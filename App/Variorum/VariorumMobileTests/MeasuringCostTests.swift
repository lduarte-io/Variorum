//
//  MeasuringCostTests.swift
//  VariorumMobileTests
//
//  VM-297 — what recording costs on the 100,000-word note: a key, the calls a typed key
//  has beside it, a save and a reading of the rows
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.3's third check, P2 and D-12).
//
//  THE SHAPE IS `MobilePerfWalkTests`': its fixture (`PerfWorlds.big`), its windowless
//  editor, 24 keys one after another, each timed as one turn with the pool drained and the
//  layout forced inside the timed window. Its functions are private to that file, so what
//  is used of them is copied here. One thing differs, in every leg alike: the gate is
//  asked through the text view's own delegate, as the app's keyboard asks it. That suite
//  asks the editor itself, and the record's question would be left out of the number.
//
//  NO SPEED IS ASSERTED. Every number is from an instrumented Debug build, unoptimised, in
//  a test's host on a simulator, and stands for no speed of the released app's. What is
//  asserted is that each leg ran as it should; and it is said loudly, as a failure, where
//  recording costs a key more than the editor's own work does.
//
//  THE LIBRARY is a copy of the fixture's on the disk, with a pool as the app has one. It
//  has no key, and no live update of it runs: the app has both.
//

import Dependencies
import Foundation
import GRDB
import ObjectiveC
import QuartzCore
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The numbers

/// Said beside every number.
nonisolated private let here = "Debug, simulator, test host"
/// Said beside every number that touches the library.
nonisolated private let library = "a library on the disk, no key, no live updates"

nonisolated private func median(_ samples: [Double]) -> Double {
    guard !samples.isEmpty else { return 0 }
    let sorted = samples.sorted()
    return sorted[sorted.count / 2]
}

nonisolated private func percentile(_ samples: [Double], _ p: Double) -> Double {
    guard !samples.isEmpty else { return 0 }
    let sorted = samples.sorted()
    return sorted[min(sorted.count - 1, Int(Double(sorted.count) * p))]
}

nonisolated private func told(_ milliseconds: Double) -> String { String(format: "%.3f ms", milliseconds) }

/// The count, the median and the 95th percentile, always together.
nonisolated private func told(_ samples: [Double], _ what: String) -> String {
    "\(samples.count) \(what), median \(told(median(samples))), 95th percentile \(told(percentile(samples, 0.95)))"
}

nonisolated private func inMilliseconds(_ nanoseconds: UInt64) -> Double { Double(nanoseconds) / 1_000_000 }

/// One line of the run's output.
nonisolated private func say(_ cells: String...) { print("cost, " + cells.joined(separator: " · ")) }

/// The load of the machine under the simulator, over the last minute.
nonisolated private func load() -> String {
    var one = 0.0
    return getloadavg(&one, 1) == 1 ? String(format: "%.2f", one) : "not told"
}

@MainActor
private func timed(_ work: () -> Void) -> Double {
    let began = CACurrentMediaTime()
    work()
    return (CACurrentMediaTime() - began) * 1000
}

/// Every order of three things: each stands in each place twice, and within an order each follows each other one twice.
nonisolated private func everyOrder<Thing>(of three: [Thing]) -> [[Thing]] {
    [[0, 1, 2], [2, 1, 0], [1, 2, 0], [0, 2, 1], [2, 0, 1], [1, 0, 2]].map { order in order.map { three[$0] } }
}

/// What was timed in one leg, play by play.
nonisolated private struct Plays {
    let each: [[Double]]

    var all: [Double] { each.flatMap { $0 } }
    var medians: [Double] { each.map { median($0) } }
    /// How far the medians of two plays of this one leg lie apart at the most.
    var apart: Double { (medians.max() ?? 0) - (medians.min() ?? 0) }

    func words(_ what: String) -> String {
        "\(told(all, what)) in \(each.count) plays, whose medians run from \(told(medians.min() ?? 0)) "
            + "to \(told(medians.max() ?? 0))"
    }

    func over(_ other: Plays) -> Over {
        Over(adds: median(all) - median(other.all), apart: max(apart, other.apart))
    }
}

