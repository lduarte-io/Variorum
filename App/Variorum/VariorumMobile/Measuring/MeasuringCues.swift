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
    case writerLetGo

    var word: MeasuringMarkWord {
        switch self {
        case .idleClockRanOut: .now
        case .writerLetGo: .again
        }
    }

    /// As the record's line has it.
    var words: String {
        let why = switch self {
        case .idleClockRanOut: "the editor's idle clock ran out"
        case .writerLetGo: "the held writer was let go"
        }
        return "\(MeasuringSentences.mark(word).debugDescription) · \(why)"
    }
}

nonisolated extension MeasuringCue {
    func waits(for moment: MeasuringCueMoment) -> Bool {
        switch moment {
        case .idleClockRanOut: self == .idleClock || self == .idleClockThenRelease
        case .writerLetGo: self == .idleClockThenRelease
        }
    }
}

#endif
