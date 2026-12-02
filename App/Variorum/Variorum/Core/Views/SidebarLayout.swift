//
//  SidebarLayout.swift
//  Variorum (Mac) — Core/Views (the shared Mac-chrome home)
//
//  The sidebar column's DECISIONS as pure functions — a `nonisolated enum`
//  of constants and pure functions over `Foundation` alone (the bottom
//  bar's `CommitBar.usesTwoRows` precedent: a threshold the view consults,
//  pinnable without a window). It lives in the shared Mac-chrome home
//  because shared chrome (`SidebarNoteBox`) reads it as well as features
//  (CLAUDE.md, Architecture).
//
//  EVERY row of the column gets one generous pitch, and the column
//  compresses only when it is too short for it — never by default. The
//  test is a function of the column's height and the row count, never a
//  fixed pixel threshold (which would compress three rows in a short window
//  that had room, or refuse to compress twenty in one that had not): rows ×
//  the generous pitch + the column's fixed chrome, against the height the
//  column actually has. An unmeasured column (height 0, the first pass
//  before geometry lands) never compresses, so the column does not flash
//  compact while mounting.
//

import Foundation

nonisolated enum SidebarLayout {
    /// The generous row — the pitch the mockup's `.sb-row` grammar gives
    /// (5 px padding around a 13 pt line) rounded to the List's own feel.
    static let generousRowHeight: CGFloat = 30
    /// The compact row — only under a column that cannot hold the
    /// generous layout; still a whole 13 pt line with air, never a squeeze.
    static let compactRowHeight: CGFloat = 24

    /// The column's fixed chrome at the generous pitch for THREE headed
    /// groups (each one `groupHeaderHeight` of header and `separatorHeight`
    /// of separator): the top padding, the headers, the separators and the
    /// bottom status inset — everything that is not a row. It is
    /// `chromeHeight(headedGroups: 3)` and nothing else: **the arithmetic is
    /// not restated here**, so a doc can never drift from the constants (the
    /// pin `ShellChromeTests.theChromeCountsOnlyTheHeadedGroupsPresent`
    /// computes from them too). The fit test counts the groups ACTUALLY
    /// present (`chromeHeight(headedGroups:)`) — up to four: starred · the
    /// note's rail · the Open strip · the AI section.
    static let fixedChromeHeight: CGFloat = chromeHeight(headedGroups: 3)

    // MARK: - The column's grammar (the mockup's `.sb-group` / `.sb-row`)
    //
    // They live HERE, not in `SidebarView`: the note box (shared chrome,
    // `Core/Views/`) lands its contents on the column's one left edge, and
    // the shared home must never reach DOWN into a feature for numbers (a
    // feature edit could then move a shared component silently). Both
    // readers ask this one place.

    /// The mockup's `.sb-group`: 12 pt of side padding around its rows.
    static let groupPadding: CGFloat = 12
    /// The mockup's `.sb-row`: 8 pt of side padding inside the row.
    static let rowPadding: CGFloat = 8
    /// **The column's content edge** — where a row's words (and a header's)
    /// land: the group's side padding plus the row's. VX-218: the bottom
    /// status family (the sync row) sits on it too, so its words line up with
    /// everything above them instead of hugging the window's rounded corner.
    static let contentInset: CGFloat = groupPadding + rowPadding
    /// The air between a group header's words and the first row's wash
    /// under them.
    static let headerAir: CGFloat = 6

    static let topPadding: CGFloat = 14
    /// The header ROW's pitch: the column's own generous pitch, with
    /// `headerAir` below the words (so the header never touches the first
    /// row's wash).
    /// **The fit math reads THIS**, so the header's height and the height
    /// the column budgets for it can never drift apart — the drift would be
    /// silent (a column that fails to compress when it should).
    static let groupHeaderHeight: CGFloat = 30
    static let separatorHeight: CGFloat = 19
    static let bottomInset: CGFloat = 96

    /// The chrome for a column carrying `headedGroups` of the four headed
    /// groups (the five areas carry neither a header nor a separator).
    static func chromeHeight(headedGroups: Int) -> CGFloat {
        topPadding + CGFloat(headedGroups) * (groupHeaderHeight + separatorHeight) + bottomInset
    }

    /// **THE ONE MEASUREMENT the "this note" rail and the note BOX share**
    /// (U-10: the box takes the same room as the rail). The rail draws a
    /// header over its mode
    /// rows and nothing else, so its group is exactly that arithmetic — and
    /// the box takes it as a fixed frame, which is what keeps the Open strip
    /// below from moving between a note and a book, or between the box's
    /// three states.
    ///
    /// It is a FUNCTION of the drawn row height, not a constant, because the
    /// column compresses (`rowHeight`) — a constant would hold at the
    /// generous pitch and lie in a short window, the silent-drift class
    /// `groupHeaderHeight` guards one layer down.
    /// `SidebarGeometry.railGroupHeight` (DEBUG) publishes what the rail
    /// actually drew, and the box publishes what IT drew, so the pin compares
    /// two measured rectangles rather than trusting this line.
    static func railGroupHeight(rowHeight: CGFloat, railRows: Int) -> CGFloat {
        groupHeaderHeight + CGFloat(railRows) * rowHeight
    }

    /// How many rows **STARRED** shows before it scrolls in place (13u2 item
    /// 10). Starred's alone: the Open list extends as far as the column
    /// allows (`openListMaxHeight`, VX-285), so the two sections deliberately
    /// differ. The `scrollingSection…` names are Starred's — the one
    /// scrolling section with a fixed window.
    static let scrollingSectionWindow = 7

    /// Whether the column compresses its rows: true only when the
    /// generous layout for `rows` rows would not fit in `columnHeight`.
    /// `rows` counts every row the column is about to draw (areas, rail,
    /// starred, and the strip's rows up to `openListFitRows`).
    static func compressesRows(columnHeight: CGFloat, rows: Int, headedGroups: Int = 3) -> Bool {
        guard columnHeight > 0 else { return false }
        let generous = CGFloat(rows) * generousRowHeight + chromeHeight(headedGroups: headedGroups)
        return generous > columnHeight
    }

    /// The row height the column draws at.
    static func rowHeight(columnHeight: CGFloat, rows: Int, headedGroups: Int = 3) -> CGFloat {
        compressesRows(columnHeight: columnHeight, rows: rows, headedGroups: headedGroups)
            ? compactRowHeight : generousRowHeight
    }

    /// Starred's tallest form: the ruled window plus half a row, so a
    /// scrollable section visibly shows there is more below.
    static func scrollingSectionMaxHeight(rowHeight: CGFloat) -> CGFloat {
        rowHeight * (CGFloat(scrollingSectionWindow) + 0.5)
    }

    /// How many rows Starred contributes to the fit test — its own rows,
    /// capped at the window it scrolls inside.
    static func scrollingSectionRowsCounted(rows: Int) -> Int {
        min(rows, scrollingSectionWindow)
    }

    // MARK: - The Open list's height (VX-285)
    //
    // The list extends as far down as the column allows and always stops
    // before the syncing area. The column's bottom family sits OUTSIDE the
    // outer last-resort scroll (`SidebarView`'s `bottom`, composed by
    // `RootView.statusRows`), so "stop before the syncing area" is exactly
    // "stop at the bottom of the outer scroll's visible height".
    //
    // So the list's tallest form is the room left under it: the outer
    // scroll's VISIBLE height, less where the list's top sits in the
    // column's content (MEASURED — what stands above it varies: starred, the
    // rail or the note box, the areas), less the content's bottom padding.
    // Filled exactly, the column's content is exactly the visible height, so
    // the outer scroll stays inert at every ordinary size.

    /// The column content's bottom padding — the air under the last group,
    /// and the last term of the Open list's height (`openListMaxHeight`).
    static let contentBottomPadding: CGFloat = 12

    /// The Open list's FLOOR, in rows: in a window too short to give it this
    /// much, the list takes this anyway and the outer last-resort scroll
    /// carries the rest. Three rows and the half row that says there is more
    /// (Starred's "visibly shows there is more" idiom). PROVISIONAL (P-U1-4 —
    /// "a few rows", no number ruled).
    static let openListFloorRows: CGFloat = 3.5

    /// **The Open list's tallest form** (VX-285): the room between where it
    /// starts and the bottom of the column's visible scroll — the sync
    /// footer's top edge — floored at `openListFloorRows`. Rounded DOWN so
    /// the filled column can never come out a fraction taller than what it
    /// shows (which would wake the outer scroll's bounce for a hair).
    ///
    /// `visibleHeight` is the outer scroll's visible height and `listTop`
    /// the list's top in the column's content space (the content's own top
    /// padding included). Either one unmeasured (0 — the first pass before
    /// geometry lands) answers the floor: a list that has not been measured
    /// never claims room it may not have.
    static func openListMaxHeight(
        visibleHeight: CGFloat, listTop: CGFloat, bottomPadding: CGFloat, rowHeight: CGFloat
    ) -> CGFloat {
        let floor = rowHeight * openListFloorRows
        guard visibleHeight > 0, listTop > 0 else { return floor }
        return max((visibleHeight - listTop - bottomPadding).rounded(.down), floor)
    }

    /// **Do the Open list's rows fit its tallest form?**
    /// True ⇒ the list hugs its rows; false ⇒ it takes `maxHeight` and
    /// scrolls in place.
    static func openListRowsFit(rows: Int, rowHeight: CGFloat, maxHeight: CGFloat) -> Bool {
        CGFloat(rows) * rowHeight <= maxHeight
    }

    /// How many of the Open list's rows the column's FIT TEST counts — the
    /// question of whether the whole column draws at the generous or the
    /// compact pitch. **Seven, deliberately, and independent of the list's
    /// height:** how far the list may grow (VX-285) does not move when the
    /// column compresses. (Counting the list at its floor instead would keep
    /// the generous pitch in more short windows, with fewer rows showing — a
    /// different trade, and not one she asked for.)
    static let openListFitRows = 7

    /// The Open strip's rows in the fit test, capped at `openListFitRows`.
    static func openStripRowsCounted(openNotes: Int) -> Int {
        min(openNotes, openListFitRows)
    }

    /// The whole column's row count, for the fit test. **Starred is capped
    /// at its window too (13u2 item 10):** an eighth starred note scrolls
    /// inside the section, so it must not push the whole column into the
    /// compact pitch (an uncapped count would).
    static func rowCount(starred: Int, areas: Int, rail: Int, openNotes: Int, aiSection: Int = 0) -> Int {
        scrollingSectionRowsCounted(rows: starred)
            + areas + rail + openStripRowsCounted(openNotes: openNotes)
            + aiSectionRowsCounted(rows: aiSection)
    }

    // MARK: - The AI section (VX-679)
    //
    // A sidebar section of its own, never under Open: near the column's
    // BOTTOM, about three rows reserved (scrolling within when more), and
    // GONE when there are no requests. It sits OUTSIDE the outer last-resort
    // scroll, just above the sync footer, so the Open list's tallest form
    // (measured — `openListMaxHeight`) stops above it by construction. The
    // column's fit test counts it as one more headed group with its rows
    // capped at the window, exactly as Starred is counted (an extra row
    // scrolls inside; it never pushes the column to the compact pitch).

    /// How many rows the AI section shows before it scrolls in place (about
    /// three rows reserved).
    static let aiSectionWindow = 3

    /// The section's tallest form: one header and the window, plus half a row
    /// so a section with more visibly shows there is more (Starred's idiom).
    static func aiSectionMaxHeight(rowHeight: CGFloat) -> CGFloat {
        groupHeaderHeight + rowHeight * (CGFloat(aiSectionWindow) + 0.5)
    }

    /// What the section's rows and headers (one "From ‹client› · N" per
    /// client) measure, unscrolled.
    static func aiSectionContentHeight(headers: Int, rows: Int, rowHeight: CGFloat) -> CGFloat {
        CGFloat(headers) * groupHeaderHeight + CGFloat(rows) * rowHeight
    }

    /// True ⇒ the section hugs its rows; false ⇒ it takes its tallest form
    /// and scrolls in place.
    static func aiSectionFits(headers: Int, rows: Int, rowHeight: CGFloat) -> Bool {
        aiSectionContentHeight(headers: headers, rows: rows, rowHeight: rowHeight)
            <= aiSectionMaxHeight(rowHeight: rowHeight)
    }

    /// How many of the section's rows the column's fit test counts — capped
    /// at the window it scrolls inside.
    static func aiSectionRowsCounted(rows: Int) -> Int {
        min(rows, aiSectionWindow)
    }

    // MARK: - The column's one transition beat

    /// **The rail's transition, in seconds — named ONCE.** The "this note"
    /// rail and the note box arrive and leave on it (nothing on the left
    /// ever snaps — `SidebarView`'s two `.animation` modifiers read it), and
    /// the scrolling sections' second reveal waits past it
    /// (`transitionSettle`). Named once so a settle can never drift from the
    /// motion's duration (`SidebarTransitionBeatTests` pins both halves).
    static let railTransition: TimeInterval = 0.22

    /// The margin a section waits past `railTransition` before it asks its
    /// reveal again: the transition's LAST frame must have landed (a frame or
    /// more at any refresh rate) and its reading been delivered.
    static let transitionSettleMargin: TimeInterval = 0.08

    /// **When a scrolling section asks its reveal again** — strictly after the
    /// rail's transition: a reveal resolved mid-transition rests short
    /// (P-U1b-5).
    static var transitionSettle: TimeInterval { railTransition + transitionSettleMargin }

    // MARK: - A scrolling section's window
    //
    // The two scrolling sections (Starred, the Open list) answer two
    // questions from ONE reading of their scroll view — where its visible
    // window sits over its rows — and both answers are pure:
    //
    // THE FADES (P-U1-6): a scrolled section's partial row would otherwise be
    // sliced through its letters right under its header. Each edge FADES over
    // a half row, and only where content lies beyond it: the top only once
    // scrolled down, the bottom only while more lies below. The depth is the
    // full half row whenever more lies beyond; its STRENGTH eases in with the
    // content beyond, and it is never fully solid at the very edge
    // (`edgeFadeCap`).
    //
    // THE REVEAL: the note she just opened must never sit with its
    // highlighted row cut at the list's edge. The Open list's viewport is a
    // function of measurements that land a pass later (`openListMaxHeight`'s
    // two, the rail arriving, the column's pitch flipping 30 ↔ 24 under the
    // rail's transition), and returning to the note she was already in
    // changes no recency — so a one-shot `scrollTo` against whatever viewport
    // stands when it runs is wrong. The reveal is a decision over the window
    // as it NOW stands — an exact content offset, landed through the
    // section's proxy, re-asked on every viewport reading (`readingAsk`) —
    // and since the edges fade, "in view" means clear of the fades too.

    /// A scrolling section's visible window over its rows, in the scroll
    /// content's space: the visible top, the visible height, the content's
    /// height. Unmeasured (a zero viewport) until the scroll view reports.
    nonisolated struct ScrollWindow: Equatable, Sendable {
        var offset: CGFloat
        var viewport: CGFloat
        var content: CGFloat

        static let unmeasured = ScrollWindow(offset: 0, viewport: 0, content: 0)
        var isMeasured: Bool { viewport > 0 }
    }

    /// ONE edge's fade: how deep it reaches into the window, and how STRONG it is. The overlay
    /// paints the room from `opacity` at the very edge down to nothing `depth`
    /// points in.
    nonisolated struct EdgeFade: Equatable, Sendable {
        /// 0 where nothing lies beyond the edge; otherwise the FULL half row —
        /// never a few-point fade (a shallow fade reads as a slice through the
        /// letters).
        var depth: CGFloat
        /// 0…1 — eased with the content beyond the edge, so the fade arrives
        /// gradually instead of popping in (the STRENGTH eases, never the
        /// depth) — whole once the row's text padding lies beyond (P-U1e-1).
        var strength: CGFloat

        /// The opacity at the very edge: the strength under the cap, so the
        /// fade is never fully solid and a hint of the partial row always shows
        /// (a partial row under a solid outer half leaves an empty band with no
        /// "there is more").
        var opacity: CGFloat { strength * SidebarLayout.edgeFadeCap }

        static let none = EdgeFade(depth: 0, strength: 0)
    }

    /// How each edge of a scrolling section fades — `.none` where nothing lies
    /// beyond that edge.
    nonisolated struct EdgeFades: Equatable, Sendable {
        var top: EdgeFade
        var bottom: EdgeFade

        static let none = EdgeFades(top: .none, bottom: .none)
    }

    /// The fade's full depth, in rows: half a row whenever more lies beyond
    /// (P-U1-6).
    static let edgeFadeRows: CGFloat = 0.5

    /// The fade's full depth at the drawn pitch.
    static func edgeFadeDepth(rowHeight: CGFloat) -> CGFloat {
        rowHeight * edgeFadeRows
    }

    /// **The fade's cap** — the most it ever covers at the very edge: never
    /// fully solid, so a hint of the next row always shows. PROVISIONAL
    /// (P-U1d-3): chosen by eye from offscreen renders of the shallow-overflow
    /// and partial-row states in both voices and both appearances.
    static let edgeFadeCap: CGFloat = 0.8

    /// Below half a point, an edge does not fade (a rounding hair of content
    /// beyond an edge is not "more").
    private static let fadeSlack: CGFloat = 0.5

    /// **The sidebar row's text LINE, in points — MEASURED** (P-U1e-1). Both
    /// voices'
    /// row title is a 13-pt system font (Study: `.system(size: 13)`; Terminal:
    /// the same size, monospaced), whose line box is 16 pt in either
    /// (`NSLayoutManager.defaultLineHeight` 16.0; ascender 12.57, descender
    /// 2.74, no leading — the same for both designs), centred in the row by
    /// `rowChrome`. So a row's text padding — above the line and below it — is
    /// `(rowHeight − 16) / 2`: 7 pt at the generous pitch, 4 at the compact.
    /// Measured offscreen: the first INK sits 7.25–
    /// 7.5 pt above a 30-pt row's bottom (the descenders of "export: it's all
    /// yours") and 4.25–4.5 above a 24-pt row's, 9.25–10.5 / 6.25–7.5 below
    /// their tops (both voices, regular and semibold) — never inside the
    /// padding.
    static let rowTextLineHeight: CGFloat = 16

    /// **How far beyond an edge the fade takes to reach full strength**
    /// (P-U1e-1, PROVISIONAL): the row's own text padding at the drawn pitch —
    /// so by the time an edge's clip can reach a row's ink, the fade over it
    /// stands at full strength (its cap). A longer ramp — the half row, 12–15
    /// pt, against a 4–7 pt padding — lets the clip cut ink under a weak
    /// fade. Never below a point (no division by a hair).
    static func edgeFadeRampDistance(rowHeight: CGFloat) -> CGFloat {
        max(1, (rowHeight - rowTextLineHeight) / 2)
    }

    /// **Which edges fade, how deep and how strong.**
    /// An edge with more than the slack beyond it fades the FULL `depth`
    /// (half a row); its strength is the content beyond it over the RAMP —
    /// the row's text padding (`edgeFadeRampDistance`), read
    /// from the pitch the depth is half of unless a ramp is given — capped at
    /// 1: the fade eases in over the first few points of scroll (never a pop)
    /// and stands whole before the clip can reach ink. A window that holds all
    /// its content fades nowhere; an unmeasured one fades nowhere.
    static func edgeFades(_ window: ScrollWindow, depth: CGFloat, ramp: CGFloat? = nil) -> EdgeFades {
        guard window.isMeasured, depth > 0 else { return .none }
        let reach = ramp ?? edgeFadeRampDistance(rowHeight: depth / edgeFadeRows)
        let above = max(0, window.offset)
        let below = max(0, window.content - (window.offset + window.viewport))
        func fade(_ beyond: CGFloat) -> EdgeFade {
            beyond < fadeSlack ? .none : EdgeFade(depth: depth, strength: min(1, beyond / max(reach, 1)))
        }
        return EdgeFades(top: fade(above), bottom: fade(below))
    }

    /// **The reveal, as an EXACT content offset** (P-U1b-6) — never an anchor
    /// fraction, which resolves the row through the lazy stack's own idea of
    /// where it sits and goes stale while the pitch flips. Row `row` of `rows`,
    /// each `rowHeight` tall, the first at
    /// the content's top: nil when it already stands wholly in the window AND
    /// clear of both fades, or nothing is measured yet; otherwise the content
    /// offset that lands it one fade's depth inside the edge it was beyond
    /// (none past the first row or the last, where nothing lies beyond to
    /// fade), clamped to what the window as read can scroll to. A second
    /// reveal from its own result moves nothing (pinned).
    ///
    /// **The bound on that fixed point**: it holds
    /// at every viewport of at least `rowHeight + 2 × depth − fadeSlack` (two
    /// rows less half a point, the depth being the half row: 59.5 pt at 30,
    /// 47.5 at 24), and at a window no taller than one row (the arm that
    /// shows the row's top). Between the two a reveal can BOUNCE: the below
    /// arm lands the row's top inside the top fade, so the next ask answers
    /// the above arm's offset and the one after it the below arm's again —
    /// pitch 30, viewport 45, a middle row: 150 ↔ 135 (the first and last
    /// rows bounce under `rowHeight + depth − fadeSlack`). No SETTLED window
    /// lies in that band: only a section whose content runs past its window
    /// has a fade at all, and a section scrolls only at the Open list's
    /// 3½-row floor (`openListFloorRows`) or more, or at Starred's 7½-row
    /// window; a section that hugs its rows fades nowhere, so every row
    /// answers nil. A frame stream can pass through the band (a one-row Open
    /// list growing to two asks on every frame, if the growth animates), but
    /// it ends on its settled reading, outside it. Hence the fixed-point
    /// pin's smallest window, 105 pt. A future section that can SETTLE
    /// scrolling under two rows must widen the `viewport <= rowHeight` arm
    /// to this bound, with a red-on-old pin.
    static func revealOffset(
        row: Int, rows: Int, rowHeight: CGFloat, window: ScrollWindow, depth: CGFloat
    ) -> CGFloat? {
        guard window.isMeasured, rowHeight > 0, row >= 0, row < rows else { return nil }
        let top = CGFloat(row) * rowHeight
        let bottom = top + rowHeight
        let fades = edgeFades(window, depth: depth)
        let above = top < window.offset + fades.top.depth - fadeSlack
        let below = bottom > window.offset + window.viewport - fades.bottom.depth + fadeSlack
        guard above || below else { return nil }
        let wanted: CGFloat
        if above || window.viewport <= rowHeight {
            // A window shorter than one row can only show the row's top.
            wanted = top - (window.viewport <= rowHeight ? 0 : min(depth, top))
        } else {
            wanted = bottom + min(depth, CGFloat(rows - 1 - row) * rowHeight) - window.viewport
        }
        let limit = max(0, window.content - window.viewport)
        return min(max(wanted, 0), limit)
    }

    // MARK: - What one reading asks of the reveal
    //
    // The rail's implicit animation delivers a section's viewport change as a
    // stream of per-frame readings, its top held, and the content's change in
    // ONE step at the commit. So ANY viewport change re-asks, however small:
    // a threshold against the previous reading lets an ease's slow tail (every
    // step below it) shrink the viewport under an offset nothing moves again,
    // leaving the current row cut by the tail's sum (P-U1c-1).

    /// What one reading of a scrolling section asks of its reveal.
    nonisolated enum ReadingAsk: Equatable, Sendable {
        /// Nothing that moves the current row: her own scroll (an offset-only
        /// change), or a content change from a row closing elsewhere (P-U1b-7).
        case none
        /// The viewport moved — an animated resize's frame, a window resize —
        /// so reveal NOW from this reading, however small the step (P-U1c-1).
        /// A reading arrives on every frame and the last one at the settled
        /// height, so this lands the row exactly when the motion ends; it
        /// schedules no settled check.
        case revealNow
        /// The content height changed under an unchanged row count — the
        /// pitch flip's own signal (P-U1b-6) — a DISCRETE request: reveal now
        /// and once more after the column's transition (`transitionSettle`).
        case request
    }

    /// **What a reading asks** (P-U1c-1): a content change under an unchanged
    /// row count is a discrete request; otherwise ANY viewport change reveals
    /// now; an offset-only change asks nothing. (The mount's first reading is
    /// the section's own bookkeeping, a request before any of this.)
    static func readingAsk(old: ScrollWindow, new: ScrollWindow, rowsChanged: Bool) -> ReadingAsk {
        if abs(new.content - old.content) > 0.5, !rowsChanged { return .request }
        if new.viewport != old.viewport { return .revealNow }
        return .none
    }

    // MARK: - Follow, not every change (R6)
    //
    // The list keeps the current note in view only on her next act — an
    // open, ⇧⌘W, ✕, Close All or back/forward; once she scrolls by hand it
    // stays where she put it until her next one of those, and resizing the
    // window never pulls it back. A reveal that knew nothing of HER scroll
    // beyond "an offset-only reading asks nothing" (`readingAsk`) would snap
    // the list back on any later reading that moves the viewport or the
    // content, and on any pitch change. So the section FOLLOWS explicitly: a
    // discrete act starts following, a hand scroll stops it, and while it is
    // stopped no reading, pitch change or settled check may reveal.

    /// A scrolling section's follow state — a PURE model fed three kinds of
    /// input: a discrete ACT (the current row changing; the section's first
    /// appearance is its initial state), a scroll PHASE change (hers or not),
    /// and every reveal ASK (a reading's, the pitch's, the settled check's).
    nonisolated struct SectionFollow: Equatable, Sendable {
        /// Following: the section keeps its current row in view. A section
        /// FOLLOWS from its first appearance.
        private(set) var following = true

        /// A discrete act — the current row changed (an open, a landing, a
        /// return): follow it again, whatever her hand did before.
        mutating func act() { following = true }

        /// The scroll view's phase changed. `hers` — a hand scroll (the phase
        /// is interacting or decelerating): following ends until the next act.
        /// Any other phase (idle, the app's own animated scroll) changes
        /// nothing — her scroll's END does not resume following either.
        mutating func phase(hers: Bool) {
            if hers { following = false }
        }

        /// What an ask may do: itself while following; nothing while not.
        func gate(_ ask: ReadingAsk) -> ReadingAsk {
            following ? ask : .none
        }
    }

    // MARK: - VX-589 — the Open list, less what Starred already shows

    /// **"Hide starred notes from Open"** (VX-589). A LOCAL preference (this
    /// Mac — the Open list is per-device view state, like appearance),
    /// default OFF, in Settings ▸ General ▸ Open notes beside its kindred
    /// "Keep open notes across launches".
    nonisolated enum OpenListStarredFilter {
        static let settingKey = "openListHidesStarred"

        /// Off unless she turned it on.
        static func isOn(_ defaults: UserDefaults) -> Bool { defaults.bool(forKey: settingKey) }

        /// **The rows the Open list DRAWS**: the strip, less every note that
        /// wears the star while the setting is on — in the strip's order. A
        /// DISPLAY filter only: the strip keeps every row (its order, its keys,
        /// closing and following are untouched), so a note returns the moment
        /// it is unstarred or the setting turns off.
        static func displayed(_ strip: [String], starredNotes: Set<String>, hidingStarred: Bool) -> [String] {
            hidingStarred ? strip.filter { !starredNotes.contains($0) } : strip
        }
    }

    // MARK: - The Open list's drop (VX-288, VX-424)
    //
    // The drop rides the API her hands use — a classic per-target
    // `dropDestination(…isTargeted:)` on each row (no synthetic road reaches
    // a drop in the sidebar, and the macOS 26 session form that offers a
    // location while hovering is never offered a real drag). Each row
    // carries TWO targets: its upper half names the slot before it and its
    // lower half the slot after it (`OpenListRowHalves`) — no hover location
    // is needed, because the half IS the target. The two halves of one
    // boundary (a row's lower half, the next row's upper half) name the SAME
    // slot, so the line never jumps between them. A row naming only the slot
    // BEFORE it could never land a drag DOWN by one (the row below the
    // dragged one would name the dragged row's own lower gap), and every
    // up-drag would land on the hovered row's top whichever half the pointer
    // was in. The end zone names the last slot.

    /// The Open list's drop, as pure decisions over the list's rows (each
    /// `rowHeight` tall, the first at the content's top — the same row model the
    /// section window reads).
    nonisolated enum OpenListDrop {
        /// Which of the list's drops a drag is over — the one SwiftUI says is
        /// TARGETED (each row half's `isTargeted`, and the end zone's).
        enum Hover: Equatable, Sendable {
            /// Row `index`'s UPPER half (or the row as a whole — its own drop,
            /// under the halves): the slot BEFORE it.
            case before(Int)
            /// Row `index`'s LOWER half: the slot AFTER it (VX-424).
            case after(Int)
            /// The END ZONE under the last row: the slot after it.
            case end
        }

        /// The insertion line's thickness — the book navigator's 2-pt line in
        /// the ring token (`BookView`'s precedent).
        static let lineThickness: CGFloat = 2

        /// The end zone's tallest form above the column's bottom padding — the
        /// book navigator's own 28-pt end zone (`BookView`'s precedent: 14 pt
        /// is too small to find).
        static let endZoneMaxHeight: CGFloat = 28

        /// **The gap a target names**, 0…rows: a row's upper half the gap
        /// BEFORE it — its own index (main's landing); its lower half the gap
        /// AFTER it — the next index (VX-424); the end zone the gap after the
        /// last row. So one boundary's two halves — row k's lower, row k+1's
        /// upper — name one gap, k+1, and the last row's lower half names the
        /// end zone's. nil for a row off the list, or a list with no rows.
        static func gap(for hover: Hover, rows: Int) -> Int? {
            switch hover {
            case .before(let index): (0..<rows).contains(index) ? index : nil
            case .after(let index): (0..<rows).contains(index) ? index + 1 : nil
            case .end: rows > 0 ? rows : nil
            }
        }

        /// **Where the dragged row goes** — the onMove destination (a PRE-move
        /// gap index, `OpenNotes.move`'s convention), which IS the gap. nil
        /// where the drop would change nothing: the dragged row's own two gaps
        /// (its own row's either half, the upper half of the row right after
        /// it, the lower half of the row right before it), or an index off the
        /// list — §12's false-offer rule: no line there, and no move.
        static func destination(gap: Int, dragged: Int, rows: Int) -> Int? {
            guard rows > 0, (0..<rows).contains(dragged), (0...rows).contains(gap) else { return nil }
            guard gap != dragged, gap != dragged + 1 else { return nil }
            return gap
        }

        /// **The insertion line's top, in the list's VIEWPORT** — nil where no
        /// line is drawn: nothing targeted, no drag of this list's in flight,
        /// nothing laid out or read yet, or a target where the drop would
        /// change nothing. The line sits centred on the boundary the target
        /// names — an upper half's row TOP, a lower half's row BOTTOM (the end
        /// zone's: the last row's bottom), one place for one boundary — held
        /// inside the rows at the two ends and inside the window (a top past a
        /// scrolled edge shows at that edge). Every input is an argument — the
        /// target, the scroll window, the rows, the pitch, the dragged row — so
        /// the line re-derives on each of them (the overlay/sink delivery law:
        /// target, scroll, list change).
        static func lineTop(
            hover: Hover?, dragged: Int?, rows: Int, rowHeight: CGFloat, window: ScrollWindow
        ) -> CGFloat? {
            guard let hover, let dragged, window.isMeasured, rowHeight > 0,
                  let gap = gap(for: hover, rows: rows),
                  destination(gap: gap, dragged: dragged, rows: rows) != nil
            else { return nil }
            let inRows = min(max(CGFloat(gap) * rowHeight - lineThickness / 2, 0),
                             max(CGFloat(rows) * rowHeight - lineThickness, 0))
            return min(max(inRows - window.offset, 0), max(window.viewport - lineThickness, 0))
        }

        /// **VX-589 — a slot among the DRAWN rows, as a slot in the STRIP.**
        /// With "Hide starred notes from Open" on, the list draws the strip
        /// less its starred notes, while the strip itself — its order, its
        /// ⌘⇧n keys, closing — is untouched (display only). The line
        /// and the drop's "own place" are judged among the rows she SEES
        /// (nil there — no line was drawn, so nothing moves); the landing then
        /// names the strip slot right before the drawn row at that slot, or
        /// right after the last drawn row. With nothing hidden this is the
        /// identity, so every pin above still describes the list.
        static func stripGap(displayedGap gap: Int, displayed: [String], strip: [String], dragged: String) -> Int? {
            guard let from = displayed.firstIndex(of: dragged),
                  destination(gap: gap, dragged: from, rows: displayed.count) != nil
            else { return nil }
            if gap < displayed.count { return strip.firstIndex(of: displayed[gap]) }
            guard let last = displayed.last, let at = strip.firstIndex(of: last) else { return nil }
            return at + 1
        }

        /// **The end zone's height** (P-U2d-2, PROVISIONAL): the room the list
        /// leaves under its rows above the column's bottom padding (the same two
        /// measurements as `openListMaxHeight`), capped at `endZoneMaxHeight`,
        /// PLUS that bottom padding — which moves INTO the zone while the list
        /// shows (`SidebarView`'s column drops its own), so the column's layout
        /// is unchanged and the zone is never absent: a list whose rows fill it
        /// (it scrolls) keeps the padding as its last-slot target. Unmeasured,
        /// the padding alone; no rows (no list), none.
        static func endZoneHeight(
            visibleHeight: CGFloat, listTop: CGFloat, bottomPadding: CGFloat, rows: Int,
            rowHeight: CGFloat
        ) -> CGFloat {
            guard rows > 0 else { return 0 }
            guard visibleHeight > 0, listTop > 0, rowHeight > 0 else { return bottomPadding }
            let room = visibleHeight - listTop - bottomPadding - CGFloat(rows) * rowHeight
            return bottomPadding + max(0, min(endZoneMaxHeight, room.rounded(.down)))
        }
    }
}
