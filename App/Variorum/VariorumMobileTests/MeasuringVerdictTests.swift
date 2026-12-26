//
//  MeasuringVerdictTests.swift
//  VariorumMobileTests
//
//  VM-297 — the verdict of a visit whose note has the held writer armed: when what it was
//  made for waited behind the hold, when it did not, when that cannot be told, and which
//  pass does not count. Beside it "Again" at the release, and the hold of a selection that
//  changes before its cue (`notes/plans/vm-297-phone-editor-measuring-build.md`, P4).
//
//  The hosted tests stand on a library on the disk, in the note of `withANote`.
//

import Dependencies
import Foundation
import GRDB
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

/// Long enough for whatever was asked of the main thread's next turn.
private func aWhile() async throws { try await Task.sleep(for: .milliseconds(60)) }

/// What every line of the first visit's verdict begins with.
private let behind = "visit 1 · a held writer, not sync · behind the hold: "
private let notHeld = " · this pass does not count: no writer was held as it was asked for"

/// A write of somebody else's that keeps the library's writer until the test ends it.
nonisolated private struct AnotherWrite: Sendable {
    let hasBegun = LockIsolated(false)
    let isToEnd = LockIsolated(false)

    func ask(of database: AppDatabase) -> Task<Void, any Error> {
        Task.detached { [hasBegun, isToEnd] in
            try await database.write { _ in
                hasBegun.setValue(true)
                while !isToEnd.value { Thread.sleep(forTimeInterval: 0.002) }
            }
        }
    }
}

@MainActor
private extension NoteForAHold {
    var verdicts: [String] { named("verdict") }

    /// A word behind a Return at the note's end: the open tail whose making is to wait.
    func typeATail() async throws { try await typeKeys(["\n", "D", "o", "g"]) }

    /// The editor's own clock runs out, and the making is asked for.
    func askForTheMaking() async {
        opening.clock.fire()
        await until { opening.model.mintInFlight }
    }

    /// The first verdict, once it is written; the log has it whole.
    func verdict() async throws -> String {
        await until { !verdicts.isEmpty }
        let first = try #require(verdicts.first)
        print("verdict: \(first)")
        return first
    }

    /// From inside "Alpha" or behind it to the end of "Gamma".
    func select(from location: Int) {
        opening.textView.selectedRange = NSRange(location: location, length: 24 - location)
    }
}

// MARK: - The making

@MainActor
@Suite("VM-297 — the verdict of a held visit", .serialized)
struct MeasuringVerdictTests {
    /// The scene of the held copies as it is meant: yes, with the mark's second word at the release.
    @Test func aMakingThatWaited() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            await note.askForTheMaking()
            #expect(note.verdicts.isEmpty)
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · the visit's first making was asked for "))
            #expect(verdict.contains(" milliseconds after the writer was entered and "))
            #expect(verdict.contains(" before it was let go · it began "))
            #expect(verdict.hasSuffix(" milliseconds after the release"), "and nothing says that it does not count")

