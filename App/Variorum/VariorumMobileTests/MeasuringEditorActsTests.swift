//
//  MeasuringEditorActsTests.swift
//  VariorumMobileTests
//
//  VM-297 — what the record says the EDITOR did: its idle clock and the blocks made of
//  the tail, the block index beside the slots, Takes' three answers, an edit over a
//  block's edge, and the first correct frame after each
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, session B1d).
//
//  ONE SCRIPT serves the hosted tests that need it. The editor's idle clock is in the test's
//  hand, and no live update of the library runs, so a made block stays in the index
//  and out of the slots until the test asks for a reading: the window in which Takes
//  answers nothing is held open for as long as the script needs it.
//

import Foundation
import GRDB
import Synchronization
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The script

/// The editor's idle clock, by the crystallizer's own injected sleep: each sleep waits for one firing.
nonisolated final class IdleClock: Sendable {
    private struct State {
        var firings = 0
        var timesSet = 0
        var isStopped = false
    }
    private let state = Mutex(State())

    var timesSet: Int { state.withLock { $0.timesSet } }

    func fire() { state.withLock { $0.firings += 1 } }

    /// Every sleep under way ends as a cancelled one does, and so does any begun later.
    func stop() { state.withLock { $0.isStopped = true } }

    /// A sleep whose task was cancelled ends by throwing, as the real one does, and takes no firing.
    func sleep() async throws {
        state.withLock { $0.timesSet += 1 }
        while true {
            try Task.checkCancellation()
            if state.withLock({ $0.isStopped }) { throw CancellationError() }
            let ranOut = state.withLock { state -> Bool in
                guard state.firings > 0 else { return false }
                state.firings -= 1
                return true
            }
            if ranOut { return }
            try await Task.sleep(for: .milliseconds(2))
        }
    }
}

/// Everything the editor was told and did in one run, as lines, by what they are about.
struct EditorReading: Sendable {
    var parts: [(name: String, lines: [String])] = []

    func firstDifference(from other: EditorReading) -> String? {
        for (mine, theirs) in zip(parts, other.parts) where mine.lines != theirs.lines {
            for i in 0..<max(mine.lines.count, theirs.lines.count) {
                let here = i < mine.lines.count ? mine.lines[i] : "nothing"
                let there = i < theirs.lines.count ? theirs.lines[i] : "nothing"
                if here != there { return "\(mine.name), line \(i + 1): \(here), where the first run has \(there)" }
            }
        }
        return nil
    }
}

/// Stands between the storage and the editor's own observer: notes each report and passes it on unchanged.
@MainActor
final class ReportFollower: NSObject, NSTextStorageDelegate {
    private let inner: MobileStorageObserver
    private(set) var reports: [String] = []

    init?(_ storage: NSTextStorage) {
        guard let inner = storage.delegate as? MobileStorageObserver else { return nil }
        self.inner = inner
        super.init()
        storage.delegate = self
    }

    private func note(_ which: String, _ mask: NSTextStorage.EditActions, _ range: NSRange, _ delta: Int) {
        let what = mask.contains(.editedCharacters) ? "characters" : "attributes alone"
        reports.append("\(which) (\(range.location),\(range.length)) change \(delta), \(what)")
    }

    nonisolated func textStorage(
        _ textStorage: NSTextStorage, willProcessEditing editedMask: NSTextStorage.EditActions,
        range editedRange: NSRange, changeInLength delta: Int
    ) {
        let inner = MainActor.assumeIsolated {
            note("first", editedMask, editedRange, delta)
            return self.inner
        }
        inner.textStorage(textStorage, willProcessEditing: editedMask, range: editedRange, changeInLength: delta)
    }

    nonisolated func textStorage(
        _ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorage.EditActions,
        range editedRange: NSRange, changeInLength delta: Int
    ) {
        let inner = MainActor.assumeIsolated {
            note("final", editedMask, editedRange, delta)
            return self.inner
        }
        inner.textStorage(textStorage, didProcessEditing: editedMask, range: editedRange, changeInLength: delta)
    }
}

/// One opening of the note, in the posture a phone types in.
@MainActor
final class Opening {
    let model: MobileEditorViewModel
    let surface: MobileWriteSurfaceView
    let clock: IdleClock
    private let window: UIWindow
    /// The index, the slots, the page and what is said, after each act.
    private(set) var states: [String] = []

