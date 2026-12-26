//
//  MeasuringList.swift
//  VariorumMobile
//
//  VM-297 — THE SITTING'S NOTES, AS ONE VALUE: what each is called, what stands in it,
//  and what it is for. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring branch).
//
//  The making (`MeasuringSitting`) and the table (`MeasuringTable`) are made from this
//  value and from nothing else, so a note is added by one entry here, in its place.
//
//  THE MARKER is a word a copy has to itself, so that a note opened again is known for
//  the right one. It stands before a fixed last word, away from what the row edits: in
//  the last paragraph as a rule, and in the first where the row works at the note's end
//  or takes its last paragraphs away.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.4, P6, D-11, D-27, D-28 and D-56.)
//

#if MEASURING_BUILD

import Foundation
import VariorumCore

nonisolated struct MeasuringPlannedNote: Equatable, Sendable {
    enum Body: Equatable, Sendable {
        /// One block for each.
        case blocks([String])
        /// Two blocks, the take of the upper one locked.
        case lockedAbove(String, String)
        /// The long note, of so many words of made-up prose.
        case long(words: Int)
    }

    /// The row as the sitting names it: "1c".
    let row: String
    /// Which copy it is; nil where the row has one.
    let copy: Int?
    let isSpare: Bool
    let body: Body
    let probe: MeasuringProbe?
    let cue: MeasuringCue?
    let change: MeasuringSmallChange?

    /// The note's title in the book: "1c · 4 spare".
    var title: String {
        row + (copy.map { " · \($0)" } ?? "") + (isSpare ? " spare" : "")
    }

    /// Where the marker goes in a paragraph of a body.
    static let markerPlace = "<marker>"

    /// The note's paragraphs, one block each, with its marker in its place. For the long note this makes all of its words,
    /// so it is asked for off the main thread.
    func paragraphs(marker: String) -> [String] {
        switch body {
        case .blocks(let texts): texts.map { Self.placed(marker, in: $0) }
        case .lockedAbove(let upper, let lower): [upper, lower].map { Self.placed(marker, in: $0) }
        case .long(let words): MeasuringList.longParagraphs(words: words, marker: marker)
        }
    }

    private static func placed(_ marker: String, in text: String) -> String {
        text.replacingOccurrences(of: markerPlace, with: marker)
    }
}

