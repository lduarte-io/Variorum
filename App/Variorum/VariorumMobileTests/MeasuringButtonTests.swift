//
//  MeasuringButtonTests.swift
//  VariorumMobileTests
//
//  VM-297 — the first probe's button: where it stands and where not, the row of icon doors
//  the same with it and without it, and its one change in each of its notes, which the
//  record tells as a change nobody asked for
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-78's piece 8).
//
//  Where UIKit leaves the caret after its replace call is a reading and not a rule, so the
//  tests print it from the record's line. Where the probe puts it back to is a rule.
//

import Foundation
import SwiftUI
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

/// The words of the lines of one kind, by the name after the time.
@MainActor
private func toldOf(_ name: String, in own: MeasuringTestRecord) -> [String] { toldOf(name, in: own.lines[...]) }

private nonisolated func toldOf(_ name: String, in lines: ArraySlice<String>) -> [String] {
    lines.compactMap { line in
        let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        guard cells.count == 3, Double(cells[0]) != nil, cells[1] == name else { return nil }
        return cells[2].trimmingCharacters(in: .whitespaces)
    }
}

/// A note of the sitting's text, in its table for what is named, and every probe's switch on but where one is off.
@MainActor
private func withAChangeableNote(
    _ change: MeasuringSmallChange?, probe: MeasuringProbe? = .smallChange, switchedOff: MeasuringProbe? = nil,
    blocks: [String] = ["Alpha first paragraph", "- Bravo second item", "Charlie last paragraph ochre grove"],
    _ body: @MainActor (AppSession, AppDatabase, MeasuringTestRecord, _ postID: String) async throws -> Void
) async throws {
    let own = try MeasuringTestRecord()
    defer { own.discard() }
    own.record.turnAll(on: true)
    if let switchedOff { own.record.turn(switchedOff, on: false) }
    try await MeasuringRecord.$inATest.withValue(own.record) {
        try await withEditorWorld { session, db in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: blocks)
            own.record.seeds.add(
                MeasuringSeededNote(row: "a test", marker: "ochre", probe: probe?.rawValue, change: change), postID: postID)
            try await body(session, db, own, postID)
        }
    }
}

// MARK: - The change

