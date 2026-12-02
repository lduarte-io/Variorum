//
//  TypedReturn.swift
//  Variorum
//
//  The Return key's DECISION (AppSpec §7; U-1, R-13u4-2, VX-806) — pure,
//  `nonisolated`, no AppKit, no store: given the caret, the tiling index, the
//  note's segmentation chip and a way to read one entry's live text, it says
//  which act the Return key is. The dispatch is `EditorViewModel.runTypedReturn`
//  / `EditorSurfaceController`; the key is `EditorTextView.insertNewline`.
//  One function because the answer is needed TWICE — at the keystroke ("is
//  this key mine?") and at the act's own turn, re-derived against the live
//  surface so two fast Returns compose instead of racing. It decides no
//  refusals: a sealed note, a locked take and a gap slot answer through the
//  doors it routes to, in their own words (P-2).
//

import Foundation
import VariorumCore

nonisolated enum TypedReturn {
    /// Where an empty block lands relative to the caret's block.
    enum Edge: Equatable, Sendable {
        /// The caret sits at the end of the block's text: the new block
        /// follows it and takes the caret (the everyday "next paragraph").
        case below
        /// The caret sits before any of the block's text: the new block
        /// goes ABOVE and the caret STAYS in the text block (the everyday
        /// "push this paragraph down").
        case above
    }

    enum Act: Equatable, Sendable {
        /// Not this gesture — the keystroke stays exactly the key it was
        /// (⇧⏎, the chip off, a selection, a note that is still all tail).
        case content
        /// An empty block beside the caret's block. `closingEmptyTail`
        /// marks the one case where an EMPTY open tail sits below the last
        /// block: its separator is the render artifact the trap lives in,
        /// so the act closes it first (no store write — the tail was never
        /// a block) and mints below the last block.
        case emptyBlock(edge: Edge, entryIndex: Int, blockID: String,
                        closingEmptyTail: Bool)
        /// The caret sits inside the block's text, at a word's EDGE (never
        /// inside a word — that is the case below): divide at the caret,
        /// through the ONE snapping rule (S4-22) the planner already
        /// applies. Single-take: in place, A keeps identity. Fanned: the
        /// keep-on-top default.
        case divideAtCaret(entryIndex: Int, blockID: String)
        /// **VX-806 — the caret sits INSIDE a word, and the whole word rides
        /// down.** Divide at `cut`, the start of the caret's word
        /// (`BoundarySnapping.wordStart(enclosing:in:)` — the floor of the
        /// one legal-cut set, so a member of it by construction), TAKEN
        /// EXACTLY by the planner's `plan(divideAtExactCut:world:)` rather
        /// than re-settled. Every other answer of the divide door stands —
        /// the locked take's refusal, the gap slot's, the fanned block's
        /// keep-on-top road (with this cut as the displayed take's). A word
        /// that starts at the block's very start never comes here: that is
        /// `.emptyBlock(edge: .above)`, the block pushed down whole.
        case divideAtWordStart(entryIndex: Int, blockID: String, cut: Int)
        // No `nothing` case: an empty block's caret mints like every other
        // end-of-block caret (R-13u4-2), and a case that can never be
        // returned is the drift class. Nothing vanishes either — the empties
        // she leaves behind stay exactly where she left them (U-19).
    }

    /// The one rule. `textAt` reads entry i's LIVE surface text (the buffer
    /// is authoritative while dirty) and is consulted for the caret's entry
    /// only — O(one block), never O(document) (P1).
    ///
    /// The tail (AppSpec §7's type-time crystallization) keeps its road: a
    /// note with no blocks yet IS the tail, and a paragraph typed there
    /// crystallizes. The ONE narrowing is an EMPTY open tail left behind by
    /// the idle mint, where the tail road plans nothing at all: there the key
    /// closes that empty render artifact and makes the block
    /// (`closingEmptyTail`; QUESTIONS #92(c)).
    static func act(
        selection: NSRange,
        index: BlockRangeIndex,
        segmentation: Segmentation,
        textAt: (Int) -> String
    ) -> Act {
        // The chip OFF returns the whole note to Return-as-content (U-19).
        guard segmentation != .oneBlock else { return .content }
        // A selection is deliberately ordinary — the K5 precedent in
        // `MarkdownActs.listReturn`, for the same reason: the ruling is
        // about a caret, and replacing a span is a different gesture.
        guard selection.length == 0, selection.location != NSNotFound,
              selection.location >= 0, selection.location <= index.documentLength
        else { return .content }
        // A note with no blocks yet is ALL tail (the fresh-post state): its
        // paragraphs are born by crystallization, which is the same promise
        // by another road.
        guard !index.entries.isEmpty else { return .content }

        let caret = selection.location
        if let tail = index.tailRange, caret >= tail.location {
            // A tail with text in it still crystallizes — the road that
            // makes the block. An EMPTY tail plans nothing at all, so the key
            // closes it and makes the block. Answered before the entries are
            // walked, so it composes ahead of the empty-block chain.
            guard index.tailLength == 0 else { return .content }
            let last = index.entries.count - 1
            return .emptyBlock(
                edge: .below, entryIndex: last,
                blockID: index.entries[last].blockID, closingEmptyTail: true)
        }

        // The caret's entry, by the tiling — the same walk
        // `updateCaretContext` makes, so "the caret's block" means one
        // thing in this app: a caret at a block's END belongs to that
        // block, and the seam character belongs to neither.
        var location = 0
        for (i, entry) in index.entries.enumerated() {
            if caret >= location, caret <= location + entry.length {
                let intra = caret - location
                // **THE CHAIN (R-13u4-2).** An empty block answers exactly
                // what a block's END answers — an empty block BELOW, the
                // caret in it — so ⏎⏎⏎ walks down a run of them. It chains
                // for free because the act RE-DERIVES on its own turn: the
                // second Return sees the block the first one made and mints
                // below THAT. Checked before `textAt`, so an empty block
                // costs no text read at all. The empties stay (U-19).
                if entry.length == 0 {
                    return .emptyBlock(
                        edge: .below, entryIndex: i, blockID: entry.blockID,
                        closingEmptyTail: false)
                }
                let text = textAt(i) as NSString
                let clamped = min(intra, text.length)
                // A block that is NOTHING but whitespace has no text to
                // stand before: past its first offset the key makes the
                // block BELOW — the prefix rule below would otherwise push
                // it down from every caret (reachable in two keystrokes:
                // ⏎, two spaces, ⏎).
                if clamped > 0, (text as String).allSatisfy(\.isWhitespace) {
                    return .emptyBlock(
                        edge: .below, entryIndex: i, blockID: entry.blockID,
                        closingEmptyTail: false)
                }
                // "Before any text" — nothing but whitespace between the
                // block's start and the caret; the mirror of the trailing
                // rule below. A caret INSIDE a leading run pushes the
                // paragraph down exactly as the block's first offset does
                // (a divide there is one the cut brain refuses).
                if text.substring(to: clamped).allSatisfy(\.isWhitespace) {
                    return .emptyBlock(
                        edge: .above, entryIndex: i, blockID: entry.blockID,
                        closingEmptyTail: false)
                }
                // A caret on a LIST LINE, anywhere but its END, is the list
                // door's (PROVISIONAL, QUESTIONS #94): the door itself claims
                // only the line's end (continue / exit / outdent), so without
                // this a mid-item ⏎ would DIVIDE the list block — the second
                // half losing its bullet, the list no longer one block. A
                // list keeps its behaviour, and mid-item that is a content
                // newline (the block stays whole). The line's END is
                // deliberately excluded: the only way this act is reached
                // there is the exit road (an empty item's lead retracted),
                // whose next word must be the block below, never a newline.
                let line = Self.lineRange(of: text, at: clamped)
                if clamped < line.upperBound,
                   MarkdownSyntax.isListLead(text.substring(with: line)) {
                    return .content
                }
                // "At the end" ignores trailing whitespace (§5.1): what
                // stands between the caret and the block's end is spacing,
                // not a paragraph to cut off.
                if text.substring(from: clamped).allSatisfy(\.isWhitespace) {
                    return .emptyBlock(
                        edge: .below, entryIndex: i, blockID: entry.blockID,
                        closingEmptyTail: false)
                }
                // **A caret INSIDE a word carries the whole word down**
                // (VX-806): the cut is the caret's word's start — the floor
                // of the one legal-cut set (S4-22), never `settle`'s nearest
                // member, which takes a late-in-word caret to the NEXT word
                // and leaves this one behind. Where the word starts the block
                // (nothing but whitespace before it — the first word, a
                // one-word block, a caret just past an opening quote), the
                // cut would be the block's start, which no divide may take:
                // the block is pushed down whole, the start arm above
                // ("before any text"). The end arm cannot be reached from
                // here — the word itself stands after its own start — so the
                // block's end stays the trailing rule's above. A caret on a
                // list line never reaches this (the list door's line rule,
                // above), and a word's EDGE is not inside a word: both keep
                // their own roads.
                if let wordStart = BoundarySnapping.wordStart(
                    enclosing: clamped, in: text as String) {
                    if text.substring(to: wordStart).allSatisfy(\.isWhitespace) {
                        return .emptyBlock(
                            edge: .above, entryIndex: i, blockID: entry.blockID,
                            closingEmptyTail: false)
                    }
                    return .divideAtWordStart(
                        entryIndex: i, blockID: entry.blockID, cut: wordStart)
                }
                return .divideAtCaret(entryIndex: i, blockID: entry.blockID)
            }
            location += entry.length + 1
        }
        return .content
    }

    /// The line `offset` sits on, terminator excluded — O(line), read from
    /// the one entry the act already holds (P1).
    static func lineRange(of text: NSString, at offset: Int) -> NSRange {
        let before = text.range(
            of: "\n", options: .backwards, range: NSRange(location: 0, length: offset))
        let start = before.location == NSNotFound ? 0 : before.location + 1
        let after = text.range(
            of: "\n", range: NSRange(location: offset, length: text.length - offset))
        let end = after.location == NSNotFound ? text.length : after.location
        return NSRange(location: start, length: end - start)
    }
}
