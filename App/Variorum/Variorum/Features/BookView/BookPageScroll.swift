//
//  BookPageScroll.swift
//  Variorum (Mac)
//
//  **A keep home's act — moving a book page by a distance** (VX-1102, the
//  Outline's tags switch; VX-1098, Read ▸ Scroll's note-titles switch). When a
//  re-stand keeps the row she was reading where it stood on the page
//  (`OutlinePlaceKeeping`'s `keep`), the landing's act moves the page by that
//  row's distance from its kept top. Both pages do it the same way, so the two
//  pieces live here once:
//  - `BookPageScrollProbe` — one point of the page's content that hands its
//    host a view whose `enclosingScrollView` is the page's own (AppKit's,
//    under the SwiftUI scroll) — read at each act, never a scroll view held
//    across a re-parent;
//  - `BookPageScroll.move` — AppKit's own scroll of that page's clip view.
//  (Moved here from `BookView.swift` — its `OutlinePageScrollProbe` and
//  `scrollPage(_:by:)`, byte-for-byte in behaviour — when the flow became the
//  second host.)
//  - `BookPageKeepHome` — **the keep home itself, ONE for both pages** (the
//    VX-1101 ladder's R1-3): the seed, the report-as-distance, the act, the
//    finish and the supersede. The two pages had each written it, and the
//    copies had already drifted in three ways — adoption (R1-1), when the
//    first aim runs, and the supersede (the Outline's dropped the home without
//    giving the kept row's true top back to the seed table) — which is how
//    R1-1 happened. Each host keeps only what is its own: its decision road
//    (`OutlinePlaceKeeping`), its rows' tops, and when it starts the landing.
//  - **VX-1126:** where the page's policy puts a knocked-off row back at once
//    (the Outline's), the move is made IN THE REPORT'S OWN UPDATE — before
//    that frame commits — with the next-turn put-back kept as a backstop that
//    reads the row's true place (`BookPageScroll.mark`); see `report`.
//  - **VX-1147:** the same home serves the Outline's mint arrival, whose row
//    belongs anywhere WHOLLY on the page (`Place.onPage`): the page moves only
//    as far as it must to show the new note, and not at all where it already
//    stands on the page — ONE move per arrival, made by the new row's report,
//    or by the backstop a turn later where it reports nothing new; never by
//    the reveal's first aim (`act`).
//

import AppKit
import SwiftUI

/// **A view inside a book page's content**, handed to its host so a keep
/// home's act can reach the page's scroll view (`NSView.enclosingScrollView`,
/// read at each act). One point; draws nothing; takes no events.
struct BookPageScrollProbe: NSViewRepresentable {
    let found: (NSView) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = ProbeView()
        found(view)
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {}

    private final class ProbeView: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}

enum BookPageScroll {
    /// **Move the page by `distance`** (positive: DOWN — the residual's sign,
    /// `LandingReach`'s convention), clamped to the document by the clip view
    /// itself. AppKit's own scroll of the page's clip view: the road VX-680's
    /// block reveal already moves the Outline by (`scrollToVisible`) and the
    /// suites' `scrollPage`. It carries no scroll phase, so it is never read as
    /// her hand; the page's own observer reports where it lands, and the rows'
    /// reports feed the landing as ever.
    @MainActor
    static func move(_ scroll: NSScrollView, by distance: CGFloat) {
        guard abs(distance) > 0.5 else { return }
        let clip = scroll.contentView
        var bounds = clip.bounds
        bounds.origin.y += clip.isFlipped ? distance : -distance
        clip.scroll(to: clip.constrainBoundsRect(bounds).origin)
        scroll.reflectScrolledClipView(clip)
    }

    /// **VX-1126 — how far the page has scrolled, in `move`'s own sign** (a
    /// move by `d` adds `d`): the clip view's origin, read the way `move`
    /// writes it. A row's top reported at mark `m` stands at `top − (now − m)`
    /// once the page has moved since, until its next report — what a keep
    /// home reads its row's TRUE place by (`BookPageKeepHome.place`).
    @MainActor
    static func mark(_ scroll: NSScrollView) -> CGFloat {
        let clip = scroll.contentView
        return clip.isFlipped ? clip.bounds.origin.y : -clip.bounds.origin.y
    }
}

