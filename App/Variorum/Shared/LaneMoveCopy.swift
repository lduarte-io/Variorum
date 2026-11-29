//
//  LaneMoveCopy.swift
//  Variorum (shared: Mac + Mobile)
//
//  VX-1037 — the lane move's words (the VX-1085 run, batch 4; L-6, R-1036-31,
//  R-1036-32): the receipt that names the tags a move put on and took off, the
//  ask a move makes before it takes off a tag the destination leaves out, and
//  the refusal table's sentence for that ask when no door could ask it. They
//  name no platform door or chord, so they live in the shared home beside the
//  refusal table that speaks one of them (`OpsRefusalTable`'s
//  `laneMoveRemovesTags` arm). Every line is a DRAFT for her copy pass
//  (PROVISIONAL, the batch record).
//

import Foundation

nonisolated enum LaneMoveCopy {
    /// The trailing group's one word (the chapter word — L-9).
    static let unfiled = "unfiled"

    /// **The receipt** (L-6): "Moved to tuesday — added #tuesday, removed
    /// #monday." — the tags as paths, in the order written; a side with
    /// nothing in it is left out. `lane` nil is the trailing group.
    static func moved(lane: String?, added: [String], removed: [String]) -> String {
        var parts: [String] = []
        if !added.isEmpty { parts.append("added " + hashed(added)) }
        if !removed.isEmpty { parts.append("removed " + hashed(removed)) }
        let head = "Moved to \(lane ?? unfiled)"
        return parts.isEmpty ? head + "." : head + " \u{2014} " + parts.joined(separator: ", ") + "."
    }

    /// **The ask before a tag-removing move** (R-1036-32 — "confirm and
    /// allow"): "Moving to tuesday takes #done off." — naming every tag the
    /// destination leaves out that the note wears.
    static func asksFirst(lane: String?, removing paths: [String]) -> String {
        "Moving to \(lane ?? unfiled) takes \(listed(paths.map { "#\($0)" })) off."
    }

    /// The ask's two answers: yes moves and takes the tags off; no changes
    /// nothing.
    static let askYes = "Move"
    static let askNo = "Cancel"

    /// The same ask's words where no door asked it (the refusal table's arm —
    /// the tags unnamed, because the table holds no store).
    static let removesTagsUnasked =
        "That lane leaves out a tag this note wears, so the move asks first \u{2014} nothing was moved."

    /// A move to the lane the note is already in — a door that did nothing
    /// says so.
    static func alreadyThere(lane: String?) -> String {
        "It\u{2019}s already in \(lane ?? unfiled)."
    }

    /// "#a, #b" joined for a receipt.
    private static func hashed(_ paths: [String]) -> String {
        paths.map { "#\($0)" }.joined(separator: ", ")
    }

    /// "#a", "#a and #b", "#a, #b and #c".
    private static func listed(_ items: [String]) -> String {
        switch items.count {
        case 0: return ""
        case 1: return items[0]
        default: return items.dropLast().joined(separator: ", ") + " and " + items[items.count - 1]
        }
    }
}
