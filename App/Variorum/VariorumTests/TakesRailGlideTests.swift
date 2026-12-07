//
//  TakesRailGlideTests.swift
//  VariorumTests
//
//  The margin rail's engagement glides the article column (R-982-8). The rule
//  and the places are the board's, unchanged — the measure pin
//  (`TakesBoardTests.theMarginGridAtRestSharesEveryStyleMeasure`) runs
//  unmodified; what these pin is the MOVE: drawn from the column's old place to
//  its new one instead of jumping, keyed on the engagement fact alone, the
//  header's control line and the article together, none under Reduce Motion.
//
//  The pure pins read `TakesRailGlide`'s rules directly. The hosted pin mounts
//  the real board and reads what the glide DREW through the DEBUG oracle
//  (`TakesRailGlideOracle`, every offset the column's translation was drawn
//  at); the glide's FACE — how it looks in both voices — is the walk's.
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
@Suite("The margin rail's engagement glides the article column (R-982-8)", .serialized, .leftWindowsLetGo)
struct TakesRailGlideTests {
    // MARK: - The rules, pure

    /// The motion is the note's side column's own — room opening beside the
    /// prose moves it the same way there — and there is none under Reduce
    /// Motion (P-982-3).
    @Test func theGlideMovesAsTheSideColumnDoesAndNotUnderReduceMotion() {
        #expect(TakesRailGlide.animation(reduceMotion: false) == PostDetailView.panelAnimation)
        #expect(TakesRailGlide.animation(reduceMotion: true) == nil)
    }

