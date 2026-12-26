//
//  MeasuringTable.swift
//  VariorumMobile
//
//  VM-297 — THE TABLE OF THE NOTES THIS BUILD MADE, AS THE DISK KEEPS IT. This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  One small file of the app's own, `Application Support/Measuring/seeded-notes.json`:
//  the book's id, whether it stands whole, and for each note what it is for. Nothing in
//  the library says any of it. It is read once, at the launch, before a note can be
//  opened, and held in memory (`MeasuringRecord.table`), so a relaunch in the middle of
//  a sitting records the same notes as before.
//
//  EVERY ID IS CHOSEN BEFORE WHAT IT NAMES IS MADE, and stands here first (R-B44). So a
//  making that was cut short anywhere leaves a table that names its book and each of its
//  notes, and nothing but what is named here is ever taken away.
//
//  A file that cannot be read is no table: the log and the sitting say so, no note is
//  recorded, and the book it named is not known any more and is left where it is. The file
//  stays as it is until the next making writes a whole one in its place.
//

#if MEASURING_BUILD

import Foundation

/// The three probes, by the names the record gives them. Each has a switch of its own (`MeasuringRecord`); the table says
/// which note was made for which.
nonisolated enum MeasuringProbe: String, CaseIterable, Codable, Sendable {
    /// A button that makes one small change through the text view's own replace call.
    case smallChange = "probe 1"
    /// The keyboard and the caret given back as the takes sheet closes.
    case keyboardBack = "probe 2"
    /// The library's one writer held for a time.
    case heldWriter = "probe 3"

    /// The stored switch of this probe's own.
    var switchKey: String {
        switch self {
        case .smallChange: "VariorumMeasuringSmallChange"
        case .keyboardBack: "VariorumMeasuringKeyboardBack"
        case .heldWriter: "VariorumMeasuringHeldWriter"
        }
    }
}

/// What the mark on the screen waits for before it says "now".
nonisolated enum MeasuringCue: String, Codable, Sendable {
    /// The editor's idle clock running out over the open tail.
    case idleClock = "the idle clock"
    /// The same, and a second one as the held writer is let go.
    case idleClockThenRelease = "the idle clock, then the writer's release"
    /// A selection across a block's edge that has stood still.
    case stillSelection = "a selection standing still"
}

/// Row 1e's small change: which one the first probe's button makes in this note.
nonisolated enum MeasuringSmallChange: String, Codable, Sendable {
    case sameLengthAbove = "the same length, above the caret"
    case longerAbove = "longer, above the caret"
    case atTheCaret = "at the caret"
}

nonisolated struct MeasuringTable: Codable, Equatable, Sendable {
    enum State: String, Codable, Sendable {
        /// No book of this build's is known.
        case nothing
        /// The book named here is being made or taken away, or was when the app ended: some of it may stand.
        case underWay = "under way"
        /// The book named here was made whole.
        case ready
    }

    struct Note: Codable, Equatable, Sendable {
        /// The note's own id in the library.
        let id: String
        /// As the book's list shows it: "1c · 4 spare".
        let title: String
        /// "1c".
        let row: String
        /// Which copy of the row it is; nil where the row has one.
        let copy: Int?
        let isSpare: Bool
        let marker: String
        let probe: MeasuringProbe?
        let cue: MeasuringCue?
        let change: MeasuringSmallChange?
    }

    var state = State.nothing
    var book: String?
    var notes: [Note] = []
    /// How many of the marker words are used up, by every making so far. It outlives an emptying, so that a later making's
    /// notes are never taken for an earlier one's.
    var markersUsed = 0

    /// What a table says when nothing stands and nothing is owed.
    var emptied: MeasuringTable { MeasuringTable(markersUsed: markersUsed) }

    /// A state other than `nothing` names its book and has notes.
    var holdsTogether: Bool { state == .nothing || (book != nil && !notes.isEmpty) }
}

nonisolated struct MeasuringTableFile: Sendable {
    let url: URL

    enum Found: Equatable, Sendable {
        case missing
        case unreadable
        case table(MeasuringTable)
    }

    func read() -> Found {
        guard FileManager.default.fileExists(atPath: url.path) else { return .missing }
        guard let bytes = try? Data(contentsOf: url),
              let table = try? JSONDecoder().decode(MeasuringTable.self, from: bytes), table.holdsTogether
        else { return .unreadable }
        return .table(table)
    }

    /// Whole or not at all: an app that ends in the middle of it leaves the file as it was.
    func write(_ table: MeasuringTable) throws {
        let words = JSONEncoder()
        words.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try words.encode(table).write(to: url, options: .atomic)
    }
}

nonisolated extension MeasuringSeededNote {
    init(_ note: MeasuringTable.Note) {
        self.init(
            row: note.title, marker: note.marker, probe: note.probe?.rawValue, cue: note.cue, change: note.change,
            isSpare: note.isSpare)
    }
}

#endif
