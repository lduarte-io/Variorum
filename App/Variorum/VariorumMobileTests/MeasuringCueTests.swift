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
                "\"Now\" · the editor's idle clock ran out", "\"Again\" · a held writer, not sync, was let go",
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

// MARK: - The two moments, as the editor's own hooks tell them

/// A sleep that nothing calls off: it is over when the test says so.
@MainActor
private final class DeafSleep {
    var wakes: CheckedContinuation<Void, Never>?
    func sleep() async { await withCheckedContinuation { wakes = $0 } }
}

@MainActor
@Suite("VM-297 — the two moments that are the mark's cue", .serialized)
struct MeasuringCueMomentTests {
    /// In the note of three blocks: from inside the first into the third.
    private let across = NSRange(location: 6, length: 18)

    /// The first firing of the visit, whatever becomes of the making: this one finds marked text, and no block is made. The
    /// second makes one and is no cue.
    @Test func theIdleClocksFirstFiring() async throws {
        try await withANoteOpen(cue: .idleClock) { opening, _, own, told in
            let textView = opening.textView, model = opening.model
            opening.caret(textView.textStorage.length)
            for key in ["\n", "D", "o"] {
                #expect(measuringKey(textView, key))
                try await aWhile()
            }
            textView.setMarkedText("g", selectedRange: NSRange(location: 1, length: 0))
            try await aWhile()
            #expect(told.words == [.recording])

            let timesSet = opening.clock.timesSet
            opening.clock.fire()
            await settleEditor(until: { opening.clock.timesSet > timesSet && told.words.count == 2 })
            #expect(told.words == [.recording, .now])
            #expect(model.index.entries.count == 3, "no block is made under marked text")

            textView.unmarkText()
            #expect(measuringKey(textView, "s"))
            await settleEditor(until: { told.words.count == 3 })
            opening.clock.fire()
            await settleEditor(until: { model.index.entries.count == 4 && !model.mintInFlight })
            #expect(model.index.entries.count == 4)
            try await aWhile()
            #expect(told.words == [.recording, .now, .recording])
            #expect(named("cue", in: own.lines) == ["\"Now\" · the editor's idle clock ran out"])
            await opening.leave()
        }
    }

    /// The time is asked for once for a selection, begins again at any change of it, and is called off where the selection
    /// no longer reaches the third block. Once the word has come, no other is waited for.
    @Test func aSelectionThatStandsStill() async throws {
        let waits = MeasuringWaits()
        try await withANoteOpen(cue: .stillSelection, sleep: { try await waits.sleep($0) }) { opening, recorder, own, told in
            let textView = opening.textView
            textView.selectedRange = across
            await settleEditor(until: { waits.asked.count == 1 })
            recorder.selectionTold("the same one, told again")
            try await aWhile()
            #expect(waits.asked == [.milliseconds(1_300)])
            #expect(waits.calledOff == 0)

            textView.selectedRange = NSRange(location: 6, length: 19)
            await settleEditor(until: { waits.asked.count == 2 && waits.calledOff == 1 })
            #expect(waits.asked.count == 2 && waits.calledOff == 1)
            textView.selectedRange = NSRange(location: 6, length: 8)
            await settleEditor(until: { waits.calledOff == 2 })
            try await aWhile()
            #expect(waits.asked.count == 2 && waits.calledOff == 2)

            textView.selectedRange = across
            await settleEditor(until: { waits.asked.count == 3 })
            #expect(told.words == [.recording])
            waits.timeIsUp()
            await settleEditor(until: { told.words.count == 2 })
            #expect(told.words == [.recording, .now])
            #expect(named("cue", in: own.lines) == [
                "\"Now\" · the selection (6,18), from the first block into the third, stood still for 1.3 seconds",
            ])

