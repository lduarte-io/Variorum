//
//  MeasuringSheetTests.swift
//  VariorumMobileTests
//
//  VM-297 — the takes sheet as it closes, by each of its roads, and what iOS tells of the
//  keyboard meanwhile (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-78's piece 2).
//
//  The two seconds after a closing are in the test's hand. What the app itself did at a
//  closing is read by the test in the same turn, so that a line is held against the page
//  and not against what the page is thought to be.
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

/// The words of the lines of one kind, by the name after the time.
private func told(_ name: String, in lines: [String]) -> [String] {
    lines.compactMap { line in
        let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        guard cells.count == 3, Double(cells[0]) != nil, cells[1] == name else { return nil }
        return cells[2].trimmingCharacters(in: .whitespaces)
    }
}

/// How the page stood at each closing of the sheet, right after the sheet's own work and in the same turn.
@MainActor
private final class Closings {
    private(set) var seen: [(caret: NSRange, holds: Bool)] = []

    init(of opening: Opening) {
        let browser = opening.model.takesBrowser
        let render = browser.onChanged
        var wasOpen = browser.isOpen
        browser.onChanged = { [weak self, weak browser, weak page = opening.textView] in
            render?()
            guard let self, let browser, let page else { return }
            if wasOpen, !browser.isOpen { self.seen.append((page.selectedRange, page.isFirstResponder)) }
            wasOpen = browser.isOpen
        }
    }
}

/// Who holds the keyboard and whether the page can be edited, after each step of a script.
@MainActor
private final class Held {
    var lines: [String] = []
}

/// The made-up note of these tests, open in the posture a phone types in, on `own`; in its table if `seeded`.
@MainActor
private func withTheNoteOpen(
    _ own: MeasuringTestRecord, seeded: Bool = true, _ body: @MainActor (Opening, AppSession) async throws -> Void
) async throws {
    try await MeasuringRecord.$inATest.withValue(own.record) {
        try await withEditorWorld { session, _ in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: ["Alpha beta.", "Second block prose."])
            if seeded { own.record.seeds.add(.forATest, postID: postID) }
            let opening = try await Opening(session, postID: postID)
            #expect((opening.model.measuring != nil) == seeded)
            try await body(opening, session)
        }
    }
}

extension Opening {
    /// The takes door at a caret, and long enough after it for the sheet.
    fileprivate func openTheSheet(at location: Int) async throws {
        caret(location)
        model.openTakesBrowserAtCaret()
        try #require(model.takesBrowser.isOpen, "the sheet opened")
        try await Task.sleep(for: .milliseconds(40))
    }
}

// MARK: - The hosted tests

