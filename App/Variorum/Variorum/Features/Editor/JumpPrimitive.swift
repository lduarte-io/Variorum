//
//  JumpPrimitive.swift
//  Variorum
//
//  THE scroll-to-location primitive (accepted Phase 6 memo, surface 3): the
//  bounded hybrid jump — scroll to a proportional estimate, force layout of
//  the ONE target fragment (`.ensuresLayout` on a single enumeration — the
//  forced layout stays bounded to that fragment, per P1), correct the scroll
//  offset, ≤6 iterations. Measured pixel-exact at ~7 ms flat from 50k to
//  200k words.
//
//  TK(macOS 27.0; pin: TK2Spike.scrub)
//  Banned alternatives (memo): `relocateViewport(to:)` — measured broken
//  (moves the viewport, never the scroll view); `scrollRangeToVisible` —
//  caret reveal only (lands mid-viewport by design). Never px-anchor across
//  reflow or relaunch — restore by text location through this primitive.
//

import AppKit

/// The correction loop, pure — testable against a fake geometry source.
nonisolated enum JumpCorrectionLoop {
    struct Result: Equatable, Sendable {
        let finalTop: Double
        let iterations: Int
        let converged: Bool
    }

    /// `targetMinY(top)` means: scroll to `top`, lay out the ONE target
    /// fragment, report its minY (nil = geometry unavailable — bail where we
    /// are). The driver's closure performs the real scroll; tests supply a
    /// fake geometry source.
    static func run(
        initialTop: Double,
        maxScroll: Double,
        tolerance: Double = 1.0,
        maxIterations: Int = 6,
        targetMinY: (Double) -> Double?
    ) -> Result {
        run(
            initialTop: initialTop, minScroll: 0, maxScroll: { maxScroll }, tolerance: tolerance,
            maxIterations: maxIterations, targetMinY: targetMinY)
    }

    /// The same loop with the scroll range read AS OF EACH CLAMP. The
    /// driver's own layout can change the document's height while it steers,
    /// so a range computed once, before the first pass, goes stale under a
    /// jump into TK2-estimated geometry: every proposal clamps to it and the
    /// "clamped at the document edge" arm below reports convergence
    /// paragraphs above the target (the measurement is at `jump`'s
    /// `maxScroll`). A constant range is the overload above.
    ///
    /// `minScroll` (VX-85) is the lowest scroll the clip may rest at — 0,
    /// except while a find bar overlays the clip's top, when the clip may
    /// scroll that strip's height
    /// ABOVE the document so its first line can rest below the bar
    /// (`JumpPrimitive.findBarInsets`; AppKit's own contentInsets model).
    static func run(
        initialTop: Double,
        minScroll: Double = 0,
        maxScroll: () -> Double,
        tolerance: Double = 1.0,
        maxIterations: Int = 6,
        targetMinY: (Double) -> Double?
    ) -> Result {
        var top = min(max(minScroll, initialTop), maxScroll())
        var iterations = 0
        while true {
            guard let minY = targetMinY(top) else {
                return Result(finalTop: top, iterations: iterations, converged: false)
            }
            if abs(minY - top) < tolerance {
                return Result(finalTop: top, iterations: iterations, converged: true)
            }
            if iterations >= maxIterations {
                return Result(finalTop: top, iterations: iterations, converged: false)
            }
            let next = min(max(minScroll, minY), maxScroll())
            if next == top {
                // Clamped (target near the document edge): as close as the
                // scroll geometry allows.
                return Result(finalTop: top, iterations: iterations, converged: true)
            }
            top = next
            iterations += 1
        }
    }
}