    var textView: MobileEditorTextView { surface.textView }
    var page: String { textView.textStorage.string }

    /// Whose the editor's two clocks are, the one before a save and the one over the open tail.
    enum Clocks {
        /// The tail's is the test's; a save waits for a flush.
        case noPause
        /// Both are the test's.
        case pause(IdleClock)
        /// Half a second and two seconds, as in the app.
        case real
    }

    init(_ session: AppSession, postID: String, clocks: Clocks = .noPause) async throws {
        let clock = IdleClock()
        let model: MobileEditorViewModel
        switch clocks {
        case .noPause:
            model = MobileEditorViewModel(session: session, postID: postID, sleep: { _ in throw CancellationError() })
        case .pause(let pause):
            model = MobileEditorViewModel(session: session, postID: postID, sleep: { _ in try await pause.sleep() })
        case .real:
            model = MobileEditorViewModel(session: session, postID: postID)
        }
        if case .real = clocks {} else { model.tailIdleSleep = { _ in try await clock.sleep() } }
        let surface = MobileWriteSurfaceView()
        surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
        self.clock = clock
        self.model = model
        self.surface = surface
        model.attach(textView: surface.textView)
        await model.loadOnce()
        window = try measuringHost(surface)
        // UIKit's own work as the view takes the keyboard is over before the first edit: the width of a report can depend
        // on it (TEXTKIT2_NOTES section 3, the VM-78 finding).
        try await Task.sleep(for: .milliseconds(400))
    }

    func caret(_ location: Int) { textView.selectedRange = NSRange(location: location, length: 0) }

    /// One act, and long enough after it for a frame.
    @discardableResult
    func act(_ name: String, _ act: () -> Bool) async throws -> Bool {
        let answer = act()
        note("\(name), \(answer ? "yes" : "no")")
        try await Task.sleep(for: .milliseconds(40))
        return answer
    }

    func note(_ name: String) {
        let blocks = model.index.entries.map { entry in
            "\(entry.blockID.suffix(4)) take \(entry.variantID?.suffix(4) ?? "none") \(entry.length)"
        }
        let tail = model.index.tailLength.map(String.init) ?? "none"
        let slots = model.slots.map { String($0.blockID.suffix(4)) }
        let sheet = model.takesBrowser.openBlockID.map { String($0.suffix(4)) } ?? "closed"
        var cells = [name]
        cells.append("index " + blocks.joined(separator: ", "))
        cells.append("tail " + tail)
        cells.append("slots " + slots.joined(separator: " "))
        cells.append("page " + page.debugDescription)
        cells.append("caret \(textView.selectedRange)")
        cells.append("says " + (model.statusMessage ?? "nothing"))
        cells.append("sheet " + sheet)
        states.append(cells.joined(separator: " | "))
    }

    /// `session`: with it, what the screen does after the editor's own leaving is done too, in the screen's order: the quiet
    /// savepoint, the hold on the coordinator given back, and the record told.
    func leave(asTheScreenDoes session: AppSession? = nil) async {
        let shown = model.arrivalCount
        await model.teardown()
        if let session {
            await session.savepointOnLeaving(model.postID)
            model.releaseAutosaveHold(ifNotShownSince: shown)
            MeasuringRecord.leavingIsDone(of: model)
        }
        clock.stop()
        note("left")
        _ = textView.resignFirstResponder()
        window.isHidden = true
        window.rootViewController = nil
    }