            textView.selectedRange = NSRange(location: 5, length: 19)
            try await aWhile()
            #expect(waits.asked.count == 3, "once in a visit")
            #expect(told.words == [.recording, .now], "a change of the selection leaves the word")
            await opening.leave()
        }
    }

    /// A key that comes before the time is up, and the leaving.
    @Test func theTimeIsCalledOffByAKeyAndByTheLeaving() async throws {
        let waits = MeasuringWaits()
        try await withANoteOpen(cue: .stillSelection, sleep: { try await waits.sleep($0) }) { opening, recorder, _, told in
            opening.textView.selectedRange = across
            await settleEditor(until: { waits.asked.count == 1 })
            // The question alone: the selection stands as it stood, as it does while the library makes the edit.
            recorder.asks(across, "Z", firstBindingReached: true)
            recorder.answered(false)
            await settleEditor(until: { waits.calledOff == 1 })
            recorder.selectionTold("the same one, told again")
            try await aWhile()
            #expect(waits.calledOff == 1 && waits.asked.count == 1, "it does not begin again by itself")

            opening.textView.selectedRange = NSRange(location: 5, length: 19)
            await settleEditor(until: { waits.asked.count == 2 })
            await opening.leave()
            await settleEditor(until: { waits.calledOff == 2 })
            #expect(waits.calledOff == 2 && waits.asked.count == 2)
            #expect(told.words == [.recording])
        }
    }

    /// The time is up in the very turn in which the selection changes, so the sleep is over before it could be called off.
    @Test func aSelectionThatChangesAsItsTimeIsUp() async throws {
        let deaf = DeafSleep()
        try await withANoteOpen(cue: .stillSelection, sleep: { _ in await deaf.sleep() }) { opening, _, own, told in
            opening.textView.selectedRange = across
            await settleEditor(until: { deaf.wakes != nil })
            let wakes = try #require(deaf.wakes)
            opening.caret(3)
            wakes.resume()
            try await aWhile()
            #expect(told.words == [.recording])
            #expect(named("cue", in: own.lines).isEmpty)
            await opening.leave()
        }
    }

    /// The same text and the same selection in a note that waits for nothing, or for the idle clock.
    @Test func inAnotherNoteASelectionIsNotWaitedFor() async throws {
        for cue in [MeasuringCue?.none, .idleClock] {
            let waits = MeasuringWaits()
            try await withANoteOpen(cue: cue, sleep: { try await waits.sleep($0) }) { opening, _, own, told in
                opening.textView.selectedRange = across
                try await aWhile()
                #expect(named("selection", in: own.lines).contains { $0.hasPrefix("(6,18) · ") }, "it was told")
                #expect(waits.asked.isEmpty)
                #expect(told.words == [.recording])
                await opening.leave()
            }
        }
    }

    /// Row 1h's act at rest, with the recorder on and off: the selection, the edit the library makes of it, the page, the
    /// saves and the storage's reports.
    @Test func theRecorderOnAndOffGiveTheSameEditor() async throws {
        try await expectTheRecorderChangesNothing("the still selection") {
            try await typedOverTheSelection(nil)
        } on: { turn in
            let own = try MeasuringTestRecord(sleep: { _ in try await Task.sleep(for: .milliseconds(10)) })
            defer { own.discard() }
            let reading = try await MeasuringRecord.$inATest.withValue(own.record) { try await typedOverTheSelection(own) }
            #expect(named("cue", in: own.lines).count == 1, "turn \(turn): the word came before the letter")
            return reading
        }
    }

    private func typedOverTheSelection(_ own: MeasuringTestRecord?) async throws -> EditorReading {
        try await withEditorWorld { session, db in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: ["Alpha one", "Beta two", "Gamma three ochre"])
            own?.record.seeds.add(
                MeasuringSeededNote(row: "a test", marker: "ochre", cue: .stillSelection), postID: postID)
            let opening = try await Opening(session, postID: postID)
            #expect((opening.model.measuring != nil) == (own != nil))
            let follower = try #require(ReportFollower(opening.textView.textStorage))

            opening.textView.selectedRange = across
            try await Task.sleep(for: .milliseconds(100))
            opening.note("the selection has stood still")
            let typed = try await opening.act("a letter over it") { measuringKey(opening.textView, "Z") }
            #expect(!typed, "the library makes the edit")
            await opening.model.pendingGestureTask?.value
            await settleEditor(until: { !opening.page.contains("Beta") })
            #expect(!opening.page.contains("Beta"))
            opening.note("the library made the edit")
            try await Task.sleep(for: .milliseconds(40))
            await opening.leave()

            let texts = try await storedBlockTexts(db, postID: postID)
            let saves = try await savedRows(db)
            var reading = EditorReading()
            reading.parts = [
                ("states", opening.states), ("reports", follower.reports),
                ("stored texts", texts.map(\.debugDescription)), ("saves", saves),
            ]
            return reading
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
        #expect(titles(.selectionStoodStill(NSRange(location: 6, length: 18))) == ["1h", "1h spare"])
    }

    private static func index(_ lengths: [Int], tail: Int? = nil) -> BlockRangeIndex {
        BlockRangeIndex(
            entries: lengths.enumerated().map { number, length in
                BlockRangeIndex.Entry(blockID: "block-\(number)", variantID: "take-\(number)", length: length, editable: true)
            },
            tailLength: tail)
    }

    /// Three blocks of 9, 8 and 17: they stand at 0, 10 and 19, and the page ends at 36.
    @Test func theSelectionFromTheFirstBlockIntoTheThird() {
        let index = Self.index([9, 8, 17])
        let selections: [(location: Int, length: Int, isMade: Bool)] = [
            (6, 18, true), (0, 36, true),
            (8, 12, true),  // a character of each
            (9, 11, false), (8, 11, false),  // from the edge before the second, and up to the third's start
            (6, 0, false), (6, 8, false), (12, 10, false), (20, 5, false),
        ]
        for one in selections {
            let selection = NSRange(location: one.location, length: one.length)
            #expect(MeasuringStillSelection.isMade(by: selection, in: index) == one.isMade, "\(selection)")
        }
    }

    @Test func aNoteOfAnotherShape() {
        let selection = NSRange(location: 6, length: 18)
        #expect(!MeasuringStillSelection.isMade(by: selection, in: Self.index([9, 26])))
        #expect(!MeasuringStillSelection.isMade(by: selection, in: Self.index([9, 8], tail: 17)), "the tail is no block")
        #expect(!MeasuringStillSelection.isMade(by: selection, in: Self.index([9, 4, 5, 6])), "past the third")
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
            (.again, .again), (.spare, nil),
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