/// What one leg's median has over another's, beside how far two plays of ONE leg lie apart.
nonisolated private struct Over: Equatable {
    let adds: Double
    let apart: Double

    var saysNothing: Bool { abs(adds) < apart }

    var words: String {
        let moved = "\(adds < 0 ? "takes \(told(-adds)) off" : "adds \(told(adds)) to") the median"
        return saysNothing
            ? "\(moved): THIS SAYS NOTHING, two plays of one leg lie up to \(told(apart)) apart"
            : "\(moved); two plays of one leg lie up to \(told(apart)) apart"
    }
}

// MARK: - The long note

/// The timed suite's own long note, in a copy of its library on the disk.
@MainActor
private func withTheLongNote(
    _ body: @MainActor (_ database: AppDatabase, _ note: String) async throws -> Void
) async throws {
    let world = try PerfWorlds.big.get()
    let note = try #require(world.seed.megaPostID)
    let folder = FileManager.default.temporaryDirectory
        .appendingPathComponent("measuring-cost-\(UUID().uuidString)", isDirectory: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let url = folder.appendingPathComponent("library.sqlite")
    try world.db.backup(to: url)
    let database = try AppDatabase.onDisk(url: url, key: nil)
    MobileEditorStyle.voice = .terminal
    try await withDependencies {
        $0.database = database
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator { Date() }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 77))
    } operation: { @MainActor in
        try await body(database, note)
    }
}

/// `prepare` runs with the editor attached and nothing drawn yet, where a recorder already stands.
@MainActor
private func openSurface(
    _ session: AppSession, _ note: String, prepare: (MobileEditorTextView) -> Void = { _ in }
) async -> (model: MobileEditorViewModel, surface: MobileWriteSurfaceView, milliseconds: Double) {
    let began = CACurrentMediaTime()
    let model = MobileEditorViewModel(
        session: session, postID: note, sleep: { _ in throw CancellationError() })
    model.tailIdleSleep = { _ in throw CancellationError() }
    let surface = MobileWriteSurfaceView()
    surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
    model.attach(textView: surface.textView)
    prepare(surface.textView)
    await model.loadOnce()
    surface.layoutIfNeeded()
    surface.textView.textLayoutManager?.textViewportLayoutController.layoutViewport()
    return (model, surface, (CACurrentMediaTime() - began) * 1000)
}

/// One character before the block's end, so that keys typed on from there stay in the block.
@MainActor
private func interiorOffset(_ model: MobileEditorViewModel, blockIndex: Int) -> Int? {
    let entries = model.index.entries
    guard !entries.isEmpty else { return nil }
    let entry = entries[min(max(blockIndex, 0), entries.count - 1)]
    guard let range = model.rangeOfBlock(entry.blockID), range.length > 1 else { return nil }
    return range.location + range.length - 1
}

@MainActor
private func scrollToEnd(_ surface: MobileWriteSurfaceView) {
    let textView = surface.textView
    for _ in 0..<12 {
        let target = max(
            0, textView.contentSize.height + textView.adjustedContentInset.bottom - textView.bounds.height)
        if abs(textView.contentOffset.y - target) <= 1 { break }
        textView.setContentOffset(CGPoint(x: 0, y: target), animated: false)
        textView.textLayoutManager?.textViewportLayoutController.layoutViewport()
        surface.layoutIfNeeded()
    }
}

/// One key: the gate asked, and the storage written on a yes. It is no keyboard: UIKit's own work for a key is not in it,
/// and the editor is not told of a moved selection.
@MainActor
private func key(_ surface: MobileWriteSurfaceView, at location: Int, _ text: String) -> Bool {
    let textView = surface.textView
    let range = NSRange(location: location, length: 0)
    guard textView.delegate?.textView?(textView, shouldChangeTextIn: range, replacementText: text) == true
    else { return false }
    textView.textStorage.replaceCharacters(
        in: range, with: NSAttributedString(string: text, attributes: [.font: MobileEditorStyle.baseFont]))
    return true
}