/// Line resolution INSIDE one layout fragment, pure.
///
/// **Why this exists (13c 1A):** a TK2 layout fragment is a whole
/// PARAGRAPH, and a Variorum block is always its own paragraph (R26/R33).
/// So a block taller than the viewport is ONE fragment, and
/// fragment-granularity scroll anchoring collapses every reading position
/// inside it to the block's first line: measured, scrolled to y=2500 inside
/// a 6127 pt block, a fragment-level anchor answers the block's start and
/// the restore lands at y=225 — a 2275 pt leap backwards on every width
/// reflow (sidebar toggle, split divider, window resize). Both halves of
/// the anchor — read and restore — resolve to the LINE through here.
nonisolated enum FragmentLines {
    /// The line whose typographic bounds contain `y` (fragment-local).
    /// Above the first line ⇒ the first; below the last (the paragraph's
    /// trailing gap) ⇒ the last. nil ⇒ the fragment has no laid-out lines.
    static func lineIndex(atLocalY y: CGFloat, lineBounds: [CGRect]) -> Int? {
        guard !lineBounds.isEmpty else { return nil }
        for (i, bounds) in lineBounds.enumerated() where y < bounds.maxY { return i }
        return lineBounds.count - 1
    }

    /// **The line she is READING at fragment-local `y`** (QUESTIONS #147):
    /// the first line whose baseline is at or below `y`, i.e. whose letters
    /// are still on screen under an edge at `y`. nil ⇒
    /// every line's baseline is above `y` — the edge is in the paragraph's
    /// trailing spacing or cuts only its last line's descenders, and the
    /// reading position belongs to what follows. `baselines` are fragment-
    /// local (a line's typographic top plus its `glyphOrigin.y`).
    static func readingLineIndex(atLocalY y: CGFloat, baselines: [CGFloat]) -> Int? {
        baselines.firstIndex { y <= $0 }
    }

    /// The line whose character range contains `offset` (fragment-local,
    /// UTF-16 — the structural API's unit). Past the last range ⇒ the last.
    static func lineIndex(atLocalOffset offset: Int, lineRanges: [NSRange]) -> Int? {
        guard !lineRanges.isEmpty else { return nil }
        for (i, range) in lineRanges.enumerated() where offset < range.upperBound { return i }
        return lineRanges.count - 1
    }
}

/// **A reading position WITH ITS PLACE on the page** (18l U0b).
///
/// The OFFSET of the line she is reading (`topVisibleOffset`) replayed
/// through `JumpPrimitive.jump` lands "that line AT the viewport top". An
/// offset cannot say where the line SAT, and two places are not "at the top":
///
/// - **The page's own top air.** At rest the page is scrolled to 0 and the
///   text container's 24-pt top inset shows above the first line (R9's
///   "generous top air"). Replaying offset 0 alone puts the first line at
///   the top — the page scrolled by exactly that inset (24.0 pt measured in
///   both voices) — on a backspace that deletes an empty block (the carve
///   lands through the full re-render), a live window resize, a voice switch.
/// - **Anywhere, for the full re-render.** A structural result that lands
///   through `renderFull` changed nothing above the anchor that the offset does
///   not carry, so the page must not move at all — the differential road's
///   promise ("untouched text never moves"), kept on the fallback road too.
///   Snapping her line to the top would move a wheel-scrolled page by the
///   edge's offset inside its line.
///
/// Pure: the capture is the model's (it owns the geometry); this is the
/// arithmetic each restore reads, one rule per kind of restore.
nonisolated struct ReadingAnchor: Equatable, Sendable {
    /// The line she is reading (`EditorViewModel.topVisibleOffset` — the
    /// reading-line rule, `FragmentLines.readingLineIndex`).
    let offset: Int
    /// That line's top minus the viewport's top edge at capture, in view
    /// points: positive when the line sat below the edge (the page's top air;
    /// a paragraph gap), negative when the edge cut it.
    let inset: Double
    /// The viewport's top edge sat ABOVE the text container — in the page's
    /// top air, above every line of the note, where no text layout can move
    /// anything (it is the container's inset).
    let inPageTopAir: Bool

    /// The full re-render's landing: the line exactly where it was.
    var exactLandingInset: Double { inset }

    /// A RE-LAYOUT's landing (a width reflow, a re-font): her reading line AT
    /// the top (QUESTIONS #147), except in the page's top air, which that
    /// rule never meant to take away — there the first line was never at the
    /// top in the first place, so the air is kept as it was.
    var reflowLandingInset: Double { inPageTopAir ? inset : 0 }

    /// **The differential road's keeper (18l-b U-B5).** A line the act did
    /// not write: its start lies strictly BEFORE the edit that began at
    /// `editLocation`, so nothing the act did can move it ("untouched text
    /// never moves"). A line at or after the edit is the act's to move (a
    /// paragraph inserted above it pushes it down) and is never "kept".
    func isUntouched(byEditAt editLocation: Int) -> Bool { offset < editLocation }

    /// How far the line has moved ON SCREEN since the capture: where it sits
    /// below the viewport's top edge now, less where it sat (`inset`). Zero on
    /// settled geometry; non-zero when TextKit re-based the laid-out text under
    /// a clip nothing moved (a floating viewport re-estimated by a
    /// layout-forcing query that runs after the edit and before the viewport
    /// pass that consumes it — TEXTKIT2_NOTES §3, 27.0, U-B5).
    func displacement(lineTop: Double, viewportTop: Double) -> Double {
        (lineTop - viewportTop) - inset
    }
}

