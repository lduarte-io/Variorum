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
}

/// **A keep home — a landing whose home is a row's own place on the page**
/// (`OutlinePlaceKeeping`'s `keep`: a re-stand that keeps the row she was
/// reading where it stood). While set, the PENDING landing on its anchor hears
/// the row's DISTANCE from its kept top (0 = home), never its raw top, and the
/// landing's act moves the page by that distance (`BookPageScroll.move`).
/// One per page, held by the page's own reference box (the Outline's
/// `OutlineLandingBox`, the flow's `FlowPlaceBox`); the host hands each call
/// its rows' tops and its one `LandingAuthority`. A keep landing adopts no
/// target in either host (R1-1): nothing on the page moves, so the follower's
/// rule names what the page shows when it ends.
@MainActor
final class BookPageKeepHome {
    /// The pending home: the anchor and the top it keeps, in the page's
    /// visible space. Set only by `begin`.
    private(set) var home: (anchor: String, top: CGFloat)?
    /// A view inside the page's content (`BookPageScrollProbe`) whose
    /// enclosing scroll view is the page's own — what the act moves. Weak:
    /// the page owns it.
    weak var probe: NSView?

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
        drop(tops: tops, authority: authority)
        guard let kept else { return }
        home = (anchor: anchor, top: kept)
        authority.noteTop(anchor, (tops[anchor] ?? kept) - kept)
    }

    /// **A row reported its top.** While the PENDING landing homes on this
    /// row, the authority hears the row's distance from its kept top, and
    /// this answers true — the host reports nothing else for the row.
    func report(_ anchor: String, top: CGFloat, authority: LandingAuthority) -> Bool {
        guard authority.anchor == anchor, let home, home.anchor == anchor else { return false }
        authority.noteTop(anchor, top - home.top)
        return true
    }

    /// **The landing's act.** Homing on `anchor`: move the page by the row's
    /// distance from its kept top — nothing on a first aim made before the
    /// re-stand's layout has reported (the distance is 0, so a page with no
    /// reason to move never does), nothing when the probe cannot reach the
    /// page — and answer true (the host's own act is not taken).
    func act(_ anchor: String, tops: [String: CGFloat]) -> Bool {
        guard let home, home.anchor == anchor else { return false }
        if let scroll = probe?.enclosingScrollView, let top = tops[anchor] {
            BookPageScroll.move(scroll, by: top - home.top)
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
        if let top = tops[home.anchor] { authority.noteTop(home.anchor, top) }
    }

    /// The page left: its landing died with it (`LandingAuthority.end()`,
    /// silent), and with it the place it was keeping.
    func forget() {
        home = nil
    }
}