nonisolated private let keysOfALeg = 24

@MainActor
private func typingSamples(_ surface: MobileWriteSurfaceView, at offset: Int) -> (samples: [Double], accepted: Int) {
    var samples: [Double] = []
    var accepted = 0
    for i in 0..<keysOfALeg {
        let began = CACurrentMediaTime()
        // One key is one turn of the run loop on a phone, and a turn drains its pool: that is part of what is timed.
        let isIn = autoreleasepool { () -> Bool in
            let answer = key(surface, at: offset + i, "x")
            surface.layoutIfNeeded()
            return answer
        }
        samples.append((CACurrentMediaTime() - began) * 1000)
        if isIn { accepted += 1 }
    }
    return (samples, accepted)
}

/// The editor is given up with nothing saved, so that the next play finds the note as this one did. Its text goes now: a
/// text stack can outlive its test in the runner's own pool.
@MainActor
private func letGo(_ surface: MobileWriteSurfaceView) {
    let storage = surface.textView.textStorage
    surface.textView.disarmCanary()
    surface.textView.delegate = nil
    storage.delegate = nil
    storage.setAttributedString(NSAttributedString())
}

// MARK: - The legs

nonisolated private enum Leg: String, CaseIterable, Sendable {
    /// Record off, as the app has it: nothing is put on the storage.
    case nothing = "no listener"
    /// The app never has this. The recorder alone puts a listener on, and with Record off there is no recorder: the test puts
    /// this one on, by the listening code's own door, and nobody takes what it hears.
    case listener = "the listener alone, no record"
    case record = "Record on"
}

nonisolated private enum Place: String, CaseIterable, Sendable {
    case top = "at the top, inside a block"
    case end = "at the end, inside a block"
    case tail = "at the end, in an open tail"
}

nonisolated private struct Play: Sendable {
    let leg: Leg
    var opening = 0.0
    var keys: [Place: [Double]] = [:]
    /// The identity audit by itself, over the page as that place's keys left it. It exists in a Debug build alone and is part
    /// of every key above.
    var audit: [Place: [Double]] = [:]
    /// The recorder's own count of its part of each key, from the lines it wrote.
    var own: [Place: [Double]] = [:]
}

