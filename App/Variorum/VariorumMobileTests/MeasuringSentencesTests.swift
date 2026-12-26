//
//  MeasuringSentencesTests.swift
//  VariorumMobileTests
//
//  VM-297 — what the measuring build says to a person, letter for letter
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`).
//

import Testing
@testable import VariorumMobile

@Suite("VM-297 — what the sitting says to a person, letter for letter")
struct MeasuringSentencesTests {
    private static let tableUnreadable =
        "The list of notes could not be read. If a book named Measuring is on the shelf, delete it. Then make the notes again."

    @Test func howFarTheNotesAre() {
        var said: [(MeasuringProgress, String)] = [
            (.notMade, "The notes are not made yet."),
            (.tableUnreadable, Self.tableUnreadable),
            (.clearing, "Clearing up after an earlier try."),
            (.starterWork, "Getting the library ready."),
            (.note(14, of: 29), "Making the notes, 14 of 29."),
            (.longNote(paragraphs: 0, of: 1_703), "Making the long note, 0 of 1,703 paragraphs."),
            (.longNote(paragraphs: 850, of: 1_703), "Making the long note, 850 of 1,703 paragraphs."),
            (.ready, "Ready. 29 notes."),
            (.failed("The app's own sentence."), "The app's own sentence."),
        ]
        for step in MeasuringResetStep.allCases { said.append((.resetting(step), "Resetting.")) }
        for (progress, sentence) in said {
            #expect(MeasuringSentences.progress(progress, notes: 29) == sentence)
        }
        // The numbers are the making's and the table's own.
        #expect(MeasuringSentences.progress(.note(2, of: 7), notes: 29) == "Making the notes, 2 of 7.")
        #expect(MeasuringSentences.progress(.ready, notes: 7) == "Ready. 7 notes.")
    }

    @Test func withNothingToExport() {
        #expect(MeasuringSentences.noRecording == "There is no recording yet.")
    }

    @Test func whatTheMarkReads() {
        #expect(MeasuringSentences.mark(.build) == "Measuring build")
        #expect(MeasuringSentences.mark(.recording) == "Recording")
        #expect(MeasuringSentences.mark(.notListening) == "Not listening")
    }

    @Test func howAResetEnded() {
        let said: [(MeasuringResetAnswer, String)] = [
            (
                .done(notesStood: true, keptAs: "measuring-record-1.txt"),
                "The notes are in the Trash and recording is off. The recording so far is kept. Export hands it over too."
            ),
            (
                .done(notesStood: true, keptAs: nil),
                "The notes are in the Trash and recording is off. There was no recording to keep."
            ),
            (
                .done(notesStood: false, keptAs: "measuring-record-1.txt"),
                "Recording is off. The recording so far is kept. Export hands it over too."
            ),
            (.done(notesStood: false, keptAs: nil), "There was nothing to reset. Recording is off."),
            (.tableUnreadable(keptAs: nil), "\(Self.tableUnreadable) Recording is off."),
            (
                .tableUnreadable(keptAs: "measuring-record-1.txt"),
                "\(Self.tableUnreadable) Recording is off. The recording so far is kept. Export hands it over too."
            ),
            (
                .refused("The app's own sentence."),
                "The app's own sentence. The reset is not finished. Reset again to go on with it."
            ),
        ]
        for (answer, sentence) in said { #expect(answer.sentence == sentence) }
    }
}
