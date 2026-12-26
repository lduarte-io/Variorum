//
//  MeasuringLibraryTests.swift
//  VariorumMobileTests
//
//  VM-297 — what the record says the LIBRARY then did: each save with its reason, the
//  writer's times, the note's rows read fresh, the app put away, and what a visit left
//  in no block (`notes/plans/vm-297-phone-editor-measuring-build.md`, session B1e).
//
//  Every hosted test stands on a library of its own on the disk, with a pool as the app
//  has one: over a library in memory a reader and the writer are one connection, and
//  nothing here could be told apart.
//
//  The half-second clock before a save is in the test's hand (`Opening`'s `.pause`), so
//  a save runs when the test says and two runs save at the same places.
//

import Dependencies
import Foundation
import GRDB
import SwiftUI
import Synchronization
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - A library on the disk

/// `withEditorWorld`'s twin over a file and a pool, in a folder of its own that goes with it.
@MainActor
private func withLibraryOnTheDisk<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    MobileEditorStyle.adopt(Queries.ThemeSettings())
    let folder = FileManager.default.temporaryDirectory
        .appendingPathComponent("measuring-library-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let db = try AppDatabase.onDisk(url: folder.appendingPathComponent("library.sqlite"), key: nil)
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 11))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// A made-up note in such a library, in the table of `own`, with `own` bound.
@MainActor
private func recorded(
    _ own: MeasuringTestRecord, blocks: [String] = ["Alpha beta.", "Second block prose."], seeded: Bool = true,
    _ body: @MainActor (AppSession, AppDatabase, String) async throws -> Void
) async throws {
    try await MeasuringRecord.$inATest.withValue(own.record) {
        try await withLibraryOnTheDisk { session, db in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: blocks)
            if seeded { own.record.seeds.add(.forATest, postID: postID) }
            try await body(session, db, postID)
            // The trace is off before its library goes.
            await own.record.writer.ordersHaveRun()
        }
    }
}

/// An editor of the note with its page attached and nothing of the note read yet: where an opening stands before the
/// screen's own arrival. No clock of it runs.
@MainActor
private func attachedOnly(
    _ session: AppSession, postID: String
) -> (model: MobileEditorViewModel, surface: MobileWriteSurfaceView) {
    let model = MobileEditorViewModel(session: session, postID: postID, sleep: { _ in throw CancellationError() })
    model.tailIdleSleep = { _ in throw CancellationError() }
    let surface = MobileWriteSurfaceView()
    surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
    model.attach(textView: surface.textView)
    return (model, surface)
}

// MARK: - Others at work

/// Another writer of the same library, on a thread of its own: it begins a write, and with `waits` ends it when told to.
nonisolated private final class AnotherWriter: Sendable {
    private struct State {
        var hasBegun = false
        var isOver = false
        var saw: String?
    }
    private let state = Mutex(State())
    private let gate = DispatchSemaphore(value: 0)

    /// `take`: the take whose text it reads before it writes anything.
    init(_ database: AppDatabase, readsTake take: String? = nil, waits: Bool) {
        DispatchQueue(label: "another writer").async { [self] in
            try? database.write { db in
                let saw = try take.flatMap { id in
                    try String.fetchOne(db, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [id])
                }
                state.withLock { state in
                    state.hasBegun = true
                    state.saw = saw
                }
                if waits { gate.wait() }
                try db.execute(sql: "UPDATE setting SET value = value")
            }
            state.withLock { $0.isOver = true }
        }
    }

    var hasBegun: Bool { state.withLock { $0.hasBegun } }
    var isOver: Bool { state.withLock { $0.isOver } }
    var saw: String? { state.withLock { $0.saw } }
    func goOn() { gate.signal() }
}

/// The record's clock, counting how often it was asked: a record that does nothing asks it never.
nonisolated private final class CountedClock: Sendable {
    private let count = Mutex(0)

    var timesAsked: Int { count.withLock { $0 } }

    func now() -> UInt64 {
        count.withLock { $0 += 1 }
        return MeasuringClock.now()
    }
}