    /// The script. Every wait is on the editor's own state, so it runs the same whether anything records it or not.
    func play() async throws {
        let textView = surface.textView
        let storage = textView.textStorage
        let model = self.model
        caret(5)
        try await act("a letter") { measuringKey(textView, "x") }
        try await act("a Backspace") { measuringBackspace(textView) }

        // The open tail: no block stands under the caret.
        caret(storage.length)
        try await act("a Return at the note's end") { measuringKey(textView, "\n") }
        try await act("Takes in the open tail") {
            model.openTakesBrowserAtCaret()
            return model.takesBrowser.isOpen
        }
        for letter in ["D", "o", "g"] { try await act("a letter in the tail") { measuringKey(textView, letter) } }

        // The clock runs out over marked text, and is set again.
        try await act("marked text in the tail") {
            textView.setMarkedText("gy", selectedRange: NSRange(location: 2, length: 0))
            return true
        }
        let timesSet = clock.timesSet
        clock.fire()
        await settleEditor(until: { self.clock.timesSet > timesSet })
        try #require(clock.timesSet > timesSet, "the clock ran out and was set again")
        #expect(model.index.entries.count == 2 && !model.mintInFlight, "no block is made under marked text")
        note("the clock ran out over marked text")
        try await act("the marked text settled") { textView.unmarkText(); return true }

        // It runs out again: a block is made, and it is in the index and not in the slots.
        clock.fire()
        await settleEditor(until: { model.index.entries.count == 3 && !model.mintInFlight })
        try #require(model.index.entries.count == 3 && model.slots.count == 2, "the made block has no slot yet")
        #expect(page == "Alpha beta.\nSecond block prose.\nDoggy")
        note("the block is made")
        try await Task.sleep(for: .milliseconds(40))
        caret(storage.length)
        let silent = try await act("Takes on the made block, before it has a slot") {
            model.openTakesBrowserAtCaret()
            return model.takesBrowser.isOpen
        }
        #expect(!silent, "the door returns without a word")

        await model.refreshTakesFromStore()
        note("the library was read")
        try #require(model.slots.count == 3)
        let opened = try await act("Takes on the made block, with its slot") {
            model.openTakesBrowserAtCaret()
            return model.takesBrowser.isOpen
        }
        #expect(opened)
        await model.takesBrowser.close()
        _ = textView.becomeFirstResponder()
        try await Task.sleep(for: .milliseconds(400))
        note("the sheet was closed")

        // Over a block's edge: refused with a sentence, and refused with an act of the library's in its place.
        caret(("Alpha beta.\n" as NSString).length)
        let joined = try await act("a Backspace over a block's edge") { measuringBackspace(textView) }
        #expect(!joined)
        #expect(model.index.entries.count == 3 && model.statusMessage != nil, "refused, with a sentence")
        textView.selectedRange = NSRange(location: 3, length: 12)
        let typedOver = try await act("a letter over a selection across blocks") { measuringKey(textView, "Z") }
        #expect(!typedOver)
        await model.pendingGestureTask?.value
        await settleEditor(until: { self.page == "AlpZond block prose.\nDoggy" })
        try #require(page == "AlpZond block prose.\nDoggy", "the library made the edit")
        note("the library made the edit")
        try await Task.sleep(for: .milliseconds(40))

        caret(storage.length)
        try await act("a letter in the made block") { measuringKey(textView, "k") }
        try await Task.sleep(for: .milliseconds(100))
    }
}

/// Opens a made-up note, plays the script and leaves it; with `reopened`, opens it once more, types one letter and leaves.
/// With `own`, all of it is on that record, and the note is in its table if `seeded`, with `cue` as what it waits for and
/// `probe` as the one it was made for.
@MainActor
func played(
    _ own: MeasuringTestRecord? = nil, seeded: Bool = true, reopened: Bool = false, cue: MeasuringCue? = nil,
    probe: MeasuringProbe? = nil
) async throws -> EditorReading {
    guard let own else { return try await playedOnce(nil, seeded: seeded, reopened: reopened, cue: cue, probe: probe) }
    return try await MeasuringRecord.$inATest.withValue(own.record) {
        try await playedOnce(own, seeded: seeded, reopened: reopened, cue: cue, probe: probe)
    }
}

