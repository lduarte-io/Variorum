//
//  MeasuringHoldTests.swift
//  VariorumMobileTests
//
//  VM-297 — the library's one writer, held by this build itself: where it is asked for and
//  where not, its four stamps, what waits behind it and what does not, what lets it go
//  before its time, and that the record asks the library for nothing meanwhile
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P4).
//
//  Every hosted test stands on a library on the disk: in memory a reader and the writer
//  are one connection. The waits before an asking are in the test's hand, and so is the
//  end of a hold: its time is longer than any test takes, but where the time is the test's
//  subject.
//

import Dependencies
import Foundation
import GRDB
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - A note made for the probe

/// Long enough for whatever was asked of the main thread's next turn.
private func aWhile() async throws { try await Task.sleep(for: .milliseconds(60)) }

/// Waits for it; where it never comes, that is a failure of the line that waited.
@MainActor
private func comesTrue(sourceLocation: SourceLocation = #_sourceLocation, _ condition: @MainActor () -> Bool) async {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: .seconds(15))
    while !condition() {
        guard clock.now < deadline else {
            Issue.record("waited for in vain", sourceLocation: sourceLocation)
            return
        }
        try? await Task.sleep(for: .milliseconds(5))
    }
}

/// What the mark on the screen was told.
@MainActor
final class MeasuringToldWords {
    var words: [MeasuringMarkWord] = []
}

/// Its three blocks are "Alpha one", "Beta two" and "Gamma three ochre". It is open, its opening's reading is answered,
/// and the trace stands.
@MainActor
struct NoteForAHold {
    let world: MeasuringWorld
    let seeded: MeasuringSeededNote
    let opening: Opening
    let recorder: MeasuringRecorder
    let waits: MeasuringWaits
    let notices: NotificationCenter
    let told: MeasuringToldWords

    var record: MeasuringRecord { world.own.record }
    var hold: MeasuringHold { record.hold }

    /// The lines of one kind, by the word after the time.
    func timed(_ name: String) -> [(at: Double, words: String)] {
        world.own.lines.compactMap { line in
            let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
            guard cells.count == 3, let at = Double(cells[0]), cells[1] == name else { return nil }
            return (at, cells[2].trimmingCharacters(in: .whitespaces))
        }
    }
    func named(_ name: String) -> [String] { timed(name).map(\.words) }
    /// How often the note's rows were read.
    var readings: Int { named("rows").count(where: { $0.contains(" rows fetched ") }) }

    func until(sourceLocation: SourceLocation = #_sourceLocation, _ condition: @MainActor () -> Bool) async {
        await comesTrue(sourceLocation: sourceLocation, condition)
    }

    /// Each key at the note's end, where no block stands once a Return was typed.
    func typeKeys(_ keys: [String], in other: Opening? = nil) async throws {
        let textView = (other ?? opening).textView
        textView.selectedRange = NSRange(location: textView.textStorage.length, length: 0)
        for key in keys {
            #expect(measuringKey(textView, key))
            try await aWhile()
        }
    }

    /// The wait before the asking is over, and the writer has been entered.
    func holdTheWriter(sourceLocation: SourceLocation = #_sourceLocation) async {
        waits.timeIsUp()
        await comesTrue(sourceLocation: sourceLocation) { hold.standing?.entered != nil }
    }

    func letGo() async {
        hold.letGo(because: .itsTimeWasUp)
        await hold.hasComeBack()
    }