/// What the record says it took of each key, by place; empty where the lines are not one whole change for each key.
nonisolated private func ownTimes(in lines: [String]) -> [Place: [Double]] {
    var times: [Double] = []
    var isWhole = true
    for line in lines {
        guard let found = line.firstMatch(of: #/^ *[0-9.]+ change \d+ .*, record ([0-9.]+)$/#), let own = Double(found.1)
        else { continue }
        times.append(own)
        for cell in [" · asked by question ", " · page matches · ", " · storage still ours · "] where !line.contains(cell) {
            isWhole = false
        }
    }
    // The keys at the top, those at the end, the Return that opens the tail, and the keys in it.
    guard isWhole, times.count == 3 * keysOfALeg + 1 else { return [:] }
    return [
        .top: Array(times[..<keysOfALeg]),
        .end: Array(times[keysOfALeg..<(2 * keysOfALeg)]),
        .tail: Array(times[(2 * keysOfALeg + 1)...]),
    ]
}

/// The note opened once in this leg, 24 keys typed in each of the three places, and the editor given up with nothing saved.
@MainActor
private func onePlay(_ leg: Leg, _ database: AppDatabase, _ note: String) async throws -> Play {
    let own = try MeasuringTestRecord(on: leg == .record)
    defer { own.discard() }
    // In the table in every leg, so that Record alone decides.
    own.record.seeds.add(.forATest, postID: note)
    return try await MeasuringRecord.$inATest.withValue(own.record) {
        var play = Play(leg: leg)
        // Of its own: a session keeps what was typed and not saved, and would give it to the next play.
        let session = AppSession(database: database)
        var ear: MeasuringEar?
        let (model, surface, opening) = await openSurface(session, note) { textView in
            guard leg == .listener else { return }
            let mine = MeasuringEar(page: textView.textStorage.mutableString)
            if MeasuringListening.listen(on: textView.textStorage, mine, attributes: true) { ear = mine }
        }
        play.opening = opening
        let storage = surface.textView.textStorage
        let listens = object_getClass(storage).map { MeasuringListening.isListening($0) } ?? false
        #expect(listens == (leg != .nothing), "with Record off the app puts no listener on")
        #expect((model.measuring != nil) == (leg == .record), "a recorder with Record on, and only then")

        // What the opening began is over before the first key, in every leg after the same wait.
        await own.record.writer.ordersHaveRun()
        #expect(own.record.writer.isWorn == (leg == .record))
        await model.measuring?.rows?.allAnswered()
        try await Task.sleep(for: .milliseconds(100))

        let blocks = model.index.entries.count
        for place in Place.allCases {
            let start: Int
            switch place {
            case .top:
                start = try #require(interiorOffset(model, blockIndex: 1))
            case .end:
                scrollToEnd(surface)
                start = try #require(interiorOffset(model, blockIndex: blocks - 2))
            case .tail:
                // By itself: text that begins with a line's end would go into the last block.
                let isIn = key(surface, at: storage.length, "\n")
                guard isIn, model.index.tailLength == 0 else {
                    Issue.record("the Return at the note's end opened no tail, so no key is timed there")
                    continue
                }
                scrollToEnd(surface)
                start = storage.length
            }
            let typed = typingSamples(surface, at: start)
            #expect(typed.accepted == keysOfALeg)
            play.keys[place] = typed.samples
            play.audit[place] = (0..<keysOfALeg).map { _ in timed { autoreleasepool { model.auditIdentityProjection() } } }
            // A frame, so that the tick the first of these keys asked for has come and gone.
            try await Task.sleep(for: .milliseconds(40))
            await model.measuring?.rows?.allAnswered()
        }
        #expect(model.index.tailLength == keysOfALeg && model.index.entries.count == blocks && !model.mintInFlight,
            "the last keys stand in the tail, and no block was made")
        #expect(model.desyncRecoveryCount == 0 && model.identityAuditFailures == 0 && !surface.textView.canaryFired)

        if let ear {
            #expect(MeasuringPage.difference(from: ear.page, to: storage.mutableString) == nil, "nothing passed the listener by")
            MeasuringListening.stopListening(on: storage)
        }
        if let recorder = model.measuring {
            recorder.end(why: "the play is over, and nothing of it is saved")
            model.measuring = nil
            let lines = own.lines
            #expect(lines.contains { $0.contains(" · missed 0 of ") }, "nothing passed the listener by")
            play.own = ownTimes(in: lines)
            #expect(play.own.count == Place.allCases.count, "one whole change for each key")
        }
        // The trace is off before another play's order, and before the library goes.
        await own.record.writer.ordersHaveRun()
        letGo(surface)
        return play
    }
}

// MARK: - The saves

nonisolated private enum Trace: String, CaseIterable, Sendable {
    case off = "no recorder and no trace"
    /// The app never has this either: it parts the trace's cost from the recorder's.
    case alone = "the trace alone, no recorder"
    case withRecord = "Record on, and the trace with it"
}

nonisolated private struct Saves: Sendable {
    let kind: Trace
    var milliseconds: [Double] = []
    /// The main thread's part of the reading at the opening; nil where nothing is read.
    var openingOnMain: Double?
    /// The same for the reading after each save.
    var settledOnMain: [Double] = []
    var lines: [String] = []
}

nonisolated private let savesOfAnOpening = 8