@MainActor
@Suite("VM-297 — the first probe's one change", .serialized)
struct MeasuringButtonTests {
    /// The caret stands at the second block's end, as in the sitting. The page keeps the keyboard, the change is asked for by
    /// nobody and is no write of the editor's, and no key is counted. After a change above it the caret stands where it
    /// stood in the words, after the one at the caret where UIKit left it; the next key lands there, and the library has it.
    @Test(arguments: [MeasuringSmallChange.sameLengthAbove, .longerAbove, .atTheCaret])
    func eachChange(_ change: MeasuringSmallChange) async throws {
        let word = NSRange(location: 6, length: 5)
        let (range, new, place) = switch change {
        case .sameLengthAbove: (word, "First", 41)
        case .longerAbove: (word, "very first", 46)
        case .atTheCaret: (NSRange(location: 41, length: 0), "now ", 45)
        }
        let isPutBack = change != .atTheCaret
        try await withAChangeableNote(change) { session, db, own, postID in
            let opening = try await Opening(session, postID: postID)
            let textView = opening.textView
            let recorder = try #require(opening.model.measuring)
            try #require(recorder.hasTheButton && textView.isFirstResponder)
            opening.caret(41)
            try #require(opening.model.index.range(ofEntryAt: 1).upperBound == 41, "the end of the list line")
            let before = opening.page as NSString
            let old = before.substring(with: range)
            // The recorder begins before the page has its words, so every visit tells the editor's first write.
            let written = toldOf("app", in: own)
            #expect(written.count == 1 && written.first?.hasPrefix("write 1 ") == true, "the first render alone: \(written)")

            recorder.changePressed()
            let after = before.replacingCharacters(in: range, with: new)
            #expect(opening.page == after)
            #expect(textView.isFirstResponder, "the page keeps the keyboard")
            let caret = textView.selectedRange, now = MeasuringWords.told(caret)
            #expect(caret == NSRange(location: place, length: 0))

            let made = "1, the button · the change is made · the caret ", asUIKitLeftIt = ", as UIKit left it"
            let said = toldOf("probe", in: own)
            let uikits = said.dropFirst().first.flatMap { line in
                line.hasPrefix(made) ? line.dropFirst(made.count).components(separatedBy: asUIKitLeftIt).first : nil
            } ?? "not told"
            print("button: \(change.rawValue), the caret (41,0) and then \(uikits), \(isPutBack ? "put back to" : "left at") \(now)")
            #expect((uikits != now) == isPutBack, "the record has UIKit's own place, and not the one the probe sets")
            var expected = [
                "1, the button · pressed, to change \(old.debugDescription) to \(new.debugDescription) at "
                    + "\(MeasuringWords.told(range)), \(change.rawValue) · the caret (41,0)",
                "\(made)\(uikits)\(asUIKitLeftIt) · the page holds the keyboard\(isPutBack ? "" : " · no caret is set")",
            ]
            if isPutBack { expected.append("1, the button · the caret is put back to where it was in the words · the caret \(now)") }
            #expect(said == expected)
            if isPutBack {
                let lines = own.lines
                let first = try #require(lines.firstIndex { $0.contains(made) })
                let second = try #require(lines.firstIndex { $0.contains(" · the caret is put back ") })
                try #require(first < second)
                let between = toldOf("selection", in: lines[first..<second])
                #expect(!between.isEmpty && between.allSatisfy { $0.hasPrefix(now + " · ") }, "the probe's own move: \(between)")
            }
            #expect(toldOf("asked", in: own).isEmpty && recorder.keyboardAsked == nil, "no key")
            #expect(toldOf("app", in: own) == written, "the press sets off no write of the editor's own")
            let changes = toldOf("change", in: own)
            #expect(changes.count == 1 && changes.first?.contains(" · NOT ASKED FOR · inside one block · ") == true)
            #expect(changes.first?.contains(" · page matches · ") == true)

            recorder.changePressed()
            #expect(opening.page == after, "once in a visit")
            #expect(toldOf("probe", in: own).last?.hasPrefix(
                "1, the button · pressed, and NOTHING IS CHANGED: the visit's one change is made already · the caret ") == true)
            #expect(toldOf("change", in: own).count == 1)

