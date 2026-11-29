//
//  OutlinePlaceKeeping.swift
//  Variorum (Mac)
//
//  **VX-1102 — a re-stand never moves a page that had no reason to move.**
//  Her words (Harbour notebook, the Outline): *"changing what tags are visible
//  scrolls me down to the first chapter, which is jarring. clicking on that
//  button shouldn't move my scroll position."*
//
//  ── THE TRACE ────────────────────────────────────────────────────────────
//  Two roads re-stand the Outline's heights and then re-land "the row at the
//  top" (`BookView`'s `landingBox.topRow` — the realized row nearest the
//  page's top edge, AT or below it): a WIDTH change (13u2b UNIT 1) and a move
//  of the book's TAGS SWITCH (the VX-1036 ladder's R2-2, modelled on it). The
//  re-land's act is `scrollTo(row, anchor: .top)`, which puts that row AT the
//  edge. That is right only when the row already sits there (a page a landing
//  settled). The book's title block is not a row, so at the top of a chaptered
//  book the row nearest the edge is the first chapter's heading, ~100 pt down
//  — and the re-land scrolled the title block away. With the first row partly
//  scrolled it pulled the next row up to the edge though nothing above had
//  changed height.
//
//  ── THE RULE ─────────────────────────────────────────────────────────────
//  A re-stand moves what she sees only through rows ABOVE the page's top edge
//  that change height (a row's own growth is downward; the page keeps its
//  offset). So:
//  - **the page at its top** (offset within the tolerance): nothing stands
//    above its top edge — leave it, on every road;
//  - **the switch road, and no NOTE row above the edge** (only the title block
//    and headings, which a switch move never resizes — the pills live in the
//    notes' headers): leave it;
//  - otherwise re-land the row she was reading so it stays WHERE IT WAS ON THE
//    PAGE: at the edge when it was at the edge (the landed page — R2-2's case,
//    its act unchanged), at its own offset when it sat below the edge
//    (`keep`, the Outline's offset home — `BookView.landOutline(keepingTop:)`);
//  - **the width road below the top** keeps 13u2b UNIT 1's re-land exactly
//    (the row at the edge): a width change resizes every row, and a keep home
//    on a road that fires continuously through a resize drag is its own
//    design (recorded in the run record's sweep, not built here).
//
//  **VX-1098 — the third road, Read ▸ Scroll's note-titles switch.** The same
//  shape in the reading flow: the switch adds or removes a quiet title line
//  inside every titled story's row (a constant lead — `FlowNoteTitle.lead`),
//  so only the STORIES change height, as only the notes' headers do on the tags
//  switch's road; the reading's title and the chapter headings never do. It
//  takes the switch road's arm — the flow's first story is the "first note"
//  (`ReadingFlowView.relandAfterTitles` asks).
//
//  Pure: scalars in, a decision out — table-tested without a window.
//

import CoreGraphics

nonisolated enum OutlinePlaceKeeping {
    /// Which re-stand asked.
    enum Road: Equatable, Sendable {
        /// The book's tags switch moved (its face, ⌘⇧I's flip) — only the
        /// NOTES' headers change height (their pills).
        case tagsSwitch
        /// The column's measure moved — every row, and the title block, reflow.
        case width
        /// **VX-1098** — Read ▸ Scroll's note-titles switch moved: only the
        /// STORIES change height (each titled note's quiet line, a constant
        /// lead inside its row); the reading's title and the chapter headings
        /// never do. The switch road's rule, over the flow's rows.
        case noteTitles
    }

    /// Where the first NOTE row stands (the one kind a switch move resizes —
    /// in Read ▸ Scroll, the first story).
    enum FirstNote: Equatable, Sendable {
        /// The book has no note rows.
        case none
        /// A note row exists but has not reported where it is — the rule
        /// assumes it may stand above the edge (the old re-land's answer).
        case unreported
        /// Its top, relative to the page's top edge.
        case at(CGFloat)
    }

    enum Decision: Equatable, Sendable {
        /// Leave the page exactly where it stands.
        case leave
        /// Re-land `anchor` at the page's top edge (the shipped act).
        case land(anchor: String)
        /// Re-land `anchor` at `top` — where it stood on the page.
        case keep(anchor: String, top: CGFloat)
    }

    /// The decision for one re-stand. `offset` is where the page stands in its
    /// scroll (0 at its top); `topRow` the row at the top and its top (nil
    /// while no row has reported); `tolerance` the landing policy's.
    ///
    /// `firstNote` is read only where the decision turns on it — the switch
    /// roads, below the top, with a row at the top — and never on the width
    /// road (the VX-1101 ladder's R1-7: the Outline's answer walks the
    /// column's rows, ∝ entries, and the width road asks on every tick of a
    /// resize drag).
    static func decide(
        road: Road, offset: CGFloat, topRow: (id: String, top: CGFloat)?,
        firstNote: @autoclosure () -> FirstNote, tolerance: CGFloat
    ) -> Decision {
        // The page at its top: nothing stands above its top edge.
        guard offset > tolerance, let topRow else { return .leave }
        switch road {
        case .width:
            return .land(anchor: topRow.id)
        case .tagsSwitch, .noteTitles:
            switch firstNote() {
            case .none:
                return .leave
            case .at(let top) where top >= -tolerance:
                // Every note row is at or below the edge: what stands above it
                // is the title block and headings, which the move never resizes.
                return .leave
            case .at, .unreported:
                return topRow.top > tolerance
                    ? .keep(anchor: topRow.id, top: topRow.top)
                    : .land(anchor: topRow.id)
            }
        }
    }
}
