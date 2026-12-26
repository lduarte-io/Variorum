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

    /// What stands under "Make the notes": how far they are, and from before the press until they are ready, to stay in the
    /// app.
    @Test func whatStandsUnderMakeTheNotes() {
        let stay = "Stay in the app until this says Ready."
        let failure = "The notes could not be made. Tap Make the notes to try again."
        var said: [(MeasuringProgress, String?, [String])] = [
            (.notMade, nil, ["The notes are not made yet.", stay]),
            (.tableUnreadable, nil, [Self.tableUnreadable, stay]),
            (.clearing, nil, ["Clearing up after an earlier try.", stay]),
            (.starterWork, nil, ["Getting the library ready.", stay]),
            (.note(14, of: 29), nil, ["Making the notes, 14 of 29.", stay]),
            (.longNote(paragraphs: 850, of: 1_703), nil, ["Making the long note, 850 of 1,703 paragraphs.", stay]),
            (.ready, nil, ["Ready. 29 notes."]),
            // With no answer of a making's nothing tells whose the failure is, and its bare words are not shown.
            (.failed("The app's own sentence."), nil, ["The notes are not made yet.", stay]),
            (.failed("The app's own sentence."), failure, [failure, stay]),
            // An answer stands no longer than the failure it is of.
            (.ready, failure, ["Ready. 29 notes."]),
        ]
        for step in MeasuringResetStep.allCases { said.append((.resetting(step), failure, ["Resetting."])) }
        for (progress, failure, lines) in said {
            #expect(MeasuringSentences.underMakeTheNotes(progress, notes: 29, failure: failure) == lines)
        }
    }

    @Test func aMakingThatFailed() {
        #expect(
            MeasuringSentences.makingFailed("The app's own sentence.")
                == "The notes could not be made. Tap Make the notes to try again. The app's own sentence.")
        #expect(
            MeasuringSentences.makingFailed(OpsRefusalCopy.unexpectedFailure)
                == "The notes could not be made. Tap Make the notes to try again.")
    }

    @Test func withNothingToExport() {
        #expect(MeasuringSentences.noRecording == "There is no recording yet.")
    }

    @Test func withNothingRecordedSinceAReset() {
        #expect(MeasuringSentences.beforeTheReset == "This is from before the Reset.")
    }

    @Test func anExportThatFailed() {
        #expect(
            MeasuringSentences.notExported
                == "The recording could not be exported. It is still on this phone. Try again.")
    }

    @Test func theSizeOfWhatIsHandedOver() {
        let said: [(Int, String)] = [
            (512, "512 bytes"), (48_300, "48 kB"), (1_234_567, "1.2 MB"),
        ]
        for (bytes, size) in said { #expect(MeasuringSentences.size(bytes: bytes) == size) }
    }

    /// The count alone would say more than is known until the fence has met the launch's own check.
    @Test func whatTheFenceRefused() {
        #expect(MeasuringSentences.requestsBlocked(0, isChecked: true) == ["Server requests blocked: 0"])
        #expect(MeasuringSentences.requestsBlocked(1_204, isChecked: true) == ["Server requests blocked: 1,204"])
        #expect(
            MeasuringSentences.requestsBlocked(0, isChecked: false)
                == [
                    "Server requests blocked: 0",
                    "Not confirmed yet. If this still stands when the notes are ready, stop and say so.",
                ])
    }

    @Test func whatTheMarkReads() {
        #expect(MeasuringSentences.mark(.build) == "Measuring build")
        #expect(MeasuringSentences.mark(.recording) == "Recording")
        #expect(MeasuringSentences.mark(.notListening) == "Not listening")
        #expect(MeasuringSentences.mark(.now) == "Now")
        #expect(MeasuringSentences.mark(.again) == "Again")
        #expect(MeasuringSentences.mark(.spare) == "Do the spare")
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
