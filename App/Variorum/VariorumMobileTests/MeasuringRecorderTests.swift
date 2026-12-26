//
//  MeasuringRecorderTests.swift
//  VariorumMobileTests
//
//  VM-297 — the text side of the record: who gets a recorder, what it writes of a
//  visit of typed edits, how a crossing is counted, and what stands in the file when
//  a stop is passed (`notes/plans/vm-297-phone-editor-measuring-build.md`, session
//  B1b). That recording changes nothing the editor does is `MeasuringListeningTests`'.
//

import Foundation
import ObjectiveC
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - Whose recorder

@MainActor
@Suite("VM-297 — which editor gets a recorder", .serialized)
struct MeasuringRecordTests {
    private func isListenedTo(_ storage: NSTextStorage) -> Bool {
        object_getClass(storage).map(MeasuringListening.isListening) ?? false
    }

    /// A note the build did not seed, with Record on; and a seeded one, with Record off: no recorder, no listener, and
    /// not a line of either.
    @Test func aNoteOutsideTheTableAndARecordThatIsOffLeaveNoTrace() async throws {
        for (isOn, isSeeded) in [(true, false), (false, true)] {
            let own = try MeasuringTestRecord(on: isOn)
            defer { own.discard() }
            try await MeasuringRecord.$inATest.withValue(own.record) {
                try await withEditorWorld { session, db in
                    let postID = try await makePost(session, blocks: ["Alpha beta."])
                    if isSeeded { own.record.seeds.add(.forATest, postID: postID) }
                    let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                    #expect(model.measuring == nil)
                    #expect(!isListenedTo(surface.textView.textStorage))
                    surface.textView.selectedRange = NSRange(location: 5, length: 0)
                    #expect(measuringKey(surface.textView, "x"))
                    await model.teardown()
                    #expect(try await storedBlockTexts(db, postID: postID) == ["Alphax beta."])
                }
            }
            #expect(own.lines.isEmpty, "seeded \(isSeeded), Record \(isOn): nothing is written")
        }
    }

    @Test func recordIsOffAtInstallAndStaysAsItWasLeft() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        #expect(!own.record.isOn, "off at install")
        own.record.isOn = true
        let relaunched = MeasuringRecord(
            defaults: try #require(UserDefaults(suiteName: own.suite)), file: own.record.file)
        #expect(relaunched.isOn, "kept across a relaunch")
        relaunched.isOn = false
        #expect(!own.record.isOn)
    }

    /// In a test runner's host the app's own record knows no note, so no editor of another suite's is ever recorded.
    @Test func theAppsOwnRecordKnowsNoNoteInATestRunnersHost() {
        #expect(MeasuringRecord.shared.seeds.notes.isEmpty)
    }