            await note.until { note.told.words.last == .again }
            #expect(note.told.words == [.recording, .now, .again])
            #expect(note.named("cue") == [
                "\"Now\" · the editor's idle clock ran out", "\"Again\" · a held writer, not sync, was let go",
            ])
            await note.opening.leave()
            #expect(note.verdicts == [verdict], "once in a visit")
        }
    }

    /// The mark's second word is for the one note whose cue names the release.
    @Test func noOtherNoteSaysAgain() async throws {
        try await withANote(cue: .idleClock) { note in
            try await note.typeATail()
            await note.holdTheWriter()
            await note.askForTheMaking()
            await note.letGo()
            _ = try await note.verdict()
            try await aWhile()
            #expect(note.told.words == [.recording, .now])
            await note.opening.leave()
        }
        try await withANote(cue: .stillSelection) { note in
            note.select(from: 6)
            await note.until { note.waits.asked.count == 1 }
            await note.holdTheWriter()
            await note.letGo()
            try await aWhile()
            #expect(note.told.words == [.recording])
            await note.opening.leave()
        }
    }

    /// The library's writer is busy as the hold is asked for, so the making is asked for before the hold is entered.
    /// Whichever of the two then has the writer first, the pass says nothing.
    @Test func aMakingAskedForBeforeTheWriterWasEntered() async throws {
        try await withANote { note in
            let other = AnotherWrite()
            try await note.typeATail()
            let write = other.ask(of: note.world.database)
            await note.until { other.hasBegun.value }
            note.waits.timeIsUp()
            await note.until { note.hold.standing != nil }
            await note.askForTheMaking()
            #expect(note.hold.standing?.entered == nil)
            other.isToEnd.setValue(true)
            try await write.value
            await note.until { note.hold.standing?.entered != nil }
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "no · the visit's first making was asked for "))
            #expect(verdict.hasSuffix(" milliseconds before the writer was entered" + notHeld))
            await note.opening.leave()
        }
    }

    @Test func aMakingAskedForAfterTheRelease() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            await note.letGo()
            #expect(note.verdicts.isEmpty, "the visit has asked for nothing yet")
            await note.askForTheMaking()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "no · the visit's first making was asked for "))
            #expect(verdict.hasSuffix(" milliseconds after the writer was let go" + notHeld))
            await note.opening.leave()
        }
    }

    /// The leaving asks for the making at once, and the time before the hold is not up.
    @Test func aNoteLeftBeforeItsHold() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.opening.leave()
            let verdict = try await note.verdict()
            #expect(verdict == behind + "no · the visit's first making was asked for, and no hold had been" + notHeld)
        }
    }

    /// With no trace on the writer the making's own beginning is not known: never a yes.
    @Test func whereNoTraceStandsItCannotBeTold() async throws {
        try await withANote { note in
            note.record.writer.lastVisitEnded()
            await note.record.writer.ordersHaveRun()
            #expect(!note.record.writer.isWorn)
            try await note.typeATail()
            await note.holdTheWriter()
            await note.askForTheMaking()
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "cannot tell · the visit's first making was asked for "))
            #expect(verdict.hasSuffix(" · when it began is not known: the trace on the writer did not stand"))
            await note.opening.leave()
        }
    }

    /// The making waited, and yet the pass does not count: a key was typed while the writer was held.
    @Test func aKeyInsideTheHold() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            try await note.typeKeys(["s"])
            await note.askForTheMaking()
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · "))
            #expect(verdict.contains(" milliseconds after the release · this pass does not count: the keyboard asked "
                + "to change the page "))
            #expect(verdict.hasSuffix(" milliseconds after the writer was entered"))
            await note.opening.leave()
        }
    }

    /// iOS puts its grey letters into the page and takes them out again, and asks the editor about neither. No key was
    /// typed, so the pass counts.
    @Test func greyLettersInsideTheHoldAreNoKey() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            let textView = note.opening.textView, before = note.opening.page
            let asked = note.named("asked").count, changes = note.named("change").count
            textView.setMarkedText("gy", selectedRange: NSRange(location: 0, length: 0))
            try await aWhile()
            #expect(note.opening.page == before + "gy")
            textView.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textView.unmarkText()
            try await aWhile()
            #expect(note.opening.page == before && textView.markedTextRange == nil)
            #expect(note.named("asked").count == asked, "nothing was asked about them")
            #expect(note.named("change").count > changes, "and they were changes of the page")

            await note.askForTheMaking()
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · "))
            #expect(verdict.hasSuffix(" milliseconds after the release"), "and nothing says that it does not count")
            await note.opening.leave()
            #expect(!note.told.words.contains(.spare))
        }
    }

    /// A note opened to be looked at, and one whose hold stands as it is left: written at the visit's end.
    @Test func aVisitThatAskedForNothing() async throws {
        try await withANote { note in
            await note.opening.leave()
            #expect(note.verdicts == [behind + "nothing was asked for"])
        }
        try await withANote(cue: .stillSelection) { note in
            note.select(from: 6)
            await note.until { note.waits.asked.count == 1 }
            await note.holdTheWriter()
            await note.opening.leave()
            #expect(note.verdicts == [behind + "nothing was asked for"])
            #expect(note.hold.standing != nil)
            await note.letGo()
            try await aWhile()
            #expect(note.verdicts.count == 1)
        }
    }

    // MARK: After the visit

    /// The visit is over and another is open: the line comes behind the visit's closing ones, names it and is timed from
    /// its opening.
    @Test func aVerdictThatComesAfterItsVisitIsOver() async throws {
        try await withANote(cue: .idleClock) { note in
            let second = try await makePost(note.world.session, blocks: ["Delta one", "Echo two"])
            note.record.seeds.add(.forATest, postID: second)
            try await note.typeATail()
            await note.holdTheWriter()
            await note.askForTheMaking()
            note.recorder.end(why: "a test's")
            let other = try await Opening(note.world.session, postID: second)
            #expect(note.verdicts.isEmpty, "what it asked for is still waited for")

            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · "))
            let lines = note.world.own.lines
            let end = try #require(lines.firstIndex { $0.hasPrefix("== end of visit 1 ") })
            let its = try #require(lines.firstIndex { $0.contains(behind) })
            #expect(end < its)
            let release = try #require(note.timed("hold").last { $0.words.hasPrefix("visit 1 · ") })
            let written = try #require(note.timed("verdict").first)
            #expect(written.at >= release.at, "both by the first visit's clock")
            await other.leave()
            await note.opening.leave()
        }
    }

    /// A Reset goes without a making that has not landed: its verdict stands in the old file, and nothing of it comes into
    /// the next one.
    @Test func aResetWaitsForNoLanding() async throws {
        try await withANote { note in
            let other = AnotherWrite()
            try await note.typeATail()
            await note.holdTheWriter()
            let write = other.ask(of: note.world.database)
            try await aWhile()
            await note.askForTheMaking()
            await note.record.endEveryVisit(why: "the notes were reset")
            #expect(other.hasBegun.value && note.opening.model.mintInFlight)
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "cannot tell · "))
            #expect(verdict.hasSuffix(" · the notes were reset before it had landed"))

            _ = try note.record.beginAnotherFile()
            other.isToEnd.setValue(true)
            try await write.value
            await note.until { !note.opening.model.mintInFlight }
            try await aWhile()
            #expect(note.verdicts.isEmpty)
            await note.opening.leave()
        }
    }
}