/// **A keep home — a landing whose home is a row's own place on the page**:
/// a kept top (`OutlinePlaceKeeping`'s `keep`: a re-stand that keeps the row
/// she was reading where it stood), or — the Outline's mint arrival, VX-1147 —
/// wholly on the page, the page moving as little as it must (`Place.onPage`).
/// While set, the PENDING landing on its anchor hears the row's DISTANCE from
/// its home (0 = home), never its raw top, and the landing's act moves the
/// page by that distance (`BookPageScroll.move`). One per page, held by the
/// page's own reference box (the Outline's `OutlineLandingBox`, the flow's
/// `FlowPlaceBox`); the host hands each call its rows' tops (and, for an
/// on-page home, their heights and the page's height) and its one
/// `LandingAuthority`. A keep landing adopts no target in either host (R1-1):
/// nothing on the page moves, so the follower's rule names what the page
/// shows when it ends; an on-page landing's target is the note she just
/// made, which its host adopts.
@MainActor
final class BookPageKeepHome {
    /// Where a home's row belongs on the page.
    enum Place: Equatable {
        /// A fixed top, in the page's visible space — the row kept where it
        /// stood.
        case top(CGFloat)
        /// Wholly on the page, the page moving as little as it must
        /// (`onPageDistance`) — not at all while the row already stands on it.
        case onPage
    }

    /// **How far the page must move** (positive: DOWN — `move`'s sign) for a
    /// row at `top`, `height` tall, to stand at its home: to its kept top; or,
    /// on the page, `onPageDistance` — 0 before the row's height and the page's
    /// are known (nothing to move toward yet). Pure; pinned.
    nonisolated static func distance(
        _ place: Place, top: CGFloat, height: CGFloat?, viewport: CGFloat?
    ) -> CGFloat {
        switch place {
        case .top(let kept):
            return top - kept
        case .onPage:
            guard let height, let viewport, viewport > 0 else { return 0 }
            return onPageDistance(top: top, height: height, viewport: viewport)
        }
    }

    /// **The least move that shows a row wholly** (VX-1147): none while it
    /// stands on the page; up to its top when it starts above the page's top;
    /// down until its foot stands at the page's foot when it runs below —
    /// never past its own top, so a row taller than the page shows its top.
    nonisolated static func onPageDistance(top: CGFloat, height: CGFloat, viewport: CGFloat) -> CGFloat {
        if top < 0 { return top }
        let below = top + height - viewport
        return below > 0 ? min(below, top) : 0
    }

    /// The pending home: the anchor and where its row belongs. Set only by
    /// `begin`.
    private(set) var home: (anchor: String, place: Place)?
    /// A view inside the page's content (`BookPageScrollProbe`) whose
    /// enclosing scroll view is the page's own — what the act moves. Weak:
    /// the page owns it.
    weak var probe: NSView?
    /// The kept row's latest report while it homes — its top, and the page's
    /// scroll mark when it was taken (`BookPageScroll.mark`) — what the row's
    /// TRUE place is read from after the page has moved (`place`; VX-1126).
    private var seen: (top: CGFloat, mark: CGFloat)?
    /// The home row's latest height and the page's height at that report — an
    /// on-page home's distance reads them (a kept top never does).
    private var seenHeight: CGFloat?
    private var viewport: CGFloat?
    /// One backstop put-back queued at a time (several reports in one turn are
    /// one look, at the row's true place then).
    private var putBackQueued = false
    /// The mark the page stood at right after the last same-update move, so
    /// the next look (a report or the backstop) can tell whether the page KEPT
    /// it (VX-1126).
    private var movedTo: CGFloat?
    /// False once a same-update move was NOT kept (the page's offset re-applied
    /// over it — row 100's class): the rest of this landing is put back by the
    /// backstop alone, R1-2's behaviour, so the two can never trade frames for
    /// the rest of the landing. A new landing starts trusting it again.
    private var movesInTheUpdate = true
    /// An on-page home's landing whose FIRST aim has not run yet — set by
    /// `begin`, taken by that aim (`act`), which leaves the move to the row's
    /// report. Weak: the host owns the authority.
    private weak var firstAimPending: LandingAuthority?

    #if DEBUG
    /// **VX-1126's DEBUG story** — the host's own trace (the Outline hands
    /// `BookOutlineGeometry.trace`; nil writes nothing — the flow): each report
    /// of the kept row with its height when the host gives one and the page's
    /// scroll mark at that report (`<anchor> KEEP report top=<t> h=<h>
    /// mark=<m>`), and each move this home made with WHEN it ran (`<anchor>
    /// KEEP move <now|next-turn|act> d=<d>`), so a pin can say what the page
    /// showed between a report and a move, and what the row stood at.
    var note: ((String) -> Void)?