@MainActor
enum JumpPrimitive {
    /// **Where the line containing `offset` sits**, in the text view's own
    /// coordinates (the fragment frame plus the container origin — the exact
    /// geometry `jump` steers, so a caller asking "is it on screen?" and the
    /// jump that answers "put it on screen" can never disagree). Lays out the
    /// ONE target fragment, like `jump` (P1); nil when the geometry is
    /// unavailable.
    ///
    /// The landing reveal's guard reads this — a caret already
    /// inside the visible rect must not be "revealed", because moving a page
    /// she can already see is exactly the lurch a reveal is meant to avoid.
    static func lineTop(ofOffset offset: Int, in textView: NSTextView) -> Double? {
        lineSpan(ofOffset: offset, in: textView)?.top
    }

    /// The line's vertical SPAN (top and bottom), same geometry as `lineTop`:
    /// "is it on screen?" has to see the line's bottom
    /// too, or a line whose top is inside the viewport and whose body is
    /// clipped below it counts as visible and is never revealed.
    static func lineSpan(
        ofOffset offset: Int, in textView: NSTextView
    ) -> (top: Double, bottom: Double)? {
        guard let layoutManager = textView.textLayoutManager,
              let contentManager = layoutManager.textContentManager
        else { return nil }
        let length = contentManager.offset(
            from: contentManager.documentRange.location,
            to: contentManager.documentRange.endLocation)
        let clamped = min(max(0, offset), length)
        // TK(macOS 26; pin: LandingOffsetTests.aBareArrivalAtTheNotesEndTheViewportAlreadyShowsDoesNotScrollThePage)
        // The document's END location is inside no element's range, so
        // enumerating FROM it yields no fragment at all (measured: `span nil`
        // at the end of a 250-paragraph note, the visibility guard skipped,
        // the page hauled to maxScroll) — and a landing at the note's end
        // (the caret resting where she stopped typing, then ⌘2 → ⌘1) is the
        // ordinary case, not a corner. Enumerate from the character before
        // it; the LOCAL offset below stays `clamped`, whose past-the-last-range
        // rule (`FragmentLines.lineIndex`) resolves to the LAST line, never
        // the one before.
        let probe = clamped == length && length > 0 ? clamped - 1 : clamped
        guard let target = contentManager.location(
            contentManager.documentRange.location, offsetBy: probe)
        else { return nil }
        var span: (top: Double, bottom: Double)?
        layoutManager.enumerateTextLayoutFragments(
            from: target, options: [.ensuresLayout]
        ) { fragment in
            let frame = fragment.layoutFragmentFrame
            let fragmentTop = Double(frame.minY)
            let fragmentStart = contentManager.offset(
                from: contentManager.documentRange.location,
                to: fragment.rangeInElement.location)
            let lines = fragment.textLineFragments
            if let i = FragmentLines.lineIndex(
                atLocalOffset: max(0, clamped - fragmentStart),
                lineRanges: lines.map(\.characterRange)) {
                let bounds = lines[i].typographicBounds
                span = (fragmentTop + Double(bounds.minY), fragmentTop + Double(bounds.maxY))
            } else {
                span = (fragmentTop, Double(frame.maxY))
            }
            return false
        }
        guard let span else { return nil }
        let origin = Double(textView.textContainerOrigin.y)
        return (span.top + origin, span.bottom + origin)
    }