// MARK: - The edit across blocks

@MainActor
@Suite("VM-297 — the verdict of a held edit across blocks", .serialized)
struct MeasuringHeldEditTests {
    @Test func anEditThatWaited() async throws {
        try await withANote(cue: .stillSelection) { note in
            note.select(from: 6)
            await note.until { note.waits.asked.count == 1 }
            await note.holdTheWriter()
            #expect(!measuringKey(note.opening.textView, "Z"))
            try await aWhile()
            #expect(note.verdicts.isEmpty)
            #expect(note.hold.standing?.lettingGo == nil, "neither the key nor the edit lets the writer go")
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · the visit's first edit across blocks was asked for "))
            #expect(verdict.contains(" before it was let go · the first write after the release began "))
            #expect(verdict.hasSuffix(" milliseconds after it, and the trace does not say whose it is"))
            await note.opening.model.pendingGestureTask?.value
            await note.opening.leave()
            #expect(note.verdicts == [verdict])
        }
    }

    /// The letter comes before the selection has stood still for its second.
    @Test func anEditBeforeItsHold() async throws {
        try await withANote(cue: .stillSelection) { note in
            note.select(from: 6)
            await note.until { note.waits.asked.count == 1 }
            #expect(!measuringKey(note.opening.textView, "Z"))
            let verdict = try await note.verdict()
            #expect(verdict
                == behind + "no · the visit's first edit across blocks was asked for, and no hold had been" + notHeld)
            await note.opening.leave()
        }
    }

    /// Changed before its cue, the selection has its writer let go, and once it stands still again the writer is asked for
    /// anew; the verdict is held against that one. After the cue a change alters nothing.
    @Test func theHoldFollowsTheSelectionUntilItsCue() async throws {
        try await withANote(cue: .stillSelection) { note in
            note.select(from: 6)
            await note.until { note.waits.asked.count == 1 }
            await note.holdTheWriter()
            await note.until { note.waits.asked.count == 2 }
            let first = try #require(note.hold.standing)

            note.select(from: 5)
            await note.hold.hasComeBack()
            #expect(note.hold.of(visit: 1)?.why == .theSelectionChanged)
            #expect(note.named("hold").last?.hasPrefix("visit 1 · a held writer, not sync · let go early: the selection "
                + "changed before its cue · milliseconds after the asking: entered ") == true)
            #expect(note.named("cue").isEmpty && note.verdicts.isEmpty)

            await note.until { note.waits.asked.count == 3 }
            #expect(note.waits.asked == [.milliseconds(1_000), .milliseconds(300), .milliseconds(1_000)])
            await note.holdTheWriter()
            let second = try #require(note.hold.standing)
            #expect(second.asked > first.asked)
            await note.until { note.waits.asked.count == 4 }
            note.waits.timeIsUp()
            await note.until { !note.named("cue").isEmpty }

            note.select(from: 6)
            try await aWhile()
            #expect(note.hold.standing != nil && note.hold.standing?.lettingGo == nil)
            #expect(note.waits.asked.count == 4 && note.named("hold").count == 3)
            #expect(!measuringKey(note.opening.textView, "Z"))
            try await aWhile()
            await note.letGo()
            let verdict = try await note.verdict()
            #expect(verdict.hasPrefix(behind + "yes · "))
            #expect(note.named("hold").count == 4)
            await note.opening.model.pendingGestureTask?.value
            await note.opening.leave()
        }
    }
}