@MainActor
private func playedOnce(
    _ own: MeasuringTestRecord?, seeded: Bool, reopened: Bool, cue: MeasuringCue?, probe: MeasuringProbe?
) async throws -> EditorReading {
    try await MobileEditTrace.$testRecorder.withValue(MobileEditTrace.Recorder(armed: true)) {
        try await withEditorWorld { session, db in
            // The sentence of the first ask still stands at the second, however slow the machine.
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: ["Alpha beta.", "Second block prose."])
            var note = MeasuringSeededNote.forATest
            note.cue = cue
            note.probe = probe?.rawValue
            if seeded { own?.record.seeds.add(note, postID: postID) }

            let opening = try await Opening(session, postID: postID)
            #expect((opening.model.measuring != nil) == (own != nil && seeded))
            let follower = try #require(ReportFollower(opening.textView.textStorage))
            MobileEditTrace.clear()
            try await opening.play()
            await opening.leave()
            var states = opening.states
            let counters = [
                "desync recoveries \(opening.model.desyncRecoveryCount)", "audit failures \(opening.model.identityAuditFailures)",
                "full renders \(opening.model.fullRenderCount)", "face resets \(opening.model.typedFaceResets)",
                "chrome passes \(opening.model.projectionChromePasses)", "canary \(opening.textView.canaryFired)",
            ]
            if reopened {
                let again = try await Opening(session, postID: postID)
                again.caret(0)
                try await again.act("a letter after reopening") { measuringKey(again.textView, "A") }
                await again.leave()
                states += again.states
            }

            let texts = try await storedBlockTexts(db, postID: postID)
            let saves = try await savedRows(db)
            let trace = MobileEditTrace.events.map(MobileEditTrace.line(for:))
                + MobileEditTrace.headline().split(separator: "\n").map(String.init)
            var reading = EditorReading()
            reading.parts = [
                ("states", states),
                ("reports", follower.reports),
                ("trace", trace),
                ("counters", counters),
                ("stored texts", texts.map(\.debugDescription)),
                ("saves", saves),
            ]
            return reading
        }
    }
}

/// Every take with the moment of its last save, and every commit. The world's calendar goes on by one second each time
/// it is asked, so one save more, or two in another order, shows here.
@MainActor
func savedRows(_ db: AppDatabase) async throws -> [String] {
    try await db.read { db in
        let takes = try String.fetchAll(db, sql: """
            SELECT id || ' ' || status || ' ' || updated_at || ' ' || COALESCE(deleted_at, 'live') || ' ' || working_text
            FROM variant ORDER BY id
            """)
        let commits = try String.fetchAll(db, sql: """
            SELECT 'commit ' || variant_id || ' ' || kind || ' ' || created_at || ' ' || text
            FROM commit_point ORDER BY created_at, id
            """)
        return takes + commits
    }
}

// MARK: - The hosted tests

@MainActor
@Suite("VM-297 — the editor's own acts, written and read back", .serialized)
struct MeasuringEditorActsTests {
    /// With the recorder on, the block index, the slots, the page, the sentences, the saves, the stored texts, the
    /// storage's reports and the edit trace are what they are with it off (`MeasuringComparison.swift`). The note waits for
    /// the idle clock, so the mark's cue is part of what is compared: the clock runs out twice in the script.
    @Test func theRecorderOnAndOffGiveTheSameEditor() async throws {
        try await expectTheRecorderChangesNothing("acts") {
            try await played()
        } on: { turn in
            let own = try MeasuringTestRecord()
            defer { own.discard() }
            let reading = try await played(own, cue: .idleClock)
            let written = own.lines
            #expect(written.filter { $0.contains("\"Now\" · the editor's idle clock ran out") }.count == 1, "turn \(turn)")
            #expect(written.contains { $0.contains("THE CLOCK FIRED") }, "turn \(turn): the recorder was there")
            #expect(written.contains { $0.contains(" · missed 0 of ") }, "turn \(turn): nothing passed the listener by")
            return reading
        }
    }