/// How many surfaces listen to a coordinator's settling, read from the coordinator itself.
@MainActor
private func listeners(of coordinator: AutosaveCoordinator) throws -> Int {
    let held = Mirror(reflecting: coordinator).children.first { $0.label == "settledObservers" }?.value
    return Mirror(reflecting: try #require(held)).children.count
}

/// Waits for it; where it never comes, that is a failure of the line that waited. The waiting stands outside `#expect`,
/// because the compiler can give a closure inside the macro's brackets the name of one beside it.
@MainActor
private func comesTrue(
    _ timeout: Duration = .seconds(15), sourceLocation: SourceLocation = #_sourceLocation,
    _ condition: @MainActor () -> Bool
) async {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while !condition() {
        guard clock.now < deadline else {
            Issue.record("waited for in vain", sourceLocation: sourceLocation)
            return
        }
        try? await Task.sleep(for: .milliseconds(10))
    }
}

// MARK: - The lines

/// The lines of one kind, by the word after the time.
private func named(_ name: String, in lines: [String]) -> [String] {
    lines.filter { line in
        let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        return cells.count == 3 && Double(cells[0]) != nil && cells[1] == name
    }
}

/// The time a line begins with, from its visit's opening.
private func milliseconds(of line: String) -> Double? {
    line.split(separator: " ", omittingEmptySubsequences: true).first.flatMap { Double($0) }
}

/// The number after a word or two.
private func number(after words: String, in line: String) -> Double? {
    guard let found = line.range(of: words + " ") else { return nil }
    return Double(line[found.upperBound...].prefix { $0.isNumber || $0 == "." })
}

private let stampNames = ["runner entered", ", entered", "committed", "replied"]

/// A save's or a making's four times after its asking, in the order the line has them.
private func stamps(in line: String) -> [Double] { stampNames.compactMap { number(after: $0, in: line) } }

// MARK: - The hosted tests

@MainActor
@Suite("VM-297 — the library's side, written and read back", .serialized)
struct MeasuringLibraryTests {
    // MARK: Nothing changes

    /// One script: a key saved after the pause and one taken back, then the editor's own acts with an idle making, a
    /// refused crossing and an act of the library's, then the leaving with its quiet savepoint.
    private func played(_ own: MeasuringTestRecord?) async throws -> EditorReading {
        try await MobileEditTrace.$testRecorder.withValue(MobileEditTrace.Recorder(armed: true)) {
            try await withLibraryOnTheDisk { session, db in
                session.status.dismissAfter = .seconds(120)
                let postID = try await makePost(session, blocks: ["Alpha beta.", "Second block prose."])
                own?.record.seeds.add(.forATest, postID: postID)
                let pause = IdleClock()
                let opening = try await Opening(session, postID: postID, clocks: .pause(pause))
                #expect((opening.model.measuring != nil) == (own != nil))
                let follower = try #require(ReportFollower(opening.textView.textStorage))
                MobileEditTrace.clear()

                opening.caret(5)
                try await opening.act("a letter") { measuringKey(opening.textView, "x") }
                pause.fire()
                await comesTrue { !opening.model.autosave.isDirty }
                opening.note("it was saved after the pause")
                try await opening.act("a Backspace") { measuringBackspace(opening.textView) }
                pause.fire()
                await comesTrue { !opening.model.autosave.isDirty }
                opening.note("that was saved too")
                let saves = opening.model.autosave.flushCount
                try await opening.play()
                let rows = opening.model.measuring?.rows
                await opening.leave(asTheScreenDoes: session)
                await rows?.allAnswered()

                let texts = try await storedBlockTexts(db, postID: postID)
                let stored = try await savedRows(db)
                let trace = MobileEditTrace.events.map(MobileEditTrace.line(for:))
                    + MobileEditTrace.headline().split(separator: "\n").map(String.init)
                var reading = EditorReading()
                reading.parts = [
                    ("states", opening.states),
                    ("reports", follower.reports),
                    ("trace", trace),
                    ("counters", [
                        "batches after the pause \(saves)", "desync recoveries \(opening.model.desyncRecoveryCount)",
                        "audit failures \(opening.model.identityAuditFailures)",
                        "full renders \(opening.model.fullRenderCount)",
                        "chrome passes \(opening.model.projectionChromePasses)", "canary \(opening.textView.canaryFired)",
                    ]),
                    ("stored texts", texts.map(\.debugDescription)),
                    ("saves", stored),
                ]
                await own?.record.writer.ordersHaveRun()
                return reading
            }
        }
    }

    /// With the saves followed, the writer traced and the rows read, the block index, the slots, the page, the sentences,
    /// the storage's reports, the edit trace, the saves and every stored row are what they are with Record off
    /// (`MeasuringComparison.swift`).
    @Test func theRecorderOnAndOffGiveTheSameLibrary() async throws {
        try await expectTheRecorderChangesNothing("library") {
            try await played(nil)
        } on: { turn in
            let own = try MeasuringTestRecord()
            defer { own.discard() }
            let reading = try await MeasuringRecord.$inATest.withValue(own.record) { try await played(own) }
            let written = own.lines
            #expect(named("save", in: written).count > 2, "turn \(turn): the saves were followed")
            #expect(named("saved", in: written).contains { stamps(in: $0).count == 4 }, "turn \(turn): the writer was traced")
            #expect(named("rows", in: written).contains { $0.contains(" rows fetched ") }, "turn \(turn): the rows were read")
            return reading
        }
    }

    // MARK: The saves and the writer

    @Test func aSavesFiveStampsStandInTheirOrder() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let pause = IdleClock()
            let opening = try await Opening(session, postID: postID, clocks: .pause(pause))
            await own.record.writer.ordersHaveRun()
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            pause.fire()
            await comesTrue { !opening.model.autosave.isDirty }

            // The open tail: one block made after a quiet moment, then several of the lines put in at once. A Return typed by
            // itself at the note's end is what opens it; text that begins with a line's end goes into the last block.
            opening.caret(opening.textView.textStorage.length)
            try await opening.act("a Return") { measuringKey(opening.textView, "\n") }
            try await opening.act("a letter in the tail") { measuringKey(opening.textView, "D") }
            opening.clock.fire()
            await comesTrue { opening.model.index.entries.count == 3 && !opening.model.mintInFlight }
            opening.caret(opening.textView.textStorage.length)
            try await opening.act("a Return, again") { measuringKey(opening.textView, "\n") }
            try await opening.act("three lines into the open tail") { measuringKey(opening.textView, "One\nTwo\nThree") }
            await comesTrue { opening.model.index.entries.count >= 5 && !opening.model.mintInFlight }
            opening.clock.fire()
            await comesTrue { opening.model.index.entries.count == 6 && !opening.model.mintInFlight }
            #expect(opening.page == "Alphax beta.\nSecond block prose.\nD\nOne\nTwo\nThree")
            await opening.leave(asTheScreenDoes: session)

            let lines = own.lines
            for line in lines { print("stamps: \(line)") }
            #expect(named("pause", in: lines).count == 1)
            let save = try #require(named("save", in: lines).first)
            #expect(save.contains(" expects \"Alpha beta.\" · writes \"Alphax beta.\" · cost 1 · why: the pause"))
            let saved = try #require(named("saved", in: lines).first)
            #expect(saved.contains(" landed · take "))
            let itsStamps = stamps(in: saved)
            #expect(itsStamps.count == 4 && itsStamps == itsStamps.sorted(), "\(itsStamps)")
            #expect(try #require(number(after: "between the two", in: saved)) > 2)
            #expect(saved.hasSuffix(" · an instrumented Debug build, signed out"))

            let makings = named("making", in: lines)
            let one = try #require(makings.first { $0.contains(" landed · ") })
            #expect(stamps(in: one).count == 4 && stamps(in: one) == stamps(in: one).sorted())
            let sent = try #require(makings.compactMap { number(after: "sent,", in: $0) }.max())
            #expect(sent > 1, "several blocks in one asking")
            #expect(makings.contains { $0.contains(" in \(Int(sent)) transactions") && stamps(in: $0).count == 4 })
            #expect(named("made", in: lines).first?.contains(" with its take ") == true)
            #expect(named("made", in: lines).first?.contains(", \"D\"") == true)
        }
    }

    /// Another write holds the writer as the save is asked, and one more waits behind it. The first is counted and its time
    /// told, neither is taken for the save's, and the pages' own reading again after the commit is not either.
    @Test func anotherWriteBeforeASaveAndOneRightAfterItAreNotTakenForIt() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            let pause = IdleClock()
            let opening = try await Opening(session, postID: postID, clocks: .pause(pause))
            await own.record.writer.ordersHaveRun()
            let updates = Task { await opening.model.start() }
            defer { updates.cancel() }
            try await Task.sleep(for: .milliseconds(300))
            let take = try #require(opening.model.index.entries.first?.variantID)

            let before = AnotherWriter(db, waits: true)
            await comesTrue { before.hasBegun }
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            pause.fire()
            await comesTrue { !named("save", in: own.lines).isEmpty }
            try await Task.sleep(for: .milliseconds(100))
            let after = AnotherWriter(db, readsTake: take, waits: false)
            try await Task.sleep(for: .milliseconds(100))
            #expect(!after.hasBegun && named("saved", in: own.lines).isEmpty, "both wait behind the first")
            before.goOn()
            await comesTrue { before.isOver && after.isOver && !opening.model.autosave.isDirty }
            #expect(after.saw == "Alphax beta.", "it came after the save")

            let saved = try #require(named("saved", in: own.lines).first)
            print("others: \(saved)")
            #expect(saved.contains("the writer first ended 1 other write"))
            let itsStamps = stamps(in: saved)
            #expect(itsStamps.count == 4 && itsStamps == itsStamps.sorted(), "\(itsStamps)")
            #expect(itsStamps.count == 4 && itsStamps[1] - itsStamps[0] > 100, "the wait for the writer is its own stretch")
            await opening.leave(asTheScreenDoes: session)
        }
    }

    /// An order to the trace that has not run yet leaves a save without the writer's times, and the line says so.
    @Test func aSaveBeforeTheTraceStandsSaysSo() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            own.record.writer.holdOrders()
            let pause = IdleClock()
            let opening = try await Opening(session, postID: postID, clocks: .pause(pause))
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            pause.fire()
            await comesTrue { !opening.model.autosave.isDirty }
            #expect(named("saved", in: own.lines).first?.contains("entered and committed: no trace yet, replied ") == true)
            own.record.writer.releaseOrders()
            await own.record.writer.ordersHaveRun()
            #expect(own.record.writer.isWorn)
            await opening.leave(asTheScreenDoes: session)
        }
    }

    @Test func theTraceGoesWithTheLastVisitAndIsThereForTheNext() async throws {
        let clock = CountedClock()
        let own = try MeasuringTestRecord(clock: { clock.now() })
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            let first = try await Opening(session, postID: postID)
            let rows = first.model.measuring?.rows
            await own.record.writer.ordersHaveRun()
            #expect(own.record.writer.isWorn)
            await first.leave(asTheScreenDoes: session)
            await rows?.allAnswered()
            await own.record.writer.ordersHaveRun()
            #expect(!own.record.writer.isWorn)
            let asked = clock.timesAsked
            try await db.write { try $0.execute(sql: "UPDATE setting SET value = value") }
            #expect(clock.timesAsked == asked, "a statement of the writer's is heard by nothing")

            // One visit ends and the next opens in the same moment: the "off" of the one never lands on the other.
            let second = try await Opening(session, postID: postID)
            await second.leave(asTheScreenDoes: session)
            let pause = IdleClock()
            let third = try await Opening(session, postID: postID, clocks: .pause(pause))
            await own.record.writer.ordersHaveRun()
            #expect(own.record.writer.isWorn)
            third.caret(5)
            try await third.act("a letter") { measuringKey(third.textView, "x") }
            pause.fire()
            await comesTrue { !third.model.autosave.isDirty }
            #expect(named("saved", in: own.lines).last.map { stamps(in: $0).count } == 4)
            #expect(named("writer", in: own.lines).count == 3)
            await third.leave(asTheScreenDoes: session)
        }
    }

    /// A note that is not in the build's table, open beside one that is: a letter typed in it and saved.
    @Test func anotherNotesSaveWritesNothingHere() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            let elsewhere = try await makePost(session, blocks: ["Elsewhere."])
            let here = try await Opening(session, postID: postID)
            let other = try await Opening(session, postID: elsewhere)
            #expect(here.model.measuring != nil && other.model.measuring == nil)
            other.caret(9)
            try await other.act("a letter") { measuringKey(other.textView, "x") }
            #expect(other.model.autosave.isDirty, "there is something to save")
            await other.model.autosave.flushNow()
            #expect(!other.model.autosave.isDirty)
            #expect(try await storedBlockTexts(db, postID: elsewhere) == ["Elsewherex."], "the other note was saved")
            #expect(named("save", in: own.lines).isEmpty && named("saved", in: own.lines).isEmpty)
            await other.leave()
            await here.leave(asTheScreenDoes: session)
        }
    }

    /// The phone keeps one save coordinator for a note, so with the note open twice a save belongs to both visits.
    @Test func withOneNoteOpenTwiceASaveIsWrittenInBothAndSaysSo() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let first = try await Opening(session, postID: postID)
            let second = try await Opening(session, postID: postID)
            #expect(first.model.autosave === second.model.autosave)
            second.caret(5)
            try await second.act("a letter") { measuringKey(second.textView, "x") }
            await second.model.autosave.flushNow()
            let saves = named("save", in: own.lines)
            #expect(saves.count == 2)
            #expect(saves.allSatisfy {
                $0.contains("save 1 ") && $0.contains("why: a door or another caller")
                    && $0.contains("visits 1 and 2 hold this one save coordinator, and each has this line")
            })
            #expect(named("saved", in: own.lines).count == 2)
            await second.leave(asTheScreenDoes: session)
            await first.leave(asTheScreenDoes: session)
        }
    }

    @Test func aRefusedSaveIsWrittenInTheSharedSentence() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            let opening = try await Opening(session, postID: postID)
            await own.record.writer.ordersHaveRun()
            let take = try #require(opening.model.index.entries.first?.variantID)
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            // The page does not know of the lock: no live update runs here.
            try await session.runner.run { ops in try ops.lockVariant(take) }
            await opening.model.autosave.flushNow()
            let saved = try #require(named("saved", in: own.lines).first)
            print("refused: \(saved)")
            let sentence = try #require(OpsRefusalCopy.words(for: OperationError.lockedVariant(id: take), roads: .phone))
            #expect(saved.contains("REFUSED: \(sentence.debugDescription) · take "))
            #expect(!saved.contains("lockedVariant"))
            #expect(saved.contains("ROLLED BACK "))
            #expect(try await storedText(db, variantID: take) == "Alpha beta.")
            await opening.leave(asTheScreenDoes: session)
        }
    }

    // MARK: The rows

    @Test func theRowsAreAnsweredWhileTheWriterIsHeld() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            let opening = try await Opening(session, postID: postID)
            let rows = try #require(opening.model.measuring?.rows)
            await rows.allAnswered()
            await own.record.writer.ordersHaveRun()
            let read = named("rows", in: own.lines)
            #expect(read.count == 1)
            #expect(read.first?.contains("visit 1, as the note opened · 2 blocks placed · commits 0 · 4 rows fetched") == true)

            let other = AnotherWriter(db, waits: true)
            await comesTrue { other.hasBegun }
            rows.read(.act)
            await comesTrue(.seconds(5)) { named("rows", in: own.lines).count == 2 }
            #expect(!other.isOver, "the writer was held through the whole of the reading")
            other.goOn()
            await comesTrue { other.isOver }
            await opening.leave(asTheScreenDoes: session)
        }
    }

    /// The editor is attached and its own first reading not yet begun: the record has asked the library for nothing, so
    /// nothing of its own can stand before that reading. Once the first version is taken in, the opening's reading comes.
    @Test func theOpeningIsReadOnlyAfterTheEditorsOwnFirstReading() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let (model, surface) = attachedOnly(session, postID: postID)
            let rows = try #require(model.measuring?.rows)
            // Asked for already, it would be answered here, whatever the library was doing.
            await rows.allAnswered()
            try #require(named("rows", in: own.lines).isEmpty, "the record read the library before the editor had")
            #expect(rows.spent == 0, "nor is one asked for and still to come")

            await model.loadOnce()
            await rows.allAnswered()
            let lines = own.lines
            for line in lines { print("opening: \(line)") }
            let read = named("rows", in: lines)
            #expect(read.count == 1)
            let one = try #require(read.first)
            #expect(one.contains("visit 1, as the note opened · 2 blocks placed"))
            #expect(one.contains("the library as it stood just after the opening"))
            let version = try #require(named("projection", in: lines).first)
            let asked = try #require(milliseconds(of: one))
            let takenIn = try #require(milliseconds(of: version))
            #expect(asked >= takenIn)
            await model.teardown()
            withExtendedLifetime(surface) {}
        }
    }

    /// The other end of the same rule: an editor left before it had read anything. The reading is owed all the same, and is
    /// asked for as the visit ends.
    @Test func aVisitThatNeverHadAVersionIsReadAsItEnds() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let (model, surface) = attachedOnly(session, postID: postID)
            let rows = try #require(model.measuring?.rows)
            await model.teardown()
            #expect(model.measuring == nil, "the visit is over")
            await rows.allAnswered()
            let read = named("rows", in: own.lines)
            for line in read { print("never opened: \(line)") }
            #expect(read.count == 1)
            #expect(read.first?.contains("visit 1, as the note opened · 2 blocks placed") == true)
            #expect(read.first?.contains("asked for as the visit ended") == true)
            withExtendedLifetime(surface) {}
        }
    }

    /// A note opened again while a save of its earlier opening is still to land shares that opening's save coordinator, so
    /// the landing is told to both visits. The one being opened asks for nothing then either: its opening's reading, which
    /// comes after, has the saved text.
    @Test func aSaveThatLandsWhileANoteIsBeingOpenedDoesNotBringItsReadingForward() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let first = try await Opening(session, postID: postID)
            first.caret(5)
            try await first.act("a letter") { measuringKey(first.textView, "x") }
            let (model, surface) = attachedOnly(session, postID: postID)
            #expect(model.autosave === first.model.autosave)
            let rows = try #require(model.measuring?.rows)
            await model.autosave.flushNow()
            #expect(named("saved", in: own.lines).count == 2, "both visits were told of the landing")
            await rows.allAnswered()
            #expect(!named("rows", in: own.lines).contains { $0.contains("visit 2") })

            await model.loadOnce()
            await rows.allAnswered()
            let lines = own.lines
            #expect(named("rows", in: lines).filter { $0.contains("visit 2") }.count == 1)
            let at = try #require(lines.firstIndex { $0.contains("visit 2, as the note opened · 2 blocks placed") })
            #expect(lines.indices.contains(at + 1) && lines[at + 1].contains("\"Alphax beta.\""))
            await model.teardown()
            withExtendedLifetime(surface) {}
            await first.leave(asTheScreenDoes: session)
        }
    }

    /// One reading for each settled moment with something saved, none for one without, and the leaving's after the quiet
    /// savepoint. A block an act took away is told as gone.
    @Test func theRowsAreReadAtTheirFourMoments() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let opening = try await Opening(session, postID: postID)
            let rows = try #require(opening.model.measuring?.rows)
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            await opening.model.autosave.flushNow()
            await opening.model.autosave.flushNow()
            await rows.allAnswered()
            #expect(named("rows", in: own.lines).count == 2, "the second flush had nothing to save")

            opening.textView.selectedRange = NSRange(location: 3, length: 12)
            try await opening.act("a letter over a selection across blocks") { measuringKey(opening.textView, "Z") }
            await opening.model.pendingGestureTask?.value
            await comesTrue { opening.model.index.entries.count == 1 }
            await rows.allAnswered()
            await opening.leave(asTheScreenDoes: session)
            await rows.allAnswered()

            let lines = own.lines
            for line in lines { print("rows: \(line)") }
            let read = named("rows", in: lines)
            #expect(read.first?.contains("the library as it stood just after the opening") == true)
            #expect(read.contains { $0.contains("visit 1, with every save landed · 2 blocks placed") })
            #expect(read.contains { $0.contains("visit 1, with an act's render done · 1 block placed") })
            #expect(read.last?.contains("after visit 1 was left · 1 block placed") == true)
            #expect(lines.contains { $0.hasPrefix("    1 ") && $0.contains("\"Alphax beta.\"") })
            #expect(lines.contains { $0.hasPrefix("    seen in this visit and no longer placed: ") })
            let commits = read.compactMap { number(after: "commits", in: $0) }
            #expect(commits.count == read.count && commits.last ?? 0 > commits.dropLast().last ?? 0,
                "the leaving's own quiet savepoint is in its reading, and in none before it: \(commits)")
            let end = try #require(lines.firstIndex { $0.hasPrefix("== end of visit 1 ") })
            let after = try #require(lines.firstIndex { $0.contains("after visit 1 was left") })
            #expect(end < after)
        }
    }

    /// The app's own Write screen, taken down as the shell takes it down: the reading after the leaving is asked from the
    /// screen's own work, once that is done.
    @Test func theRealScreensLeavingIsFollowedByAReading() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let model = MobileEditorViewModel(session: session, postID: postID)
            let gate = ScreenGate()
            let screen = HostedSurface(GatedScreen(gate: gate) {
                MobileWriteScreen(session: session, postID: postID, editor: model)
            })
            defer { screen.tearDown() }
            await comesTrue { model.textView != nil && model.arrivalCount > 0 && model.slots.count == 2 }
            // The screen's own arrival may run in no task of this test's, and then finds no record: a page shown again does.
            if model.measuring == nil { await model.arrive(focus: false) }
            let rows = try #require(model.measuring?.rows)
            gate.isShown = false
            await comesTrue { own.lines.contains { $0.contains("after visit 1 was left") } }
            await rows.allAnswered()
            #expect(model.measuring == nil)
        }
    }

    // MARK: The app put away

    @Test func thePutAwayLinesReachTheDiskAndNothingIsReadMeanwhile() async throws {
        let notices = NotificationCenter()
        let own = try MeasuringTestRecord(notices: notices)
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let opening = try await Opening(session, postID: postID)
            let rows = try #require(opening.model.measuring?.rows)
            await rows.allAnswered()
            await own.record.writer.ordersHaveRun()
            let scene = try #require(opening.surface.window?.windowScene)
            opening.caret(5)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }

            notices.post(name: UIScene.willDeactivateNotification, object: scene)
            notices.post(name: UIScene.didEnterBackgroundNotification, object: scene)
            notices.post(name: UIApplication.protectedDataWillBecomeUnavailableNotification, object: UIApplication.shared)
            await opening.model.finish()

            // Nothing here asks the file to be written: what the disk holds is what the record itself brought to it.
            let away = own.linesOnTheDisk
            for line in away { print("away: \(line)") }
            let steps = [
                "the app is about to leave the screen", "THE APP IS PUT AWAY", "protected files are about to go out of reach",
                "what was typed is about to be landed", "why: the app is put away", "landed · take ",
                "with every save landed · the app is away, so nothing is read before it is back",
            ]
            var from = 0
            for step in steps {
                let at = try #require(away.indices.first { $0 >= from && away[$0].contains(step) }, "\(step)")
                from = at + 1
            }
            #expect(away.filter { $0.contains(" rows fetched ") }.count == 1, "the opening's reading alone")

            notices.post(name: UIScene.willEnterForegroundNotification, object: scene)
            notices.post(name: UIScene.didActivateNotification, object: scene)
            await rows.allAnswered()
            let back = own.lines
            #expect(back.contains { $0.contains("the app is coming back") } && back.contains { $0.contains("THE APP IS BACK") })
            #expect(back.contains { $0.contains("read as the app came back, for 1 that fell due while it was away") })
            #expect(back.contains { $0.contains("\"Alphax beta.\"") && $0.hasPrefix("    1 ") })
            await opening.leave(asTheScreenDoes: session)
        }
    }

    // MARK: The open tail as it is landed, and what is left of it

    @Test func theTailIsToldAsItIsLandedAndAsTheVisitEnds() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, db, postID in
            // No marked text: the tail is made into a block and nothing is left.
            let first = try await Opening(session, postID: postID)
            first.caret(first.textView.textStorage.length)
            for key in ["\n", "D", "o", "g"] { try await first.act("a key") { measuringKey(first.textView, key) } }
            await first.leave(asTheScreenDoes: session)
            #expect(try await storedBlockTexts(db, postID: postID).last == "Dog")
            let plain = own.lines
            #expect(named("finish", in: plain).first?
                .contains("the open tail holds 3 characters, something to make · marked none") == true)
            #expect(plain.contains("  text in no block as the visit ended: none"))

            // Marked text in the tail's last word.
            let second = try await Opening(session, postID: postID)
            second.caret(second.textView.textStorage.length)
            for key in ["\n", "C", "a", "t"] { try await second.act("a key") { measuringKey(second.textView, key) } }
            try await second.act("marked text") {
                second.textView.setMarkedText("ch", selectedRange: NSRange(location: 2, length: 0))
                return true
            }
            #expect(second.textView.markedTextRange != nil)
            await second.leave(asTheScreenDoes: session)
            let lines = own.lines
            for line in lines { print("tail: \(line)") }
            #expect(named("finish", in: lines).last?.contains("holds 5 characters, something to make · marked (") == true)
            #expect(lines.contains("  TEXT IN NO BLOCK AND IN NO SAVE as the visit ended: 5 characters, \"Catch\""))
            #expect(lines.filter { $0 == "  text in no block as the visit ended: none" }.count == 1)
            // What the library itself holds of the note: the recorder's word and the library's are two different proofs.
            let texts = try await storedBlockTexts(db, postID: postID)
            print("tail: the library holds \(texts)")
            #expect(!texts.contains { $0.contains("Cat") }, "as today's code is read: no block of the note has the paragraph")
        }
    }

    // MARK: Nothing where nothing records

    @Test func aNoteOutsideTheTableAndARecordThatIsOffLeaveTheLibraryAlone() async throws {
        var alone: (open: Int, left: Int) = (0, 0)
        for (isOn, seeded) in [(true, false), (false, true)] {
            let clock = CountedClock()
            let own = try MeasuringTestRecord(on: isOn, clock: { clock.now() })
            defer { own.discard() }
            try await recorded(own, seeded: seeded) { session, _, postID in
                let opening = try await Opening(session, postID: postID)
                alone.open = try listeners(of: opening.model.autosave)
                opening.caret(5)
                try await opening.act("a letter") { measuringKey(opening.textView, "x") }
                await opening.model.autosave.flushNow()
                await opening.leave(asTheScreenDoes: session)
                alone.left = try listeners(of: opening.model.autosave)
                await own.record.writer.ordersHaveRun()
                #expect(!own.record.writer.isWorn)
            }
            #expect(own.lines.isEmpty)
            #expect(clock.timesAsked == 0, "no line, no trace and no reading asked it for a time")
        }

        // The other way about: a recorded visit has one listener more, and takes it with it.
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await recorded(own) { session, _, postID in
            let opening = try await Opening(session, postID: postID)
            #expect(alone.open > 0, "the editor's own is counted")
            #expect(try listeners(of: opening.model.autosave) == alone.open + 1)
            await opening.leave()
            #expect(try listeners(of: opening.model.autosave) == alone.left)
        }
    }

    // MARK: One whole visit

    /// A visit of a made-up note with the editor's own clocks and its live updates, as a phone runs them, and its reopening:
    /// typed keys, a save after the pause, a block made after a quiet moment, a refused crossing, the app put away and
    /// brought back, and a leaving with marked text standing in the open tail. A copy of the file is kept in the host's
    /// Documents folder before anything is asked of it.
    @Test func oneWholeVisitIsWrittenForReading() async throws {
        let notices = NotificationCenter()
        let own = try MeasuringTestRecord(notices: notices)
        defer { own.discard() }
        try await recorded(own, blocks: ["Alpha beta.", "Second block prose.", "Third one."]) { session, _, postID in
            // The app lets go of the screen's editor once its leaving is done, and so does this: the first opening is gone
            // with the end of its scope.
            do {
                let opening = try await Opening(session, postID: postID, clocks: .real)
                let model = opening.model
                let updates = Task { [weak model] in await model?.start() }
                let rows = try #require(model.measuring?.rows)
                let textView = opening.textView

                opening.caret(5)
                for key in ["x", "y"] { try await opening.act("a letter") { measuringKey(textView, key) } }
                await comesTrue { !model.autosave.isDirty }

                opening.caret(textView.textStorage.length)
                for key in ["\n", "N", "e", "w"] { try await opening.act("a key") { measuringKey(textView, key) } }
                await comesTrue { model.index.entries.count == 4 && model.slots.count == 4 }

                opening.caret(("Alphaxy beta.\n" as NSString).length)
                let crossed = try await opening.act("a Backspace over an edge") { measuringBackspace(textView) }
                #expect(!crossed)

                opening.caret(5)
                try await opening.act("a letter before the app is put away") { measuringKey(textView, "z") }
                let scene = try #require(opening.surface.window?.windowScene)
                notices.post(name: UIScene.willDeactivateNotification, object: scene)
                notices.post(name: UIScene.didEnterBackgroundNotification, object: scene)
                await model.finish()
                notices.post(name: UIScene.willEnterForegroundNotification, object: scene)
                notices.post(name: UIScene.didActivateNotification, object: scene)
                await rows.allAnswered()

                opening.caret(textView.textStorage.length)
                for key in ["\n", "O", "k"] { try await opening.act("a key") { measuringKey(textView, key) } }
                try await opening.act("marked text") {
                    textView.setMarkedText("ay", selectedRange: NSRange(location: 2, length: 0))
                    return true
                }
                // The live updates end as the screen goes, before its leaving does its work.
                updates.cancel()
                await opening.leave(asTheScreenDoes: session)
                await rows.allAnswered()
            }

            let again = try await Opening(session, postID: postID, clocks: .real)
            let last = again.model.measuring?.rows
            await last?.allAnswered()
            await again.leave(asTheScreenDoes: session)
            await last?.allAnswered()
            await own.record.writer.ordersHaveRun()

            let lines = own.lines
            let kept = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("measuring-library-visit-\(Int(Date().timeIntervalSince1970)).txt")
            try FileManager.default.copyItem(at: own.record.file.url, to: kept)
            for line in lines { print("whole visit: \(line)") }
            for name in [
                "open", "writer", "rows", "asked", "change", "selection", "marked", "pause", "save", "saved", "idle",
                "making", "made", "map", "route", "said", "frame", "away", "finish", "leaving", "projection",
            ] {
                #expect(!named(name, in: lines).isEmpty, "no line of \(name)")
            }
            #expect(lines.filter { $0.hasPrefix("== end of visit ") }.count == 2)
            #expect(lines.contains { $0.contains("after visit 1 was left") })
            #expect(lines.contains { $0.contains("visit 2, as the note opened") })
        }
    }
}

