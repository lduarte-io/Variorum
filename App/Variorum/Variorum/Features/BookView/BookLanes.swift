//
//  BookLanes.swift
//  Variorum
//
//  VX-1037 — the lanes FACES (the VX-1085 run, batch 4; the design record
//  `notes/plans/vx-1036-organizing-inside-a-book.md` §4f over §4d over §4b
//  L-1…L-10; her rulings R-1036-3…6, -31, -32, -41).
//
//  A laned gathering's surfaces draw what the ONE order home already resolved
//  (`Queries.assembleReading` — each entry's `laneIndex` and `alsoLanes`, the
//  page grouped lane by lane, the unfiled trailing): this brain never decides
//  where a note files, it only lays the resolved entries under the lanes'
//  headings (`Queries.gatheringLanes` — every lane, the EMPTY ones too, whose
//  heading the entries cannot carry). Pure, pinned.
//
//  A lane heading lives in the CHAPTER-ANCHOR namespace under a key no section
//  id can take (`lane-N` — section ids are UUIDs), so every road that lands,
//  follows or names a chapter — the chapter reveal, the viewed follower, the
//  navigator's mark, the position words — takes a lane the same way.
//

import Foundation
import VariorumCore

nonisolated enum BookLanes {
    // MARK: - The lane's key in the chapter namespace

    static let keyPrefix = "lane-"

    /// The key a lane heading answers to where a chapter's section id would
    /// stand (`Row.chapterAnchor(key)`, the viewed pair's `sectionID`, the
    /// navigator row's scroll identity).
    static func key(_ index: Int) -> String { keyPrefix + String(index) }

    /// The lane a key names (nil for a real chapter's section id).
    static func index(ofKey key: String) -> Int? {
        guard key.hasPrefix(keyPrefix) else { return nil }
        return Int(key.dropFirst(keyPrefix.count))
    }

    // MARK: - The groups (L-1, L-4, L-9)

    /// One heading's notes: a lane (every one, the empty ones too — R-1036-41)
    /// or, `lane == nil`, the trailing "unfiled" group.
    struct Group: Equatable, Sendable {
        let lane: Queries.LaneHeading?
        let entries: [Queries.ReadingEntry]

        /// The heading's key in the chapter namespace (nil for unfiled).
        var key: String? { lane.map { BookLanes.key($0.index) } }
    }

    /// **The page under its lanes**: every lane in lane order, each with the
    /// notes the assembly filed under it in the page's own order; then the
    /// unfiled, only while it holds a note (L-9). An entry whose lane names no
    /// heading here — the lane set changing under the page, the two
    /// observations a beat apart — files unfiled for that beat, never dropped.
    static func grouped(
        entries: [Queries.ReadingEntry], lanes: [Queries.LaneHeading]
    ) -> [Group] {
        let known = Set(lanes.map(\.index))
        var byLane: [Int: [Queries.ReadingEntry]] = [:]
        var unfiled: [Queries.ReadingEntry] = []
        for entry in entries {
            if let index = entry.laneIndex, known.contains(index) {
                byLane[index, default: []].append(entry)
            } else {
                unfiled.append(entry)
            }
        }
        var groups = lanes.map { Group(lane: $0, entries: byLane[$0.index] ?? []) }
        if !unfiled.isEmpty { groups.append(Group(lane: nil, entries: unfiled)) }
        return groups
    }

    /// **Book and Read's sections** (L-4: "a lane opens a section as a chapter
    /// does"; an empty lane is skipped there): each lane HOLDING notes as a
    /// display section named for the lane and keyed in the chapter namespace,
    /// the unfiled as the chapterless group. The sections are DISPLAY values
    /// for the read-only surfaces' own grouping (their headings, their
    /// openings, their anchors) — never a row, never handed to a chapter act.
    static func readGroups(
        entries: [Queries.ReadingEntry], lanes: [Queries.LaneHeading], readingID: String
    ) -> [(section: ReadingSection?, entries: [Queries.ReadingEntry])] {
        grouped(entries: entries, lanes: lanes).compactMap { group in
            guard let lane = group.lane else { return (nil, group.entries) }
            guard !group.entries.isEmpty else { return nil }
            return (displaySection(lane, readingID: readingID), group.entries)
        }
    }

    /// A lane as the read-only surfaces' grouping value (`readGroups`).
    static func displaySection(_ lane: Queries.LaneHeading, readingID: String) -> ReadingSection {
        ReadingSection(
            id: key(lane.index), readingId: readingID, name: lane.name,
            position: key(lane.index), createdAt: .distantPast, updatedAt: .distantPast)
    }

    // MARK: - "also:" (L-5, R-1036-6)

    /// The LATER lanes a note also matches, by name, in lane order — the
    /// assembly's own `alsoLanes`, named by the headings read.
    static func alsoNames(
        _ entry: Queries.ReadingEntry, lanes: [Queries.LaneHeading]
    ) -> [String] {
        entry.alsoLanes.compactMap { index in lanes.first { $0.index == index }?.name }
    }

    /// The one quiet mark — "also: thursday", "also: thursday, friday" — nil
    /// when the note matches no later lane. Never drawn twice: a note files
    /// once (first lane wins) and wears this once.
    static func alsoLine(_ names: [String]) -> String? {
        names.isEmpty ? nil : "also: " + names.joined(separator: ", ")
    }
}

// MARK: - The faces' words (sentence case; no word capitalised for emphasis)

/// The lanes faces' words — one home (the receipts and the confirm that every
/// platform could speak are `LaneMoveCopy`'s, in the shared refusal home).
nonisolated enum BookLanesCopy {
    /// A lane heading's hover on the Outline's page (a chapter heading's twin).
    static let headingHelp = "Put this lane at the top of the page"
    /// A navigator lane row's hover.
    static let navigatorRowHelp = "Show this lane"
    /// The "also:" mark's hover — why the note files where it does.
    static let alsoHelp = "This note also matches these lanes \u{2014} it files under the first one in lane order"
}
