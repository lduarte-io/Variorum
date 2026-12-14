//
//  ReorderDropRule.swift
//  Variorum
//
//  **Would a reorder drop move the block** — the one answer the boards'
//  block-reorder drops act on and their landing lines are drawn from (the
//  Lenses grip, Compare's grip): a drop lands `blockID` right before `target`
//  (nil: at the end of `order`). It moves nothing when the block is not in
//  the order, when the target is the block itself or not in the order, when
//  the target is the block right after it (its own slot, from below), and
//  when the block is already last and the drop is at the end. A drag lights
//  a line only where its drop will land (VX-1351; her rule that nothing
//  lights where a drop would change nothing).
//

import Foundation

nonisolated enum ReorderDropRule {
    static func moves(_ blockID: String, before target: String?, in order: [String]) -> Bool {
        guard let from = order.firstIndex(of: blockID) else { return false }
        guard let target else { return from != order.count - 1 }
        guard target != blockID, let to = order.firstIndex(of: target) else { return false }
        return to != from + 1
    }
}
