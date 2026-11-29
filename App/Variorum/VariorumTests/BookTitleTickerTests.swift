//
//  BookTitleTickerTests.swift
//  VariorumTests
//
//  **VX-1080 (T-2 as amended by R-1036-35) — a long note title in a book**:
//  at rest one line cut with "…"; the radio ticker ONLY under the pointer and
//  on the live note; one title moving at a time, the pointer's first; never
//  under Reduce Motion. The ticker is the wing label's (`WingMarquee`, its
//  `.ellipsis` rest — a parameter, never a sibling: `WingToolbarLabelTests`
//  stay unmodified and green as the parity proof). These pins hold the
//  arbiter and the plan's new gate; the motion itself is a walk clip.
//

import CoreGraphics
import Foundation
import Testing
@testable import Variorum

@MainActor
@Suite("VX-1080 — the long title rests with …, and one moves at a time")
struct BookTitleTickerTests {
    // MARK: - The arbiter (pure)

    @Test func thePointersTitleMovesFirst() {
        #expect(BookTitleTickerRule.mover(hovered: "a", live: "b", overflowing: ["a", "b"]) == "a",
                "the title under the pointer moves; the live note's waits")
    }

    @Test func theLiveNotesTitleMovesWhenThePointerIsElsewhere() {
        #expect(BookTitleTickerRule.mover(hovered: nil, live: "b", overflowing: ["a", "b"]) == "b")
        #expect(BookTitleTickerRule.mover(hovered: "a", live: "b", overflowing: ["b"]) == "b",
                "a title that FITS never claims the pointer — the live note's keeps moving")
    }

    @Test func aTitleThatFitsNeverMoves() {
        #expect(BookTitleTickerRule.mover(hovered: "a", live: "b", overflowing: []) == nil)
        #expect(BookTitleTickerRule.mover(hovered: nil, live: nil, overflowing: ["a"]) == nil,
                "no pointer, no live note: every title rests")
    }

    @Test func theModelHoldsOneMoverAndForgetsAReleasedRow() {
        let ticker = BookTitleTickerModel()
        ticker.title("a", overflows: true)
        ticker.title("b", overflows: true)
        #expect(ticker.isMoving("b", live: "b") && !ticker.isMoving("a", live: "b"))
        ticker.pointer("a", isOn: true)
        #expect(ticker.isMoving("a", live: "b") && !ticker.isMoving("b", live: "b"), "one at a time")
        ticker.pointer("a", isOn: false)
        #expect(ticker.isMoving("b", live: "b"), "the pointer left: the live note's moves again")
        ticker.pointer("a", isOn: true)
        ticker.forget("a")
        #expect(ticker.hovered == nil && !ticker.overflowing.contains("a"), "a released row lets go")
        ticker.pointer("b", isOn: false)
        #expect(ticker.hovered == nil, "a pointer leaving a card it was not on changes nothing")
    }

    // MARK: - The ticker's plan, gated

    @Test func anInactiveTitleIsStillAndSoIsReduceMotion() {
        #expect(WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: false, active: false) == .still,
                "at rest: no clock at all")
        #expect(WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: true, active: true) == .still,
                "never under Reduce Motion")
        #expect(WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: false, active: true).loops)
        #expect(WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: false)
                == WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: false, active: true),
                "the wing label's call (no gate) is the active plan, byte for byte")
    }

    @Test func overflowIsThePlansOwnTest() {
        #expect(WingMarqueePlan.overflows(words: 120.4, viewport: 120) == false, "sub-point noise")
        #expect(WingMarqueePlan.overflows(words: 121, viewport: 120))
        #expect(WingMarqueePlan.overflows(words: 200, viewport: 0) == false, "unmeasured")
    }

    @Test func theTitlesRestIsTheEllipsisAndTheWingLabelsTheClip() {
        let title = WingMarquee(words: "a long title", maxWidth: .infinity, resting: .ellipsis, active: false)
        #expect(title.resting == .ellipsis && !title.active)
        let wing = WingMarquee(words: "in walk wing", maxWidth: 53)
        #expect(wing.resting == .clip && wing.active, "the wing label's defaults are its shipped arm")
        #expect(wing.asker == .standing, "VX-1104: the wing label never takes the pointer's lead")
    }

    // MARK: - VX-1104 — the hover-intent lead (her "it should start faster")

    /// Under the POINTER the first pass waits the short hover-intent lead
    /// (PROVISIONAL P-1101-B1-3, 0.4 s); every later pass the 2.5-s rest.
    @Test func thePointersTitleStartsAfterTheShortLeadAndRestsAsBefore() {
        let pointer = WingMarqueePlan.plan(
            words: 300, viewport: 120, reduceMotion: false, active: true, asker: .pointer)
        guard case .ticker(let ticker) = pointer else {
            Issue.record("the pointer's long title ticks: \(pointer)")
            return
        }
        #expect(WingMarqueePlan.hoverLead == 0.4, "the lead (PROVISIONAL P-1101-B1-3)")
        #expect(ticker.firstWait == WingMarqueePlan.hoverLead, "the first pass waits the lead")
        #expect(ticker.rest == 2.5, "the rest between passes is unchanged")
        #expect(WingMarqueePlan.hoverLead < WingMarqueePlan.rest)
    }

    /// The live note's arm and the wing label keep the standing plan, byte for
    /// byte (PROVISIONAL P-1101-B1-4): the first pass waits the rest.
    @Test func theLiveArmAndTheWingLabelKeepTheirStandingPlan() {
        let standing = WingMarqueePlan.plan(
            words: 300, viewport: 120, reduceMotion: false, active: true, asker: .standing)
        #expect(standing == WingMarqueePlan.plan(words: 300, viewport: 120, reduceMotion: false),
                "the wing label's call is the standing plan")
        guard case .ticker(let ticker) = standing else {
            Issue.record("a long title ticks: \(standing)")
            return
        }
        #expect(ticker.lead == nil && ticker.firstWait == WingMarqueePlan.rest)
        #expect(WingMarqueePlan.plan(words: 101, viewport: 53, reduceMotion: false)
                == .ticker(.init(travel: 125, duration: 5, rest: 2.5)),
                "the wing label's plan, as its own suite pins it")
    }

    /// Reduce Motion still moves nothing, whoever asks; a title that fits never moves.
    @Test func thePointerNeverOverridesReduceMotionOrAFittingTitle() {
        #expect(WingMarqueePlan.plan(
            words: 300, viewport: 120, reduceMotion: true, active: true, asker: .pointer) == .still)
        #expect(WingMarqueePlan.plan(
            words: 100, viewport: 120, reduceMotion: false, active: true, asker: .pointer) == .still)
    }

    /// The arbiter names who asked: the pointer's title (the pointer's lead),
    /// else the live note's (the standing rest) — still one at a time.
    @Test func theArbiterNamesWhoAsked() {
        #expect(BookTitleTickerRule.move(hovered: "a", live: "b", overflowing: ["a", "b"])?.asker == .pointer)
        #expect(BookTitleTickerRule.move(hovered: nil, live: "b", overflowing: ["a", "b"])?.asker == .standing)
        #expect(BookTitleTickerRule.move(hovered: "b", live: "b", overflowing: ["b"])?.asker == .pointer,
                "the live note's title under the pointer takes the pointer's lead")
        #expect(BookTitleTickerRule.move(hovered: "a", live: "b", overflowing: ["b"])?.asker == .standing,
                "a title that fits never claims the pointer")
        let ticker = BookTitleTickerModel()
        ticker.title("a", overflows: true)
        ticker.title("b", overflows: true)
        ticker.pointer("a", isOn: true)
        #expect(ticker.asker("a", live: "b") == .pointer && ticker.isMoving("a", live: "b"))
        #expect(ticker.asker("b", live: "b") == .standing && !ticker.isMoving("b", live: "b"), "one at a time")
        ticker.pointer("a", isOn: false)
        #expect(ticker.asker("b", live: "b") == .standing && ticker.isMoving("b", live: "b"))
    }
}