/// The note opened once, and one key typed and saved eight times over. The library keeps them.
@MainActor
private func someSaves(_ kind: Trace, _ database: AppDatabase, _ note: String) async throws -> Saves {
    let own = try MeasuringTestRecord(on: kind == .withRecord)
    defer { own.discard() }
    own.record.seeds.add(.forATest, postID: note)
    return try await MeasuringRecord.$inATest.withValue(own.record) {
        var saves = Saves(kind: kind)
        let session = AppSession(database: database)
        let (model, surface, _) = await openSurface(session, note)
        #expect((model.measuring != nil) == (kind == .withRecord))
        // With Record off this writer has no order but the test's.
        let writer = own.record.writer
        if kind == .alone { writer.visitOpened(on: database) { _ in } }
        await writer.ordersHaveRun()
        #expect(writer.isWorn == (kind != .off))
        let rows = model.measuring?.rows
        await rows?.allAnswered()
        saves.openingOnMain = rows.map { inMilliseconds($0.spent) }

        let start = try #require(interiorOffset(model, blockIndex: 1))
        for i in 0..<savesOfAnOpening {
            let isIn = key(surface, at: start + i, "x")
            #expect(isIn && model.autosave.isDirty)
            let before = rows?.spent ?? 0
            let began = CACurrentMediaTime()
            await model.autosave.flushNow()
            saves.milliseconds.append((CACurrentMediaTime() - began) * 1000)
            #expect(!model.autosave.isDirty, "it landed")
            await rows?.allAnswered()
            if let rows { saves.settledOnMain.append(inMilliseconds(rows.spent - before)) }
        }
        #expect(model.desyncRecoveryCount == 0 && model.identityAuditFailures == 0)

        if let recorder = model.measuring {
            recorder.end(why: "the saves are over")
            model.measuring = nil
            saves.lines = own.lines
        }
        if kind == .alone { writer.lastVisitEnded() }
        await writer.ordersHaveRun()
        #expect(!writer.isWorn)
        letGo(surface)
        return saves
    }
}

/// The number after a word or two of a line.
nonisolated private func number(after words: String, in line: String) -> Double? {
    guard let found = line.range(of: words + " ") else { return nil }
    return Double(line[found.upperBound...].prefix { $0.isNumber || $0 == "." })
}

/// The number after those words in each of the lines that has them.
nonisolated private func numbers(after words: String, in lines: [String]) -> [Double] {
    lines.compactMap { number(after: words, in: $0) }
}

/// One reading, as its line has it.
nonisolated private struct Reading: Sendable {
    let rows: Int
    /// From the asking to its answer on the main thread, whatever else the main thread had to do before it came to it.
    let answered: Double
}