    private func noteReport(_ anchor: String, top: CGFloat, height: CGFloat?) {
        guard let note else { return }
        let mark = probe?.enclosingScrollView.map(BookPageScroll.mark) ?? 0
        note("\(anchor) KEEP report top=\(top)" + (height.map { " h=\($0)" } ?? "") + " mark=\(mark)")
    }

    private func noteMove(_ anchor: String, _ when: String, _ distance: CGFloat) {
        note?("\(anchor) KEEP move \(when) d=\(distance)")
    }
    #endif

    init() {}

    /// **What a re-stand's decision asks of a landing**: nothing (`leave`),
    /// the row at the edge (`land` — the shipped act, no kept top), or the
    /// row kept where it stood (`keep`) — which, on a page the probe cannot
    /// reach, falls back to the shipped act rather than none.
    func landing(for decision: OutlinePlaceKeeping.Decision) -> (anchor: String, keptTop: CGFloat?)? {
        switch decision {
        case .leave:
            return nil
        case .land(let anchor):
            return (anchor, nil)
        case .keep(let anchor, let top):
            return (anchor, probe?.enclosingScrollView == nil ? nil : top)
        }
    }

    /// **A landing STARTS on `anchor`** — every landing on the page, kept or
    /// not, calls this first. A home an earlier landing was still keeping is
    /// let go (`drop` — the authority's `land` replaces that landing
    /// silently, so its finish never runs); then, for a keep, the new home and
    /// its SEED: the row's distance from that place now (until this landing
    /// its reports said its raw top, and the authority seeds a landing from
    /// the last report — a row that never moves reports nothing, so a raw seed
    /// would read as "away" until the watchdog).
    func begin(
        _ anchor: String, keepingTop kept: CGFloat?, tops: [String: CGFloat],
        authority: LandingAuthority
    ) {
        begin(anchor, place: kept.map(Place.top), tops: tops, authority: authority)
    }

    /// `begin` for either home — `heights` and `viewport` are what an on-page
    /// home's seed reads (a row not yet reported seeds as home: its first
    /// report, in the update it is laid out, says where it is).
    func begin(
        _ anchor: String, place: Place?, tops: [String: CGFloat],
        heights: [String: CGFloat] = [:], viewport: CGFloat? = nil,
        authority: LandingAuthority
    ) {
        drop(tops: tops, authority: authority)
        guard let place else { return }
        home = (anchor: anchor, place: place)
        // A report is kept only with the mark it was read at (no scroll view
        // reached, no true place — the act then reads the host's top).
        seen = nil
        seenHeight = heights[anchor]
        self.viewport = viewport
        movedTo = nil
        movesInTheUpdate = true
        firstAimPending = place == .onPage ? authority : nil
        if let top = tops[anchor], let scroll = probe?.enclosingScrollView {
            seen = (top: top, mark: BookPageScroll.mark(scroll))
        }
        switch place {
        case .top(let kept):
            authority.noteTop(anchor, (tops[anchor] ?? kept) - kept)
        case .onPage:
            authority.noteTop(anchor, tops[anchor].map {
                Self.distance(place, top: $0, height: seenHeight, viewport: viewport)
            } ?? 0)
        }
    }

    /// The home row's distance from its home when it stands at `top`.
    private func distance(_ place: Place, top: CGFloat) -> CGFloat {
        Self.distance(place, top: top, height: seenHeight, viewport: viewport)
    }

    /// **Where the kept row stands NOW** (VX-1126): its last report, moved by
    /// however far the page has scrolled since that report — exact until the
    /// row reports again (a change in the column's layout brings a new
    /// report). nil before the row has reported.
    private func place(_ scroll: NSScrollView) -> CGFloat? {
        guard let seen else { return nil }
        return seen.top - (BookPageScroll.mark(scroll) - seen.mark)
    }

    /// Did the page keep the last same-update move? Asked once, at the next
    /// look; a page standing elsewhere than the move left it means the move
    /// was not kept, and the rest of the landing is the backstop's.
    private func checkTheLastMove(_ anchor: String, _ scroll: NSScrollView) {
        guard let expected = movedTo else { return }
        movedTo = nil
        guard abs(BookPageScroll.mark(scroll) - expected) > 0.5 else { return }
        movesInTheUpdate = false
        #if DEBUG
        note?("\(anchor) KEEP move not kept — the backstop alone from here")
        #endif
    }