/// The app's Write screen built inside a host's body, as the shell builds it, so that closing the gate takes it down.
@MainActor
@Observable
private final class ScreenGate {
    var isShown = true
}

private struct GatedScreen: View {
    let gate: ScreenGate
    let build: @MainActor () -> MobileWriteScreen

    var body: some View {
        if gate.isShown { build() } else { Color.clear }
    }
}

// MARK: - The pure rules

@Suite("VM-297 — the library's side, its pure rules")
struct MeasuringLibraryRuleTests {
    @Test func aTextIsToldWholeOnAShortNoteAndByWhatChangedOnALongOne() {
        #expect(MeasuringTold("Alphax beta.", against: "Alpha beta.", onALongNote: false).words == "\"Alphax beta.\"")
        #expect(MeasuringTold("", onALongNote: false).words == "\"\"")

        let sum = MeasuringPage.checksum(of: "Alphax beta.", in: NSRange(location: 0, length: 12))
        let long = "a text 12 long, checksum \(sum)"
        #expect(MeasuringTold("Alphax beta.", against: "Alpha beta.", onALongNote: true).words
            == long + ", changed (5,0) \"\" -> \"x\"")
        #expect(MeasuringTold("Alphax beta.", against: "Alphax beta.", onALongNote: true).words == long + ", the same as before")
        #expect(MeasuringTold("Alphax beta.", onALongNote: true).words == long)

