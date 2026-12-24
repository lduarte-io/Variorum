//
//  ReorderDropRule.swift
//  Variorum
//
//  **Would a reorder drop move the thing dragged** — the one answer a reorder's
//  drop acts on and its landing line is drawn from. It moves nothing when the
//  thing or its target is not in the order, when it lands right before itself or
//  right before the one after it (its own slot, from above and from below), and
//  when it is already last and the drop is at the end. A drag lights a line only
//  where its drop will land, and nothing where the drop would change nothing
//  (VX-1351).
//
//  Two spellings of one rule: by PLACE, for a surface that counts its entries,
//  and by ID, which finds the two places and asks the first.
//

import Foundation

nonisolated enum ReorderDropRule {
    /// The entry at `from` lands right before the entry at `boundary`
    /// (`count`: at the end).
    static func moves(from: Int, toBoundary boundary: Int, of count: Int) -> Bool {
        guard from >= 0, from < count, boundary >= 0, boundary <= count else { return false }
        return boundary != from && boundary != from + 1
    }

    /// `blockID` lands right before `target` (nil: at the end of `order`).
    static func moves(_ blockID: String, before target: String?, in order: [String]) -> Bool {
        guard let from = order.firstIndex(of: blockID) else { return false }
        guard let target else { return moves(from: from, toBoundary: order.count, of: order.count) }
        guard let to = order.firstIndex(of: target) else { return false }
        return moves(from: from, toBoundary: to, of: order.count)
    }
}