    /// A note the build did not seed, with Record on: the crystallizer's hooks, the takes door and the frame write nothing,
    /// and no display link is made.
    @Test func inANoteOutsideTheTableNothingIsWrittenAndNoLinkIsMade() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        let before = MeasuringFrameTick.made
        let reading = try await played(own, seeded: false)
        #expect(reading.parts.first?.lines.isEmpty == false, "the script was played")
        #expect(own.lines.isEmpty)
        #expect(MeasuringFrameTick.made == before)
    }

    /// The lines of one kind, by the word after the time.
    private func named(_ name: String, in lines: [String]) -> [String] {
        lines.filter { line in
            let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
            return cells.count == 3 && Double(cells[0]) != nil && cells[1] == name
        }
    }

    private func moment(of line: String) -> Double? { line.split(separator: " ").first.flatMap { Double($0) } }

    /// One visit with its reopening, on the disk, read back: every kind of line the editor's side has. A copy of the file is
    /// kept in the host's Documents folder before anything is asked of it.
    @Test func aVisitOfTheEditorsOwnActsReadsBackLineForLine() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        _ = try await played(own, reopened: true)
        let all = own.lines
        let kept = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("measuring-visit-\(Int(Date().timeIntervalSince1970)).txt")
        try FileManager.default.copyItem(at: own.record.file.url, to: kept)
        for line in all { print("visit: \(line)") }

        // The header, and the opening line.
        #expect(all.first?.hasPrefix("RECORD format 8 · instrument 5 · written ") == true)
        #expect(all.contains { $0.contains("the lines stand in the order things ended and carry the time they began") })
        #expect(all.contains { $0.contains("one display-link tick: a frame handed over, never the glass") })
        #expect(named("open", in: all).count == 2, "the visit and its reopening")
        #expect(named("open", in: all).allSatisfy { $0.contains(" · input language ") })

        let end = try #require(all.firstIndex { $0.hasPrefix("== end of visit 1 ") })
        let written = Array(all[..<end])

        // The idle clock: set at each key in the tail, run out over marked text and put back, run out again.
        let idle = named("idle", in: written)
        #expect(idle.contains { $0.contains("the clock is set: 2000 ms, for a tail of 3") })
        let fired = idle.filter { $0.contains("THE CLOCK FIRED") }
        #expect(fired.count == 2)
        #expect(fired.first?.contains("marked (35,2)") == true)
        #expect(fired.last?.hasSuffix("marked none") == true)
        let putBack = try #require(idle.firstIndex { $0.contains("put back: marked text stands") })
        #expect(idle[putBack - 1] == fired.first)
        #expect(idle[putBack + 1].contains("the clock is set"))

        // The block: sent, made, in the index with no slot, asked for in vain, in the slots, opened. In that order.
        let steps: [(String, String)] = [
            ("idle", "marked none"), ("making", "sent, 1 paragraph, the whole tail"), ("made", "the library has made "),
            ("map", "NO SLOT YET: "), ("takes", "HAS NO SLOT YET"), ("projection", "nothing to change on the page"),
            ("map", "slots: the same"), ("takes", "THE SHEET OPENED"),
        ]
        var from = 0
        var times: [Double] = []
        for (name, words) in steps {
            let place = written.indices.first { at in
                at >= from && written[at].contains(words) && !named(name, in: [written[at]]).isEmpty
            }
            let at = try #require(place, "\(name): \(words)")
            times.append(try #require(moment(of: written[at])))
            from = at + 1
        }
        #expect(times == times.sorted(), "\(times)")
        #expect(named("making", in: written).first?.contains("\"Doggy\"") == true)

        // Takes' three answers, each with the status line's item.
        let takes = named("takes", in: written)
        #expect(takes.count == 3)
        #expect(takes.first?.contains("asked at 32 · no block there · no sheet") == true)
        #expect(takes.first?.contains("A NEW ITEM: \"Tap into a block first") == true)
        #expect(takes.dropFirst().first?.contains("no sheet, and not a word") == true)
        #expect(takes.dropFirst().first?.contains("THE SAME ITEM STILL STANDS: \"Tap into a block first") == true)
        #expect(takes.last?.contains("(chosen)") == true, "the opened sheet's card, by id")

        // The index at the end of a change, and of a refused one nothing.
        #expect(named("map", in: written).contains { $0.contains("tail 3") && $0.contains("after change ") })

        // Over a block's edge: a sentence for the one, the library's act for the other.
        let routes = named("route", in: written)
        #expect(routes.count == 2)
        #expect(routes.first?.contains("refused, and the sentence says why") == true)
        #expect(routes.last?.contains("an edit across blocks goes to the library: it edits ") == true)
        #expect(named("said", in: written).filter { $0.contains("a refusal: \"") }.count == 2)
        let flight = named("flight", in: written)
        #expect(flight.first?.contains("a structural act begins") == true)
        #expect(flight.last?.contains("the page holds the library's version") == true)
        #expect(named("projection", in: written).contains { $0.contains("the page is drawn for the first time") })

        // The frames.
        let frames = named("frame", in: written)
        for line in frames { print("frame: \(line)") }
        #expect(frames.first?.contains("the page is drawn for the first time") == true)
        #expect(frames.contains { $0.contains("after change") && $0.contains("the page reads as the change was to leave it") })
        #expect(frames.contains { $0.contains("the making of ") })
        #expect(frames.contains { $0.contains("the act of question ") && $0.contains("not compared") })
        #expect(!frames.contains { $0.contains("NOT YET") })
    }
}

// MARK: - The pure rules

