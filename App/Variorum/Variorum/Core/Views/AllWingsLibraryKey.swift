//
//  AllWingsLibraryKey.swift
//  Variorum (Mac)
//
//  **The All Wings Library's keys** — the one home both the Library's listing
//  and its Timeline read (P-1086-A-6, `notes/plans/vx-1086-execution-plan.md`
//  §3).
//

import Foundation

nonisolated enum AllWingsLibraryKey {
    /// The All Wings Library's own key, its remembered place's included. A
    /// wing id is a UUID and Home is `''`, so no wing can be named this.
    static let place = "all wings"

    /// **What the All Wings Library re-asks on**: its own key and the wings
    /// switched out of it, so a wing switched out (or back in) leaves (or
    /// joins) the listing at once — a switched-out wing is absent. The
    /// remembered place keys on `place` alone, so the switch starts no
    /// place over.
    static func reask(outOfAll: Set<String>) -> String {
        ([place] + outOfAll.sorted()).joined(separator: "|")
    }
}