// MARK: - The spare

@MainActor
@Suite("VM-297 — a pass that does not count, and its spare", .serialized)
struct MeasuringSpareTests {
    /// Said once the note is left, gone while the same note is open again, back as it is left again, and gone for good with
    /// any other note, one that this build did not make too.
    @Test func itStandsWhileNoNoteIsOpenUntilAnotherOneIs() async throws {
        try await withANote { note in
            let session = note.world.session
            let another = try await makePost(session, blocks: ["Delta one"])
            try await note.typeATail()
            await note.opening.leave()
            #expect(note.verdicts.last?.hasSuffix(notHeld) == true)
            #expect(note.told.words == [.recording, .spare])

            let again = try await Opening(session, postID: note.opening.model.postID)
            #expect(note.told.words == [.recording, .spare, .recording])
            await again.leave()
            #expect(note.told.words == [.recording, .spare, .recording, .spare], "a look at it changes nothing")

            let other = try await Opening(session, postID: another)
            #expect(other.model.measuring == nil)
            #expect(note.told.words == [.recording, .spare, .recording, .spare, .recording])
            await other.leave()
            #expect(note.told.words.count == 5)
        }
    }

    /// Not before the verdict is known, though the visit is over and no note is open.
    @Test func itComesWithTheVerdictOfAVisitThatIsOver() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            try await note.typeKeys(["s"])
            await note.askForTheMaking()
            await note.until { note.told.words.last == .now }
            note.recorder.end(why: "a test's")
            try await aWhile()
            #expect(note.told.words == [.recording, .now, .recording])
            await note.letGo()
            _ = try await note.verdict()
            #expect(note.told.words == [.recording, .now, .recording, .spare])
            await note.opening.leave()
        }
    }

    /// Of a spare there is no other.
    @Test func aSpareNeverSaysIt() async throws {
        try await withANote(isSpare: true) { note in
            try await note.typeATail()
            await note.opening.leave()
            #expect(note.verdicts.last?.hasSuffix(notHeld) == true)
            #expect(note.told.words == [.recording])
        }
    }

    /// A pass that counts, and a visit that asked for nothing.
    @Test func whereNothingWasSpoiledNothingIsSaid() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            await note.askForTheMaking()
            await note.letGo()
            _ = try await note.verdict()
            await note.until { note.told.words.last == .again }
            await note.opening.leave()
            #expect(note.told.words == [.recording, .now, .again, .recording])
        }
        try await withANote { note in
            await note.opening.leave()
            #expect(note.verdicts.count == 1 && note.told.words == [.recording])
        }
    }

    /// With Record off the mark says what this app is, and a Reset takes the word away.
    @Test func recordOffStandsBeforeItAndAResetTakesItAway() async throws {
        try await withANote { note in
            try await note.typeATail()
            await note.opening.leave()
            note.record.isOn = false
            #expect(note.told.words == [.recording, .spare, .build])
            note.record.isOn = true
            #expect(note.told.words == [.recording, .spare, .build, .spare])
            await note.record.endEveryVisit(why: "the notes were reset")
            #expect(note.told.words == [.recording, .spare, .build, .spare, .recording])
        }
        // A verdict that comes in only as the notes are reset says nothing of a spare either.
        try await withANote { note in
            try await note.typeATail()
            await note.holdTheWriter()
            try await note.typeKeys(["s"])
            await note.askForTheMaking()
            await note.until { note.told.words.last == .now }
            await note.record.endEveryVisit(why: "the notes were reset")
            #expect(note.verdicts.count == 1)
            #expect(note.told.words == [.recording, .now, .recording])
            await note.opening.leave()
        }
    }
}

// MARK: - The rule by itself

@Suite("VM-297 — the verdict's rule and its line")
struct MeasuringVerdictRuleTests {
    private static func ms(_ time: UInt64) -> UInt64 { time * 1_000_000 }

    /// Entered at 10 and let go at 50, in milliseconds, unless said otherwise.
    private static func verdict(
        _ waiting: MeasuringVerdict.Waiting = .making, asked: UInt64?, began: UInt64? = nil,
        unknown: MeasuringVerdict.WhyUnknown = .theVisitEndedFirst, entered: UInt64? = 10, key: UInt64? = nil
    ) -> MeasuringVerdict {
        var held = MeasuringHeld(visit: 4, opened: 0, milliseconds: 40, asked: ms(9))
        held.entered = entered.map(ms)
        held.lettingGo = entered == nil ? nil : ms(50)
        return MeasuringVerdict(
            visit: 4, waiting: waiting, asked: asked.map(ms), beginning: began.map { .at(ms($0)) } ?? .unknown(unknown),
            held: held, keyboardAsked: key.map(ms))
    }