    func tell(_ name: Notification.Name) throws {
        notices.post(name: name, object: try #require(opening.surface.window?.windowScene))
    }
}

/// Longer than any test takes: such a hold is over when the test lets it go.
private let untilToldSo = 60_000

@MainActor
func withANote(
    cue: MeasuringCue = .idleClockThenRelease, probe: MeasuringProbe? = .heldWriter, switchIsOn: Bool = true,
    isSpare: Bool = false, heldFor milliseconds: Int = untilToldSo,
    _ body: @MainActor (NoteForAHold) async throws -> Void
) async throws {
    let waits = MeasuringWaits(), notices = NotificationCenter(), told = MeasuringToldWords()
    let own = try MeasuringTestRecord(
        sleep: { try await waits.sleep($0) },
        holdTimes: MeasuringHoldTimes(length: milliseconds, longerLength: milliseconds), notices: notices,
        mark: { told.words.append($0) })
    own.record.turn(.heldWriter, on: switchIsOn)
    try await withAMeasuringWorld(on: own) { world in
        let postID = try await makePost(world.session, blocks: ["Alpha one", "Beta two", "Gamma three ochre"])
        let seeded = MeasuringSeededNote(
            row: "a test", marker: "ochre", probe: probe?.rawValue, cue: cue, isSpare: isSpare)
        own.record.seeds.add(seeded, postID: postID)
        let opening = try await Opening(world.session, postID: postID)
        let recorder = try #require(opening.model.measuring)
        await recorder.rows?.allAnswered()
        await own.record.writer.ordersHaveRun()
        // However the test ends, the library is not left held.
        defer { own.record.hold.letGo(because: .itsTimeWasUp) }
        try await body(NoteForAHold(
            world: world, seeded: seeded, opening: opening, recorder: recorder, waits: waits, notices: notices,
            told: told))
    }
}

/// What lets a hold go before its time.
nonisolated enum MeasuringHoldEnd: CaseIterable, Sendable {
    case theAppLeavesTheScreen
    case aReset
    case recordGoesOff
}

// MARK: - The hosted tests

@MainActor
@Suite("VM-297 — the library's writer, held", .serialized)
struct MeasuringHoldTests {
    // MARK: The stamps

    /// Asked for one and a half seconds after the last edit of the open tail and once in a visit, held for its time from
    /// its entering, with nothing written.
    @Test func theFourStampsStandInTheirOrder() async throws {
        try await withANote(heldFor: 300) { note in
            let database = note.world.database
            let changes = try await database.write { $0.totalChangesCount }
            try await note.typeKeys(["\n", "D", "o", "g"])
            #expect(Set(note.waits.asked) == [.milliseconds(1_500)])
            #expect(note.waits.asked.count == note.waits.calledOff + 1, "begun again at each edit of the tail")
            #expect(note.hold.of(visit: 1) == nil && note.named("hold").isEmpty)
            let asked = note.waits.asked.count

            note.waits.timeIsUp()
            await comesTrue { note.hold.of(visit: 1)?.returned != nil }
            let held = try #require(note.hold.of(visit: 1))
            let entered = try #require(held.entered)
            let lettingGo = try #require(held.lettingGo)
            let committed = try #require(held.committed)
            #expect(held.asked <= entered && entered < lettingGo && lettingGo <= committed)
            #expect(lettingGo - entered >= 300_000_000)
            #expect(held.why == .itsTimeWasUp)
            #expect(note.hold.standing == nil)
            let changesNow = try await database.write { $0.totalChangesCount }
            #expect(changesNow == changes, "it wrote nothing")

            let lines = note.timed("hold")
            for line in lines { print("hold: \(line.at) \(line.words)") }
            try #require(lines.count == 2)
            #expect(lines[0].words
                == "visit 1 · a held writer, not sync · asked for, to be held for 0.3 seconds from its entering")
            #expect(lines[1].words.hasPrefix("visit 1 · a held writer, not sync · let go: its time was up · "
                + "milliseconds after the asking: entered "))
            #expect(abs(lines[0].at - Double(held.asked - held.opened) / 1_000_000) < 0.06, "counted from the opening")

