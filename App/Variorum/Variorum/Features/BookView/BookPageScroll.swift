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
