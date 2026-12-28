//
//  MobileShelfLayout.swift
//  VariorumMobile
//
//  THE SHELF'S PROPORTIONS, as a pure brain (R27; the binding record is
//  `notes/plans/mobile-round-2.md` §41).
//
//  THE RULE: at rest the box is one line and the books have the rest. Open,
//  the books region takes what its rows naturally need, capped by ~8 book
//  rows AND by half the room, and the writing region takes everything else —
//  with a floor under it, so the box never degenerates into a line. It rules
//  PROPORTIONS, not a position: with what sits ABOVE the writing area
//  bounded, the writing area is generous by construction at any shelf size.
//
//  ── THE KEYBOARD ───────────────────────────────────────────────────────
//  The shelf never opts out of keyboard avoidance: its field DWELLS at the
//  bottom of the layout, unlike Write's, whose own text view scrolls itself,
//  so an opt-out would leave the box UNDER the keyboard. What this answers is
//  **which region absorbs the shrink**: the books region is a share of
//  whatever room exists, so a keyboard that halves the room halves the BOOKS
//  and the writing area keeps its ruled share of what is left.
//
//  ── WHAT IS MEASURED AND WHAT IS ESTIMATED ─────────────────────────────
//  `region` is REAL: it comes from a `GeometryReader` around exactly the
//  books+writing area, so it already carries the keyboard's inset, the
//  safe areas, the top line and the tab bar.
//
//  The per-row heights below are ESTIMATES of what the shelf's own rows
//  render at, and they are used for ONE decision only — whether the books
//  region can shrink BELOW its cap because few books exist. An error
//  there costs a little empty air or a slightly early scroll; it can
//  never mis-size the writing area, which is always the residual.
//  `MobileShelfLayoutTests` measures the real rendered rows off a hosted
//  surface and fails if a constant drifts out of tolerance.
//

import CoreGraphics
import Foundation