    /// **A row reported its top** (and, from a host with on-page homes, its
    /// height and the page's height). While the PENDING landing homes on this
    /// row, the authority hears the row's distance from its home (`distance`),
    /// and this answers true — the host reports nothing else for the row. An
    /// on-page home's row is moved exactly as a kept row is, below: the new
    /// note's first report, in the update that lays it out, moves the page
    /// before that frame commits.
    ///
    /// **The VX-1101 ladder's R1-2 — a kept row knocked off its place is put
    /// back at once, not at the authority's next quiet look.** A keep landing
    /// starts in the re-stand's own breath (the Outline's switch `onChange`),
    /// before the move's layout, so its first aim moves nothing; the rows above
    /// that change height then push the kept row off by their growth, and the
    /// authority's correction came only at its quiet interval (0.25 s at the
    /// Outline's `.quiet` pace) — the line she was reading shifted for a
    /// quarter second, then jumped back. R1-2 put it back on the next
    /// main-queue turn instead, which left ONE frame: the update that laid the
    /// grown rows out committed its frame before that turn ran (VX-1126 — the
    /// stage caught it, one frame about 20 pt low).
    ///
    /// **VX-1126 — the page moves IN THE SAME UPDATE as the height change.**
    /// A report more than the policy's tolerance away moves the page NOW, by
    /// the distance the row just reported (the column's own measurement of
    /// what grew above it), from inside the geometry action that delivered
    /// the report — before that update's frame is committed, so no frame
    /// shows the row away. The authority then hears the row's true distance
    /// after the move. **And the next-turn put-back stays, as a BACKSTOP**
    /// (ledger row 100's lesson is that SwiftUI's scroll can re-apply its own
    /// offset over a scroll made while its content changes size — the reason
    /// R1-2 kept out of the reporting update): one turn later it reads the
    /// row's TRUE place (`place` — the last report, moved by however far the
    /// page has scrolled since) and moves the page by what is left, which is
    /// nothing when the same-update move stood, and exactly R1-2's put-back
    /// when it did not; and a same-update move the page did not keep is not
    /// tried again in that landing (`movesInTheUpdate`), so the two can never
    /// trade frames. So the frame goes where SwiftUI lets the move stand,
    /// and nothing is worse anywhere else. The authority still hears every
    /// report and settles at its hold; its policy, pace and budget are
    /// untouched, and so is every landing that is not a keep home (the `.land`
    /// arm — the row at the edge — included).
    ///
    /// **Only where the page's own policy corrects at the quiet interval**
    /// (`LandingCorrectionPace.quiet` — the Outline's): a page whose policy
    /// SPACES its corrections by the hold (`.spacedByTheHold` — Read ▸
    /// Scroll's flow, for row 100's measured reason: a correction issued inside
    /// a content storm is undone) keeps that spacing, so its keep home is
    /// exactly what it was. One code path; the difference is each page's
    /// policy data, never a per-host branch. (The flow also starts its keep
    /// landing a turn late, so its first aim already reads the toggle's
    /// layout.)
    func report(
        _ anchor: String, top: CGFloat, height: CGFloat? = nil, viewport: CGFloat? = nil,
        authority: LandingAuthority
    ) -> Bool {
        guard authority.anchor == anchor, let home, home.anchor == anchor else { return false }
        #if DEBUG
        noteReport(anchor, top: top, height: height)
        #endif
        let scroll = probe?.enclosingScrollView
        if let scroll { checkTheLastMove(anchor, scroll) }
        // The mark BEFORE any move: the report was laid out at this scroll
        // (kept only with a mark — see `begin`).
        seen = scroll.map { (top: top, mark: BookPageScroll.mark($0)) }
        if let height { seenHeight = height }
        if let viewport { self.viewport = viewport }
        let distance = self.distance(home.place, top: top)
        authority.noteTop(anchor, distance)
        if abs(distance) > authority.policy.tolerance, Self.putsBackAtOnce(authority.policy.correctionPace) {
            // VX-1126: the same update — the move before this frame commits
            // (unless an earlier one in this landing was not kept).
            if let scroll, movesInTheUpdate {
                #if DEBUG
                noteMove(anchor, "now", distance)
                #endif
                BookPageScroll.move(scroll, by: distance)
                movedTo = BookPageScroll.mark(scroll)
                // What the row's distance is now, by the page's own scroll
                // (0 when the move stood; the residual when the document's end
                // clamped it) — the authority settles on the truth.
                if let now = place(scroll) { authority.noteTop(anchor, self.distance(home.place, top: now)) }
            }
            // The backstop, a turn later, at the row's true place.
            putBack(anchor, authority: authority)
        }
        return true
    }