@MainActor
@Suite("VM-297 — the takes sheet as it closes, and the keyboard", .serialized)
struct MeasuringSheetTests {
    /// The caret as the sheet opened and the caret now are two readings, and so are the closing and the two seconds later:
    /// the test moves the one between the first two, and gives the page the keyboard between the last.
    @Test func aClosingByHandIsToldAtOnceAndTwoSecondsLater() async throws {
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) })
        defer { own.discard() }
        try await withTheNoteOpen(own) { opening, _ in
            let closings = Closings(of: opening)
            try await opening.openTheSheet(at: 14)
            #expect(told("sheet", in: own.lines).isEmpty, "an open sheet has not closed")
            opening.caret(3)
            await opening.model.takesBrowser.close()

            try #require(closings.seen.count == 1)
            let page = closings.seen[0]
            #expect(page.caret != NSRange(location: 14, length: 0), "the two carets can be told apart")
            #expect(!page.holds)
            #expect(told("sheet", in: own.lines) == [
                "closing 1 · by Done or a tap on the dimmed page · the caret as the sheet opened (14,0), "
                    + "now \(MeasuringWords.told(page.caret)) · the page does not hold the keyboard",
            ])
            opening.model.takesBrowser.onChanged?()
            #expect(told("sheet", in: own.lines).count == 1, "a closed sheet drawn again has not closed again")
            await settleEditor(until: { !waits.asked.isEmpty })
            #expect(waits.asked == [.seconds(2)])

            #expect(opening.textView.becomeFirstResponder())
            waits.timeIsUp()
            await settleEditor(until: { told("sheet", in: own.lines).count == 2 })
            let later = told("sheet", in: own.lines)
            #expect(later.count == 2)
            #expect(later.last?.hasPrefix("after closing 1, two seconds later · ") == true)
            #expect(later.last?.hasSuffix(" · the page holds the keyboard") == true)

            await opening.leave()
            #expect(told("sheet", in: own.lines) == later, "once for each closing")
        }
        for line in own.lines { print("sheet: \(line)") }
        // UIKit's own notice of the page, which took the keyboard as the note opened. Whether one comes as the page gives it
        // up to the sheet is iOS's to say, since the page is made unable to be edited first: the lines above have it.
        #expect(told("editing", in: own.lines).first == "the page's own editing begins")
    }

    /// The block the sheet stands on is deleted in the library, and the editor reads the note again.
    @Test func aClosingBecauseItsBlockWentSaysSo() async throws {
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) })
        defer { own.discard() }
        try await withTheNoteOpen(own) { opening, session in
            let closings = Closings(of: opening)
            try await opening.openTheSheet(at: 14)
            let block = try #require(opening.model.takesBrowser.openBlockID)
            try await session.runner.run { ops in try ops.deleteBlock(block) }
            await opening.model.refreshTakesFromStore()

            try #require(closings.seen.count == 1, "the sheet closed by itself")
            let page = closings.seen[0]
            #expect(told("sheet", in: own.lines) == [
                "closing 1 · BECAUSE ITS BLOCK WENT · the caret as the sheet opened (14,0), "
                    + "now \(MeasuringWords.told(page.caret)) · \(MeasuringWords.pageHolds(page.holds))",
            ])

            // The next closing has a road, a caret and a number of its own.
            try await opening.openTheSheet(at: 2)
            await opening.model.takesBrowser.close()
            #expect(told("sheet", in: own.lines).last?.hasPrefix(
                "closing 2 · by Done or a tap on the dimmed page · the caret as the sheet opened (2,0), ") == true)
            await opening.leave()
        }
    }

    /// The visit writes how it stood then, before its closing lines. After it nothing waits, and nothing is heard: the page
    /// gives the keyboard up once the visit is over, and that leaves no line.
    @Test func aVisitLeftInsideTheTwoSeconds() async throws {
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) })
        defer { own.discard() }
        try await withTheNoteOpen(own) { opening, _ in
            try await opening.openTheSheet(at: 14)
            await opening.model.takesBrowser.close()
            await settleEditor(until: { !waits.asked.isEmpty })
            #expect(opening.textView.becomeFirstResponder())
            await opening.leave()
            await settleEditor(until: { waits.calledOff == 1 })
            #expect(waits.calledOff == 1, "the wait went with the visit")
        }
        let lines = own.lines
        let look = try #require(lines.firstIndex { $0.contains("after closing 1, ") })
        let end = try #require(lines.firstIndex { $0.hasPrefix("== end of visit 1 ") })
        #expect(lines[look].contains("AS THE VISIT ENDED, before the two seconds were over · "))
        #expect(look < end)
        #expect(told("sheet", in: lines).count == 2)
        for kind in ["sheet", "keyboard", "editing"] {
            #expect(told(kind, in: Array(lines[end...])).isEmpty, "\(kind), after the visit")
        }
    }

    /// Through the whole visit and no longer, and of this page's editing alone. The center is the test's, so none but the
    /// test's notices come.
    @Test func iOSsNoticesAreWrittenWhileTheVisitLasts() async throws {
        let center = NotificationCenter()
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) }, notices: center)
        defer { own.discard() }
        try await withTheNoteOpen(own) { opening, _ in
            let page = opening.textView
            try #require(page.isFirstResponder)
            @MainActor func postThemAll() {
                for name in [
                    UIResponder.keyboardWillShowNotification, UIResponder.keyboardDidShowNotification,
                    UIResponder.keyboardWillHideNotification, UIResponder.keyboardDidHideNotification,
                ] { center.post(name: name, object: nil) }
                center.post(name: UITextView.textDidBeginEditingNotification, object: page)
                center.post(name: UITextView.textDidEndEditingNotification, object: page)
                center.post(name: UITextView.textDidBeginEditingNotification, object: UITextView())
            }
            #expect(told("keyboard", in: own.lines).isEmpty && told("editing", in: own.lines).isEmpty)
            postThemAll()
            #expect(told("keyboard", in: own.lines) == [
                "it will show · the page holds the keyboard", "it did show · the page holds the keyboard",
                "it will hide · the page holds the keyboard", "it did hide · the page holds the keyboard",
            ])
            #expect(told("editing", in: own.lines) == ["the page's own editing begins", "the page's own editing ends"])

            // Where the keyboard is, two seconds after a closing, is what the last notice said.
            try await opening.openTheSheet(at: 14)
            await opening.model.takesBrowser.close()
            center.post(name: UIResponder.keyboardDidShowNotification, object: nil)
            waits.timeIsUp()
            await settleEditor(until: { told("sheet", in: own.lines).count == 2 })
            #expect(told("sheet", in: own.lines).last
                == "after closing 1, two seconds later · the keyboard is up · the page does not hold the keyboard")

            // Held past its visit, so that what is not heard any more is not so only because the recorder has gone.
            let recorder = try #require(opening.model.measuring)
            await opening.leave()
            #expect(opening.model.measuring == nil)
            let before = told("keyboard", in: own.lines) + told("editing", in: own.lines)
            postThemAll()
            #expect(told("keyboard", in: own.lines) + told("editing", in: own.lines) == before)
            withExtendedLifetime(recorder) {}
        }
    }

    /// A note the build did not seed, with Record on: its sheet closes, and nothing is written, waited for or heard.
    @Test func inANoteOutsideTheTableNothingIsWritten() async throws {
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) })
        defer { own.discard() }
        try await withTheNoteOpen(own, seeded: false) { opening, _ in
            let closings = Closings(of: opening)
            try await opening.openTheSheet(at: 14)
            await opening.model.takesBrowser.close()
            #expect(closings.seen.count == 1)
            try await Task.sleep(for: .milliseconds(100))
            await opening.leave()
        }
        #expect(own.lines.isEmpty)
        #expect(waits.asked.isEmpty)
    }

    /// The same sheet with the recorder on and off: who holds the keyboard, whether the page can be edited, the caret at each
    /// closing, the page, the saves and the storage's reports.
    @Test func theRecorderOnAndOffGiveTheSameSheet() async throws {
        try await expectTheRecorderChangesNothing("the sheet") {
            try await playedWithTheSheet(nil)
        } on: { turn in
            // The wait after a closing runs out inside the script, so that what it does is compared too.
            let own = try MeasuringTestRecord(sleep: { _ in try await Task.sleep(for: .milliseconds(10)) })
            defer { own.discard() }
            let reading = try await MeasuringRecord.$inATest.withValue(own.record) { try await playedWithTheSheet(own) }
            let sheet = told("sheet", in: own.lines)
            #expect(sheet.count == 4, "turn \(turn): the recorder was there, at both closings and after both; \(sheet)")
            #expect(sheet.filter { $0.contains(", two seconds later · ") }.count == 2)
            return reading
        }
    }

    /// Opens the note, closes the sheet by hand and by its block's going, types a letter after each, and leaves.
    private func playedWithTheSheet(_ own: MeasuringTestRecord?) async throws -> EditorReading {
        try await withEditorWorld { session, db in
            session.status.dismissAfter = .seconds(120)
            let postID = try await makePost(session, blocks: ["Alpha beta.", "Second block prose.", "Third."])
            own?.record.seeds.add(.forATest, postID: postID)
            let opening = try await Opening(session, postID: postID)
            #expect((opening.model.measuring != nil) == (own != nil))
            let textView = opening.textView
            let follower = try #require(ReportFollower(textView.textStorage))
            let closings = Closings(of: opening)
            let held = Held()
            @MainActor func note(_ name: String) {
                opening.note(name)
                held.lines.append(
                    "\(name): holds the keyboard \(textView.isFirstResponder), can be edited \(textView.isEditable)")
            }
            @MainActor func goOnTyping() async throws {
                _ = textView.becomeFirstResponder()
                try await Task.sleep(for: .milliseconds(400))
                opening.caret(5)
                try await opening.act("a letter") { measuringKey(textView, "x") }
                note("typed again")
            }

            try await opening.openTheSheet(at: 14)
            note("the sheet is open")
            await opening.model.takesBrowser.close()
            note("closed by hand")
            try await Task.sleep(for: .milliseconds(100))
            note("a while after it")
            try await goOnTyping()

            try await opening.openTheSheet(at: textView.textStorage.length)
            let block = try #require(opening.model.takesBrowser.openBlockID)
            try await session.runner.run { ops in try ops.deleteBlock(block) }
            await opening.model.refreshTakesFromStore()
            #expect(!opening.model.takesBrowser.isOpen)
            note("closed because its block went")
            try await Task.sleep(for: .milliseconds(100))
            note("a while after that")
            try await goOnTyping()
            await opening.leave()

            let texts = try await storedBlockTexts(db, postID: postID)
            let saves = try await savedRows(db)
            var reading = EditorReading()
            reading.parts = [
                ("states", opening.states),
                ("the keyboard", held.lines),
                ("closings", closings.seen.map { "caret \($0.caret), holds the keyboard \($0.holds)" }),
                ("reports", follower.reports),
                ("stored texts", texts.map(\.debugDescription)),
                ("saves", saves),
            ]
            return reading
        }
    }
}

