//
//  MeasuringListTests.swift
//  VariorumMobileTests
//
//  VM-297 — the sitting's notes read as a table: every title in its order, every
//  fixture's paragraphs, which note is for which probe, cue and change, and the marker
//  words (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.4, D-11, D-27, D-28,
//  D-56).
//

import Foundation
import Testing
import VariorumCore
@testable import VariorumMobile

@Suite("VM-297 — the sitting's notes, as a table")
struct MeasuringListTests {
    private let list = MeasuringList.sitting()

    @Test func everyTitleInItsOrder() {
        #expect(list.notes.map(\.title) == [
            "warm-up", "S",
            "1a · 1", "1a · 2", "1a · 3", "1a · 4", "1a · 5", "1a+",
            "1b", "1b+",
            "1c · 1", "1c · 2", "1c · 3", "1c · 4", "1c · 5", "1c · 4 spare", "1c · 5 spare",
            "1e · 1", "1e · 2", "1e · 3", "1e · 4",
            "1f · 1", "1f · 2",
            "1a++", "held Backspace", "1d", "1h", "1h spare", "long",
        ])
        #expect(list.notes.count == 29)
    }

    @Test func everyFixturesParagraphs() {
        let t = ["Alpha first paragraph", "- Bravo second item", "Charlie last paragraph ochre grove"]
        let c = ["Alpha one", "Beta two", "Gamma three ochre grove"]
        let others: [String: [String]] = [
            "warm-up": ["Tea is poured by the ochre grove"],
            "1e · 4": ["Alpha first paragraph ochre grove", "- Delta first item"],
            "1f · 1": c, "1h": c, "1h spare": c,
            "1f · 2": ["Alpha locked paragraph", "Beta open paragraph ochre grove"],
            "held Backspace": [
                "First one ochre grove", "Second two",
                "Third three goes on for a while, past an old wall and a low gate, until it comes down to the water at last",
            ],
        ]
        for note in list.notes where note.title != "long" {
            #expect(note.paragraphs(marker: "ochre") == others[note.title] ?? t, "\(note.title)")
        }
        // The one with a locked paragraph, and nothing else of its kind.
        #expect(list.notes.filter { if case .lockedAbove = $0.body { true } else { false } }.map(\.title) == ["1f · 2"])
        // Two or three lines on a phone.
        #expect((90...130).contains(others["held Backspace"]?.last?.count ?? 0))
    }

    @Test func theLongNote() throws {
        let long = try #require(list.notes.last)
        #expect(long.body == .long(words: 100_000))
        let paragraphs = long.paragraphs(marker: "ochre")
        #expect(paragraphs.first?.hasSuffix(". ochre grove") == true)
        #expect(paragraphs.dropFirst().prefix(3) == ["Alpha one", "Beta two", "Gamma three"])
        #expect(paragraphs.count > 1_000)
        #expect(paragraphs.allSatisfy { !$0.contains("\n") && !$0.isEmpty })
        let words = paragraphs.reduce(0) { $0 + $1.split(separator: " ").count }
        #expect(words >= 100_000 && words < 101_000, "\(words)")
        #expect(long.paragraphs(marker: "ochre") == paragraphs, "the same at every asking")
        // One block for each paragraph, whatever they are stored in lots of.
        #expect(SegmentationRules.bulkSegments(paragraphs.joined(separator: "\n"), mode: .paragraph) == paragraphs)
    }

    /// Every note that is for a probe, waits for a cue or has a small change, and no other.
    @Test func whichNoteIsForWhat() {
        let said = list.notes.compactMap { note -> String? in
            let cells = [note.probe?.rawValue, note.cue?.rawValue, note.change?.rawValue].compactMap(\.self)
            return cells.isEmpty ? nil : ([note.title] + cells).joined(separator: " | ")
        }
        #expect(said == [
            "1a+ | the idle clock",
            "1c · 2 | the idle clock",
            "1c · 3 | the idle clock",
            "1c · 4 | probe 3 | the idle clock, then the writer's release",
            "1c · 5 | probe 3 | the idle clock",
            "1c · 4 spare | probe 3 | the idle clock, then the writer's release",
            "1c · 5 spare | probe 3 | the idle clock",
            "1e · 1 | probe 1 | the same length, above the caret",
            "1e · 2 | probe 1 | longer, above the caret",
            "1e · 3 | probe 1 | at the caret",
            "1d | probe 2",
            "1h | probe 3 | a selection standing still",
            "1h spare | probe 3 | a selection standing still",
        ])
    }

    /// One marker in each note, once in it, none in two notes, and none that a fixture or the long prose has of its own.
    @Test func oneMarkerEachAndNoneTwice() {
        #expect(Set(MeasuringList.markers).count == MeasuringList.markers.count)
        #expect(MeasuringList.markers.count >= 3 * list.notes.count)

        var ids = 0
        let entries = list.entries(markersUsed: 0) { ids += 1; return "\(ids)" }
        #expect(entries.map(\.id) == (1...29).map(String.init))
        #expect(entries.map(\.title) == list.notes.map(\.title))
        #expect(Set(entries.map(\.marker)).count == entries.count)

        let markers = Set(MeasuringList.markers)
        for (note, entry) in zip(list.notes, entries) {
            let words = note.paragraphs(marker: entry.marker).joined(separator: " ")
                .split(whereSeparator: { !$0.isLetter }).map { $0.lowercased() }
            #expect(words.filter(markers.contains) == [entry.marker], "\(note.title)")
        }
    }

    @Test func aLaterMakingTakesTheNextMarkers() {
        let first = list.entries(markersUsed: 0) { "" }.map(\.marker)
        let second = list.entries(markersUsed: 29) { "" }.map(\.marker)
        #expect(Set(first).isDisjoint(with: second))
        #expect(first + second == Array(MeasuringList.markers.prefix(58)))
        // Where the words run out they begin again, and no note of one making shares one.
        let last = list.entries(markersUsed: MeasuringList.markers.count - 3) { "" }.map(\.marker)
        #expect(Set(last).count == last.count)
        #expect(last.dropFirst(3).first == MeasuringList.markers.first)
    }
}