    /// Whether a page whose policy corrects at `pace` puts a knocked-off kept
    /// row back at once — in the report's own update, with the next-turn
    /// backstop (above). Pure; pinned.
    nonisolated static func putsBackAtOnce(_ pace: LandingCorrectionPace) -> Bool {
        switch pace {
        case .quiet: true
        case .spacedByTheHold: false
        }
    }

    /// **The backstop**, on the next main-queue turn: only while the same
    /// landing still homes on the same row (her scroll, a supersede or the
    /// page leaving in the turn between cancels it), by what is LEFT of the
    /// row's distance at its true place (`place`) — nothing when the
    /// same-update move stood (VX-1126), R1-2's put-back when SwiftUI undid it.
    private func putBack(_ anchor: String, authority: LandingAuthority) {
        guard !putBackQueued else { return }
        putBackQueued = true
        DispatchQueue.main.async { [self, weak authority] in
            self.putBackQueued = false
            guard let authority, authority.anchor == anchor,
                  let home = self.home, home.anchor == anchor,
                  let scroll = self.probe?.enclosingScrollView
            else { return }
            self.checkTheLastMove(anchor, scroll)
            guard let now = self.place(scroll) else { return }
            let left = self.distance(home.place, top: now)
            guard abs(left) > 0.5 else { return }
            #if DEBUG
            self.noteMove(anchor, "next-turn", left)
            #endif
            BookPageScroll.move(scroll, by: left)
        }
    }

    /// **The landing's act.** Homing on `anchor`: move the page by the row's
    /// distance from its home at its TRUE place (`place` — VX-1126: a
    /// correction never re-applies a distance the page already took; before
    /// the row has reported, the host's last top) — nothing on a first aim
    /// made before the re-stand's layout has reported (the distance is 0, so
    /// a page with no reason to move never does), nothing for a row never
    /// reported (a new note not yet laid out), nothing when the probe cannot
    /// reach the page — and answer true (the host's own act is not taken).
    ///
    /// **An on-page home's FIRST aim moves nothing itself** (VX-1147): it
    /// runs inside the update that runs the reveal (the authority's `land`
    /// aims at once), and the reports that update delivers next were laid
    /// out before any move made here, at the mark the page stood at — so a
    /// move now is counted again by the row's report, which reads its top as
    /// if laid out after it (`report` takes the mark at delivery). The row's
    /// report in that update makes the one least move from its own geometry;
    /// the backstop (`putBack`), a turn later, moves by what is still left at
    /// the row's true place — nothing after that report's move, the whole
    /// least move where the row reported nothing new. A kept top's first aim
    /// is 0 by construction (its kept top IS the row's last top) and keeps
    /// the act as it was.
    func act(_ anchor: String, tops: [String: CGFloat]) -> Bool {
        guard let home, home.anchor == anchor else { return false }
        if let authority = firstAimPending {
            firstAimPending = nil
            #if DEBUG
            note?("\(anchor) KEEP first aim left to the row's report")
            #endif
            putBack(anchor, authority: authority)
            return true
        }
        if let scroll = probe?.enclosingScrollView, let top = place(scroll) ?? tops[anchor] {
            let distance = self.distance(home.place, top: top)
            #if DEBUG
            noteMove(anchor, "act", distance)
            #endif
            BookPageScroll.move(scroll, by: distance)
        }
        return true
    }

    /// **The keep landing ENDED** (settled, given up or handed over — never at
    /// the authority's `end()`, which is the page leaving: `forget`): the
    /// authority's seed table gets the ROW's true top back (its reports
    /// carried the distance while it homed — a later landing on the row must
    /// seed from where the row is), and the home goes.
    func finish(_ ended: String, tops: [String: CGFloat], authority: LandingAuthority) {
        guard let home, home.anchor == ended else { return }
        drop(tops: tops, authority: authority)
    }

    /// A home let go (its landing ended, or another landing supersedes it):
    /// the row's true top back to the seed table, and the home goes.
    func drop(tops: [String: CGFloat], authority: LandingAuthority) {
        guard let home else { return }
        self.home = nil
        seen = nil
        seenHeight = nil
        viewport = nil
        movedTo = nil
        firstAimPending = nil
        if let top = tops[home.anchor] { authority.noteTop(home.anchor, top) }
    }

    /// The page left: its landing died with it (`LandingAuthority.end()`,
    /// silent), and with it the place it was keeping.
    func forget() {
        home = nil
        seen = nil
        seenHeight = nil
        viewport = nil
        movedTo = nil
        firstAimPending = nil
    }
}