// MARK: - The words

@Suite("VM-297 — the takes sheet as it closes: the words")
struct MeasuringSheetWordsTests {
    @Test func whereTheKeyboardIs() {
        let said: [(MeasuringKeyboardNotice?, String)] = [
            (.willShow, "the keyboard is on its way up"), (.didShow, "the keyboard is up"),
            (.willHide, "the keyboard is on its way down"), (.didHide, "the keyboard is down"),
            (nil, "iOS has said nothing of the keyboard in this visit"),
        ]
        for (last, words) in said { #expect(MeasuringKeyboardNotice.whereItIs(after: last) == words) }
    }

    /// What could not be known is said to be unknown.
    @Test func whatIsNotKnownIsSaid() {
        let closed = MeasuringSheetClosed(
            number: 3, road: nil, caretAsItOpened: nil, caret: nil, pageHoldsTheKeyboard: nil)
        #expect(closed.words
            == "closing 3 · by a road that was not seen · the caret as the sheet opened not known, now not known · "
                + "whether the page holds the keyboard is not known, the page had gone")
        let holding = MeasuringSheetClosed(
            number: 1, road: .byHand, caretAsItOpened: NSRange(location: 4, length: 2),
            caret: NSRange(location: 4, length: 0), pageHoldsTheKeyboard: true)
        #expect(holding.words
            == "closing 1 · by Done or a tap on the dimmed page · the caret as the sheet opened (4,2), now (4,0) · "
                + "the page holds the keyboard")
    }
}
