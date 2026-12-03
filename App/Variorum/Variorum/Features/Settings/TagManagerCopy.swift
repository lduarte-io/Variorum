//
//  TagManagerCopy.swift
//  Variorum (Mac)
//
//  Settings ▸ Tags' own words, in one place so a pin reads the sentence
//  rather than a rendering of it — and (VX-840) the sweep sheet's linked
//  boxes, a pure rule beside the words that describe it.
//

import Foundation

import VariorumCore

nonisolated enum TagManagerCopy {
    // MARK: - A colour for each tag (VX-1109, VX-1150 — PROVISIONAL words,
    // hers to tune: P-1151-B3-6)

    /// The registry verb (`.setTagColor`) — the swatch's accessibility label.
    static let colourVerb = "Choose Colour\u{2026}"

    /// Where the act lives (the registry's note).
    static let colourHome = "A tag\u{2019}s colour is chosen in Settings \u{25B8} Tags."

    /// A choice's name, under its swatch: a default's lowercase name,
    /// "custom" for her own colour, "none" for no colour (the tag keeps its
    /// own hue).
    static func colourName(_ color: TagColorChoice?) -> String {
        switch color {
        case .token(let token): token.rawValue
        case .custom: customName
        case nil: "none"
        }
    }

    /// The custom swatch's name and hover.
    static let customName = "custom"
    static let customHelp = "Your own colour \u{2014} type a hex, or pick one with the colour well"

    /// What the colour IS, said in full — the swatch door's accessibility
    /// value and its hover: a custom colour carries its hex.
    static func colourDescription(_ color: TagColorChoice?) -> String {
        guard case .custom = color, let hex = color?.hex else { return colourName(color) }
        return "custom #\(hex)"
    }

    /// The popover's heading.
    static func colourTitle(name: String) -> String {
        "Colour for \u{201C}\(name)\u{201D}"
    }

    /// The swatch door's hover.
    static func colourHelp(name: String, current: TagColorChoice?) -> String {
        guard let current else { return "Choose a colour for \u{201C}\(name)\u{201D}" }
        return "\u{201C}\(name)\u{201D} is \(colourDescription(current)) \u{2014} choose another colour, or none"
    }

    /// A choice's hover.
    static func choiceHelp(_ color: TagColorChoice?) -> String {
        switch color {
        case .token(let token): token.rawValue
        case .custom: customHelp
        case nil: "No colour \u{2014} the tag keeps its own hue"
        }
    }

    /// The hex field's label (its accessibility label too) and its prompt.
    static let hexFieldLabel = "Hex colour"
    static let hexPrompt = "#3E8C77"

    /// The colour well's hover and accessibility label.
    static let wellHelp = "Pick a colour of your own"

    /// A malformed hex's line in the popover — what she typed, and the shape
    /// a colour takes; nothing is written.
    static func hexRefusal(_ typed: String) -> String {
        let shown = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        return "\u{201C}\(shown)\u{201D} isn\u{2019}t a colour \u{2014} type six hex digits, like 3E8C77."
    }

    /// The custom swatch pressed with nothing drafted.
    static let customNeedsAColour = "Type a hex, or pick a colour with the colour well."

    /// **VX-838 (the VX-828 run, batch E — her pick R-828-2):** the pane NAMES
    /// its wing in its header. The vocabulary is per-wing (R-13ia-1), and a
    /// wing-scoped list that never said which wing it was is the bug's root.
    /// "in ‹wing›" is the window toolbar's own phrase for the wing you're in
    /// (VX-552's label beside New Note), so the two read as one sentence; the
    /// header voices it as chrome, the toolbar's way. Home is "Home".
    ///
    /// VM-60: the sentence's one home is `WingWords.tagsTitle` (shared, so the
    /// phone's tag manager says it too); this forwards, byte-identical.
    static func title(wingName: String) -> String {
        WingWords.tagsTitle(wingName: wingName)
    }

    // MARK: - VX-840 — the unused-tags sweep (PROVISIONAL words, hers to tune)

    /// The registry verb (`.deleteUnusedTags`) — the undo entry says the same
    /// ("Undo Delete Unused Tags", `Operations.deleteUnusedTagsUndoLabel`).
    static let sweepVerb = "Delete Unused Tags"

    /// The door, carrying the count it lists (batch D's "Delete 3 empty
    /// blocks…" shape — the ellipsis is the sheet it opens).
    static func doorLabel(count: Int) -> String {
        "Delete \(count) unused \(count == 1 ? "tag" : "tags")\u{2026}"
    }

    static let doorHelp =
        "Tags no note, snippet or thing in the Trash wears \u{2014} you choose which go"

    static func sheetTitle(wingName: String) -> String {
        "Unused tags in \(wingName)"
    }

    static let sheetLine = "No note or block wears these \u{2014} nothing in the Trash does either. "
        + "Uncheck any you want to keep; \u{2325}\u{2318}Z puts the rest back."

    /// The sheet's destructive button — the checked count.
    static func confirmVerb(count: Int) -> String {
        "Delete \(count) \(count == 1 ? "Tag" : "Tags")"
    }

    /// The receipt, in the pane's own message line (the Settings window has
    /// no status bar) — counting what really went, never what the sheet
    /// guessed (Empty Trash's rule).
    static func receipt(count: Int) -> String {
        count == 1
            ? "Deleted 1 unused tag \u{2014} \u{2325}\u{2318}Z puts it back."
            : "Deleted \(count) unused tags \u{2014} \u{2325}\u{2318}Z puts them back."
    }

    /// The race's refusal: everything she checked was worn (or gone) by the
    /// press — nothing was written.
    static let nothingLeftToDelete =
        "None of those tags are unused any more \u{2014} nothing was deleted."

    // MARK: - VX-1157 — the lanes a checked tag is named by (PROVISIONAL
    // words: P-1151-B4-2)

    /// How many gatherings the sheet names by line before it counts the rest.
    static let laneLineCap = 3

    /// **The sheet's lane sentences** for the CHECKED tags: one line per live
    /// gathering whose lanes name a checked tag, in the read's order, naming
    /// those lanes — "Also named by the lane “monday” in “week” — the lane
    /// will stay, empty." A lane stays when its tag goes (removing a tag never
    /// removes a lane); it is said EMPTY only where every such lane is a
    /// one-tag lane of a checked tag — the tag is unworn, so that lane holds
    /// nothing now and nothing after. Past `laneLineCap` gatherings, one line
    /// counts the rest. Pure over the snapshot and the boxes, so it follows
    /// every box she flips.
    static func laneLines(_ uses: [Queries.LaneTagUse], checked: Set<String>) -> [String] {
        let named: [(gathering: String, lanes: [Queries.LaneTagUse.Lane])] = uses.compactMap { use in
            let lanes = use.lanes.filter { !$0.tagIDs.isDisjoint(with: checked) }
            return lanes.isEmpty ? nil : (use.gatheringName, lanes)
        }
        var lines: [String] = named.prefix(laneLineCap).map { entry in
            let empty = entry.lanes.allSatisfy { $0.oneTagID.map(checked.contains) ?? false }
            let stay = (entry.lanes.count == 1 ? "the lane will stay" : "the lanes will stay")
                + (empty ? ", empty." : ".")
            return "Also named by \(laneWords(entry.lanes.map(\.name))) in "
                + "\u{201C}\(entry.gathering)\u{201D} \u{2014} \(stay)"
        }
        let rest = named.count - laneLineCap
        if rest > 0 {
            lines.append("Also named by lanes in \(rest) more \(rest == 1 ? "gathering" : "gatherings").")
        }
        return lines
    }

    /// The lanes, named: one or two by name, more by count.
    private static func laneWords(_ names: [String]) -> String {
        func quoted(_ name: String) -> String { "\u{201C}\(name)\u{201D}" }
        switch names.count {
        case 1: return "the lane " + quoted(names[0])
        case 2: return "the lanes " + quoted(names[0]) + " and " + quoted(names[1])
        default: return "\(names.count) lanes"
        }
    }
}

