//
//  MeasuringKeyboardBackTests.swift
//  VariorumMobileTests
//
//  VM-297 — the second probe: the page has the keyboard and its caret again as the takes
//  sheet closes, in the note made for it and in no other
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-78's piece 9).
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

/// A note of three blocks open in the posture a phone types in, its record with every switch on but where one is off, and
/// the two seconds after a closing in the test's hand.
@MainActor
private struct NoteWithTakes {
    let own: MeasuringTestRecord
    let waits: MeasuringWaits
    let opening: Opening
    let db: AppDatabase
    let postID: String

    func told(_ name: String) -> [String] {
        own.lines.compactMap { line in
            let cells = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
            guard cells.count == 3, Double(cells[0]) != nil, cells[1] == name else { return nil }
            return cells[2].trimmingCharacters(in: .whitespaces)
        }
    }

    /// Takes at one caret, the page's caret then put at another if one is named, and Done.
    func openAndClose(at location: Int, movedTo other: Int? = nil) async throws {
        opening.caret(location)
        opening.model.openTakesBrowserAtCaret()
        try #require(opening.model.takesBrowser.isOpen && !opening.textView.isFirstResponder)
        try await Task.sleep(for: .milliseconds(40))
        if let other { opening.caret(other) }
        await opening.model.takesBrowser.close()
    }

    static func open(
        madeFor probe: MeasuringProbe?, switchedOff: MeasuringProbe? = nil, _ body: @MainActor (Self) async throws -> Void
    ) async throws {
        let waits = MeasuringWaits()
        let own = try MeasuringTestRecord(sleep: { try await waits.sleep($0) })
        defer { own.discard() }
        own.record.turnAll(on: true)
        if let switchedOff { own.record.turn(switchedOff, on: false) }
        try await MeasuringRecord.$inATest.withValue(own.record) {
            try await withEditorWorld { session, db in
                session.status.dismissAfter = .seconds(120)
                let postID = try await makePost(session, blocks: ["Alpha beta.", "Second block prose.", "Third."])
                own.record.seeds.add(
                    MeasuringSeededNote(row: "a test", marker: "ochre", probe: probe?.rawValue), postID: postID)
                let opening = try await Opening(session, postID: postID)
                try await body(Self(own: own, waits: waits, opening: opening, db: db, postID: postID))
            }
        }
    }
}

@MainActor
@Suite("VM-297 — the second probe: the keyboard given back", .serialized)
struct MeasuringKeyboardBackTests {
    /// Two closings in one visit, each with a caret of its own: at the first the caret has moved and is set back, at the
    /// second it has not. A closing with no opening before it then has neither the road nor the caret of the one before.
    @Test func thePageHasTheKeyboardAndItsCaretAfterDone() async throws {
        try await NoteWithTakes.open(madeFor: .keyboardBack) { note in
            let textView = note.opening.textView
            let recorder = try #require(note.opening.model.measuring)
            try await note.openAndClose(at: 14, movedTo: 3)
            #expect(textView.isFirstResponder)
            #expect(textView.selectedRange == NSRange(location: 14, length: 0))
            #expect(note.told("sheet").first?.hasSuffix(" · the page does not hold the keyboard") == true, "as it closed")
            #expect(note.told("probe").count == 1)
            #expect(note.told("probe").first?.hasPrefix("2, the keyboard given back · the page took it · the caret ") == true)
            #expect(note.told("probe").first?.hasSuffix(" and is set back to (14,0)") == true)

            await settleEditor(until: { !note.waits.asked.isEmpty })
            note.waits.timeIsUp()
            await settleEditor(until: { note.told("sheet").count == 2 })
            #expect(note.told("sheet").last?.hasSuffix(
                " · the page holds the keyboard · the caret is where the probe left it, (14,0)") == true)
            #expect(measuringKey(textView, "x"))
            #expect(note.opening.page.hasPrefix("Alpha beta.\nSexcond block"))

            try await note.openAndClose(at: 2)
            #expect(textView.isFirstResponder && textView.selectedRange == NSRange(location: 2, length: 0))
            #expect(note.told("sheet").last?.contains(" · the caret as the sheet opened (2,0), now ") == true)
            #expect(note.told("probe").count == 2)

            recorder.takesClosed()
            #expect(note.told("sheet").last?.hasPrefix(
                "closing 3 · by a road that was not seen · the caret as the sheet opened not known, now (2,0) · ") == true)
            #expect(note.told("probe").last == "2, the keyboard given back · the page took it · "
                + "the caret as the sheet opened is not known, and it stays at (2,0)")
            for line in note.own.lines where line.contains(" probe ") || line.contains(" sheet ") { print("back: \(line)") }
            await note.opening.leave()
            let stored = try await storedBlockTexts(note.db, postID: note.postID)
            #expect(stored == ["Alpha beta.", "Sexcond block prose.", "Third."])
        }
    }

    /// A note made for no probe and one made for another, with every switch on, and the probe's own note with its switch off:
    /// today's answer, and no word of a probe.
    @Test(arguments: [(nil, nil), (.smallChange, nil), (.keyboardBack, .keyboardBack)] as [(MeasuringProbe?, MeasuringProbe?)])
    func noOtherNoteHasItBack(probe: MeasuringProbe?, switchedOff: MeasuringProbe?) async throws {
        try await NoteWithTakes.open(madeFor: probe, switchedOff: switchedOff) { note in
            try await note.openAndClose(at: 14, movedTo: 3)
            #expect(!note.opening.textView.isFirstResponder)
            #expect(note.opening.textView.selectedRange != NSRange(location: 14, length: 0), "nobody set it")
            await settleEditor(until: { !note.waits.asked.isEmpty })
            note.waits.timeIsUp()
            await settleEditor(until: { note.told("sheet").count == 2 })
            #expect(note.told("sheet").last?.hasSuffix(" · the page does not hold the keyboard") == true)
            #expect(note.told("probe").isEmpty)
            await note.opening.leave()
        }
    }
}
