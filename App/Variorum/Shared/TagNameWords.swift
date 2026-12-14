//
//  TagNameWords.swift
//  Variorum (shared by the Mac and the phone)
//
//  THE ONE HOME of the words a face draws for a stored tag id, and of the
//  sentences a leftover says (notes/plans/vx-1323/design.md §8): a live tag
//  reads "#path"; a deleted tag reads the name it had with the mark,
//  "#walk (deleted)"; an id no row here names keeps "(deleted tag)". Every
//  face takes its words from here, fed by the one name read
//  (`Queries.storedTagNames`); the lane headings' words are the core's
//  (`GatheringLanes.displayName`), built on the same two tokens. Every
//  sentence is PROVISIONAL (the design's section 11).
//

import Foundation
import VariorumCore

nonisolated enum TagNameWords {
    /// A dead term no row names — an unknown id, the dead term `""`.
    static let unknown = RuleGrammar.deadTermWords

    /// **A stored tag id's words**: "#path" (live, a retired copy as its
    /// survivor), "#path (deleted)", or "(deleted tag)" (unknown, or not read).
    static func term(_ name: StoredTagName?) -> String {
        switch name {
        case .live(let path)?: "#\(path)"
        case .deleted(let path)?: "#\(path) \(RuleGrammar.deletedMark)"
        case .unknown?, nil: unknown
        }
    }

    /// **The same words by the tag's LEAF** — the phone's row chips ("#walk",
    /// "#walk (deleted)", "(deleted tag)").
    static func leafTerm(_ name: StoredTagName?) -> String {
        func leaf(_ path: String) -> String { path.split(separator: "/").last.map(String.init) ?? path }
        switch name {
        case .live(let path)?: return "#\(leaf(path))"
        case .deleted(let path)?: return "#\(leaf(path)) \(RuleGrammar.deletedMark)"
        case .unknown?, nil: return unknown
        }
    }

    /// The deleted tags' names a sentence lists, each as "#path" (the
    /// sentence itself says they were deleted); the unknown ones counted.
    private static func listed(_ dead: [StoredTagName]) -> (named: [String], unnamed: Int) {
        var named: [String] = []
        var unnamed = 0
        for name in dead {
            if case .deleted(let path) = name { named.append("#\(path)") } else { unnamed += 1 }
        }
        return (named, unnamed)
    }

    /// **Why it can never match**: "a tag its rule needs, #walk, was
    /// deleted" · "tags its rule needs, #walk and #hike, were deleted" ·
    /// "a tag its rule needs was deleted" (no row names it).
    static func why(_ dead: [StoredTagName]) -> String {
        let (named, unnamed) = listed(dead)
        let total = named.count + unnamed
        if named.isEmpty {
            return total > 1 ? "tags its rule needs were deleted" : "a tag its rule needs was deleted"
        }
        if total == 1 { return "a tag its rule needs, \(named[0]), was deleted" }
        // Two by name, the rest by count — the confirm's own shape.
        let shown = Array(named.prefix(2))
        let rest = total - shown.count
        let names = switch (shown.count, rest) {
        case (1, _): "\(shown[0]) and \(rest) more"
        case (_, 0): "\(shown[0]) and \(shown[1])"
        default: "\(shown[0]), \(shown[1]) and \(rest) more"
        }
        return "tags its rule needs, \(names), were deleted"
    }

    /// **A gathering whose rule can never match**, on its own page in the
    /// empty state's place (VX-1327).
    static func gatheringNeverMatches(_ dead: [StoredTagName]) -> String {
        "This gathering can never show a note: \(why(dead))."
    }

    /// **A lane whose rule can never match**, under its heading on the page
    /// and on its row in Gathering Settings (VX-1327).
    static func laneNeverMatches(_ dead: [StoredTagName]) -> String {
        "This lane can never hold a note: \(why(dead))."
    }

    /// **A book whose collecting rule can never match** — its settings'
    /// Collecting section (R-1186-4): it keeps its notes and has stopped.
    static func bookStopped(_ dead: [StoredTagName]) -> String {
        "This book has stopped collecting: \(why(dead)). It keeps every note it has."
    }
}