            #expect(measuringKey(textView, "x"))
            #expect(opening.page == (after as NSString).replacingCharacters(in: caret, with: "x"))
            #expect(recorder.keyboardAsked != nil)
            let blocks = opening.page.split(separator: "\n").map(String.init)
            await opening.leave()
            let stored = try await storedBlockTexts(db, postID: postID)
            #expect(stored == blocks)
        }
    }

    /// A press that finds nothing says why, and leaves the visit its one change.
    @Test func whereThereIsNothingToChange() async throws {
        try await withAChangeableNote(.longerAbove, blocks: ["Alpha firstly", "Beta first"]) { session, _, own, postID in
            let opening = try await Opening(session, postID: postID)
            let page = opening.page
            opening.caret(3)
            opening.model.measuring?.changePressed()
            #expect(opening.page == page)
            #expect(toldOf("probe", in: own)
                == ["1, the button · pressed, and NOTHING IS CHANGED: the first block has no word \"first\" · the caret (3,0)"])
            await opening.leave()
        }
        try await withAChangeableNote(.atTheCaret) { session, _, own, postID in
            let opening = try await Opening(session, postID: postID)
            let page = opening.page
            opening.textView.selectedRange = NSRange(location: 0, length: 5)
            opening.model.measuring?.changePressed()
            opening.textView.isEditable = false
            opening.model.measuring?.changePressed()
            #expect(opening.page == page)
            let said = toldOf("probe", in: own)
            #expect(said.first == "1, the button · pressed, and NOTHING IS CHANGED: a stretch is selected, and there is no caret "
                + "· the caret (0,5)")
            #expect(said.last?.contains(" NOTHING IS CHANGED: the page cannot be edited · ") == true)
            opening.textView.isEditable = true
            opening.caret(0)
            opening.model.measuring?.changePressed()
            #expect(opening.page == "now " + page)
            await opening.leave()
        }
    }

    // MARK: On the screen

    /// The app's own Write screen. The button stands right of the row's last door and over none of them, a finger's press of
    /// it makes the change and leaves the keyboard, and it goes with its visit; the six doors stand where they stood.
    @Test(arguments: [402.0, 393, 375])
    func theRowIsTheSameWithTheButtonAndWithoutIt(width: Double) async throws {
        try await withAChangeableNote(.sameLengthAbove) { session, _, own, postID in
            let (model, screen) = try await shown(session, postID, width: width)
            defer { screen.tearDown() }
            await settle(screen) { screen.element(labeled: "Change") != nil }
            let button = try #require(screen.element(labeled: "Change"), "\(screen.visibleLabels)").accessibilityFrame
            let with = try doors(of: screen)
            print("button: at \(width) wide \(button), the last door \(with[5])")
            #expect(button.maxX <= width && button.height >= 43.5 && button.width >= 43.5)
            #expect(abs(button.midY - with[5].midY) <= 0.5)
            #expect(button.minX >= with[5].maxX - (width < 390 ? 1.5 : 0), "it covers no door")

            let textView = try #require(model.textView)
            let held = textView.becomeFirstResponder()
            let page = textView.textStorage.string
            #expect(screen.activate("Change"))
            #expect(textView.textStorage.string == page.replacingOccurrences(of: "Alpha first", with: "Alpha First"))
            #expect(textView.isFirstResponder == held)
            #expect(toldOf("probe", in: own).count == 3)

            model.measuring?.end(why: "a test's")
            await settle(screen) { screen.element(labeled: "Change") == nil }
            #expect(screen.element(labeled: "Change") == nil)
            let without = try doors(of: screen)
            for (one, other) in zip(with, without) {
                #expect(abs(one.minX - other.minX) <= 0.1 && abs(one.minY - other.minY) <= 0.1 && one.size == other.size)
            }
        }
    }

    /// A note made for no probe, one made for the second, and one made for the first whose switch is off.
    @Test(arguments: [(nil, nil), (.keyboardBack, nil), (.smallChange, .smallChange)] as [(MeasuringProbe?, MeasuringProbe?)])
    func noOtherNoteHasIt(probe: MeasuringProbe?, switchedOff: MeasuringProbe?) async throws {
        try await withAChangeableNote(.sameLengthAbove, probe: probe, switchedOff: switchedOff) { session, _, own, postID in
            let (model, screen) = try await shown(session, postID, width: 402)
            defer { screen.tearDown() }
            await screen.settle(20)
            let recorder = try #require(model.measuring)
            #expect(!recorder.hasTheButton)
            _ = try doors(of: screen)
            #expect(screen.element(labeled: "Change") == nil)
            let page = model.textView?.textStorage.string
            recorder.changePressed()
            #expect(model.textView?.textStorage.string == page && toldOf("probe", in: own).isEmpty)
        }
    }

    private func shown(
        _ session: AppSession, _ postID: String, width: Double
    ) async throws -> (MobileEditorViewModel, HostedSurface<MobileWriteScreen>) {
        let model = MobileEditorViewModel(session: session, postID: postID)
        let screen = HostedSurface(
            MobileWriteScreen(session: session, postID: postID, editor: model), size: CGSize(width: width, height: 874))
        await settle(screen) { model.arrivalCount > 0 && (model.textView?.textStorage.length ?? 0) > 0 }
        // The screen's own arrival may run in no task of this test's, and then finds no record: a page shown again does.
        if model.measuring == nil { await model.arrive(focus: false) }
        try #require(model.measuring != nil)
        return (model, screen)
    }

    private func settle(_ screen: HostedSurface<MobileWriteScreen>, until isSo: @MainActor () -> Bool) async {
        for _ in 0..<300 where !isSo() { await screen.settle(1) }
    }

    private func doors(of screen: HostedSurface<MobileWriteScreen>) throws -> [CGRect] {
        try MobileNoteTopTests.rowDoors.map {
            try #require(screen.element(labeled: $0), "\($0): \(screen.visibleLabels)").accessibilityFrame
        }
    }
}