/// **VX-840 — the sheet's LINKED BOXES** (the fork's ruling Q-E3 (i)): every
/// unused tag listed, all checked; the boxes encode `deleteTag`'s subtree
/// reality, so they never promise what the operation would not do —
/// unchecking a tag unchecks its listed ANCESTORS (deleting an ancestor would
/// take the kept child with it), checking a tag checks everything listed
/// UNDER it. So a checked tag's listed subtree is always wholly checked, and
/// the act deletes exactly the checked set. Pure: the pins drive it.
///
/// "Under" is `tagSubtree`'s own rule — the same stored wing and the path
/// prefix. UNUSED is closed downward (vx-809's brain is subtree-honest), so
/// the listed subtree of an unused tag IS its whole live subtree.
nonisolated struct UnusedTagSelection: Equatable, Sendable {
    nonisolated struct Row: Equatable, Sendable, Identifiable {
        let id: String
        let name: String
        let path: String
        let wingID: String
        /// Path components below its root — the manager's indent.
        var depth: Int { path.reduce(0) { $0 + ($1 == "/" ? 1 : 0) } }
    }

    /// The listed tags, in the listing's path order.
    let rows: [Row]
    private(set) var checked: Set<String>

    init(rows: [Row]) {
        self.rows = rows
        self.checked = Set(rows.map(\.id))
    }

    func isChecked(_ id: String) -> Bool { checked.contains(id) }

    /// The checked ids, in the list's order — what the act is handed.
    var checkedIDs: [String] { rows.map(\.id).filter(checked.contains) }

    var checkedCount: Int { checked.count }

    /// Flips one box, carrying the subtree rule (above).
    mutating func toggle(_ id: String) {
        guard let row = rows.first(where: { $0.id == id }) else { return }
        if checked.contains(id) {
            checked.remove(id)
            for other in rows where Self.isAncestor(other, of: row) { checked.remove(other.id) }
        } else {
            checked.insert(id)
            for other in rows where Self.isAncestor(row, of: other) { checked.insert(other.id) }
        }
    }

    /// `a` holds `b` under it: the same stored wing, and `b`'s path runs on
    /// past `a`'s at a "/".
    static func isAncestor(_ a: Row, of b: Row) -> Bool {
        a.wingID == b.wingID && b.path.hasPrefix(a.path + "/")
    }
}