    /// The listener is on from the attaching to the end of the leaving, and a page shown again is a visit of its own.
    @Test func theListenerComesOffWithTheLeavingAndAPageShownAgainIsAnotherVisit() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await MeasuringRecord.$inATest.withValue(own.record) {
            try await withEditorWorld { session, _ in
                let postID = try await makePost(session, blocks: ["Alpha beta."])
                own.record.seeds.add(.forATest, postID: postID)
                let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                let storage = surface.textView.textStorage
                #expect(model.measuring != nil)
                #expect(isListenedTo(storage))
                await model.teardown()
                #expect(model.measuring == nil)
                #expect(!isListenedTo(storage))

                await model.takeAutosaveHold()
                await model.arrive(focus: false)
                #expect(model.measuring != nil)
                #expect(isListenedTo(storage))
                await model.teardown()
                #expect(!isListenedTo(storage))
            }
        }
        let lines = own.lines
        #expect(lines.filter { $0.hasPrefix("== visit ") }.count == 2)
        #expect(lines.filter { $0.hasPrefix("== end of visit ") }.count == 2)
        #expect(MeasuringRecord.totals(of: lines.joined(separator: "\n")).ended == 2)
    }

    /// A storage that takes no listener: the visit says so first, and the page's true difference stands for the parts.
    @Test func whereTheListenerCannotBePutOnTheTrueDifferenceIsRecorded() async throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        try await MeasuringRecord.$inATest.withValue(own.record) {
            try await withEditorWorld { session, _ in
                let postID = try await makePost(session, blocks: ["Alpha beta."])
                own.record.seeds.add(.forATest, postID: postID)
                let model = MobileEditorViewModel(
                    session: session, postID: postID, sleep: { _ in throw CancellationError() })
                model.tailIdleSleep = { _ in throw CancellationError() }
                let surface = MobileWriteSurfaceView()
                surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
                // A storage listened to by another takes no second listener.
                #expect(MeasuringListening.listen(on: surface.textView.textStorage, MeasuringEar()))
                model.attach(textView: surface.textView)
                await model.loadOnce()
                surface.textView.selectedRange = NSRange(location: 5, length: 0)
                #expect(measuringKey(surface.textView, "x"))
                await model.teardown()
            }
        }
        let lines = own.lines
        #expect(lines.contains { $0.contains("NOT LISTENING, so the page's true difference alone is recorded") })
        #expect(lines.contains { $0.contains("change 1") && $0.contains("not listened to, true difference (5,0) \"\" -> \"x\"") })
        #expect(lines.contains { $0.hasPrefix("  not listening · ") })
    }

    /// The three answers, each told in the visit's first line and taken once: the switches turned about while the note
    /// stands open change nothing of the visit.
    @Test func theFirstLineSaysWhetherTheNotesProbeIsArmed() async throws {
        let answers: [(probe: MeasuringProbe?, on: Set<MeasuringProbe>, arming: MeasuringArming, words: String)] = [
            (.heldWriter, [.heldWriter], .armed(.heldWriter), "armed: probe 3"),
            (
                .heldWriter, [.smallChange, .keyboardBack], .switchIsOff(.heldWriter),
                "made for probe 3, its switch is off"
            ),
            (nil, Set(MeasuringProbe.allCases), .madeForNone, "armed: no probe"),
        ]
        for one in answers {
            let own = try MeasuringTestRecord()
            defer { own.discard() }
            try await MeasuringRecord.$inATest.withValue(own.record) {
                try await withEditorWorld { session, _ in
                    let postID = try await makePost(session, blocks: ["Alpha beta."])
                    own.record.seeds.add(
                        MeasuringSeededNote(row: "a test", marker: "ochre", probe: one.probe?.rawValue), postID: postID)
                    for probe in one.on { own.record.turn(probe, on: true) }
                    let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                    for probe in MeasuringProbe.allCases { own.record.turn(probe, on: !one.on.contains(probe)) }
                    #expect(model.measuring?.arming == one.arming)
                    await model.teardown()
                    withExtendedLifetime(surface) {}
                }
            }
            let titles = own.lines.filter { $0.hasPrefix("== visit ") }
            #expect(titles.count == 1)
            #expect(
                titles.first?.hasPrefix("== visit 1 · row a test · marker ochre · \(one.words) · opened ") == true,
                "\(titles)")
        }
    }

    @Test func theHeaderSaysWhatCanAndWhatCannotBeRead() throws {
        let own = try MeasuringTestRecord()
        defer { own.discard() }
        let header = MeasuringHeader.lines(record: own.record).joined(separator: "\n")
        #expect(header.hasPrefix("RECORD format 8 · instrument 5 · written "))
        #expect(header.contains("Debug, instrumented · code "))
        #expect(!header.contains("code unknown"))
        #expect(header.contains("the listener can be put on"))
        #expect(header.contains("not readable by an app, so written down by hand: the keyboard's own settings"))
        #expect(header.contains("requests refused 0 · this launch's own check of the fence "))
        #expect(header.contains(
            "recording adds about 0.6 to 0.8 ms to a key on the 100,000-word note (6.4 to 7.5 ms without it), and up to about "
                + "1.1 ms at the 95th percentile, measured in a test's host on a simulator; not measured on a phone"))
    }
}

// MARK: - One visit

@MainActor
@Suite("VM-297 — one visit, written and read back", .serialized)
struct MeasuringRecorderTests {
    /// Opens a seeded note in the posture a phone types in, makes `edits`, leaves, and answers the visit's lines.
    private func visit(
        blocks: [String], hearing: MeasuringRecord.Hearing = .init(),
        inputLanguage: @escaping @MainActor (UITextView) -> String? = MeasuringRecord.inputLanguage(of:),
        _ edits: @MainActor (MobileEditorTextView, MobileEditorViewModel, MeasuringTestRecord) async throws -> Void
    ) async throws -> [String] {
        let own = try MeasuringTestRecord(hearing: hearing, inputLanguage: inputLanguage)
        defer { own.discard() }
        return try await MeasuringRecord.$inATest.withValue(own.record) {
            try await withEditorWorld { session, _ in
                let postID = try await makePost(session, blocks: blocks)
                own.record.seeds.add(.forATest, postID: postID)
                let (model, surface) = await makeSurfaceEditor(session, postID: postID)
                let window = try measuringHost(surface)
                try await Task.sleep(for: .milliseconds(300))
                try await edits(surface.textView, model, own)
                await model.teardown()
                _ = surface.textView.resignFirstResponder()
                window.isHidden = true
                window.rootViewController = nil
                return own.lines
            }
        }
    }

    /// A line in its cells.
    private func cells(_ line: String) -> [String] { line.components(separatedBy: " · ") }

    /// The lines of one kind ("asked", "change"), each in its cells.
    private func lines(_ lines: [String], named name: String) throws -> [[String]] {
        let mark = try Regex("^ *[0-9.]+ \(name) [0-9]+ ")
        return lines.filter { $0.firstMatch(of: mark) != nil }.map(cells)
    }