@Suite("VM-297 — which blocks are told, and which text is correct: the rules")
struct MeasuringEditorRulesTests {
    struct Told: Sendable, CustomTestStringConvertible {
        let name: String
        let count: Int
        let touched: Range<Int>?
        var isWhole = false
        let places: [Int]
        var testDescription: String { name }
    }

    static let told: [Told] = [
        Told(name: "a short note, whole", count: 3, touched: 1..<2, isWhole: true, places: [0, 1, 2]),
        Told(name: "a short note, nothing touched", count: 3, touched: nil, isWhole: true, places: [0, 1, 2]),
        Told(name: "one block in the middle, with its neighbours", count: 3000, touched: 5..<6, places: [4, 5, 6]),
        Told(name: "the first block", count: 3000, touched: 0..<1, places: [0, 1]),
        Told(name: "the last block", count: 3000, touched: 2999..<3000, places: [2998, 2999]),
        Told(name: "nothing touched: the counts alone", count: 3000, touched: nil, places: []),
        Told(name: "a run that fits", count: 3000, touched: 100..<106, places: Array(99..<107)),
        Told(name: "a long run, by its two ends", count: 3000, touched: 100..<600,
             places: [99, 100, 101, 102, 597, 598, 599, 600]),
        Told(name: "past the end", count: 3000, touched: 3000..<3002, places: []),
    ]

    @Test(arguments: told) func theBlocksToldGrowWithTheChange(_ row: Told) {
        #expect(MeasuringMap.places(touched: row.touched, of: row.count, isWhole: row.isWhole) == row.places)
    }

    private static func slots(_ count: Int) -> [Queries.RenderedBlock] {
        (0..<count).map { n in
            Queries.RenderedBlock(
                blockID: "block-\(100_000 + n)", placementID: "p\(n)", position: "m\(n)", variantID: "v\(n)", text: "text",
                activeVariantCount: 1, liveVariantCount: 1, commentCount: 0, variantLocked: false)
        }
    }

    /// A block made at the end of the note, before and after its slot, on a short note and on a long one.
    @Test func aMadeBlockIsToldWithoutItsSlotAndThenWithIt() {
        for count in [2, 3000] {
            let slots = Self.slots(count + 1)
            let index = BlockRangeIndex(slots: slots, tail: nil)
            let made = count..<(count + 1)
            let before = MeasuringMap(index: index, slots: Array(slots.dropLast()), touched: made)
            let after = MeasuringMap(index: index, slots: slots, touched: made)
            #expect(!before.allHaveSlots && after.allHaveSlots)
            #expect(before.blocks.count == (count == 2 ? 3 : 2), "\(count): a neighbour and the block, never the note")
            #expect(before.words.contains(count == 2 ? "NO SLOT YET: 100002" : "NO SLOT AT ITS PLACE: 103000"))
            #expect(!after.words.contains("NO SLOT"))
            #expect(after.isNews(after: before))
            #expect(!after.isNews(after: after))
        }
    }

    /// With nothing touched on a long note, only a moved count is news.
    @Test func onALongNoteOnlyAMovedCountIsNews() {
        let slots = Self.slots(3000)
        let index = BlockRangeIndex(slots: slots, tail: nil)
        let change = MeasuringMap(index: index, slots: slots, touched: 7..<8)
        #expect(change.blocks.map(\.place) == [7, 8, 9])
        let taken = MeasuringMap(index: index, slots: slots, touched: nil)
        #expect(!taken.isNews(after: change))
        #expect(taken.words == "3000 blocks · tail none · 3000 slots")
        let withATail = MeasuringMap(index: BlockRangeIndex(slots: slots, tail: "Dog"), slots: slots, touched: nil)
        #expect(withATail.isNews(after: change))
    }

    struct Page: Sendable, CustomTestStringConvertible {
        let name: String
        let expected: MeasuringExpected?
        let page: String
        let isCorrect: Bool
        var testDescription: String { name }
    }

    private static func at(_ location: Int, _ length: Int = 0) -> NSRange { NSRange(location: location, length: length) }