    /// At rest the column is drawn exactly where it is laid out, at every
    /// board width and every measure — so nothing the glide adds can move a
    /// resting board by a point.
    @Test func atRestTheColumnIsDrawnWhereItIsLaidOut() {
        let measures = [
            TakesBoardView.articleMeasure(engagedRailWidth: nil),
            TakesBoardView.articleMeasure(engagedRailWidth: TakesBoardView.railWidth(columns: 1)),
            TakesBoardView.articleMeasure(engagedRailWidth: TakesBoardView.railWidth(columns: 2)),
        ]
        for width in [400, 700, 900, 1200, 1500, 2400] as [CGFloat] {
            for measure in measures {
                #expect(TakesRailGlide.offset(boardWidth: width, measure: measure, shown: measure) == 0,
                        "at rest: width \(width), measure \(measure)")
            }
        }
    }

    /// A glide STARTS where the column was and covers exactly the distance its
    /// centring moves: half the rail's room on a board wide enough for both
    /// measures, less where the engaged composition overfills the board, and
    /// nothing where neither measure fits. Letting go is the mirror.
    @Test func aGlideStartsWhereTheColumnWasAndCoversTheCentringsMove() {
        let rest = TakesBoardView.articleMeasure(engagedRailWidth: nil)
        let engaged = TakesBoardView.articleMeasure(
            engagedRailWidth: TakesBoardView.railWidth(columns: 1))
        let leading = { (width: CGFloat, measure: CGFloat) in
            TakesBoardView.articleColumnLeading(boardWidth: width, measure: measure)
        }

        let wide: CGFloat = 1500
        let engaging = TakesRailGlide.offset(boardWidth: wide, measure: engaged, shown: rest)
        #expect(engaging == (engaged - rest) / 2, "a wide board: half the rail's room (\(engaging))")
        #expect(leading(wide, engaged) + engaging == leading(wide, rest),
                "drawn at the start exactly where the resting column stood")
        #expect(TakesRailGlide.offset(boardWidth: wide, measure: rest, shown: engaged) == -engaging,
                "letting go is the mirror")

        let narrow: CGFloat = 900
        let clamped = TakesRailGlide.offset(boardWidth: narrow, measure: engaged, shown: rest)
        #expect(clamped == leading(narrow, rest) - TakesBoardView.articleSidePadding,
                "an engaged composition wider than the board starts at the padding (\(clamped))")
        #expect(clamped > 0 && clamped < engaging, "…so the glide is the shorter distance")

        #expect(TakesRailGlide.offset(boardWidth: 600, measure: engaged, shown: rest) == 0,
                "neither measure fits: nothing moves")
    }

    /// Keyed on the engagement alone and scoped to the glide: a flip puts the
    /// glide's motion on the transaction and MARKS it; the column's contents
    /// drop a marked animation and keep any other (the side column's); Reduce
    /// Motion's flip clears whatever was animating, so the move is at once; a
    /// transaction that disables animations is left alone.
    @Test func theGlideIsTheEngagementsAloneAndTheContentsStayStill() {
        let glide = PostDetailView.panelAnimation

        var flip = Transaction()
        TakesRailGlide.engage(&flip, animation: glide)
        #expect(flip.animation == glide, "a flip carries the glide's motion")
        #expect(flip.isTakesRailGlide, "…marked as the glide's")
        var inside = flip
        TakesRailGlide.keepContentsStill(&inside)
        #expect(inside.animation == nil, "the column's contents never animate with the glide")

        var sideColumn = Transaction(animation: glide)
        TakesRailGlide.keepContentsStill(&sideColumn)
        #expect(sideColumn.animation == glide,
                "an animation the glide did not start reaches the contents untouched")

        var reduced = Transaction(animation: .linear)
        TakesRailGlide.engage(&reduced, animation: nil)
        #expect(reduced.animation == nil, "under Reduce Motion the move is at once")

        var disabled = Transaction()
        disabled.disablesAnimations = true
        TakesRailGlide.engage(&disabled, animation: glide)
        #expect(disabled.animation == nil && !disabled.isTakesRailGlide,
                "a transaction that disables animations is left alone")
    }

    // MARK: - The glide, drawn (hosted)

    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView,
        until predicate: () -> Bool, maxTurns: Int = 40
    ) async {
        for _ in 0..<maxTurns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    private func panes(in view: NSView) -> [PaneTextView] {
        var found: [PaneTextView] = []
        if let pane = view as? PaneTextView { found.append(pane) }
        for sub in view.subviews { found.append(contentsOf: panes(in: sub)) }
        return found
    }

    private static let sentence = "Honest prose keeps flowing along the measured line and wraps. "

    /// **RED ON OLD — the column jumped.** Her case: margin grid under
    /// follow-the-scroll, a note with no fan; its first take arrives through
    /// the store (as ⌘T, an AI's take or a sync's lands) → the rail engages →
    /// the header's control line and the article are each DRAWN on their way
    /// from the old place to the new one, by the same distance, and come to
    /// rest where the layout puts them. Follow-the-scroll off → the rail lets
    /// go → they glide back the same way. A GUARD rides along (green on both
    /// sides): a window resize with the rail engaged glides nothing.
    /// ORACLE: the DEBUG glide oracle records every offset each column's
    /// translation was drawn at, keyed by this session's probe scope; on the
    /// old board nothing is drawn through a translation at all.
    @Test func aFirstFanUnderFollowTheScrollGlidesTheHeaderAndTheArticleTogether() async throws {
        await HostLaunchSettle.wait()
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 967))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            try ops.setFanStyle(.marginGrid)
            let post = try ops.createPost(title: "the rail's glide")
            let minted = try ops.newBlock(
                in: post.id, text: String(repeating: Self.sentence, count: 5))

            let model = TakesViewModel(session: session, postID: post.id)
            model.adopt(try await db.read { try Queries.takesProjection($0, post: post.id) })
            defer { model.teardown() }
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1500, height: 1000),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(
                rootView: TakesBoardView(session: session, postID: post.id, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1500, height: 1000)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            await settle(window, hosting, until: { !panes(in: hosting).isEmpty })
            await settle(window, hosting, until: { false }, maxTurns: 6)
            // After the mount: the board's appearance sets the option from the
            // settings, so hers is set once it has appeared.
            model.followTheScroll = true
            await settle(window, hosting, until: { false }, maxTurns: 6)
            #expect(model.projection.fanStyle == .marginGrid, "fixture: margin grid")
            #expect(!model.projection.slots.contains { $0.hasFan }, "fixture: no fan yet")

            let scope = session.debugProbeScope
            let header = "\(scope)|header"
            let article = "\(scope)|article"
            let none = TakesRailGlideOracle.Seen()

            // THE RAIL ENGAGES: the first take arrives through the store.
            TakesRailGlideOracle.reset(scope)
            _ = try ops.branchVariant(minted.block.id, from: minted.variant.id)
            await settle(window, hosting, until: { model.projection.slots.contains { $0.hasFan } })
            #expect(model.projection.slots.contains { $0.hasFan }, "fixture: the first fan arrived")
            await settle(window, hosting, until: { false }, maxTurns: 15)
            let engagedHeader = TakesRailGlideOracle.seen(header) ?? none
            let engagedArticle = TakesRailGlideOracle.seen(article) ?? none
            #expect(engagedHeader.peak > 1,
                    "RED ON OLD: the header's line was drawn on its way, not jumped (\(engagedHeader))")
            #expect(engagedArticle.peak > 1,
                    "RED ON OLD: the article was drawn on its way, not jumped (\(engagedArticle))")
            #expect(abs(engagedHeader.peak - engagedArticle.peak) < 1,
                    "the header and the article glide the same distance — together")
            #expect(engagedHeader.last == 0 && engagedArticle.last == 0,
                    "both come to rest where the layout puts them")

            // A GUARD: a window resize with the rail engaged glides nothing.
            TakesRailGlideOracle.reset(scope)
            window.setContentSize(NSSize(width: 1300, height: 1000))
            hosting.frame = NSRect(x: 0, y: 0, width: 1300, height: 1000)
            await settle(window, hosting, until: { false }, maxTurns: 10)
            #expect((TakesRailGlideOracle.seen(header) ?? none).peak == 0,
                    "a width change never glides the header")
            #expect((TakesRailGlideOracle.seen(article) ?? none).peak == 0,
                    "a width change never glides the article")

            // THE RAIL LETS GO: follow-the-scroll off, no fan expanded.
            TakesRailGlideOracle.reset(scope)
            model.followTheScroll = false
            await settle(window, hosting, until: { false }, maxTurns: 15)
            let freedHeader = TakesRailGlideOracle.seen(header) ?? none
            let freedArticle = TakesRailGlideOracle.seen(article) ?? none
            #expect(freedHeader.peak < -1,
                    "RED ON OLD: letting go, the header's line glides back (\(freedHeader))")
            #expect(freedArticle.peak < -1,
                    "RED ON OLD: letting go, the article glides back (\(freedArticle))")
            #expect(abs(freedHeader.peak - freedArticle.peak) < 1, "…together")
            #expect(freedHeader.last == 0 && freedArticle.last == 0, "…to rest where laid out")
        }
    }
}