            // Whether a key was typed after the writer was held can be told from the recorder and the stamps.
            let before = try #require(note.recorder.keyboardAsked)
            #expect(before < entered)
            try await note.typeKeys(["s"])
            let after = try #require(note.recorder.keyboardAsked)
            #expect(after > entered)
            #expect(note.waits.asked.count == asked, "no second one is waited for in the visit")
            await note.opening.leave()
        }
    }

    // MARK: What waits behind it

    /// The scene of the held copies: the making asked for as the editor's own clock runs out waits, and so does any other
    /// write, while a reader is answered.
    @Test func aWriteAskedForInsideWaitsAndAReaderIsAnswered() async throws {
        try await withANote { note in
            let model = note.opening.model, database = note.world.database
            try await note.typeKeys(["\n", "D", "o", "g"])
            await note.holdTheWriter()
            note.opening.clock.fire()
            await comesTrue { model.mintInFlight }
            let began = LockIsolated<UInt64?>(nil)
            let another = Task.detached {
                try await database.write { db in
                    began.setValue(MeasuringClock.now())
                    try db.execute(sql: "UPDATE setting SET value = value")
                }
            }
            let blocks = try await database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM block") }
            try await Task.sleep(for: .milliseconds(100))
            let standing = try #require(note.hold.standing, "the writer is held through all of this")
            #expect(standing.entered != nil && standing.lettingGo == nil)
            #expect((blocks ?? 0) >= 3, "a reader is answered")
            #expect(model.mintInFlight && model.index.entries.count == 3 && began.value == nil)

            await note.letGo()
            try await another.value
            await comesTrue { model.index.entries.count == 4 && !model.mintInFlight }
            let lettingGo = try #require(note.hold.of(visit: 1)?.lettingGo)
            let itsBeginning = try #require(began.value)
            #expect(itsBeginning > lettingGo)
            await note.opening.leave()
        }
    }

    // MARK: Let go early

    @Test(arguments: MeasuringHoldEnd.allCases)
    func itIsLetGoAtOnce(_ end: MeasuringHoldEnd) async throws {
        try await withANote { note in
            try await note.typeKeys(["\n", "D", "o", "g"])
            await note.holdTheWriter()
            let why: MeasuringHeld.LetGo
            switch end {
            case .theAppLeavesTheScreen:
                why = .theAppLeavesTheScreen
                try note.tell(UIScene.willDeactivateNotification)
                await note.hold.hasComeBack()
                try note.tell(UIScene.didActivateNotification)
            case .aReset:
                why = .theNotesAreReset
                note.recorder.rows?.read(.act)
                // What a Reset calls first, and on whose return nothing is to come that would write into the file.
                await note.record.endEveryVisit(why: "the notes were reset")
                #expect(note.hold.standing == nil)
                #expect(note.named("rows").contains { $0.contains("read as a held writer, not sync, was let go, for ") })
            case .recordGoesOff:
                why = .recordWentOff
                note.record.isOn = false
                await note.hold.hasComeBack()
            }
            let held = try #require(note.hold.of(visit: 1))
            #expect(held.why == why && held.committed != nil)
            #expect(note.named("hold").last?.contains("visit 1 · a held writer, not sync · \(why.words) · ") == true)
            await note.opening.leave()
        }
    }

    @Test func offTheScreenAndWithRecordOffNoneIsAskedFor() async throws {
        try await withANote { note in
            try await note.typeKeys(["\n", "D"])
            try note.tell(UIScene.willDeactivateNotification)
            note.waits.timeIsUp()
            await comesTrue { !note.named("hold").isEmpty }
            #expect(note.named("hold") == ["visit 1 · a held writer, not sync · NOT ASKED FOR: "
                + "the app is off the screen, or about to leave it"])
            #expect(note.hold.of(visit: 1) == nil)
            await note.opening.leave()
        }
        try await withANote { note in
            try await note.typeKeys(["\n", "D"])
            note.record.isOn = false
            note.waits.timeIsUp()
            await comesTrue { !note.named("hold").isEmpty }
            #expect(note.named("hold") == ["visit 1 · a held writer, not sync · NOT ASKED FOR: Record is off"])
            #expect(note.hold.of(visit: 1) == nil)
            await note.opening.leave()
        }
    }

    // MARK: Nothing is asked meanwhile

    @Test func nothingIsAskedInsideAndOneReadingComesAfter() async throws {
        try await withANote { note in
            let rows = try #require(note.recorder.rows), writer = note.record.writer
            #expect(note.readings == 1, "the opening's")
            try await note.typeKeys(["\n", "D", "o", "g"])
            await note.holdTheWriter()
            rows.read(.act)
            rows.read(.act)
            writer.lastVisitEnded()
            await rows.allAnswered()
            await writer.ordersHaveRun()
            #expect(writer.isWorn, "the order waits, and the trace goes on hearing")
            #expect(note.readings == 1)
            #expect(note.named("rows").count(where: {
                $0 == "visit 1, with an act's render done · a held writer, not sync, stands, so nothing is read before it is let go"
            }) == 2)

            await note.letGo()
            await rows.allAnswered()
            await writer.ordersHaveRun()
            #expect(!writer.isWorn)
            #expect(note.readings == 2)
            #expect(note.named("rows").last?.contains(
                " · read as a held writer, not sync, was let go, for 2 that fell due while it stood · ") == true)
            await note.opening.leave()
        }
    }

    /// The app put away inside a hold: the release undoes nothing of the app's being away.
    @Test func theAppsReturnIsWaitedForWhereBothStood() async throws {
        try await withANote { note in
            let rows = try #require(note.recorder.rows), writer = note.record.writer
            try await note.typeKeys(["\n", "D", "o", "g"])
            await note.holdTheWriter()
            rows.read(.act)
            writer.lastVisitEnded()
            try note.tell(UIScene.willDeactivateNotification)
            try note.tell(UIScene.didEnterBackgroundNotification)
            await note.hold.hasComeBack()
            #expect(note.world.own.linesOnTheDisk.contains { $0.contains("let go early: the app was leaving the screen") },
                "the line reaches the disk while the app is away")
            rows.read(.act)
            await rows.allAnswered()
            await writer.ordersHaveRun()
            #expect(writer.isWorn && note.readings == 1)

            try note.tell(UIScene.willEnterForegroundNotification)
            try note.tell(UIScene.didActivateNotification)
            await rows.allAnswered()
            await writer.ordersHaveRun()
            #expect(!writer.isWorn && note.readings == 2)
            #expect(note.named("rows").last?.contains("read as the app came back, for 1 that fell due while it was away "
                + "and 1 that fell due while a held writer, not sync, stood") == true)
            await note.opening.leave()
        }
    }

    // MARK: Another note inside it

    /// A note that opens inside another's hold says so, has the release on its own clock, and asks for no second hold,
    /// though it is made for the probe too.
    @Test func aNoteThatOpensInsideAHold() async throws {
        try await withANote { note in
            let second = try await makePost(note.world.session, blocks: ["Delta one", "Echo two"])
            note.record.seeds.add(note.seeded, postID: second)
            try await note.typeKeys(["\n", "D", "o", "g"])
            await note.holdTheWriter()

            let other = try await Opening(note.world.session, postID: second)
            #expect(note.hold.standing?.visit == 1, "its opening waits for nothing that the writer has")
            let recorder = try #require(other.model.measuring)
            let inside = "visit 2 · a held writer, not sync · "
            let opens = note.timed("hold").filter {
                $0.words.hasPrefix(inside + "the one of visit 1 stands as this note opens, asked for ")
            }
            #expect(opens.count == 1)
            try await note.typeKeys(["\n", "N"], in: other)
            note.waits.timeIsUp()
            await comesTrue { note.named("hold").contains(inside + "NOT ASKED FOR: the one of visit 1 stands") }
            #expect(note.hold.of(visit: 2) == nil && note.hold.standing?.visit == 1)
            #expect(note.named("rows").contains("visit 2, as the note opened · a held writer, not sync, stands, "
                + "so nothing is read before it is let go"))
            #expect(note.named("writer").count == 1, "its order to the trace waits")

            await note.letGo()
            await recorder.rows?.allAnswered()
            let released = note.timed("hold").filter {
                $0.words.hasPrefix(inside + "the one of visit 1 lets go at this line's time, committed ")
            }
            #expect(released.count == 1 && opens.count == 1)
            if let released = released.first, let opens = opens.first { #expect(released.at > opens.at) }
            #expect(note.named("rows").contains { $0.contains("visit 2, as the note opened · read as a held writer, not sync, "
                + "was let go, for 1 that fell due while it stood") })
            await comesTrue { note.named("writer").count == 2 }
            await other.leave()
            await note.opening.leave()
        }
    }

    // MARK: Where it is asked for

    /// Row 1h's own: asked for after one second of the still selection, the cue three tenths later, and the act of the
    /// first letter waits for the release.
    @Test func aStillSelectionsHoldComesBeforeItsCue() async throws {
        try await withANote(cue: .stillSelection) { note in
            let textView = note.opening.textView, page = note.opening.page
            textView.selectedRange = NSRange(location: 6, length: 18)
            await comesTrue { note.waits.asked.count == 1 }
            #expect(note.waits.asked == [.milliseconds(1_000)])
            await note.holdTheWriter()
            await comesTrue { note.waits.asked.count == 2 }
            #expect(note.waits.asked == [.milliseconds(1_000), .milliseconds(300)])
            #expect(note.named("cue").isEmpty)
            note.waits.timeIsUp()
            await comesTrue { !note.named("cue").isEmpty }
            #expect(note.hold.standing?.lettingGo == nil && note.hold.standing != nil)

            #expect(!measuringKey(textView, "Z"))
            try await Task.sleep(for: .milliseconds(100))
            #expect(note.opening.page == page, "the act waits")
            await note.letGo()
            await note.opening.model.pendingGestureTask?.value
            await comesTrue { note.opening.page == "Alpha Z three ochre" }
            await note.opening.leave()
        }
    }

    /// Takes and the leaving call the time off. A tail that was emptied meanwhile asks for nothing, since the editor's own
    /// clock is out by then, and the next edit begins the time again.
    @Test func whatCallsTheTimeOff() async throws {
        try await withANote { note in
            let waits = note.waits
            try await note.typeKeys(["\n", "D"])
            #expect(measuringBackspace(note.opening.textView))
            try await aWhile()
            waits.timeIsUp()
            try await aWhile()
            #expect(note.hold.of(visit: 1) == nil && note.named("hold").isEmpty)

            try await note.typeKeys(["D", "o"])
            #expect(waits.asked.count == waits.calledOff + 2, "one ran out, and one is under way")
            note.opening.model.openTakesBrowserAtCaret()
            try await aWhile()
            #expect(waits.asked.count == waits.calledOff + 1)
            try await note.typeKeys(["g"])
            #expect(waits.asked.count == waits.calledOff + 2)
            await note.opening.leave()
            await comesTrue { waits.asked.count == waits.calledOff + 1 }
            #expect(note.hold.of(visit: 1) == nil && note.named("hold").isEmpty)
        }
    }

    /// Made for it with its switch off, and made for none with its switch on: nothing is waited for before a hold, and the
    /// cue of the still selection has its one time as ever.
    @Test func whereTheProbeIsNotArmedNothingIsHeld() async throws {
        let unarmed: [(probe: MeasuringProbe?, switchIsOn: Bool)] = [(.heldWriter, false), (nil, true)]
        for one in unarmed {
            try await withANote(cue: .idleClockThenRelease, probe: one.probe, switchIsOn: one.switchIsOn) { note in
                try await note.typeKeys(["\n", "D", "o", "g"])
                #expect(note.waits.asked.isEmpty)
                #expect(note.hold.of(visit: 1) == nil && note.named("hold").isEmpty)
                await note.opening.leave()
            }
            try await withANote(cue: .stillSelection, probe: one.probe, switchIsOn: one.switchIsOn) { note in
                note.opening.textView.selectedRange = NSRange(location: 6, length: 18)
                await comesTrue { !note.waits.asked.isEmpty }
                #expect(note.waits.asked == [.milliseconds(1_300)])
                note.waits.timeIsUp()
                await comesTrue { !note.named("cue").isEmpty }
                #expect(note.named("hold").isEmpty)
                await note.opening.leave()
            }
        }
    }

    /// In a note made for the probe whose switch is off, the editor is what it is with Record off.
    @Test func theRecorderOnAndOffGiveTheSameEditorWhereTheHoldIsNotArmed() async throws {
        try await expectTheRecorderChangesNothing("a hold that is not armed") {
            try await played()
        } on: { turn in
            let own = try MeasuringTestRecord()
            defer { own.discard() }
            let reading = try await played(own, cue: .idleClockThenRelease, probe: .heldWriter)
            #expect(own.lines.contains { $0.contains("made for probe 3, its switch is off") }, "turn \(turn)")
            #expect(own.record.hold.of(visit: 1) == nil, "turn \(turn)")
            return reading
        }
    }
}

