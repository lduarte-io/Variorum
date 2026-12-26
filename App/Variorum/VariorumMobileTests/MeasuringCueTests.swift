//
//  MeasuringCueTests.swift
//  VariorumMobileTests
//
//  VM-297 — the mark's two cue words, "Now" and "Again": when each comes, when it goes, and
//  what the record says of it (`notes/plans/vm-297-phone-editor-measuring-build.md`, P5).
//
//  A test runner's host puts no mark up, so the hosted tests read what the record tells it;
//  the plates are looked at by themselves.
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

@MainActor
private final class Told {
    var words: [MeasuringMarkWord] = []
}

/// The words of the lines of one kind, by the name after the time.
private func named(_ name: String, in lines: [String]) -> [String] {
    lines.compactMap { line in
        let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        guard cells.count == 3, Double(cells[0]) != nil, cells[1] == name else { return nil }
        return cells[2].trimmingCharacters(in: .whitespaces)
    }
}

/// Long enough for whatever was asked of the main thread's next turn, and for a frame after it.
private func aWhile() async throws { try await Task.sleep(for: .milliseconds(60)) }

/// A made-up note of three blocks whose entry in the table has this cue, open in the posture a phone types in.
@MainActor
private func withANoteOpen(
    cue: MeasuringCue?, probe: MeasuringProbe? = nil,
    sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
    _ body: @MainActor (Opening, MeasuringRecorder, MeasuringTestRecord, Told) async throws -> Void
) async throws {
    let told = Told()
    let own = try MeasuringTestRecord(sleep: sleep, mark: { told.words.append($0) })
    defer { own.discard() }
    try await MeasuringRecord.$inATest.withValue(own.record) {
        try await withEditorWorld { session, _ in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: ["Alpha one", "Beta two", "Gamma three ochre"])
            own.record.seeds.add(
                MeasuringSeededNote(row: "a test", marker: "ochre", probe: probe?.rawValue, cue: cue), postID: postID)
            let opening = try await Opening(session, postID: postID)
            let recorder = try #require(opening.model.measuring)
            #expect(told.words == [.recording])
            try await body(opening, recorder, own, told)
        }
    }
}

// MARK: - The words

