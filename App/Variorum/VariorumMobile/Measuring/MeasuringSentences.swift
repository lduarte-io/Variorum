//
//  MeasuringSentences.swift
//  VariorumMobile
//
//  VM-297 — WHAT THE MEASURING BUILD SAYS TO A PERSON: the rows of its screen and what stands
//  under each, how far the notes are, the mark's words, the start of recording where it
//  refuses, the export, and Reset as it asks and as it ends. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on the
//  measuring branch).
//
//  THE RULE for every word a person reads: "recording" and never "record", "measuring aid"
//  or "aid" and never "probe", short sentences, no file name. The log, the file names and
//  the record file's own text keep their words. A refusal of the library's own is said in
//  the app's words for it (`OpsRefusalCopy`).
//

#if MEASURING_BUILD

import Foundation

nonisolated enum MeasuringSentences {
    // MARK: The screen's rows

    /// The row in Settings that opens the screen.
    static let door = "Measuring…"
    /// The screen's title, as a path in the app's voice.
    static let path = ["Settings", "measuring"]

    static let sittingGroup = "Sitting"
    static let makeTheNotes = "Make the notes"
    static let startRecording = "Start recording"
    /// Under "Start recording", until the row has an answer of its own.
    static let whatStartingDoes =
        "Starts the recording, turns on three measuring aids, and opens the notes. "
            + "Each aid works only in the notes made for it."

    static let switchesGroup = "Switches"
    static let recordingSwitch = "Recording"
    static func aid(_ probe: MeasuringProbe) -> String {
        switch probe {
        case .smallChange: "Aid 1: a small change to the page"
        case .keyboardBack: "Aid 2: keyboard back after Takes"
        case .heldWriter: "Aid 3: a busy library"
        }
    }
    static let aboutTheAids = "An aid works only in a note made for it. You do not need to touch these."

    static let recordingGroup = "Recording"
    static let exportTheRecording = "Export the recording"
    static let resetEverything = "Reset"

    /// Where no library is open, or its launch has not been read yet.
    static let notOpen = "The library is not open yet."

    // MARK: How far the notes are

    /// What stands under "Make the notes", line by line. `failure`: the last making's, where the screen that asks has one
    /// (`makingFailed`). A progress that says no more than that something failed cannot tell a making's failure from a
    /// Reset's, so its own words are not shown: without an answer the line says that the notes are not made.
    static func underMakeTheNotes(_ progress: MeasuringProgress, notes: Int, failure: String?) -> [String] {
        switch progress {
        case .failed: [failure ?? self.progress(.notMade, notes: notes), stayInTheApp]
        case .notMade, .tableUnreadable, .clearing, .starterWork, .note, .longNote:
            [self.progress(progress, notes: notes), stayInTheApp]
        // The one is the Ready that is waited for, and the other ends without one.
        case .ready, .resetting: [self.progress(progress, notes: notes)]
        }
    }

    /// A line of its own under the progress, from before the press until the progress says Ready.
    static let stayInTheApp = "Stay in the app until this says Ready."

    /// `why`: the app's own sentence for what refused. Its plain fallback tells nothing that ours does not, and is left out.
    static func makingFailed(_ why: String) -> String {
        let ours = "The notes could not be made. Tap Make the notes to try again."
        return why == OpsRefusalCopy.unexpectedFailure ? ours : "\(ours) \(why)"
    }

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
        case .now: "Now"
        case .again: "Again"
        case .spare: "Do the spare"
        }
    }

    // MARK: The button on a note's page

    static let change = "Change"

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

    /// Where all there is to hand over is what a Reset kept (`MeasuringRecord.isAllFromBeforeAReset`).
    static let beforeTheReset = "This is from before the Reset."

    /// Where what is there could not be read or written. It is never said to be no recording.
    static let notExported = "The recording could not be exported. It is still on this phone. Try again."

    /// The system's own form for a file's size, in English like the other numbers: "1.2 MB".
    static func size(bytes: Int) -> String {
        Int64(bytes).formatted(.byteCount(style: .file).locale(Locale(identifier: "en_US")))
    }

    // MARK: The fence

    /// A count of 0 says that nothing asked only where the fence has met this launch's own check (`MeasuringFence`), so a
    /// second line stands under it where it has not.
    static func requestsBlocked(_ count: Int, isChecked: Bool) -> [String] {
        let blocked = "Server requests blocked: \(counted(count))"
        return isChecked ? [blocked] : [blocked, notConfirmed]
    }

    /// Where the check is not back, and where it came back without the block's own refusal: the two are not told apart. It
    /// stands under the count, and under "Start recording" where that was pressed meanwhile.
    static let notConfirmed = "Not confirmed yet. If this still stands when the notes are ready, stop and say so."

    // MARK: Reset

    /// The question before it, and what it keeps. A slip on the row would otherwise delete notes not reached yet.
    static let resetQuestion = "Delete the made-up notes and start over?"
    static let resetKeepsTheRecording = "The recording so far is kept."
    static let startOver = "Start over"
    static let cancel = "Cancel"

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