// MARK: - The rules by themselves

@Suite("VM-297 — the held writer: its lengths and its lines")
struct MeasuringHoldRuleTests {
    @Test func howLongEachNoteOfTheSittingHolds() {
        let times = MeasuringHoldTimes()
        #expect(times.afterTheLastEdit == 1_500 && times.ofAStillSelection == 1_000)
        let lengths = MeasuringList.sitting(longWords: 1_000).notes.filter { $0.probe == .heldWriter }.map { note in
            "\(note.title): \(note.cue.map { times.length(in: $0) } ?? 0)"
        }
        #expect(Set(lengths) == [
            "1c · 4: 4000", "1c · 4 spare: 4000", "1c · 5: 8000", "1c · 5 spare: 8000", "1h: 4000", "1h spare: 4000",
        ])
    }

    @Test func aHoldThatDidNotComeToItsEndSaysSo() {
        var held = MeasuringHeld(visit: 4, opened: 0, milliseconds: 4_000, asked: 1_000_000)
        held.returned = 3_000_000
        #expect(MeasuringHoldSaid.isOver(held).words == "visit 4 · a held writer, not sync · NOT ENTERED: the library gave "
            + "no writer · answered 2.00 milliseconds after the asking")
        #expect(MeasuringHoldSaid.anotherIsOver(visit: 5, held).words == "visit 5 · a held writer, not sync · "
            + "the one of visit 4 is over, and no writer was let go: see its own line")

        held.entered = 1_500_000
        held.lettingGo = 2_000_000
        held.why = .recordWentOff
        #expect(MeasuringHoldSaid.isOver(held).words == "visit 4 · a held writer, not sync · let go early: Record went off · "
            + "milliseconds after the asking: entered 0.50, letting go 1.00, NOT COMMITTED, answered 2.00")
        held.isCommitted = true
        #expect(MeasuringHoldSaid.isOver(held).words.hasSuffix("letting go 1.00, committed 2.00"))
        #expect(MeasuringHoldSaid.anotherIsOver(visit: 5, held).words == "visit 5 · a held writer, not sync · "
            + "the one of visit 4 lets go at this line's time, committed 1.00 milliseconds after it")
    }

    @Test func whatOneReadingStandsFor() {
        #expect(MeasuringRowsWaited(until: .away, away: 2).words
            == "read as the app came back, for 2 that fell due while it was away")
        #expect(MeasuringRowsWaited(until: .heldWriter, held: 3).words
            == "read as a held writer, not sync, was let go, for 3 that fell due while it stood")
        #expect(MeasuringRowsWaited(until: .heldWriter, away: 1, held: 2).words == "read as a held writer, not sync, was let "
            + "go, for 1 that fell due while the app was away and 2 that fell due while it stood")
    }
}
