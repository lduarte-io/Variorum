//
//  MeasuringCues.swift
//  VariorumMobile
//
//  VM-297 — WHAT MAKES THE MARK ON THE SCREEN SAY "NOW" AND "AGAIN". This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  Some of the sitting's notes wait for a moment the page does not show, and the table
//  names it for each (`MeasuringCue`). The recorder hears the moment, and the word follows
//  from it (`MeasuringRecorder.cue`). No probe's switch is asked: a note whose probe is off
//  is the same visit at rest, with the same cue.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P5.)
//

#if MEASURING_BUILD

import Foundation

/// A moment that a note can wait for.
nonisolated enum MeasuringCueMoment: Equatable, Sendable {
    /// The clock over the open tail, whatever then becomes of the making.
    case idleClockRanOut
    /// The selection, as it stood.
    case selectionStoodStill(NSRange)
    case writerLetGo

    var word: MeasuringMarkWord {
        switch self {
        case .idleClockRanOut, .selectionStoodStill: .now
        case .writerLetGo: .again
        }
    }

    /// As the record's line has it.
    var words: String {
        let why = switch self {
        case .idleClockRanOut: "the editor's idle clock ran out"
        case .selectionStoodStill(let selection):
            "the selection \(MeasuringWords.told(selection)), from the first block into the third, stood still for "
                + String(format: "%.1f seconds", Double(MeasuringStillSelection.milliseconds) / 1000)
        case .writerLetGo: "a held writer, not sync, was let go"
        }
        return "\(MeasuringSentences.mark(word).debugDescription) · \(why)"
    }
}

nonisolated extension MeasuringCue {
    func waits(for moment: MeasuringCueMoment) -> Bool {
        switch moment {
        case .idleClockRanOut: self == .idleClock || self == .idleClockThenRelease
        case .selectionStoodStill: self == .stillSelection
        case .writerLetGo: self == .idleClockThenRelease
        }
    }
}

/// The selection a note waits for whose cue is a selection that stands still, and how long it is to stand.
nonisolated enum MeasuringStillSelection {
    static let milliseconds = 1_300

    /// It begins in the note's first block and ends in its third, with a character of each at the least. By the editor's
    /// own block index: what stands between two blocks is in neither, so a selection that ends where the third begins has
    /// nothing of it.
    static func isMade(by selection: NSRange, in index: BlockRangeIndex) -> Bool {
        guard index.entries.count > 2 else { return false }
        let first = index.range(ofEntryAt: 0), third = index.range(ofEntryAt: 2)
        return NSLocationInRange(selection.location, first)
            && selection.upperBound > third.location && selection.upperBound <= third.upperBound
    }
}

#endif