nonisolated private func readings(_ moment: String, in lines: [String]) -> [Reading] {
    lines.filter { $0.contains(moment) }.compactMap { line in
        guard let found = line.firstMatch(of: #/ (\d+) rows fetched · answered ([0-9.]+) ms after the asking/#),
              let rows = Int(found.1), let answered = Double(found.2)
        else { return nil }
        return Reading(rows: rows, answered: answered)
    }
}

// MARK: - The calls by themselves

nonisolated private let asksOfARound = 100_000

/// The hook as the shared crystallizer has it: a host of no known kind is asked for its recorder, and has none.
@MainActor
private func askForARecorder(_ host: some TailCrystallizerHost) {
    for _ in 0..<asksOfARound { MeasuringRecorder.of(host)?.idleClockFired() }
}

@MainActor
private func theLoopAlone(_ host: some TailCrystallizerHost) {
    for _ in 0..<asksOfARound {}
}

// MARK: - The suite

@MainActor
@Suite("VM-297 — what recording costs on the 100,000-word note", .serialized)
struct MeasuringCostTests {
    @Test func aMedianThatMovesLessThanTwoPlaysOfOneLegSaysNothing() {
        let one = Plays(each: [[1, 2, 3], [2, 3, 4]])
        #expect(one.medians == [2, 3] && one.apart == 1)
        #expect(Plays(each: [[3, 4, 3], [3, 3, 3]]).over(one) == Over(adds: 0, apart: 1))
        #expect(Plays(each: [[3, 3, 3], [3, 3, 3]]).over(one).saysNothing)
        let far = Plays(each: [[6, 6, 6], [6, 7, 8]]).over(one)
        #expect(far.adds == 3 && !far.saysNothing)
        for order in everyOrder(of: Leg.allCases) { #expect(Set(order).count == 3) }
        for place in 0..<3 { #expect(Set(everyOrder(of: Leg.allCases).map { $0[place] }).count == 3) }
    }

    // MARK: A key

    private func tell(_ play: Play, _ name: String) {
        let leg = "\(name), \(play.leg.rawValue)"
        for place in Place.allCases {
            let keys = play.keys[place] ?? []
            let audit = "the identity audit by itself: \(told(play.audit[place] ?? [], "times"))"
            let own = play.own[place].map { "the record's own count of its part: \(told($0, "changes"))" } ?? "no record"
            say("\(leg), \(place.rawValue): \(told(keys, "keys"))", audit, own, here)
            let each = keys.map { String(format: "%.2f", $0) }.joined(separator: " ")
            say("\(leg), \(place.rawValue), each key: \(each)")
        }
        say("\(leg): opened in \(told(play.opening)), 1 sample", here, library)
    }

    /// Three legs in every order of the three, so eighteen plays, six of each leg. One more goes before them and is told and
    /// not counted: the first in the process, before any recorder.
    @Test func whatAKeyCostsInTheThreeLegs() async throws {
        try await withTheLongNote { database, note in
            say("the load is \(load()) as the keys begin", "edit trace armed: \(MobileEditTrace.isArmed)")
            tell(try await onePlay(.nothing, database, note), "play 0, NOT COUNTED")
            var plays: [Play] = []
            for leg in everyOrder(of: Leg.allCases).joined() {
                let play = try await onePlay(leg, database, note)
                plays.append(play)
                tell(play, "play \(plays.count)")
            }
            say("the load is \(load()) as the keys end")

            func keys(_ leg: Leg, _ place: Place) -> Plays {
                Plays(each: plays.filter { $0.leg == leg }.compactMap { $0.keys[place] })
            }
            for place in Place.allCases {
                let at = place.rawValue
                for leg in Leg.allCases {
                    let its = keys(leg, place)
                    #expect(its.each.count == 6 && its.all.count == 6 * keysOfALeg)
                    say("ALL PLAYS, \(leg.rawValue), \(at): \(its.words("keys"))", here)
                }
                let audits = plays.compactMap { $0.audit[place] }.flatMap { $0 }
                say("ALL PLAYS, every leg, \(at), the identity audit by itself: \(told(audits, "times"))", here)
                let own = plays.compactMap { $0.own[place] }.flatMap { $0 }
                say("ALL PLAYS, Record on, \(at), the record's own count of its part: \(told(own, "changes"))", here)

                let nothing = keys(.nothing, place)
                let listening = keys(.listener, place).over(nothing)
                let recording = keys(.record, place).over(nothing)
                say("ALL PLAYS, \(at): the listener alone, against no listener, \(listening.words)", here)
                say("ALL PLAYS, \(at): Record on, against no listener, \(recording.words)", here)
                // The audit is a Debug build's witness and not the editor's work, so it is taken away here.
                let editors = median(nothing.all) - median(audits)
                say("ALL PLAYS, \(at): the editor's own work is \(told(editors)) a key, the median with no listener less the audit's",
                    here)
                if recording.adds > editors {
                    let costs = "recording adds \(told(recording.adds)) to a key, more than the editor's own \(told(editors))"
                    Issue.record("STOP AND REPORT: \(at), \(costs)")
                }
            }
            for leg in Leg.allCases {
                let openings = Plays(each: plays.filter { $0.leg == leg }.map { [$0.opening] })
                say("ALL PLAYS, \(leg.rawValue): \(openings.words("openings"))", here, library)
            }
        }
    }

    // MARK: The calls that no key of the legs makes

    /// The ask for a recorder where there is none, many times over; then, with Record on, what a typed key has in the app
    /// beside what the legs type: the two notices of a selection, and a display link of its own with its tick. In the legs 24
    /// keys go by in one turn of the run loop and share one link, and its tick comes after them.
    @Test func theCallsThatNoKeyOfTheLegsMakes() async throws {
        try await withTheLongNote { database, note in
            say("the load is \(load()) as the calls begin")
            let (bare, page, _) = await openSurface(AppSession(database: database), note)
            #expect(bare.measuring == nil)
            var asks: [Double] = [], loops: [Double] = []
            for _ in 0..<5 {
                asks.append(timed { askForARecorder(bare) })
                loops.append(timed { theLoopAlone(bare) })
            }
            func each(_ rounds: [Double]) -> String {
                rounds.map { String(format: "%.0f", $0 * 1_000_000 / Double(asksOfARound)) }.joined(separator: " ")
            }
            say("no recorder: asking the crystallizer's host for one, nanoseconds each, 5 rounds of \(asksOfARound): \(each(asks))",
                "the loop alone: \(each(loops))", "a key in the open tail asks once", here)
            letGo(page)

            let own = try MeasuringTestRecord()
            defer { own.discard() }
            own.record.seeds.add(.forATest, postID: note)
            try await MeasuringRecord.$inATest.withValue(own.record) {
                let (model, surface, _) = await openSurface(AppSession(database: database), note)
                let recorder = try #require(model.measuring)
                await own.record.writer.ordersHaveRun()
                await recorder.rows?.allAnswered()
                let start = try #require(interiorOffset(model, blockIndex: 1))
                var notices: [Double] = [], links: [Double] = [], ticks: [Double] = []
                for i in 0..<keysOfALeg {
                    let isIn = key(surface, at: start + i, "x")
                    #expect(isIn)
                    surface.layoutIfNeeded()
                    surface.textView.selectedRange = NSRange(location: start + i + 1, length: 0)
                    notices.append(timed {
                        recorder.selectionTold("the selection changed")
                        recorder.selectionTold("the text changed")
                    })
                    links.append(timed { MeasuringFrameTick(for: recorder).cancel() })
                    // The key's own frame, answered here and not by the run loop, which has no turn between these keys.
                    ticks.append(timed { recorder.frameHandedOver() })
                }
                recorder.end(why: "the calls are over, and nothing is saved")
                model.measuring = nil
                await own.record.writer.ordersHaveRun()
                let place = "Record on, \(Place.top.rawValue)"
                say("\(place), a key's two notices of a selection together: \(told(notices, "times"))", here)
                say("\(place), a display link made and given up: \(told(links, "times"))", here)
                say("\(place), its tick answered: \(told(ticks, "times"))", here)
                let frames = own.lines.filter { $0.contains(" frame ") && $0.contains("after change ") }
                #expect(frames.count == keysOfALeg && frames.allSatisfy { !$0.contains("NOT YET") }, "each tick was a key's")
                letGo(surface)
            }
            say("the load is \(load()) as the calls end")
        }
    }

    // MARK: The library

    private func tell(_ saves: Saves, _ name: String) {
        let kind = "\(name), \(saves.kind.rawValue)"
        say("\(kind): \(told(saves.milliseconds, "saves")), from the asking to its answer on the main thread", here, library)
        let each = saves.milliseconds.map { String(format: "%.2f", $0) }.joined(separator: " ")
        say("\(kind), each save: \(each)")
        guard saves.kind == .withRecord else { return }

        let landed = saves.lines.filter { $0.contains(" landed · take ") }
        func middle(_ words: String) -> String { String(format: "%.2f", median(numbers(after: words, in: landed))) }
        let stamps = [
            "runner entered \(middle("runner entered"))", "entered \(middle(", entered"))",
            "committed \(middle("committed"))", "replied \(middle("replied"))",
        ].joined(separator: ", ")
        say("\(name), the writer's stamps, medians of \(landed.count) saves, milliseconds after the asking: \(stamps)",
            "statements \(middle("between the two"))", "the trace's own \(middle("the trace's own"))", here, library)

        for reading in readings("as the note opened", in: saves.lines) {
            let main = told(saves.openingOnMain ?? 0)
            say("\(name), the reading at the opening: \(reading.rows) rows, answered \(told(reading.answered)) after the asking",
                "the main thread's part \(main)", "1 sample", here, library)
        }
        let settled = readings("with every save landed", in: saves.lines)
        say("\(name), the reading after a save: \(settled.first?.rows ?? 0) rows",
            "after the asking: \(told(settled.map(\.answered), "readings"))",
            "the main thread's part: \(told(saves.settledOnMain, "readings"))", here, library)
    }

    /// Eighteen openings, six of each kind, eight saves in each; one opening goes before them and is told and not counted.
    @Test func whatASaveAndAReadingCost() async throws {
        try await withTheLongNote { database, note in
            say("the load is \(load()) as the saves begin")
            tell(try await someSaves(.off, database, note), "opening 0, NOT COUNTED")
            var openings: [Saves] = []
            for kind in everyOrder(of: Trace.allCases).joined() {
                let saves = try await someSaves(kind, database, note)
                openings.append(saves)
                tell(saves, "opening \(openings.count)")
                #expect(saves.milliseconds.count == savesOfAnOpening)
                guard kind == .withRecord else { continue }
                let landed = saves.lines.filter { $0.contains(" landed · take ") }
                #expect(landed.count == savesOfAnOpening, "every save was followed")
                #expect(numbers(after: "committed", in: landed).count == savesOfAnOpening, "with the writer's stamps")
                #expect(readings("as the note opened", in: saves.lines).count == 1)
                #expect(readings("with every save landed", in: saves.lines).count == savesOfAnOpening)
                #expect(!saves.lines.contains { $0.contains("NOT READ") })
            }

            func its(_ kind: Trace) -> Plays { Plays(each: openings.filter { $0.kind == kind }.map(\.milliseconds)) }
            for kind in Trace.allCases { say("ALL OPENINGS, \(kind.rawValue): \(its(kind).words("saves"))", here, library) }
            let tracing = its(.alone).over(its(.off))
            let recording = its(.withRecord).over(its(.off))
            say("ALL OPENINGS, a save: the trace alone, against none, \(tracing.words)", here, library)
            say("ALL OPENINGS, a save: Record on, against no recorder and no trace, \(recording.words)", here, library)
            let written = openings.flatMap(\.lines)
            for (name, moment, main) in [
                ("the reading at the opening", "as the note opened", openings.compactMap(\.openingOnMain)),
                ("the reading after a save", "with every save landed", openings.flatMap(\.settledOnMain)),
            ] {
                let answered = readings(moment, in: written).map(\.answered)
                say("ALL OPENINGS, \(name), after the asking: \(told(answered, "readings"))",
                    "the main thread's part: \(told(main, "readings"))", here, library)
            }

            // The reading itself, on the reader's own thread, with nothing waited for and nothing on the main thread.
            let touched = try await database.read { db -> [String] in
                try String.fetchAll(db, sql: """
                    SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL
                    ORDER BY position, id LIMIT 1 OFFSET 1
                    """, arguments: [note])
            }
            #expect(touched.count == 1)
            let bare = try await database.read { db -> [Reading] in
                var before = MeasuringRowsReading.Before()
                var each: [Reading] = []
                for _ in 0...savesOfAnOpening {
                    let began = MeasuringClock.now()
                    let one = try MeasuringRowsReading.read(db, note: note, touched: touched, before: &before)
                    each.append(Reading(rows: one.rows, answered: Double(MeasuringClock.now() - began) / 1_000_000))
                }
                return each
            }
            let later = Array(bare.dropFirst())
            say("the reading by itself, on a reader: the first, with nothing to hold it against, \(told(bare[0].answered))",
                "\(bare[0].rows) rows", "1 sample", here, library)
            say("the reading by itself, on a reader, held against the one before: \(told(later.map(\.answered), "readings"))",
                "\(later[0].rows) rows", here, library)
            say("the load is \(load()) as the saves end")
        }
    }
}