@MainActor
@Suite("VM-297 — the mark's cue words", .serialized)
struct MeasuringCueTests {
    /// The moment is told of by the test. Each word stands until the keyboard's next question or Takes: a caret's move and
    /// a question the app asks itself leave it.
    @Test func eachWordComesOnTheNextTurnAndOnceInAVisit() async throws {
        try await withANoteOpen(cue: .idleClockThenRelease) { opening, recorder, own, told in
            recorder.cue(.idleClockRanOut)
            #expect(told.words == [.recording], "whoever tells of the moment only asks")
            await settleEditor(until: { told.words.count == 2 })
            #expect(told.words == [.recording, .now])

            let moves = named("selection", in: own.lines).count
            opening.caret(3)
            recorder.theAppAsks()
            recorder.asks(NSRange(location: 3, length: 0), "x", firstBindingReached: true)
            recorder.answered(false)
            recorder.theAppHasAsked()
            try await aWhile()
            #expect(named("selection", in: own.lines).count > moves, "the caret's move was told")
            #expect(told.words == [.recording, .now])

            #expect(measuringKey(opening.textView, "x"))
            #expect(told.words == [.recording, .now], "the key only asks too")
            await settleEditor(until: { told.words.count == 3 })
            #expect(told.words == [.recording, .now, .recording])
            recorder.cue(.idleClockRanOut)
            try await aWhile()
            #expect(told.words.count == 3, "once in a visit")

            recorder.cue(.writerLetGo)
            await settleEditor(until: { told.words.count == 4 })
            #expect(told.words.last == .again)
            try await aWhile()
            opening.model.openTakesBrowserAtCaret()
            await settleEditor(until: { told.words.count == 5 })
            #expect(told.words.last == .recording)
            recorder.cue(.writerLetGo)
            try await aWhile()
            #expect(told.words.count == 5)

            #expect(named("cue", in: own.lines) == [
                "\"Now\" · the editor's idle clock ran out", "\"Again\" · the held writer was let go",
            ])
            let frames = named("frame", in: own.lines).filter { $0.contains("the mark's ") }
            #expect(frames.count == 2, "the frame that carried each; \(frames)")
            #expect(frames.first?.contains("the mark's \"Now\"") == true)
            #expect(frames.last?.contains("the mark's \"Again\"") == true)
            await opening.model.takesBrowser.close()
            await opening.leave()
        }
    }

    /// From the leaving on nothing is said: a writer that is let go for it, or a clock that runs out in it, is no cue.
    @Test func asTheNoteIsLeftTheWordGoesAndNoneComes() async throws {
        try await withANoteOpen(cue: .idleClockThenRelease) { opening, recorder, _, told in
            recorder.cue(.idleClockRanOut)
            await settleEditor(until: { told.words.count == 2 })
            recorder.leaving()
            await settleEditor(until: { told.words.count == 3 })
            #expect(told.words == [.recording, .now, .recording])
            recorder.cue(.writerLetGo)
            try await aWhile()
            #expect(told.words.count == 3)
            await opening.leave()
        }
    }

    /// A page that goes without a leaving ends its visit all the same.
    @Test func asTheVisitEndsTheWordGoesAndNoneComes() async throws {
        try await withANoteOpen(cue: .idleClockThenRelease) { opening, recorder, _, told in
            recorder.cue(.idleClockRanOut)
            await settleEditor(until: { told.words.count == 2 })
            recorder.end(why: "a test's")
            await settleEditor(until: { told.words.count == 3 })
            #expect(told.words == [.recording, .now, .recording])
            recorder.cue(.writerLetGo)
            try await aWhile()
            #expect(told.words.count == 3)
            await opening.leave()
        }
    }

    /// By the main thread's next turn the cue can be over, or another word can stand before it. The line says what the mark
    /// reads instead, and no frame is waited for.
    @Test func aCueThatIsNotShownSaysSo() async throws {
        try await withANoteOpen(cue: .idleClockThenRelease) { opening, recorder, own, told in
            recorder.cue(.idleClockRanOut)
            #expect(measuringKey(opening.textView, "x"))
            await settleEditor(until: { named("cue", in: own.lines).count == 2 })
            #expect(named("cue", in: own.lines).last == "\"Now\" NOT SHOWN: the mark reads \"Recording\"")

            own.record.isOn = false
            recorder.cue(.writerLetGo)
            await settleEditor(until: { named("cue", in: own.lines).count == 4 })
            #expect(named("cue", in: own.lines).last == "\"Again\" NOT SHOWN: the mark reads \"Measuring build\"")
            #expect(told.words == [.recording, .build])
            try await aWhile()
            #expect(!own.lines.contains { $0.contains("the mark's ") })
            await opening.leave()
        }
    }

    /// The visit is over in the very turn of its cue: nothing is written behind its closing lines.
    @Test func aVisitThatEndsInTheTurnOfItsCue() async throws {
        try await withANoteOpen(cue: .idleClock) { opening, recorder, own, told in
            recorder.cue(.idleClockRanOut)
            recorder.end(why: "a test's")
            try await aWhile()
            #expect(told.words == [.recording])
            #expect(named("cue", in: own.lines) == ["\"Now\" · the editor's idle clock ran out"])
            await opening.leave()
        }
    }

    /// No other note than the one made for a moment hears of it, and a note's cue asks for no probe's switch.
    @Test func onlyTheNoteMadeForItAndWhateverTheSwitch() async throws {
        try await withANoteOpen(cue: nil) { opening, recorder, own, told in
            recorder.cue(.idleClockRanOut)
            recorder.cue(.writerLetGo)
            try await aWhile()
            #expect(told.words == [.recording])
            #expect(named("cue", in: own.lines).isEmpty)
            await opening.leave()
        }
        try await withANoteOpen(cue: .idleClockThenRelease, probe: .heldWriter) { opening, recorder, _, told in
            #expect(recorder.arming == .switchIsOff(.heldWriter))
            recorder.cue(.idleClockRanOut)
            await settleEditor(until: { told.words.count == 2 })
            #expect(told.words == [.recording, .now])
            await opening.leave()
        }
    }
}