    /// TK(macOS 27.0; pin: LibrarySearchLandingTests.aMatchInTheNotesFirstLineIsNotHiddenUnderTheBar)
    /// **What a SHOWN find bar covers of the clip** (VX-85 — measured by a
    /// headless AppKit probe): the scroll
    /// view lays its `NSTextFinderBarView` (32 pt) OVER the clip's top edge —
    /// the clip keeps its whole frame and its bounds origin does not move —
    /// and says so through the CLIP's own `contentInsets` (top 32 · bottom 6).
    /// So the clip's top strip is exactly where a landing's line is hidden.
    /// Zero whenever no bar is shown, so every caller that reads it is
    /// byte-unchanged without one (whatever else might set an inset).
    /// Re-measure at the next point release (TEXTKIT2_NOTES §5's matrix).
    static func findBarInsets(of scrollView: NSScrollView) -> (top: Double, bottom: Double) {
        guard scrollView.isFindBarVisible else { return (0, 0) }
        let insets = scrollView.contentView.contentInsets
        return (Double(max(0, insets.top)), Double(max(0, insets.bottom)))
    }

    /// Lands the LINE containing `offset` (UTF-16) at the viewport top —
    /// or, with `landingInset`, that many points BELOW the viewport top.
    ///
    /// The LINE, not the fragment: a block taller than the viewport is one
    /// fragment, and landing the fragment would land the block's first line
    /// (`FragmentLines`). For a single-line fragment the two coincide.
    ///
    /// **`landingInset`** is the whole of the mode-switch carry's AppKit
    /// half, and it needs no new scroll machinery: the correction loop
    /// converges `top` to whatever its closure reports, so a closure
    /// reporting `minY − inset` converges to a scroll offset that leaves
    /// exactly `inset` points between the viewport's top and the line. It
    /// defaults to 0 and may be NEGATIVE (a block taller than the viewport,
    /// scrolled past its top — `ViewportCarry.topInset` says when).
    static func jump(
        toOffset offset: Int, textView: NSTextView, scrollView: NSScrollView?,
        landingInset: Double = 0
    ) {
        guard let scrollView,
              let layoutManager = textView.textLayoutManager,
              let contentManager = layoutManager.textContentManager
        else { return }

        let clip = scrollView.contentView
        // Fragment geometry is TEXT-CONTAINER-relative; the scroll offset this
        // loop steers is VIEW-relative. This and `topVisibleOffset` both
        // convert, so read-then-restore is exact by construction — convert
        // one half without the other and every jump lands its target one
        // container inset off the viewport top (the same conversion
        // `refreshDecorations` applies).
        let containerOriginY = Double(textView.textContainerOrigin.y)
        let docHeight = textView.frame.height
        // The typewriter room is part of the document, so the scroll RANGE
        // includes it — which is what lets a jump put the LAST block at the
        // viewport top instead of clamping a viewport short of it. The
        // proportional ESTIMATE deliberately excludes the room: the room
        // holds no text, so counting it would bias every guess downward.
        let room = Double((textView as? EditorTextView)?.typewriterRoom ?? 0)
        let textHeight = max(1, Double(docHeight) - room)
        // TK(macOS 27.0; pin: JumpViewportLayoutTests.aJumpWhoseOwnLayoutGrowsTheDocumentStillLandsItsLine)
        // The scroll RANGE is the one the LAST pass left, read at every use —
        // never a number taken once from the frame at entry (18k C6b). A jump
        // into TK2-estimated geometry lays that geometry out as it steers,
        // and after a whole-document re-font TK2 re-estimates the note LOW by
        // thousands of points: measured, a Study restore entered on an
        // 18,276-pt frame, its first pass grew the frame to 20,853, and every
        // proposal after that clamped to the entry range's 17,448 while the
        // line sat at 19,816 — "converged" 2,368 pt above it. On a frame that
        // does not move (every settled landing) this is the same number.
        func maxScroll() -> Double { Double(max(0, textView.frame.height - clip.bounds.height)) }
        // VX-85: while a find bar overlays the clip's top, the clip may rest
        // that strip's height above the document (AppKit's contentInsets
        // model), so a landing that asks for the bar's height of air can
        // place even the FIRST line below the bar. Without a bar this is 0.
        let minScroll = -findBarInsets(of: scrollView).top
        let docLength = contentManager.offset(
            from: contentManager.documentRange.location,
            to: contentManager.documentRange.endLocation)
        guard docLength > 0 else { return }
        let clamped = min(max(0, offset), docLength)
        // The same end-of-document rule as `lineSpan` (`docLength > 0` is
        // guarded above). Without it the closure's enumeration yields
        // nothing, the loop bails AFTER its first scroll, and the page sits
        // at the clamped proportional estimate — `maxScroll`, which with the
        // typewriter room is "the last line at the viewport top": on a short
        // note the whole note scrolled off but its last line.
        let probe = clamped == docLength ? clamped - 1 : clamped
        guard let target = contentManager.location(
            contentManager.documentRange.location, offsetBy: probe)
        else { return }

        func scroll(to y: Double) {
            let wanted = min(max(minScroll, y), maxScroll())
            clip.scroll(to: NSPoint(x: 0, y: wanted))
            scrollView.reflectScrolledClipView(clip)
            layoutManager.textViewportLayoutController.layoutViewport()
            // TK(macOS 27.0; pin: JumpViewportLayoutTests.aJumpIntoEstimatedGeometryLandsItsLineAtTheViewportTop)
            // The viewport layout above can MOVE THE CLIP by about the height
            // change its own pass causes (measured +29 pt with the frame +29,
            // −23.23 with the frame −23.5), while the target line stays put.
            // The loop below judges convergence against the top it ASKED for,
            // so it would report "converged" with the line a line-plus-gap
            // off the top (18k C6). Put the clip back
            // where it was asked to be, once: the geometry that pass settled
            // no longer changes, so the second layout leaves it (9 of 9
            // measured). A clamp at a maximum the pass SHRANK is not a
            // displacement and is left alone. On settled geometry the clip is
            // already where it was asked to be and none of this runs.
            let reachable = min(wanted, maxScroll())
            if abs(Double(clip.bounds.origin.y) - reachable) >= 0.5 {
                clip.scroll(to: NSPoint(x: 0, y: wanted))
                scrollView.reflectScrolledClipView(clip)
                layoutManager.textViewportLayoutController.layoutViewport()
            }
        }

        // 1. Proportional estimate → 2. single-fragment ensureLayout →
        // 3. bounded scroll correction. The closure scrolls to the loop's
        // proposed top, then measures the target fragment there.
        let estimate = Double(clamped) / Double(docLength) * textHeight - landingInset
        _ = JumpCorrectionLoop.run(
            initialTop: estimate,
            minScroll: minScroll,
            maxScroll: maxScroll
        ) { top in
            scroll(to: top)
            var minY: Double?
            layoutManager.enumerateTextLayoutFragments(
                from: target, options: [.ensuresLayout]
            ) { fragment in
                let fragmentTop = Double(fragment.layoutFragmentFrame.minY)
                // The target LINE inside the fragment. `rangeInElement`
                // is documented "relative to the document origin", and a
                // line's `characterRange` is fragment-local, so the two
                // compose into the line's offset within this paragraph.
                let fragmentStart = contentManager.offset(
                    from: contentManager.documentRange.location,
                    to: fragment.rangeInElement.location)
                let lines = fragment.textLineFragments
                if let i = FragmentLines.lineIndex(
                    atLocalOffset: max(0, clamped - fragmentStart),
                    lineRanges: lines.map(\.characterRange)) {
                    minY = fragmentTop + Double(lines[i].typographicBounds.minY)
                        + containerOriginY
                } else {
                    minY = fragmentTop + containerOriginY
                }
                return false
            }
            // The loop steers `top` toward what this reports, so reporting the
            // line's own minY lands it at the viewport top and reporting
            // `minY − inset` lands it `inset` points below (0 by default).
            return minY.map { $0 - landingInset }
        }
    }
}