    /// The typed script, read back from the disk: every question with its answer, every change with its parts, in the
    /// order they came.
    @Test func aVisitOfTypedEditsReadsBackLineForLine() async throws {
        let written = try await visit(blocks: ["Alpha beta.", "Second block prose."]) { textView, model, _ in
            textView.selectedRange = NSRange(location: 5, length: 0)
            #expect(measuringKey(textView, "x"))
            #expect(measuringBackspace(textView))
            textView.selectedRange = NSRange(location: textView.textStorage.length, length: 0)
            #expect(measuringKey(textView, "\n"))
            #expect(measuringKey(textView, "D"))
            textView.selectedRange = NSRange(location: 3, length: 12)
            #expect(!measuringKey(textView, "Z"), "a change over two blocks is refused")
            await model.pendingGestureTask?.value
        }
        for line in written { print("visit: \(line)") }

        let asked = try lines(written, named: "asked")
        #expect(asked.first?[0].hasSuffix("(5,0) \"x\" by the keyboard") == true)
        #expect(asked.first?[1] == "selection (5,0)")
        #expect(asked.first?[2] == "marked none")
        #expect(asked.first?[3] == "yes")
        #expect(asked.first?[4] == "FIRST BINDING NOT HERE", "in a test runner's host nothing is bound")
        #expect(asked.dropFirst().first?[0].hasSuffix("(5,1) \"\" by the keyboard") == true)
        #expect(asked.count == 5)
        #expect(asked.last?[0].hasSuffix("(3,12) \"Z\" by the keyboard") == true)
        #expect(asked.last?[1] == "selection (3,12)")
        #expect(asked.last?[3] == "NO")

        let changes = try lines(written, named: "change")
        #expect(changes.first?[0].contains("1 part: (5,0) \"\" -> \"x\" [") == true)
        #expect(changes.first?.contains("asked by question 1") == true)
        #expect(changes.first?.contains("inside one block") == true)
        #expect(changes.first?.contains { $0.hasPrefix("routed: block 1 ") && $0.hasSuffix(", by the question's own answer") } == true)
        #expect(changes.first?.contains("storage still ours") == true)
        #expect(changes.first?.contains { $0.hasPrefix("editor's attribute writes ") } == true)
        #expect(changes.first?.last?.contains(" from the question, of it audit ") == true)
        #expect(changes.dropFirst().first?[0].contains(" (5,1) \"x\" -> \"\" [") == true)
        #expect(changes.contains { $0[0].contains("-> \"\\n\"") && $0.contains { $0.hasPrefix("routed: opens the tail") } })
        #expect(changes.contains { $0[0].contains("-> \"D\"") && $0.contains { $0.hasPrefix("routed: the open tail") } })
        #expect(changes.allSatisfy { $0.contains("page matches") }, "nothing passed the listener by")

        // The first render is the app's own writing, and the page it left is in the record.
        let first = try #require(written.firstIndex { $0.contains(" app write 1 ") })
        #expect(written[first].contains("-> \"Alpha beta.\\nSecond block prose.\""))
        // Its lines stand in the order they came: the opening, the first render, the questions and changes, the leaving.
        let order = ["== visit 1 ", " open ", " app write 1 ", " asked 1 ", " change 1 ", " asked 2 ", " change 2 ",
                     " asked 5 ", " leaving ", "== end of visit 1 "]
        let places = order.map { mark in written.firstIndex { $0.contains(mark) } ?? -1 }
        #expect(places == places.sorted() && !places.contains(-1), "\(places)")
        #expect(written.contains { $0.contains("the first binding did not reach ") })
    }

    /// What stands in the file is what was appended, in order, whatever the batches were.
    @Test func theFileHoldsEveryEntryInOrder() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("measuring-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = MeasuringRecordFile(url: folder.appendingPathComponent("record.txt"), batch: .milliseconds(5))
        var entries: [MeasuringRecordEntry] = []
        for n in 0..<300 {
            let entry = MeasuringRecordEntry(
                at: UInt64(n) * 1_000_000, event: .selection(NSRange(location: n, length: 0), by: "entry \(n)"))
            entries.append(entry)
            file.append(entry)
            if n % 50 == 0 { try await Task.sleep(for: .milliseconds(12)) }
            if n % 97 == 0 { file.flush(waiting: true) }
        }
        let expected = entries.flatMap(MeasuringWords.lines(for:))
        #expect(try file.contents().split(separator: "\n").map(String.init) == expected)
        #expect(expected.first == "      0.0 selection   (0,0) · entry 0")
    }

    /// The editor's own question before its own edit is not the keyboard's: Return at the end of a list line asks again,
    /// and puts the next marker in after asking a third time.
    @Test func whoAskedIsTold() async throws {
        let written = try await visit(blocks: ["- one item"]) { textView, _, _ in
            textView.selectedRange = NSRange(location: textView.textStorage.length, length: 0)
            #expect(measuringKey(textView, "\n"))
            #expect(textView.textStorage.string == "- one item\n- ")
        }
        let asked = try lines(written, named: "asked")
        #expect(asked.map { $0[0].hasSuffix("by the keyboard") } == [true, false, false])
        #expect(asked.map { $0[0].hasSuffix("by the app itself") } == [false, true, true])
        #expect(written.contains { $0.contains("questions 3, of them by the app itself 2") })
    }

    // One question that iOS carries out in more than one pass, as the simulator's own recordings have it. In a test nothing
    // carries a question out by itself, so each pass is made here, at the place and in the order the recording has it.

    /// The gate asked as the keyboard asks it, and nothing changed yet.
    private func asks(_ textView: UITextView, _ location: Int, _ length: Int, _ text: String) -> Bool {
        textView.delegate?.textView?(
            textView, shouldChangeTextIn: NSRange(location: location, length: length), replacementText: text) ?? false
    }

    private func takesOut(_ textView: UITextView, _ location: Int, _ length: Int) {
        systemPathEdit(textView.textStorage, range: NSRange(location: location, length: length), replacement: "")
    }

