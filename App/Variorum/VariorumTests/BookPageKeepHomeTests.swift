//
//  BookPageKeepHomeTests.swift
//  VariorumTests
//
//  **VX-1126 — the keep home's own mechanism, without a window.** The Outline's
//  keep case showed ONE displaced frame: the cards above the edge changed
//  height in one update, and R1-2's put-back ran on the next main-queue turn,
//  after that update's frame was committed. The fix moves the page in the
//  REPORT'S OWN UPDATE (inside the geometry action that delivered the report)
//  and keeps the next-turn put-back as a BACKSTOP that reads the row's true
//  place (`BookPageScroll.mark`). Whether a frame is drawn is the hosted frame
//  pin's (`BookTagsSwitchPlaceTests/withACardAboveTheTopEdgeNoFrameShowsTheRow
//  SheWasReadingAway`); these pins are the arithmetic and the order, on
//  AppKit's own scroll view, load-independent:
//  - a knocked-off kept row is put back IN THE REPORT'S CALL (this file lands
//    with the fix, so its red-on-old is a behavioral revert: with the
//    report's same-update move removed it is RED — the page moves only a turn
//    later, R1-2's tree);
//  - the backstop moves nothing when that move stood, and puts the row back
//    when the page's offset was re-applied behind its back (ledger row 100's
//    class);
//  - the landing's act reads the row's TRUE place, so a correction after a
//    same-update move never moves the page a second time;
//  - a page whose policy spaces its corrections by the hold (Read ▸ Scroll's
//    flow) puts nothing back of either kind;
//  - a mint's arrival (VX-1147's on-page home) moves the page ONCE, by its
//    least move, when its row reports in the update that runs the reveal —
//    the reveal's own first aim, made inside that update, is never counted
//    again by a report laid out before it; where the row reports nothing new
//    there, the backstop makes the move a turn later; an arrival already on
//    the page moves nothing.
//

import AppKit
import Foundation
import Testing
@testable import Variorum

@MainActor
@Suite("VX-1126 — the keep home moves the page in the report's own update", .serialized)
struct BookPageKeepHomeTests {
    /// A flipped document (as SwiftUI's is), so the clip view is flipped too.
    private final class FlippedDocument: NSView {
        override var isFlipped: Bool { true }
    }