// MARK: - The rule by itself

@Suite("VM-297 — what the button changes")
struct MeasuringButtonRuleTests {
    @Test func theWordIsTheFirstBlocksOwn() {
        let page = "Alpha First, firstly\nfirst first" as NSString
        let above = MeasuringSmallChange.longerAbove, caret = NSRange(location: 4, length: 0)
        let none = MeasuringSmallChange.Found.nothing(why: "the first block has no word \"first\"")
        #expect(above.find(in: page, firstBlock: NSRange(location: 0, length: 20), caret: caret) == none)
        #expect(above.find(in: page, firstBlock: nil, caret: caret) == none)
        #expect(above.find(in: page, firstBlock: NSRange(location: 21, length: 11), caret: caret)
            == .edit(.longerAbove, NSRange(location: 21, length: 5), old: "first", new: "very first"))
        #expect(MeasuringSmallChange.atTheCaret.find(in: page, firstBlock: nil, caret: caret)
            == .edit(.atTheCaret, caret, old: "", new: "now "))
    }

    /// An end at or before the word's start stays, one at or after its end moves by what the change adds or takes, and one
    /// inside goes to the end of the new word.
    @Test func whereTheCaretIsPutBackTo() {
        func after(_ held: (Int, Int), _ new: String, _ change: MeasuringSmallChange = .longerAbove) -> NSRange? {
            change.selection(NSRange(location: held.0, length: held.1), onceChanged: NSRange(location: 6, length: 5), reads: new)
        }
        let places: [(held: (Int, Int), new: String, place: (Int, Int))] = [
            ((41, 0), "First", (41, 0)), ((41, 0), "very first", (46, 0)), ((41, 0), "one", (39, 0)),
            ((3, 0), "very first", (3, 0)), ((6, 0), "very first", (6, 0)), ((11, 0), "very first", (16, 0)),
            ((8, 0), "very first", (16, 0)), ((8, 0), "First", (11, 0)), ((7, 3), "very first", (16, 0)),
            ((0, 6), "very first", (0, 6)), ((11, 4), "very first", (16, 4)), ((3, 10), "very first", (3, 15)),
            ((3, 6), "very first", (3, 13)), ((9, 10), "very first", (16, 8)), ((6, 5), "very first", (6, 10)),
        ]
        for (held, new, place) in places {
            #expect(after(held, new) == NSRange(location: place.0, length: place.1), "\(held), to \(new)")
        }
        #expect(after((41, 0), "First", .sameLengthAbove) == NSRange(location: 41, length: 0))
        #expect(after((41, 0), "now ", .atTheCaret) == nil, "no caret is set there")
    }

    /// Every note the sitting makes for it has a change it can make.
    @Test func eachOfTheSittingsNotesHasItsChange() {
        let notes = MeasuringList.sitting(longWords: 60).notes.filter { $0.probe == .smallChange }
        #expect(notes.map(\.change) == [.sameLengthAbove, .longerAbove, .atTheCaret])
        for note in notes {
            guard case .blocks(let texts) = note.body, let first = texts.first as NSString? else {
                Issue.record("a note of blocks")
                continue
            }
            let found = note.change?.find(
                in: first, firstBlock: NSRange(location: 0, length: first.length), caret: NSRange(location: 0, length: 0))
            if case .edit = found {} else { Issue.record("\(String(describing: found))") }
        }
    }
}
