//
//  MeasuringCrossing.swift
//  VariorumMobile
//
//  VM-297 — WHICH CHANGES CROSSED A BLOCK'S BOUNDARY WITHOUT ASKING, AND WHOSE
//  SHAPE THEY HAVE. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring
//  branch).
//
//  Pure: a change, the selection before it and the block map as it stood before
//  it, in; a verdict, out. The geometry is the editor's own
//  (`BlockRangeIndex.verdict`), so "crosses" here is what "crosses" is there. This
//  is a count of changes and not of the editor's stops: one stop need not mean one
//  crossing. (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2 item 8.)
//

#if MEASURING_BUILD

import Foundation
import VariorumCore

nonisolated enum MeasuringCrossing {
    /// A change of the page's characters, by what it replaced in the page as it stood before.
    struct Change: Equatable, Sendable {
        /// The joint range of all its parts.
        let old: NSRange
        /// The joint length of what stands there after it.
        let newLength: Int
        /// How many replacements it was made of; 1 when they were not heard one by one.
        let parts: Int
        /// The last selection known before it; nil when none was.
        let selection: NSRange?
        /// Whether the editor was asked about this very change, alone or as a part of more, and said yes.
        let asked: Bool
    }

    /// Whose shape a crossing has. Hers is exactly her selection, or a deletion that starts or ends at her caret.
    enum Shape: Equatable, Sendable {
        case hers
        case notHers
        case cannotTell(Reason)

        enum Reason: Equatable, Sendable {
            case noSelectionKnown
            /// Made of more than one replacement. `asOne` is the shape the same change would have as a single one, so that
            /// a change sent whole and the same change sent as a deletion and an insertion are never counted differently
            /// without a word about it.
            case severalParts(asOne: OneShape)
        }
    }

    enum OneShape: Equatable, Sendable { case hers, notHers, noSelectionKnown }

    enum Verdict: Equatable, Sendable {
        /// Inside one block, or inside the open tail.
        case inside
        /// Exactly the line break before an empty tail: no block's text and no boundary between two blocks.
        case closedAnEmptyTail
        case crossed(asked: Bool, Shape)
        /// The change lies outside the page the block map describes.
        case offTheMap
    }

    static func judge(_ change: Change, over blocks: BlockRangeIndex) -> Verdict {
        switch blocks.verdict(replacing: change.old, replacementIsSingleNewline: false, segmentation: .paragraph) {
        case .block, .tail, .openTail: return .inside
        case .closeTail: return .closedAnEmptyTail
        case .refuse(.readOnlySlot), .refuse(.lockedVariant): return .inside
        case .refuse(.indexDesync): return .offTheMap
        case .refuse(.crossesBlockBoundary): break
        }
        let one = shapeAsOne(change)
        if change.parts > 1 {
            return .crossed(asked: change.asked, .cannotTell(.severalParts(asOne: one)))
        }
        switch one {
        case .hers: return .crossed(asked: change.asked, .hers)
        case .notHers: return .crossed(asked: change.asked, .notHers)
        case .noSelectionKnown: return .crossed(asked: change.asked, .cannotTell(.noSelectionKnown))
        }
    }

    private static func shapeAsOne(_ change: Change) -> OneShape {
        guard let selection = change.selection else { return .noSelectionKnown }
        if selection.length > 0 { return change.old == selection ? .hers : .notHers }
        let deletes = change.newLength == 0 && change.old.length > 0
        let atHerCaret = change.old.location == selection.location || change.old.upperBound == selection.location
        return deletes && atHerCaret ? .hers : .notHers
    }

    // MARK: The joint range of several replacements

    /// What the replacements, made in order, replaced together: the shortest stretch of the page as it stood before the
    /// first of them that holds all they touched, and the length of what stands there after the last. Each range is in
    /// the page as it stood when that replacement was made. nil for none.
    static func joint(of parts: [(range: NSRange, newLength: Int)]) -> (old: NSRange, newLength: Int)? {
        guard let first = parts.first else { return nil }
        var old = first.range
        // The same stretch, in the page as it stands now.
        var now = NSRange(location: first.range.location, length: first.newLength)
        for part in parts.dropFirst() {
            // Outside the stretch already touched, the page is still the old one, character for character.
            let start = min(now.location, part.range.location)
            let end = max(now.upperBound, part.range.upperBound)
            old = NSRange(
                location: old.location - (now.location - start),
                length: old.length + (now.location - start) + (end - now.upperBound))
            now = NSRange(location: start, length: end - start + part.newLength - part.range.length)
        }
        return (old, now.length)
    }

    // MARK: The count

    /// The running count of one visit. The app's own writes are not in it.
    struct Count: Equatable, Sendable {
        private(set) var changes = 0
        /// Crossings that no question named whole, and their three kinds.
        private(set) var crossed = 0
        private(set) var hers = 0
        private(set) var notHers = 0
        private(set) var cannotTell = 0
        /// Of the unasked crossings, those made of more than one replacement.
        private(set) var inSeveralParts = 0
        /// Crossings the editor was asked about and allowed.
        private(set) var crossedAfterAsking = 0
        private(set) var offTheMap = 0

        mutating func add(_ verdict: Verdict) {
            changes += 1
            switch verdict {
            case .inside, .closedAnEmptyTail: break
            case .offTheMap: offTheMap += 1
            case .crossed(asked: true, _): crossedAfterAsking += 1
            case .crossed(asked: false, let shape):
                crossed += 1
                switch shape {
                case .hers: hers += 1
                case .notHers: notHers += 1
                case .cannotTell(let reason):
                    cannotTell += 1
                    if case .severalParts = reason { inSeveralParts += 1 }
                }
            }
        }
    }
}

#endif