nonisolated enum MobileShelfLayout {

    // MARK: - Her numbers

    /// R27: the books region never renders taller than this many book rows
    /// (plus its trailing door); past it the LIST scrolls inside itself and
    /// the writing area does not move.
    static let visibleBookRowCap = 8

    /// R27: the books region may never take more than this share of the room,
    /// so the writing area keeps roughly the other half however many books
    /// exist.
    static let maximumBooksShare: CGFloat = 0.5

    /// **HER GUARANTEE** (QUESTIONS #191): the shelf always has room to
    /// write. It is a promise, and it is expressed in LINES because that is
    /// what room to write means — a pixel count would drift the moment the
    /// type or the chrome changed.
    ///
    /// `theWritingFloorIsAGuaranteeInEveryShelfState` pins the PROMISE
    /// (`writing >= min(region, minimumWritingHeight)`, for every shelf state
    /// this app can render) rather than the arithmetic that produces it — so
    /// a layout change that violates it fails loudly instead of eroding it
    /// quietly.
    static let guaranteedWritingLines = 6

    /// The floor under the EXPANDED writing area, derived from her guarantee.
    /// Below this the box stops being a place to write, so the books region
    /// yields further instead: on a small phone, at a large text size, with
    /// the keyboard up.
    ///
    /// **In LINES of the box's own text, at its own size** (VM-48): the box
    /// types in the note body, which grows with Dynamic Type, so the shelf
    /// hands in the box's line at the current text size and six of THOSE
    /// are what the floor keeps.
    static func minimumWritingHeight(lineHeight: CGFloat) -> CGFloat {
        CGFloat(guaranteedWritingLines) * lineHeight + writingBoxChromeHeight
    }

    /// The floor at the default text size.
    static var minimumWritingHeight: CGFloat {
        minimumWritingHeight(lineHeight: quickEntryLineHeight)
    }

    // MARK: - Row metrics (estimates — see the header)

    // These are the phone type layer's roles at the default text size (VM-48).

    /// One line of the quick-entry box at the default text size — the
    /// sizing sheet's 24 pt line for the box's note-body type ("Resting
    /// height 48: 11 · one 24 pt line · 11"). The box draws its text on this
    /// pitch. Measured against the real fonts by `MobileShelfLayoutTests`.
    static let quickEntryLineHeight: CGFloat = 24

    /// One meta line at the default text size (the sheet's 13 / 18) — the
    /// box's status row ("✓ saved" and the `open ↵` door).
    static let metaLineHeight: CGFloat = 18

    /// `bookRow`: the row title's line (`rowTitle`, the sheet's 17 / 22)
    /// with 11 pt of vertical padding a side. Also stands in for the
    /// trailing `+ new book` row and the Today fallback row, which carry
    /// the same padding at the control size.
    static let bookRowHeight: CGFloat = 22 + 2 * 11

    /// The quick-note box's own chrome inside the writing region — the
    /// box's padding (10 a side), the gap to the status row (6), the status
    /// row (one meta line), the box's bottom margin (8) and 8 pt of air.
    /// What is left is the FIELD.
    static let writingBoxChromeHeight: CGFloat = 2 * 10 + 6 + metaLineHeight + 8 + 8

    /// The field never caps below this, however cramped the room —
    /// a three-line box is still a box.
    static let minimumWritingLines = 3

    // MARK: - At rest, the box is ONE LINE

    /// The box is one line until she clicks into it (QUESTIONS #191).
    ///
    /// The two states are a LAYOUT fact, not a decoration: at rest the
    /// books get everything above one collapsed line, and the ~8-row cap
    /// does not apply — the cap exists only to protect a writing area, and
    /// at rest there is none to protect. Once the box opens, the R27 split
    /// takes over and her floor guarantee binds, which is exactly when
    /// writing room matters most. The caret asks for the opening; when it
    /// comes is `wait(region:atCaret:)`'s.
    enum WritingState: Equatable {
        /// One line, anchored at the bottom of the shelf: at rest, and with
        /// the caret taken while the room under the box is still changing.
        case collapsed
        /// Open: R27's proportions, and her floor guarantee.
        case expanded
    }

    /// The collapsed box's whole region — one line plus the box's chrome
    /// (its border padding, and the saved-indicator row that appears the
    /// moment there is text to be honest about).
    static func collapsedWritingHeight(lineHeight: CGFloat) -> CGFloat {
        lineHeight + writingBoxChromeHeight
    }

    /// The collapsed box at the default text size.
    static var collapsedWritingHeight: CGFloat {
        collapsedWritingHeight(lineHeight: quickEntryLineHeight)
    }

    // MARK: - The split

    struct Split: Equatable {
        /// The bounded, self-scrolling books region.
        var booksHeight: CGFloat
        /// The writing region — the quick-note box's whole home.
        var writingHeight: CGFloat
    }

    /// The natural height of everything the books region wants to show.
    /// `extraRows` counts the region's trailing doors (`+ new book`, and the
    /// Today fallback row when it renders).
    static func naturalBooksHeight(bookRows: Int, extraRows: Int) -> CGFloat {
        var height = CGFloat(max(0, bookRows)) * bookRowHeight
        height += CGFloat(max(0, extraRows)) * bookRowHeight
        return height
    }

    /// R27's whole ruling, as arithmetic.
    ///
    /// `region` is the real height available to books + writing together.
    /// The result always partitions it exactly (`books + writing == region`
    /// for any non-negative region), so nothing can fall off the bottom.
    ///
    /// `lineHeight` is one line of the box's text at the current text size
    /// (VM-48 — the box types in the note body, which scales); the default
    /// is the default size's.
    static func split(
        region: CGFloat, bookRows: Int, extraRows: Int,
        writing state: WritingState = .expanded,
        lineHeight: CGFloat = quickEntryLineHeight
    ) -> Split {
        guard region > 0 else { return Split(booksHeight: 0, writingHeight: 0) }

        // AT REST: one line at the bottom, and the books take everything
        // else. No cap here — capping the books against a collapsed box would
        // only mint dead air above it.
        if state == .collapsed {
            let box = min(region, collapsedWritingHeight(lineHeight: lineHeight))
            return Split(booksHeight: region - box, writingHeight: box)
        }

        let natural = naturalBooksHeight(bookRows: bookRows, extraRows: extraRows)
        // Her ~8 books, and the trailing door that always sits under them.
        let rowCap = CGFloat(visibleBookRowCap) * bookRowHeight + bookRowHeight
        // Her half-the-screen.
        let shareCap = region * maximumBooksShare

        let wanted = min(natural, min(rowCap, shareCap))
        // The writing area is the residual, floored — and the floor wins,
        // because a books list that scrolls is a smaller loss than a box
        // she cannot write in.
        let writing = max(
            region - wanted, min(region, minimumWritingHeight(lineHeight: lineHeight)))
        return Split(
            booksHeight: max(0, region - writing), writingHeight: writing)
    }

    // MARK: - Opening once, in the room that stands

    /// **The split, by the room the box is open in** (nil: it is not open).
    ///
    /// The caret alone never opens the box. A keyboard that rises shrinks the
    /// region a moment after the caret comes, so a box opened at the caret is
    /// handed the whole page's height first and the keyboard's after it: two
    /// heights on two clocks. Here it stays one line until the shelf names the
    /// room, so the pass that takes the keyboard's room moves it whole, and it
    /// then opens once. With `room` equal to the region this is the expanded
    /// split to the point.
    ///
    /// A region smaller than the room is split as it is, since the box never
    /// keeps height it has lost. In a larger one the box keeps the height it
    /// has and the books take the rest, until the shelf opens it in the new
    /// room. So no pass hands the box a height above the one it would settle at
    /// in that pass's region.
    /// The record: `notes/plans/fixes/vm-296-capture-box-lags.md`.
    static func split(
        region: CGFloat, bookRows: Int, extraRows: Int, openIn room: CGFloat?,
        lineHeight: CGFloat = quickEntryLineHeight
    ) -> Split {
        guard let room else {
            return split(
                region: region, bookRows: bookRows, extraRows: extraRows,
                writing: .collapsed, lineHeight: lineHeight)
        }
        let writing = split(
            region: min(room, region), bookRows: bookRows, extraRows: extraRows,
            writing: .expanded, lineHeight: lineHeight).writingHeight
        return Split(booksHeight: max(0, region - writing), writingHeight: writing)
    }

    /// How long a room that has changed since the caret came must stand still
    /// before the box opens in it. Read from a simulator's recorded rises: the
    /// keyboard takes its room in one pass and every pass after it finds the
    /// same height, so about two frames tell a room that stands from one that
    /// is changed again at once (P-296-F3).
    static let openingBeat: Duration = .milliseconds(30)

    /// How long the box waits for a room that does not change: no software
    /// keyboard is coming (a hardware one is attached), and it opens in the page
    /// as it stands. Read from the same rises: the caret comes before the room
    /// is taken by about 55 ms on a later tap, and by 116 to 199 as a launch's
    /// or a boot's first. A keyboard that takes its room later than this meets a
    /// box already open in the whole page (P-296-F2, P-296-F3).
    static let openingBackstop: Duration = .milliseconds(500)

    /// Which of the two the box waits: the beat once the room differs from the
    /// one the caret came in, the backstop while it does not.
    static func wait(region: CGFloat, atCaret: CGFloat?) -> Duration {
        guard let atCaret, region != atCaret else { return openingBackstop }
        return openingBeat
    }

    /// How many lines the quick-note field may grow to before it scrolls
    /// inside itself — derived from the writing region so the box fills
    /// its ruled area on a big phone and cannot overflow it on a small one.
    ///
    /// The lines are for WRAPPING: ⏎ opens the note at any height, so no
    /// newline is typed in the box, and a pasted capture keeps the newlines it
    /// carries.
    static func writingLineCap(
        writingHeight: CGFloat, lineHeight: CGFloat = quickEntryLineHeight
    ) -> Int {
        guard lineHeight > 0 else { return minimumWritingLines }
        let fieldHeight = writingHeight - writingBoxChromeHeight
        let lines = Int((fieldHeight / lineHeight).rounded(.down))
        return max(minimumWritingLines, lines)
    }
}