nonisolated struct MeasuringList: Equatable, Sendable {
    /// In the book's order, which is the sitting's.
    let notes: [MeasuringPlannedNote]

    // MARK: The fixtures

    /// The word after every marker.
    static let lastWord = "grove"
    private static let marked = "\(MeasuringPlannedNote.markerPlace) \(lastWord)"

    private static let t = MeasuringPlannedNote.Body.blocks([
        "Alpha first paragraph", "- Bravo second item", "Charlie last paragraph \(marked)",
    ])
    private static let c = MeasuringPlannedNote.Body.blocks(["Alpha one", "Beta two", "Gamma three \(marked)"])
    /// It ends in the list line, where its row works.
    private static let l = MeasuringPlannedNote.Body.blocks(["Alpha first paragraph \(marked)", "- Delta first item"])
    private static let p = MeasuringPlannedNote.Body.lockedAbove("Alpha locked paragraph", "Beta open paragraph \(marked)")
    /// The last paragraph is two or three lines long, so that a Backspace held at its end is taking whole words by the time
    /// it comes to the edge above.
    private static let heldBackspace = MeasuringPlannedNote.Body.blocks([
        "First one \(marked)", "Second two",
        "Third three goes on for a while, past an old wall and a low gate, until it comes down to the water at last",
    ])
    private static let warmUp = MeasuringPlannedNote.Body.blocks(["Tea is poured by the \(marked)"])

    // MARK: The order

    private static func note(
        _ row: String, copy: Int? = nil, spare: Bool = false, _ body: MeasuringPlannedNote.Body,
        probe: MeasuringProbe? = nil, cue: MeasuringCue? = nil, change: MeasuringSmallChange? = nil
    ) -> MeasuringPlannedNote {
        MeasuringPlannedNote(
            row: row, copy: copy, isSpare: spare, body: body, probe: probe, cue: cue, change: change)
    }

    /// `longWords`: the long note's length, less in a test that is about something else.
    static func sitting(longWords: Int = 100_000) -> MeasuringList {
        var notes = [note("warm-up", warmUp), note("S", t)]
        for copy in 1...5 { notes.append(note("1a", copy: copy, t)) }
        notes.append(note("1a+", t, cue: .idleClock))
        notes.append(note("1b", t))
        notes.append(note("1b+", t))
        // The first is a bare Return, with nothing for the clock to make. Two are at rest and two are held; each held one
        // has a spare, for a pass whose timing was spoiled.
        notes.append(note("1c", copy: 1, t))
        for copy in 2...3 { notes.append(note("1c", copy: copy, t, cue: .idleClock)) }
        for spare in [false, true] {
            notes.append(note("1c", copy: 4, spare: spare, t, probe: .heldWriter, cue: .idleClockThenRelease))
            notes.append(note("1c", copy: 5, spare: spare, t, probe: .heldWriter, cue: .idleClock))
        }
        notes.append(note("1e", copy: 1, t, probe: .smallChange, change: .sameLengthAbove))
        notes.append(note("1e", copy: 2, t, probe: .smallChange, change: .longerAbove))
        notes.append(note("1e", copy: 3, t, probe: .smallChange, change: .atTheCaret))
        notes.append(note("1e", copy: 4, l))
        notes.append(note("1f", copy: 1, c))
        notes.append(note("1f", copy: 2, p))
        notes.append(note("1a++", t))
        notes.append(note("held Backspace", heldBackspace))
        notes.append(note("1d", t, probe: .keyboardBack))
        for spare in [false, true] {
            notes.append(note("1h", spare: spare, c, probe: .heldWriter, cue: .stillSelection))
        }
        notes.append(note("long", .long(words: longWords)))
        return MeasuringList(notes: notes)
    }

    // MARK: The long note

    /// Made-up prose, the same at every making but for the marker, which closes the first paragraph. The second, third and
    /// fourth are the three short ones, so that they are reached with no scrolling and stand above all the rest.
    static func longParagraphs(words: Int, marker: String) -> [String] {
        var paragraphs = MobilePerfFixtureSeeder.megaProse(targetWords: words)
            .flatMap { $0.text.split(separator: "\n").map(String.init) }
        guard !paragraphs.isEmpty else { return [] }
        paragraphs[0] += " \(marker) \(lastWord)"
        paragraphs.insert(contentsOf: ["Alpha one", "Beta two", "Gamma three"], at: 1)
        return paragraphs
    }

    // MARK: The markers

    /// Ordinary words, each once. None stands in a fixture, nor in the long note's prose.
    static let markers = [
        "ochre", "walnut", "copper", "velvet", "marble", "saffron", "thistle", "lantern", "pebble", "cedar", "ribbon",
        "harvest", "meadow", "candle", "willow", "feather", "granite", "clover", "barrel", "orchard", "basket",
        "blanket", "bridge", "button", "cabin", "canal", "carpet", "castle", "cellar", "cherry", "chimney", "circle",
        "cobalt", "coral", "cotton", "cradle", "crystal", "curtain", "daisy", "desert", "dragon", "drum", "eagle",
        "ember", "falcon", "fern", "fiddle", "flint", "forest", "fossil", "fountain", "galley", "ginger", "glacier",
        "goblet", "hammer", "hazel", "helmet", "heron", "hollow", "honey", "indigo", "island", "ivory", "jacket",
        "jasmine", "kettle", "ladder", "lagoon", "lemon", "lilac", "linen", "magnet", "maple", "mirror", "mustard",
        "needle", "nettle", "nutmeg", "olive", "onyx", "otter", "paddle", "parcel", "pepper", "pigeon", "pillow",
        "plum", "pocket", "poplar", "prairie", "quarry", "quartz", "rabbit", "raven", "reed", "rocket", "saddle",
        "sailor", "scarlet", "shadow", "silver", "sparrow", "spindle", "spruce", "sugar", "teapot", "temple", "ticket",
        "timber", "tulip", "tunnel", "turnip", "violet", "wagon", "wheat",
    ]

    /// The marker of a making's nth note, counted on from what earlier makings used. Past the list's end it begins again.
    static func marker(_ place: Int) -> String { markers[place % markers.count] }

    /// What the table says of each note, before any of them is made: its id chosen, its marker the next one.
    func entries(markersUsed used: Int, id: () -> String) -> [MeasuringTable.Note] {
        notes.enumerated().map { place, note in
            MeasuringTable.Note(
                id: id(), title: note.title, row: note.row, copy: note.copy, isSpare: note.isSpare,
                marker: Self.marker(used + place), probe: note.probe, cue: note.cue, change: note.change)
        }
    }
}

#endif