// MARK: - The rules by themselves

@Suite("VM-297 — the mark's cues: which note waits for what, and the frame")
struct MeasuringCueRuleTests {
    private func titles(_ moment: MeasuringCueMoment) -> [String] {
        MeasuringList.sitting(longWords: 1_000).notes.filter { $0.cue?.waits(for: moment) == true }.map(\.title)
    }

    @Test func whichNotesOfTheSittingWaitForWhat() {
        #expect(titles(.idleClockRanOut)
            == ["1a+", "1c · 2", "1c · 3", "1c · 4", "1c · 5", "1c · 4 spare", "1c · 5 spare"])
        #expect(titles(.writerLetGo) == ["1c · 4", "1c · 4 spare"])
    }

    /// The mark is not the page: the next frame is the cue's also while the page waits for a drawing.
    @Test func theNextFrameIsTheCues() {
        var owed = MeasuringOwed()
        let isWanted = owed.cueShown(.now)
        #expect(isWanted)
        #expect(owed.unseen?.words == "NONE SEEN before the visit ended, after the mark's \"Now\"")
        let first = owed.tick(over: "a")
        #expect(first?.words == "after the mark's \"Now\" · not compared")
        let second = owed.tick(over: "a")
        #expect(second == nil)

        _ = owed.changeEnded(1, toRead: nil)
        _ = owed.cueShown(.again)
        let third = owed.tick(over: "a")
        #expect(third?.cues == [.again] && third?.changes == [])
    }
}

// MARK: - The plates

@MainActor
@Suite("VM-297 — the mark's plates")
struct MeasuringMarkPlateTests {
    /// One shows at a time. Each cue's plate has its word, its size and its place while it is still hidden.
    @Test func onePlateShowsAndTheOthersAreReady() throws {
        let controller = MeasuringMarkController(look: Queries.ThemeSettings(), word: .recording)
        controller.view.frame = CGRect(x: 0, y: 0, width: 393, height: 852)
        controller.view.layoutIfNeeded()
        let plates = controller.view.subviews
        let cues = plates.compactMap { $0 as? MeasuringCuePlate }
        try #require(plates.count == 3 && cues.map(\.word) == [.now, .again])
        let first = plates[0]
        for cue in cues {
            #expect(cue.isHidden && cue.bounds.width > 0 && cue.bounds.height > 0)
            #expect(abs(cue.frame.maxX - first.frame.maxX) < 0.5 && abs(cue.frame.maxY - first.frame.maxY) < 0.5)
            #expect((cue.subviews.first as? UILabel)?.text == MeasuringSentences.mark(cue.word))
        }

        /// nil is the first plate, which carries every word that is no cue.
        @MainActor func showing() -> [MeasuringMarkWord?] {
            plates.filter { !$0.isHidden }.map { ($0 as? MeasuringCuePlate)?.word }
        }
        #expect(showing() == [nil])
        let steps: [(MeasuringMarkWord, MeasuringMarkWord?)] = [
            (.now, .now), (.again, .again), (.recording, nil), (.now, .now), (.notListening, nil), (.build, nil),
        ]
        for (word, plate) in steps {
            controller.read(word)
            #expect(showing() == [plate], "\(word)")
        }
    }

    /// The app's scene can come anew while a cue stands.
    @Test func aMarkPutUpWhileACueStandsShowsIt() {
        let controller = MeasuringMarkController(look: Queries.ThemeSettings(), word: .now)
        controller.loadViewIfNeeded()
        let showing = controller.view.subviews.filter { !$0.isHidden }
        #expect(showing.count == 1 && (showing.first as? MeasuringCuePlate)?.word == .now)
    }
}