        // Past the longest text told whole, a short note's is told as a long note's is.
        let past = String(repeating: "a", count: MeasuringText.longestWhole + 1)
        let told = MeasuringTold(past, against: String(past.dropLast()), onALongNote: false)
        #expect(told.whole == nil && told.length == past.count)
        #expect(told.words.hasSuffix(", changed (400,0) \"\" -> \"a\""))
        #expect(!told.words.contains("aaa"))
        #expect(MeasuringTold(String(past.dropLast()), onALongNote: false).whole != nil)
    }

    @Test func whyASaveRan() {
        // The batch the pause asked for is the pause's, whatever else is under way by then.
        #expect(MeasuringSaveReason.of(batch: 3, pause: 3, isLeaving: false, isAway: false) == .pause)
        #expect(MeasuringSaveReason.of(batch: 3, pause: 3, isLeaving: true, isAway: true) == .pause)
        // The one after it is not.
        #expect(MeasuringSaveReason.of(batch: 4, pause: 3, isLeaving: false, isAway: false) == .door)
        #expect(MeasuringSaveReason.of(batch: 1, pause: nil, isLeaving: false, isAway: false) == .door)
        #expect(MeasuringSaveReason.of(batch: 4, pause: 3, isLeaving: true, isAway: false) == .leaving)
        #expect(MeasuringSaveReason.of(batch: 4, pause: 3, isLeaving: false, isAway: true) == .putAway)
        #expect(MeasuringSaveReason.of(batch: 4, pause: 3, isLeaving: true, isAway: true) == .leavingWhilePutAway)
    }

    @Test func aStatementsFirstWordIsAllThatIsTakenOfIt() {
        let table: [(String, MeasuringStatement)] = [
            ("BEGIN IMMEDIATE TRANSACTION", .begin), ("begin deferred transaction", .begin), ("COMMIT TRANSACTION", .commit),
            ("ROLLBACK TRANSACTION", .rollback), ("ROLLBACK TRANSACTION TO SAVEPOINT one", .rollback),
            ("UPDATE variant SET locked = 1", .writes), ("\n  INSERT INTO variant VALUES (1)", .writes),
            ("DELETE FROM variant", .writes), ("REPLACE INTO variant VALUES (1)", .writes),
            ("-- a trigger's own program", .ofATrigger), ("SELECT 1", .other), ("PRAGMA query_only = 1", .other),
            ("SAVEPOINT one", .other), ("", .other),
        ]
        for (statement, kind) in table { #expect(MeasuringStatement(statement) == kind, "\(statement)") }
    }

    private func transaction(
        _ thread: UInt64, _ began: UInt64, _ ended: UInt64, wrote: Bool = true, committed: Bool = true
    ) -> MeasuringTransaction {
        var one = MeasuringTransaction(thread: thread, began: began)
        one.ended = ended
        one.isCommitted = committed
        one.wrote = wrote
        one.statements = 5
        one.triggers = 2
        one.trace = 1
        return one
    }

    private func judged(
        _ seen: [MeasuringTransaction], madeOf count: Int = 1, isRefused: Bool = false, traceStood: Bool = true
    ) -> MeasuringWriteTimes.Writer {
        MeasuringWriteTimes.writer(
            seen: seen, onThread: 7, from: 100, to: 200, madeOf: count, isRefused: isRefused, traceStood: traceStood)
    }

    private func own(
        _ entered: UInt64, _ ended: UInt64, transactions: Int = 1, committed: Bool = true, othersBefore: Int = 0
    ) -> MeasuringWriteTimes.Writer {
        .told(.init(
            entered: entered, ended: ended, isCommitted: committed, transactions: transactions, statements: 5 * transactions,
            triggers: 2 * transactions, trace: UInt64(transactions), othersBefore: othersBefore))
    }

    @Test func whoseATransactionIs() {
        #expect(judged([transaction(7, 110, 120)]) == own(110, 120))
        // Another writer's before it is counted, one after it and one that only read are not.
        #expect(judged([transaction(8, 90, 105), transaction(7, 110, 120), transaction(8, 125, 130)])
            == own(110, 120, othersBefore: 1))
        #expect(judged([transaction(8, 90, 105, wrote: false), transaction(7, 110, 120)]) == own(110, 120))
        // What follows on the ask's own thread and writes nothing is the pages reading again.
        #expect(judged([transaction(7, 110, 120), transaction(7, 121, 125, wrote: false)]) == own(110, 120))
        // A save that changed nothing is still its own.
        #expect(judged([transaction(7, 110, 120, wrote: false)]) == own(110, 120))
        // On that thread and outside the runner's two lines it is somebody else's.
        #expect(judged([transaction(7, 90, 99)]) == .cannotTell)
        #expect(judged([transaction(7, 201, 210)]) == .cannotTell)

        // A making is one transaction for each block.
        let three = [transaction(7, 110, 120), transaction(7, 130, 140), transaction(7, 150, 160)]
        #expect(judged(three, madeOf: 3) == own(110, 160, transactions: 3))
        #expect(judged(Array(three.prefix(2)), madeOf: 3) == .cannotTell)
        #expect(judged(three, madeOf: 2) == .cannotTell)

        // A refusal ends with the one that was rolled back.
        #expect(judged([transaction(7, 110, 120, wrote: false, committed: false)], isRefused: true)
            == own(110, 120, committed: false))
        #expect(judged(
            [transaction(7, 110, 120), transaction(7, 130, 140, committed: false)], madeOf: 3, isRefused: true)
            == own(110, 140, transactions: 2, committed: false))
        #expect(judged([transaction(7, 110, 120)], isRefused: true) == .cannotTell)
        #expect(judged([transaction(7, 110, 120, committed: false)]) == .cannotTell)

        #expect(judged([]) == .cannotTell)
        #expect(judged([], traceStood: false) == .noTraceYet)
    }

    @Test func theFiveStampsInWords() {
        func times(_ writer: MeasuringWriteTimes.Writer, entered: UInt64? = 1_000_000) -> String {
            MeasuringWriteTimes(asked: 0, runnerEntered: entered, writer: writer, replied: 4_000_000).words
        }
        #expect(times(own(2_000_000, 3_000_000, othersBefore: 2))
            == "milliseconds after the asking: runner entered 1.00, entered 2.00, committed 3.00, replied 4.00"
            + " · between the two 5 statements and 2 pieces of triggers, the trace's own 0.00"
            + " · the writer first ended 2 other writes · an instrumented Debug build, signed out")
        #expect(times(.noTraceYet).contains("runner entered 1.00, entered and committed: no trace yet, replied 4.00"))
        #expect(times(.cannotTell, entered: nil)
            .contains("the runner never came to it, entered and committed: cannot tell, replied 4.00"))
    }

    @Test func whichBlocksAReadingTells() {
        let short = (1...16).map { "b\($0)" }, long = (1...3000).map { "b\($0)" }
        func places(
            _ concerned: [String], gone: [String] = [], of placed: [String], before: [String] = []
        ) -> (places: [Int], leftOut: Int) {
            MeasuringRowsReading.places(told: concerned, gone: gone, of: placed, before: before)
        }
        #expect(places([], of: short).places == Array(0..<16))
        #expect(places([], of: []).places.isEmpty)
        #expect(places([], of: long).places.isEmpty)
        #expect(places(["b100"], of: long).places == [98, 99, 100])
        #expect(places(["b1", "b3000"], of: long).places == [0, 1, 2998, 2999])
        #expect(places(["elsewhere"], of: long).places.isEmpty)

        // The last sixteen concerned, the latest kept.
        let many = places(long.enumerated().filter { $0.offset % 10 == 0 }.map(\.element), of: long)
        #expect(many.leftOut == 300 - 16)
        #expect(many.places.last == 2991 && many.places.first == 2839)

        // Where a block stood, the two that stand beside the gap.
        let without = long.filter { $0 != "b100" && $0 != "b101" }
        #expect(places([], gone: ["b100"], of: without, before: long).places == [98, 99])
        #expect(without[98] == "b99" && without[99] == "b102")
        #expect(places([], gone: ["b1"], of: Array(long.dropFirst()), before: long).places == [0])
        #expect(places([], gone: ["never placed"], of: long, before: long).places.isEmpty)
    }

    @Test func whatWasLeftInNoBlock() {
        #expect(MeasuringLeftover.none.words == "text in no block as the visit ended: none")
        #expect(MeasuringLeftover.stands(MeasuringText("Doggy")).words
            == "TEXT IN NO BLOCK AND IN NO SAVE as the visit ended: 5 characters, \"Doggy\"")
        #expect(MeasuringLeftover.notRead.words.hasSuffix("could not be read, the editor had gone"))
        #expect(MeasuringFinishing(marked: nil, tail: 0, holdsSomethingToMake: false).words
            == "what was typed is about to be landed · the open tail is empty · marked none")
        #expect(MeasuringFinishing(marked: NSRange(location: 3, length: 2), tail: 1, holdsSomethingToMake: false).words
            .hasSuffix("the open tail holds 1 character, nothing to make · marked (3,2)"))
    }

    /// When two runs with the recorder off let the one between them be compared.
    @Test func whichDifferenceIsAWidthAlone() {
        func reading(_ length: Int, trace: [String], states: String = "the same") -> EditorReading {
            var one = EditorReading()
            one.parts = [
                ("states", [states]),
                ("reports", ["first (5,1) change 1, characters", "final (5,\(length)) change 1, characters"]),
                ("trace", ["#1 GATE  at 5 len 0  repl 1 → armed"] + trace),
            ]
            return one
        }
        let narrow = ["#2 EDIT  at 5 len 1  Δ+1  after 1 gate", "  widened           0   (past the change)"]
        let wide = [
            "#2 EDIT  at 5 len 8  Δ+1  after 1 gate  ⚠ widened — changed at 5 len 1",
            "  widened           1   (past the change)",
        ]
        let first = reading(1, trace: narrow)
        #expect(reading(1, trace: narrow).difference(from: first) == .none)
        #expect(reading(8, trace: wide).difference(from: first)
            == .width("reports, line 2: final (5,8) change 1, characters, where the first run has final (5,1) change 1, characters"))
        // Anything beside the width is a difference, and so is a trace that differs where no report does.
        for other in [
            reading(8, trace: wide, states: "another"), reading(1, trace: wide), reading(8, trace: Array(wide.prefix(1))),
            reading(8, trace: [wide[0] + " · rescued", wide[1]]), reading(8, trace: [narrow[0] + "s", wide[1]]),
        ] {
            guard case .real = other.difference(from: first) else {
                Issue.record("taken for a width alone: \(other.parts)")
                continue
            }
        }
    }
}