    /// The visit's changes, each in its cells, after it is held that one question alone was asked and allowed, that what
    /// changed is what the recording has, and that the lines stand in the order of their times.
    private func passes(_ written: [String], after question: String, are parts: [String]) throws -> [[String]] {
        for line in written where line.contains(" asked ") || line.contains(" change ") { print("passes: \(line)") }
        let asked = try lines(written, named: "asked")
        #expect(asked.count == 1)
        #expect(asked.first?[0].hasSuffix("\(question) by the keyboard") == true)
        #expect(asked.first?[3] == "yes")
        let changes = try lines(written, named: "change")
        try #require(changes.count == parts.count)
        for (change, part) in zip(changes, parts) { #expect(change[0].contains("1 part: \(part) [")) }
        let times = changes.compactMap { $0[0].split(separator: " ").first.flatMap { Double($0) } }
        #expect(times.count == changes.count && times == times.sorted(), "\(times)")
        return changes
    }

    /// A key over grey letters: iOS asks at the caret, takes the letters out, and then puts the key in.
    @Test func aKeyOverMarkedTextIsAskedForThoughTheMarkedTextGoesFirst() async throws {
        let written = try await visit(blocks: ["Alpha first paragraph tomor", "- Bravo second item"]) { textView, _, _ in
            textView.selectedRange = NSRange(location: 27, length: 0)
            textView.setMarkedText("row", selectedRange: NSRange(location: 0, length: 0))
            #expect(asks(textView, 27, 0, "x"))
            textView.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textView.insertText("x")
        }
        let changes = try passes(
            written, after: "(27,0) \"x\"",
            are: ["(27,0) \"\" -> \"row\"", "(27,3) \"row\" -> \"\"", "(27,0) \"\" -> \"x\""])
        #expect(try lines(written, named: "asked").first?[2] == "marked (27,3)")
        #expect(changes[0].contains("NOT ASKED FOR: marked text put in"))
        #expect(changes[1].contains("NOT ASKED FOR: the marked text taken out, question 1 still stands"))
        #expect(changes[2].contains("asked by question 1"))
        #expect(changes[2].last?.contains(" from the first call, ") == true, "from the question it would stand before change 2")
    }

    /// A held Backspace that asks for two words at once: iOS takes them out one by one, the last one first.
    @Test func twoWordsAskedForAtOnceAreEachAPart() async throws {
        let written = try await visit(blocks: ["First one cabin grove", "Second two", "Third three"]) { textView, _, _ in
            textView.selectedRange = NSRange(location: 33, length: 0)
            #expect(asks(textView, 33, 11, ""))
            takesOut(textView, 38, 6)
            takesOut(textView, 33, 5)
        }
        let changes = try passes(
            written, after: "(33,11) \"\"", are: ["(38,6) \" three\" -> \"\"", "(33,5) \"Third\" -> \"\""])
        #expect(changes[0].contains("part of what question 1 asked"))
        #expect(changes[1].contains("part of what question 1 asked"))
    }

    /// The same inside a paragraph: with the second word goes the space before it, which the question did not name.
    @Test func theSpaceBeforeTheWordsAskedForIsBeyondTheQuestion() async throws {
        let written = try await visit(
            blocks: ["First one cabin grove", "Second two", "Third three goes on"]
        ) { textView, _, _ in
            textView.selectedRange = NSRange(location: 44, length: 0)
            #expect(asks(textView, 45, 7, ""))
            takesOut(textView, 49, 3)
            takesOut(textView, 44, 5)
        }
        let changes = try passes(
            written, after: "(45,7) \"\"", are: ["(49,3) \" on\" -> \"\"", "(44,5) \" goes\" -> \"\""])
        #expect(changes[0].contains("part of what question 1 asked"))
        #expect(changes[1].contains("reaches 1 character beyond what question 1 asked"))
    }

    /// Backspace over grey letters: iOS asks about an empty stretch at the caret, takes the grey letters out, and then the
    /// letter before the caret, which the question did not name.
    @Test func theLetterBackspaceTakesOverMarkedTextIsBeyondTheQuestion() async throws {
        let written = try await visit(blocks: ["Alpha first paragraph tomor", "- Bravo second item"]) { textView, _, _ in
            textView.selectedRange = NSRange(location: 27, length: 0)
            textView.setMarkedText("row", selectedRange: NSRange(location: 0, length: 0))
            #expect(asks(textView, 27, 0, ""))
            textView.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textView.deleteBackward()
        }
        let changes = try passes(
            written, after: "(27,0) \"\"",
            are: ["(27,0) \"\" -> \"row\"", "(27,3) \"row\" -> \"\"", "(26,1) \"r\" -> \"\""])
        #expect(changes[1].contains("NOT ASKED FOR: the marked text taken out, question 1 still stands"))
        #expect(changes[2].contains("reaches 1 character beyond what question 1 asked"))
    }

    /// Grey letters come behind a key as a change of their own, which no question named: the marked range says what they
    /// are. The same letters put in without a mark are explained by nothing.
    @Test func markedTextPutInIsToldAsWhatItIs() async throws {
        for isMarked in [true, false] {
            let written = try await visit(blocks: ["Alpha first paragraph tomo", "- Bravo second item"]) { textView, _, _ in
                textView.selectedRange = NSRange(location: 26, length: 0)
                #expect(measuringKey(textView, "r"))
                if isMarked {
                    textView.setMarkedText("row", selectedRange: NSRange(location: 0, length: 0))
                } else {
                    systemPathEdit(textView.textStorage, range: NSRange(location: 27, length: 0), replacement: "row")
                }
            }
            let changes = try passes(
                written, after: "(26,0) \"r\"", are: ["(26,0) \"\" -> \"r\"", "(27,0) \"\" -> \"row\""])
            #expect(changes[0].contains("asked by question 1"))
            #expect(changes[1].contains("marked \(isMarked ? "(27,3)" : "none")"), "the mark at the two reports")
            #expect(changes[1].contains(isMarked ? "NOT ASKED FOR: marked text put in" : "NOT ASKED FOR"))
        }
    }

    /// Grey letters go again with no question standing: before iOS asks for the whole word, and as the app goes away. The
    /// same letters taken out once they are accepted, and so the page's own, are explained by nothing.
    @Test func markedTextTakenOutIsToldAsWhatItIs() async throws {
        for isAccepted in [false, true] {
            let written = try await visit(blocks: ["Alpha first paragraph tomo", "- Bravo second item"]) { textView, _, _ in
                textView.selectedRange = NSRange(location: 26, length: 0)
                #expect(measuringKey(textView, "r"))
                textView.setMarkedText("row", selectedRange: NSRange(location: 0, length: 0))
                if isAccepted {
                    textView.unmarkText()
                    takesOut(textView, 27, 3)
                } else {
                    textView.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
                }
            }
            let changes = try passes(
                written, after: "(26,0) \"r\"",
                are: ["(26,0) \"\" -> \"r\"", "(27,0) \"\" -> \"row\"", "(27,3) \"row\" -> \"\""])
            #expect(changes[1].contains("marked (27,3)") && changes[2].contains("marked none"))
            #expect(changes[2].contains(isAccepted ? "NOT ASKED FOR" : "NOT ASKED FOR: marked text taken out"))
        }
    }

    /// THE CONTROL: the question of the two words, and a deletion that lies elsewhere.
    @Test func aDeletionElsewhereIsAboutAnotherChange() async throws {
        let written = try await visit(blocks: ["First one cabin grove", "Second two", "Third three"]) { textView, _, _ in
            textView.selectedRange = NSRange(location: 33, length: 0)
            #expect(asks(textView, 33, 11, ""))
            takesOut(textView, 5, 4)
        }
        let changes = try passes(written, after: "(33,11) \"\"", are: ["(5,4) \" one\" -> \"\""])
        #expect(changes[0].contains("NOT ASKED FOR: question 1 was about another change"))
    }

    /// A write of the editor's own between a question and its change leaves the question as it stood, and the change is
    /// still the first after it. The write is told to the recorder by hand, and changes nothing of the page.
    @Test func theAppsOwnWriteTakesNothingFromAQuestion() async throws {
        let written = try await visit(blocks: ["First one cabin grove", "Second two", "Third three"]) { textView, model, _ in
            textView.selectedRange = NSRange(location: 33, length: 0)
            #expect(asks(textView, 33, 11, ""))
            let recorder = try #require(model.measuring)
            let nothing = NSRange(location: 0, length: 0)
            recorder.firstReport(.editedCharacters, nothing, 0, firstBindingReached: true)
            recorder.finalReport(.editedCharacters, nothing, 0, firstBindingReached: true)
            recorder.theAppWrote()
            recorder.finalReportAnswered()
            takesOut(textView, 33, 11)
        }
        let changes = try passes(written, after: "(33,11) \"\"", are: ["(33,11) \"Third three\" -> \"\""])
        #expect(written.contains { $0.contains(" app write 2 ") })
        #expect(changes[0].contains("asked by question 1"))
        #expect(changes[0].last?.contains(" from the question, ") == true)
    }

    /// The closing line keeps the two starting points apart, each with the times of its own changes and no other's.
    @Test func theClosingLineTellsTheTwoStartingPointsApart() async throws {
        let written = try await visit(blocks: ["Alpha beta.", "Second block prose."]) { textView, _, _ in
            textView.selectedRange = NSRange(location: 5, length: 0)
            for key in ["x", "y", "z"] { #expect(measuringKey(textView, key)) }
            takesOut(textView, 0, 1)
        }
        let told = try lines(written, named: "change").compactMap(\.last)
        func spread(_ start: String) throws -> String {
            let times = told.filter { $0.contains(" from \(start), ") }
                .compactMap { $0.split(separator: " ").dropFirst().first.map(String.init) }
                .sorted { (Double($0) ?? 0) < (Double($1) ?? 0) }
            try #require(times.count == (start == "the question" ? 3 : 1), "\(told)")
            return "from \(start) \(times[times.count / 2]) and \(times[times.count - 1])"
        }
        let fromTheQuestion = try spread("the question"), fromTheFirstCall = try spread("the first call")
        let closing = try #require(written.first { $0.contains("milliseconds, median and largest: ") })
        print("closing: \(closing)")
        #expect(closing.contains("whole \(fromTheQuestion), \(fromTheFirstCall) · "), "\(told)")
    }

    /// The calls about marked text are in the record where they are listened to. Where they are not, a move of the marked
    /// range is written as unknown and never left out, and a replacement keeps the names of its attributes.
    @Test func marksAreToldOrToldToBeUnknown() async throws {
        for heard in [true, false] {
            let written = try await visit(
                blocks: ["Alpha beta."], hearing: .init(attributeWrites: true, marks: heard)
            ) { textView, _, _ in
                textView.selectedRange = NSRange(location: 5, length: 0)
                textView.setMarkedText("te", selectedRange: NSRange(location: 2, length: 0))
                textView.unmarkText()
                #expect(measuringKey(textView, "x"))
            }
            for line in written where line.contains("marked") { print("marks heard \(heard): \(line)") }
            let told = written.contains { $0.contains("\"te\" selected (2,0) [setMarkedText]") }
            #expect(told == heard)
            #expect(written.contains { $0.contains(" [unmarkText]") } == heard)
            if !heard {
                #expect(written.contains { $0.contains("UNKNOWN by which call") })
                #expect(written.contains { $0.contains(" wearing ") })
            }
        }
    }

    @MainActor private final class LanguageAsked { var times = 0 }

    /// A text view that tells its input language as it is opened is asked for it once. One that tells none then is asked
    /// at each selection until it first tells one: that has one line, right after the selection's own, and it is not asked
    /// again however many selections follow.
    @Test func theInputLanguageIsReadUntilItIsFirstTold() async throws {
        for tellsAt in [1, 3] {
            let asked = LanguageAsked()
            let written = try await visit(
                blocks: ["Alpha beta."],
                inputLanguage: { _ in
                    asked.times += 1
                    return asked.times < tellsAt ? nil : "en-US"
                }
            ) { textView, _, _ in
                for place in 1...4 { textView.selectedRange = NSRange(location: place, length: 0) }
                #expect(measuringKey(textView, "x"))
            }
            for line in written where line.contains("language") { print("language told at \(tellsAt): \(line)") }
            #expect(asked.times == tellsAt, "it is not asked for once it is told")

            let opening = try #require(written.first { $0.contains(" open ") })
            #expect(opening.contains(" · input language \(tellsAt == 1 ? "en-US" : "not told") · "))
            let told = written.indices.filter { written[$0].contains(" language    input language ") }
            guard tellsAt > 1 else {
                #expect(told.isEmpty, "the opening line has it")
                continue
            }
            #expect(told.count == 1)
            let place = try #require(told.first)
            #expect(written[place].hasSuffix("input language en-US · the text view had told none until now"))
            let selections = written.indices.filter { written[$0].contains(" selection   (") }
            #expect(selections.filter { $0 < place }.count == tellsAt - 1, "asked at the opening, and at each selection")
            #expect(selections.contains(place - 1), "after the selection's own line")
            #expect(selections.contains { $0 > place }, "and selections followed it")
        }
    }

    @MainActor private final class Seen { var files: [[String]] = [] }

    /// A change that crosses a block without asking is counted, with its shape; the stop it sets off is in the file on the
    /// disk before it is passed, told from the audit's and counted apart from the crossing.
    @Test func aStopIsOnTheDiskBeforeItIsPassedAndTheCrossingIsCountedApart() async throws {
        let onTheDisk = Seen()
        let before = MeasuringStop.counts
        var written: [String] = []
        for caret in [NSRange(location: 9, length: 5), NSRange(location: 2, length: 0)] {
            written += try await visit(blocks: ["Alpha beta.", "Gamma delta."]) { textView, model, own in
                let handler: @Sendable @MainActor (String, StaticString, UInt) -> Void = { message, file, line in
                    MeasuringStop.note(message, file: file, line: line)
                    onTheDisk.files.append(own.linesOnTheDisk)
                }
                await EditorAssertionSeam.$handler.withValue(handler) {
                    textView.selectedRange = caret
                    let page = textView.textStorage.string
                    systemPathEdit(textView.textStorage, range: NSRange(location: 9, length: 5), replacement: "Z")
                    await settleEditor(until: { textView.textStorage.string == page })
                    #expect(textView.textStorage.string == page, "the page was healed behind the stop")
                    #expect(model.desyncRecoveryCount == 1)
                }
            }
        }
        #expect(onTheDisk.files.count == 2)
        for lines in onTheDisk.files {
            #expect(lines.last?.contains(" STOP ") == true)
            #expect(lines.last?.contains("passed: the desync recovery · at VariorumMobile/MobileEditorViewModel.swift:") == true)
            #expect(lines.last?.contains("inside the report of a change") == true)
        }
        #expect(MeasuringStop.counts.desyncRecoveries == before.desyncRecoveries + 2)
        #expect(MeasuringStop.counts.identityAudits == before.identityAudits)

        let crossed = written.filter { $0.contains("CROSSED A BLOCK") }
        #expect(crossed.count == 2)
        #expect(crossed.first?.contains("CROSSED A BLOCK WITHOUT ASKING, like hers between \"Alpha bet\" and \"mma delta.\"") == true)
        #expect(crossed.last?.contains("CROSSED A BLOCK WITHOUT ASKING, not like hers between ") == true)
        #expect(crossed.allSatisfy { $0.contains("NOT ASKED FOR") && $0.contains("routed: REFUSED, it crosses a block") })
        #expect(written.filter { $0.contains("crossed a block without asking 1 (") }.count == 2)
        #expect(written.filter { $0.contains("stops passed: desync recovery 1, identity audit 0, other 0") }.count == 2)
    }

    /// After a fallback to TextKit 1 the visit is marked: nothing after it is a reading of today's editor.
    @Test func aFallbackMarksTheVisit() async throws {
        let kept = MobileFallbackCanary.assertionHandler
        MobileFallbackCanary.assertionHandler = { MeasuringStop.noteFallback($0) }
        defer { MobileFallbackCanary.assertionHandler = kept }
        let before = MeasuringStop.counts
        let written = try await visit(blocks: ["Alpha beta."]) { textView, model, _ in
            _ = textView.layoutManager  // the deliberate TextKit 1 touch
            if textView.textLayoutManager == nil {
                print("fallback: the page left TextKit 2; the canary's own road")
                textView.canaryCheckpointAfterMutation()
                #expect(textView.canaryFired)
                #expect(MeasuringStop.counts.fallbacks == before.fallbacks + 1)
            } else {
                print("fallback: the page would not leave TextKit 2; the recorder is told of one by hand")
                model.measuring?.stopped(.fallback, at: "a test", openVisits: 1)
            }
        }
        #expect(MeasuringStop.counts.all == before.all, "counted apart from the seam's stops")
        #expect(written.contains { $0.contains("THE EDITOR LEFT TEXTKIT 2 · from here on this visit is not a reading") })
        #expect(written.contains { $0.contains("left TextKit 2: YES") })
    }
}

// MARK: - The pure parts

@Suite("VM-297 — crossings, differences and texts: the rules")
struct MeasuringRulesTests {
    /// Alpha is 0..<5, the line break 5, Beta 6..<10, the line break 10, Gamma 11..<16.
    private static func map(tail: Int?) -> BlockRangeIndex {
        BlockRangeIndex(entries: [("a", 5), ("b", 4), ("c", 5)].map {
            BlockRangeIndex.Entry(blockID: $0.0, variantID: $0.0 == "b" ? "v" : "w", length: $0.1, editable: $0.0 != "b")
        }, tailLength: tail)
    }

    struct Row: Sendable, CustomTestStringConvertible {
        let name: String
        let old: NSRange
        var new = 0
        var parts = 1
        var selection: NSRange?
        var asked = false
        var tail: Int?
        let verdict: MeasuringCrossing.Verdict
        var testDescription: String { name }
    }

    private static func at(_ location: Int, _ length: Int = 0) -> NSRange { NSRange(location: location, length: length) }

    static let table: [Row] = [
        Row(name: "a letter inside a block", old: at(2), new: 1, selection: at(2), verdict: .inside),
        Row(name: "a whole block's text", old: at(0, 5), selection: at(0, 5), verdict: .inside),
        Row(name: "inside a locked block", old: at(7, 1), selection: at(8), verdict: .inside),
        Row(name: "a letter in the open tail", old: at(17), new: 1, tail: 2, verdict: .inside),
        Row(name: "the line break before an empty tail", old: at(16, 1), selection: at(17), asked: true, tail: 0,
            verdict: .closedAnEmptyTail),
        Row(name: "the line break before a tail with words", old: at(16, 1), selection: at(17), tail: 3,
            verdict: .crossed(asked: false, .hers)),
        Row(name: "her selection over a boundary, typed over", old: at(3, 5), new: 1, selection: at(3, 5),
            verdict: .crossed(asked: false, .hers)),
        Row(name: "a stretch that is not her selection", old: at(3, 5), new: 1, selection: at(3, 4),
            verdict: .crossed(asked: false, .notHers)),
        Row(name: "a deletion that ends at her caret", old: at(4, 3), selection: at(7), verdict: .crossed(asked: false, .hers)),
        Row(name: "a deletion that starts at her caret", old: at(4, 3), selection: at(4), verdict: .crossed(asked: false, .hers)),
        Row(name: "a deletion round her caret", old: at(4, 3), selection: at(5), verdict: .crossed(asked: false, .notHers)),
        Row(name: "a replacement that ends at her caret", old: at(4, 3), new: 2, selection: at(7),
            verdict: .crossed(asked: false, .notHers)),
        Row(name: "no selection known", old: at(4, 3), verdict: .crossed(asked: false, .cannotTell(.noSelectionKnown))),
        Row(name: "her selection, as a deletion and an insertion", old: at(3, 5), new: 1, parts: 2, selection: at(3, 5),
            verdict: .crossed(asked: false, .cannotTell(.severalParts(asOne: .hers)))),
        Row(name: "two parts, nowhere near her", old: at(3, 5), new: 1, parts: 2, selection: at(12),
            verdict: .crossed(asked: false, .cannotTell(.severalParts(asOne: .notHers)))),
        Row(name: "a crossing that was asked about", old: at(4, 3), selection: at(7), asked: true,
            verdict: .crossed(asked: true, .hers)),
        Row(name: "past the end of the map", old: at(15, 9), selection: at(15), verdict: .offTheMap),
    ]

    @Test(arguments: table) func theCrossingCountsTable(_ row: Row) {
        let change = MeasuringCrossing.Change(
            old: row.old, newLength: row.new, parts: row.parts, selection: row.selection, asked: row.asked)
        #expect(MeasuringCrossing.judge(change, over: Self.map(tail: row.tail)) == row.verdict)
    }

    @Test func theCountSplitsWhatNobodyAskedAbout() {
        var count = MeasuringCrossing.Count()
        for row in Self.table {
            count.add(MeasuringCrossing.judge(
                MeasuringCrossing.Change(
                    old: row.old, newLength: row.new, parts: row.parts, selection: row.selection, asked: row.asked),
                over: Self.map(tail: row.tail)))
        }
        #expect(count.changes == Self.table.count)
        #expect(count.crossed == 10)
        #expect(count.hers == 4)
        #expect(count.notHers == 3)
        #expect(count.cannotTell == 3)
        #expect(count.hers + count.notHers + count.cannotTell == count.crossed)
        #expect(count.inSeveralParts == 2)
        #expect(count.crossedAfterAsking == 1)
        #expect(count.offTheMap == 1)
    }

    /// The two histories of `ax⏎pB⏎cy`: parts made in order, each range in the page as it stood when it was made.
    @Test func partsJoinIntoTheStretchTheyReplacedTogether() throws {
        let u = try #require(MeasuringCrossing.joint(of: [(Self.at(4, 3), 1), (Self.at(1, 1), 1)]))
        #expect(u.old == Self.at(1, 6))
        #expect(u.newLength == 4)
        let v = try #require(MeasuringCrossing.joint(of: [(Self.at(6, 1), 2), (Self.at(1, 4), 1)]))
        #expect(v.old == Self.at(1, 6))
        #expect(v.newLength == 4)
        let sent = try #require(MeasuringCrossing.joint(of: [(Self.at(3, 5), 0), (Self.at(3), 1)]))
        #expect(sent.old == Self.at(3, 5), "a deletion and an insertion at its place are the one replacement")
        #expect(sent.newLength == 1)
        #expect(MeasuringCrossing.joint(of: []) == nil)
    }

    @Test func twoPagesDifferWhereTheyDiffer() throws {
        #expect(MeasuringPage.difference(from: "same", to: "same") == nil)
        #expect(MeasuringPage.difference(from: "", to: "") == nil)
        let inserted = try #require(MeasuringPage.difference(from: "Alpha", to: "Alxpha"))
        #expect(inserted.range == Self.at(2))
        #expect(inserted.new == MeasuringText("x"))
        let repeated = try #require(MeasuringPage.difference(from: "aa", to: "aaa"))
        #expect(repeated.range == Self.at(2), "of a letter repeated, the last")
        let gone = try #require(MeasuringPage.difference(from: "ax\npB\ncy", to: ""))
        #expect(gone.range == Self.at(0, 8))

        // On both sides of the piece the comparison works through, and across it.
        let long = String(repeating: "abcdefgh", count: 2_600) as NSString
        for place in [0, 8_191, 8_192, 8_193, long.length - 1] {
            let other = NSMutableString(string: long as String)
            other.replaceCharacters(in: Self.at(place, 1), with: "ZZ")
            let found = try #require(MeasuringPage.difference(from: long, to: other))
            #expect(found.range == Self.at(place, 1))
            #expect(found.new == MeasuringText("ZZ"))
        }
    }

    /// A short text is kept whole. A long one keeps its ends, its length and a checksum, and holds no copy of itself.
    @Test func aLongTextIsKeptByItsEnds() {
        let short = MeasuringText("Alpha\nbeta")
        #expect(short.quoted == "\"Alpha\\nbeta\"")
        let page = String(repeating: "made-up words ", count: 40_000)
        let long = MeasuringText(page)
        #expect(long.length == page.utf16.count)
        #expect(long.head.utf16.count == MeasuringText.end)
        #expect(long.tail?.utf16.count == MeasuringText.end)
        #expect(long.checksum?.count == 8)
        #expect(long != MeasuringText(page + " "))
        #expect(MeasuringText(page) == long)
    }

    @Test func anExportAddsUpTheWholeFile() {
        let file = """
            RECORD format 1 · instrument 1 · written 2026-12-25 10:00:00.000
            == visit 1 · row 1c · 1 · marker ochre · armed: no probe · opened 2026-12-25 10:00:01.000 ==
                 12.0 STOP        passed: the desync recovery · at a place
              questions 3, of them by the app itself 1 · the first binding did not reach 0 of 9 questions and reports
            == end of visit 1 · row 1c · 1 · left · 2026-12-25 10:00:09.000 ==
            RECORD format 1 · instrument 1 · written 2026-12-25 10:01:00.000
            == visit 1 · row 1c · 2 · marker sable · armed: no probe · opened 2026-12-25 10:01:01.000 ==
              questions 4, of them by the app itself 0 · the first binding did not reach 2 of 11 questions and reports
            """
        let totals = MeasuringRecord.totals(of: file)
        #expect(totals == MeasuringRecord.Totals(opened: 2, ended: 1, bindingMisses: 2, bindingReads: 20, stops: 1))
    }
}