    static let pages: [Page] = [
        Page(name: "a letter typed", expected: MeasuringExpected(asked: at(5), "x", pageBefore: 11),
             page: "Alphax beta.", isCorrect: true),
        Page(name: "another letter in its place", expected: MeasuringExpected(asked: at(5), "x", pageBefore: 11),
             page: "Alphay beta.", isCorrect: false),
        Page(name: "the letter, and one more elsewhere", expected: MeasuringExpected(asked: at(5), "x", pageBefore: 11),
             page: "Alphax beta..", isCorrect: false),
        Page(name: "a deletion", expected: MeasuringExpected(asked: at(5, 1), "", pageBefore: 12),
             page: "Alpha beta.", isCorrect: true),
        Page(name: "a deletion not made", expected: MeasuringExpected(asked: at(5, 1), "", pageBefore: 12),
             page: "Alphax beta.", isCorrect: false),
        Page(name: "a letter at the page's end", expected: MeasuringExpected(asked: at(5), "s", pageBefore: 5),
             page: "Alphas", isCorrect: true),
        Page(name: "a letter's twin of another code", expected: MeasuringExpected(asked: at(0), "\u{212B}", pageBefore: 1),
             page: "\u{C5}a", isCorrect: false),
        Page(name: "the page emptied", expected: MeasuringExpected(asked: at(0, 5), "", pageBefore: 5), page: "", isCorrect: true),
        Page(name: "what nobody asked for, as it was left", expected: MeasuringExpected(leftIn: "the tea", at: at(0, 3)),
             page: "the tea", isCorrect: true),
        Page(name: "and moved since", expected: MeasuringExpected(leftIn: "the tea", at: at(0, 3)),
             page: "teh tea", isCorrect: false),
    ]

    @Test(arguments: pages) func theTextThatCountsAsCorrect(_ row: Page) throws {
        #expect(try #require(row.expected).isHeld(by: row.page as NSString) == row.isCorrect)
    }

    /// What each tick is the first correct frame after.
    @Test func eachTickIsForWhatEndedBeforeIt() {
        let letter = MeasuringExpected(asked: Self.at(0), "a", pageBefore: 0)
        let wrong = MeasuringExpected(asked: Self.at(0), "b", pageBefore: 0)

        // Two changes in one frame: the page reads as the later of them was to leave it.
        var owed = MeasuringOwed()
        let afterNothing = owed.tick(over: "a")
        #expect(afterNothing == nil)
        var isWanted = owed.changeEnded(1, toRead: wrong)
        #expect(isWanted)
        isWanted = owed.changeEnded(2, toRead: letter)
        #expect(isWanted)
        var frame = owed.tick(over: "a")
        #expect(frame?.changes == [1, 2] && frame?.isCompared == true)

        // A page that reads wrong waits for a drawing, and the frame after it is the change's.
        _ = owed.changeEnded(3, toRead: wrong)
        frame = owed.tick(over: "a")
        #expect(frame?.notYet == [3] && frame?.changes == [])
        isWanted = owed.changeEnded(4, toRead: letter)
        #expect(!isWanted, "no tick is wanted while the page reads wrong")
        isWanted = owed.drawn("drawn")
        #expect(isWanted)
        frame = owed.tick(over: "a")
        #expect(frame?.changes == [3, 4] && frame?.isCompared == false)

        // A change the editor set out to repair is not looked at before the repair.
        isWanted = owed.changeEnded(5, toRead: nil)
        #expect(!isWanted)
        frame = owed.tick(over: "a")
        #expect(frame == nil)
        #expect(owed.unseen?.changes == [5])
        _ = owed.drawn("repaired")
        frame = owed.tick(over: "a")
        #expect(frame?.changes == [5])

        // What the editor wrote over is not compared any more.
        _ = owed.changeEnded(6, toRead: wrong)
        owed.editorWrote()
        frame = owed.tick(over: "a")
        #expect(frame?.changes == [6] && frame?.isCompared == false)

        // The library's act is told of after its drawing, and never when it changed nothing.
        owed.actStarted(byQuestion: 7)
        _ = owed.changeEnded(7, toRead: letter)
        frame = owed.tick(over: "a")
        #expect(frame?.changes == [7] && frame?.acts == [], "the act is not made yet")
        _ = owed.drawn("drawn")
        owed.actLanded()
        frame = owed.tick(over: "a")
        #expect(frame?.acts == [7])
        owed.actStarted(byQuestion: 8)
        owed.actLanded()
        #expect(owed.unseen == nil)

        isWanted = owed.blocksMade(["block-1"])
        #expect(isWanted)
        frame = owed.tick(over: "a")
        #expect(frame?.made == ["block-1"])
    }
}