    /// AppKit's own scroll view over a tall flipped document, scrolled to the
    /// middle, with a probe inside the document — the page a keep home acts on.
    private func page() -> (scroll: NSScrollView, probe: NSView) {
        let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 300, height: 400))
        let document = FlippedDocument(frame: NSRect(x: 0, y: 0, width: 300, height: 4000))
        scroll.documentView = document
        let probe = NSView(frame: NSRect(x: 0, y: 0, width: 1, height: 1))
        document.addSubview(probe)
        scroll.contentView.scroll(to: NSPoint(x: 0, y: 1000))
        scroll.reflectScrolledClipView(scroll.contentView)
        return (scroll, probe)
    }

    /// **One main-queue turn — AWAITED (the backstop's).** The stage's B1-S1:
    /// these pins first spun `RunLoop.main.run(until:)` from a SYNCHRONOUS
    /// main-actor test, and a test running as a main-queue job cannot drain
    /// the main queue under itself — the backstop's `DispatchQueue.main.async`
    /// block never ran inside the test (the two undo pins read +0.0; the first
    /// pin's "moved nothing more" held vacuously). Measured headlessly in a
    /// scratch program: a block queued from a main-actor job does NOT run
    /// during a nested `RunLoop.main.run`, and DOES run before an awaited
    /// continuation queued after it. So the test suspends here, behind the
    /// backstop on the FIFO main queue, and resumes only once it has run.
    private func turn() async {
        await withCheckedContinuation { (resume: CheckedContinuation<Void, Never>) in
            DispatchQueue.main.async { resume.resume() }
        }
    }

    /// A keep landing on `row`, kept at `kept`, its row last reported there.
    private func keeping(
        _ keep: BookPageKeepHome, _ authority: LandingAuthority, row: String, kept: CGFloat
    ) {
        let tops = [row: kept]
        keep.begin(row, keepingTop: kept, tops: tops, authority: authority)
        authority.land(row) { id in _ = keep.act(id, tops: tops) }
    }

    /// **RED ON OLD (by behavioral revert — the report's same-update move
    /// removed).** The row reports 20 pt off its kept place (the cards above
    /// grew): the page moves by those 20 pt INSIDE the report's own call —
    /// before the update that reported can commit its frame — and the
    /// backstop, a turn later, finds the row home and moves nothing more.
    /// Old: the call moved nothing; the page moved a turn later.
    @Test func aKnockedOffRowIsPutBackInTheReportsOwnCall() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        keeping(keep, authority, row: "row", kept: 62)
        let start = BookPageScroll.mark(scroll)
        #expect(keep.report("row", top: 82, authority: authority), "the pending keep landing hears its row")
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the page moved by the row's 20 pt in the report's own call — not \(BookPageScroll.mark(scroll) - start)")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the backstop found the row home and moved nothing more — not \(BookPageScroll.mark(scroll) - start)")
    }

    /// **The backstop (row 100's class).** The same report, but the page's
    /// offset is put back behind the keep home's back before the turn ends
    /// (what SwiftUI's scroll can do to a scroll made while its content
    /// changes size): a turn later the backstop reads the row's TRUE place —
    /// 20 pt off again — and puts it back (R1-2's put-back did the same, from
    /// its own latest report). RED with the backstop removed.
    @Test func theBackstopPutsTheRowBackWhenTheMoveWasUndone() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        keeping(keep, authority, row: "row", kept: 62)
        let start = BookPageScroll.mark(scroll)
        _ = keep.report("row", top: 82, authority: authority)
        // Undone behind its back: the clip back where it was.
        scroll.contentView.scroll(to: NSPoint(x: 0, y: start))
        scroll.reflectScrolledClipView(scroll.contentView)
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the backstop put the row back by its true distance — the page at +\(BookPageScroll.mark(scroll) - start), not +20")
    }

    /// **The bound (row 100's class, should it bite every time).** A
    /// same-update move the page did NOT keep (its offset put back behind the
    /// keep home's back) is never tried again in that landing: the row's next
    /// report, still 20 pt off, moves nothing in its call — the backstop alone
    /// puts it back a turn later (R1-2's behaviour). So the two can never trade
    /// frames for the rest of a landing. RED with the bound removed (the
    /// `movesInTheUpdate` guard): the second report would move in its call.
    @Test func anUndoneMoveLeavesTheRestOfTheLandingToTheBackstop() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        keeping(keep, authority, row: "row", kept: 62)
        let start = BookPageScroll.mark(scroll)
        _ = keep.report("row", top: 82, authority: authority)
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5, "the first move, in the call")
        // Not kept: the clip back where it was, and the row re-reports there.
        scroll.contentView.scroll(to: NSPoint(x: 0, y: start))
        scroll.reflectScrolledClipView(scroll.contentView)
        _ = keep.report("row", top: 82, authority: authority)
        #expect(abs(BookPageScroll.mark(scroll) - start) <= 0.5,
                "a move the page did not keep is not tried again in the call — the page at +\(BookPageScroll.mark(scroll) - start)")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the backstop put the row back — the page at +\(BookPageScroll.mark(scroll) - start), not +20")
    }

    /// **The act reads the row's true place.** After the report's own move,
    /// a landing correction (the authority's act) with the host's last raw top
    /// still saying 82 moves the page by NOTHING more — the row is home. With
    /// the act reading the host's raw top, the page would take the same 20 pt
    /// twice. A guard of the fix's own combination (R1-2's tree made no
    /// same-update move to double): RED on this tree with the act's `place`
    /// reading removed (R-C3).
    ///
    /// **Judged AT THE ACT, before any turn** (the re-verify window's B1-S3:
    /// judged only after the turn, this pin stayed green under R-C3). The act
    /// that reads the raw top DOES move the page a second time (+40), but the
    /// backstop queued by the report runs on the next turn, reads the row's
    /// true place (20 pt above its home now), finds the page off where the
    /// same-update move left it, and moves it back by 20 — so after the turn
    /// the page stands at +20 either way, and the overshoot (a frame drawn 20
    /// pt the wrong way) is invisible to a reading taken then. The act's own
    /// effect is the page right after the call; the after-turn reading stays
    /// as the second half (nothing else moves it).
    @Test func theActNeverMovesThePageByADistanceItAlreadyTook() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        keeping(keep, authority, row: "row", kept: 62)
        let start = BookPageScroll.mark(scroll)
        _ = keep.report("row", top: 82, authority: authority)
        #expect(keep.act("row", tops: ["row": 82]), "the keep home takes the act")
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the act moved the page by nothing more — the page at +\(BookPageScroll.mark(scroll) - start) right after the act, not +20")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 20)) <= 0.5,
                "the page moved by 20 in all, never twice — not \(BookPageScroll.mark(scroll) - start)")
    }

    // MARK: - A mint's arrival (the on-page home, VX-1147)

    /// The page's height in these pins — the scroll view `page()` builds.
    private static let viewport: CGFloat = 400

    /// An arrival's landing on `row`, as the Outline starts one: the on-page
    /// home seeded from the row's last report (`seed`), then the authority's
    /// `land`, whose FIRST aim — the keep home's act — runs at once, inside
    /// the update that runs the reveal.
    private func arriving(
        _ keep: BookPageKeepHome, _ authority: LandingAuthority, row: String,
        seed: (top: CGFloat, height: CGFloat)
    ) {
        let tops = [row: seed.top]
        keep.begin(
            row, place: .onPage, tops: tops, heights: [row: seed.height], viewport: Self.viewport,
            authority: authority)
        authority.land(row) { id in _ = keep.act(id, tops: tops) }
    }

    /// **RED ON OLD — the live order the walk traced.** The entries delivered
    /// the new note before its arrival, so its row stood and reported as a
    /// CARD below the fold (top 380, 50 tall: its foot 30 pt under the page's
    /// foot). The arrival focuses the note and asks for the reveal in one turn;
    /// the next update lays the row out EXPANDED (104 tall, the same top), runs
    /// the reveal — the landing's first aim — and only then delivers the row's
    /// report, laid out before anything in that update moved the page. One
    /// least move shows the expanded note: 380 + 104 − 400 = 84. Old: the first
    /// aim moved the page 30 from the card's report, and the report, read as
    /// if laid out after that move, moved it 84 more — the first move counted
    /// twice, 30 pt of air under the note (the walk's: 149, then 203, 151 pt of
    /// air). The note's foot is read off that report and the page's whole move
    /// since the landing began — where the row truly stands.
    @Test func anArrivalWhoseRowReportsInTheRevealsUpdateMovesThePageOnce() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        let start = BookPageScroll.mark(scroll)
        arriving(keep, authority, row: "new", seed: (top: 380, height: 50))
        #expect(keep.report("new", top: 380, height: 104, viewport: Self.viewport, authority: authority),
                "the pending arrival hears its row")
        func foot() -> CGFloat { 380 + 104 - (BookPageScroll.mark(scroll) - start) }
        #expect(abs(foot() - Self.viewport) <= 0.5,
                "the note's foot at the page's foot in the reveal's own update — not \(Self.viewport - foot()) pt of air (the page moved \(BookPageScroll.mark(scroll) - start), not 84)")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 84)) <= 0.5,
                "one least move in all, 84 — the page moved \(BookPageScroll.mark(scroll) - start)")
        #expect(abs(foot() - Self.viewport) <= 0.5,
                "the note's foot still at the page's foot a turn later — \(Self.viewport - foot()) pt of air")
    }

    /// **The fallback — a row that reports nothing new in the reveal's
    /// update** (it already stood as it stands, so its geometry does not
    /// change): the move its last report asks for is made by the backstop, a
    /// turn later, once — never left for the authority's quiet look. Green on
    /// the old tree too (its first aim moved at once); RED on a fix that left
    /// the first aim's move to the row's report and queued nothing behind it.
    @Test func anArrivalWhoseRowReportsNothingNewIsMovedOnceByTheBackstop() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        let start = BookPageScroll.mark(scroll)
        arriving(keep, authority, row: "new", seed: (top: 380, height: 104))
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - (start + 84)) <= 0.5,
                "the least move, once, by a turn later — the page moved \(BookPageScroll.mark(scroll) - start), not 84")
    }

    /// **An arrival already on the page never moves it** — not at its first
    /// aim, not at the row's report in that update, not a turn later. Green on
    /// both trees.
    @Test func anArrivalOnThePageMovesNothing() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .bookOutline)
        defer { authority.end() }
        let start = BookPageScroll.mark(scroll)
        arriving(keep, authority, row: "new", seed: (top: 200, height: 50))
        _ = keep.report("new", top: 200, height: 104, viewport: Self.viewport, authority: authority)
        #expect(abs(BookPageScroll.mark(scroll) - start) <= 0.5, "nothing moved in the update")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - start) <= 0.5, "nothing moved a turn later")
    }

    /// **The flow keeps its keep home as it was.** On Read ▸ Scroll's policy
    /// (corrections spaced by the hold), a report off the kept place moves
    /// nothing — neither in the call nor a turn later; the authority corrects
    /// from quiet, as before.
    @Test func aPageThatSpacesItsCorrectionsPutsNothingBack() async {
        let (scroll, probe) = page()
        let keep = BookPageKeepHome()
        keep.probe = probe
        let authority = LandingAuthority(policy: .readingFlow)
        defer { authority.end() }
        keeping(keep, authority, row: "row", kept: 62)
        let start = BookPageScroll.mark(scroll)
        _ = keep.report("row", top: 82, authority: authority)
        #expect(abs(BookPageScroll.mark(scroll) - start) <= 0.5, "nothing moved in the call")
        await turn()
        #expect(abs(BookPageScroll.mark(scroll) - start) <= 0.5, "nothing moved a turn later")
    }
}