    /// The whole line, by its cells.
    private func says(
        _ verdict: MeasuringVerdict, _ cells: String..., sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let whole = ["visit 4", "a held writer, not sync"] + cells
        #expect(verdict.words == whole.joined(separator: " · "), sourceLocation: sourceLocation)
    }

    @Test func whatEachVerdictSays() {
        let making = "the visit's first making was asked for", edit = "the visit's first edit across blocks was asked for"
        let inside = "10.00 milliseconds after the writer was entered and 30.00 before it was let go"
        let doesNotCount = "this pass does not count: no writer was held as it was asked for"
        says(
            Self.verdict(asked: 20, began: 51), "behind the hold: yes", "\(making) \(inside)",
            "it began 1.00 milliseconds after the release")
        says(
            Self.verdict(.edit, asked: 20, began: 51), "behind the hold: yes", "\(edit) \(inside)",
            "the first write after the release began 1.00 milliseconds after it, and the trace does not say whose it is")
        says(
            Self.verdict(asked: 8, began: 51), "behind the hold: no",
            "\(making) 2.00 milliseconds before the writer was entered", doesNotCount)
        says(
            Self.verdict(asked: 53, began: 54), "behind the hold: no",
            "\(making) 3.00 milliseconds after the writer was let go", doesNotCount)
        says(
            Self.verdict(asked: 20, began: 45), "behind the hold: no", "\(making) \(inside)",
            "it began 5.00 milliseconds before the release")
        says(
            Self.verdict(asked: 20, began: 51, entered: nil), "behind the hold: no",
            "\(making), and the library gave no writer to hold", doesNotCount)
        says(Self.verdict(asked: nil), "behind the hold: nothing was asked for")
    }

    @Test func whatIsNotKnownIsNeverAYes() {
        let whys: [(MeasuringVerdict.WhyUnknown, String)] = [
            (.theTraceDidNotStand, "when it began is not known: the trace on the writer did not stand"),
            (.amongOtherTransactions, "when it began cannot be told from the writer's other transactions"),
            (.nothingWasWritten, "nothing was written after the release"),
            (.theVisitEndedFirst, "the visit ended before it had landed"),
            (.theNotesWereReset, "the notes were reset before it had landed"),
        ]
        for (why, words) in whys {
            let verdict = Self.verdict(asked: 20, unknown: why)
            #expect(verdict.answer == .cannotTell && verdict.spoiled.isEmpty)
            says(
                verdict, "behind the hold: cannot tell", "the visit's first making was asked for 10.00 milliseconds after the "
                    + "writer was entered and 30.00 before it was let go", words)
        }
        #expect(Self.verdict(asked: 53, unknown: .theTraceDidNotStand).answer == .no, "asked for outside it, whatever began")
    }

    @Test func whichPassDoesNotCount() {
        #expect(Self.verdict(asked: 20, began: 51, key: 9).spoiled.isEmpty, "a key before the writer was entered")
        #expect(Self.verdict(asked: 20, began: 51, key: 12).spoiled == [.theKeyboardAsked(Self.ms(2))])
        #expect(Self.verdict(.edit, asked: 20, began: 51, key: 12).spoiled.isEmpty, "the edit is made by a key")
        #expect(Self.verdict(asked: nil, key: 12).spoiled.isEmpty, "nothing was asked for")
        #expect(Self.verdict(asked: 53, began: 54, key: 12).words.hasSuffix(notHeld
            + ", and the keyboard asked to change the page 2.00 milliseconds after the writer was entered"))
    }

    @Test func theFirstWriteAfterTheRelease() {
        typealias Beginning = MeasuringVerdict.Beginning
        let seen = [
            MeasuringTransaction(thread: 1, began: 10), MeasuringTransaction(thread: 2, began: 40, wrote: true),
            MeasuringTransaction(thread: 1, began: 60), MeasuringTransaction(thread: 2, began: 70, wrote: true),
            MeasuringTransaction(thread: 2, began: 80, wrote: true),
        ]
        #expect(Beginning(ofTheFirstWriteAfter: 50, in: seen, traceStood: true) == .at(70))
        #expect(Beginning(ofTheFirstWriteAfter: 80, in: seen, traceStood: true) == .unknown(.nothingWasWritten))
        #expect(Beginning(ofTheFirstWriteAfter: 50, in: seen, traceStood: false) == .unknown(.theTraceDidNotStand))
    }
}
