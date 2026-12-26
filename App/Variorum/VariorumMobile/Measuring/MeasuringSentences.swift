//
//  MeasuringSentences.swift
//  VariorumMobile
//
//  VM-297 — WHAT THE SITTING SAYS TO A PERSON: how far the notes are, the mark's words, the
//  start of recording where it refuses, and Reset as it ends. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on the
//  measuring branch).
//
//  THE RULE for every word a person reads: "recording" and never "record", short
//  sentences. The log, the file names and the record file's own text keep their words. A
//  refusal of the library's own is said in the app's words for it (`OpsRefusalCopy`).
//

#if MEASURING_BUILD

import Foundation

nonisolated enum MeasuringSentences {
    // MARK: How far the notes are

    /// The line of progress. `notes`: how many the table names, which `ready` does not carry.
    static func progress(_ progress: MeasuringProgress, notes: Int) -> String {
        switch progress {
        case .notMade: "The notes are not made yet."
        case .tableUnreadable: tableUnreadable
        case .clearing: "Clearing up after an earlier try."
        case .starterWork: "Getting the library ready."
        case .note(let number, of: let all): "Making the notes, \(counted(number)) of \(counted(all))."
        case .longNote(paragraphs: let stored, of: let all):
            "Making the long note, \(counted(stored)) of \(counted(all)) paragraphs."
        case .ready: "Ready. \(counted(notes)) notes."
        case .failed(let why): why
        case .resetting: "Resetting."
        }
    }

    /// The sentences are English whatever the phone is set to, and so are their numbers: "1,703".
    private static func counted(_ number: Int) -> String { number.formatted(.number.locale(Locale(identifier: "en_US"))) }

    static let tableUnreadable =
        "The list of notes could not be read. If a book named \(MeasuringSitting.bookName) is on the shelf, delete it. "
            + "Then make the notes again."

    // MARK: The mark on the screen

    static func mark(_ word: MeasuringMarkWord) -> String {
        switch word {
        case .build: "Measuring build"
        case .recording: "Recording"
        case .notListening: "Not listening"
        }
    }

    // MARK: The start of recording, refused

    static let notMade = "The notes are not made yet. Make them first, then start recording."
    static let beingMade = "The notes are still being made. Recording can start when they are ready."
    static let notFinished = "The notes were not finished. Make them again, then start recording."
    static let beingReset = "A reset is still running. Make the notes again when it is done, then start recording."
    static let notWhole =
        "The notes are no longer whole: the book, or a note that belongs in it, is gone. Reset makes room for new ones."

    // MARK: The export

    /// Where there is nothing to hand over.
    static let noRecording = "There is no recording yet."

    // MARK: Reset

    static func reset(_ notesStood: Bool, recordingIsKept: Bool) -> String {
        guard notesStood || recordingIsKept else { return "There was nothing to reset. Recording is off." }
        let notes = notesStood ? "The notes are in the Trash and recording is off." : "Recording is off."
        return "\(notes) \(recordingIsKept ? kept : "There was no recording to keep.")"
    }

    /// Nothing is known of what stood, so nothing is said to have been taken away.
    static func resetOverAnUnreadableTable(recordingIsKept: Bool) -> String {
        "\(tableUnreadable) Recording is off.\(recordingIsKept ? " \(kept)" : "")"
    }

    private static let kept = "The recording so far is kept. Export hands it over too."

    /// `why`: the app's own sentence for what refused.
    static func resetStopped(_ why: String) -> String { "\(why) The reset is not finished. Reset again to go on with it." }
}

#endif
