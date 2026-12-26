//
//  MeasuringMap.swift
//  VariorumMobile
//
//  VM-297 — THE BLOCK INDEX AND THE SLOTS, AS THE RECORD TELLS THEM. This file is
//  compiled into the measuring build only (`MEASURING_BUILD`, the phone target's
//  Debug configuration on the measuring branch).
//
//  The index is what the editor routes an edit by. The slots are what the rest of
//  the screen finds a block by, Takes among it. A block that has just been made is in
//  the first and not yet in the second, and these lines show for how long.
//
//  WHAT A LINE COSTS GROWS WITH THE CHANGE, NEVER WITH THE NOTE. A short note is told
//  whole. Of a longer one only the blocks that were touched are read, with a
//  neighbour on each side, and the counts.
//
//  The recorder keeps the last of these values and NEVER THE INDEX ITSELF: the index
//  is a value over an array, and with a second holder of that array the editor's next
//  edit of it would copy every entry of the note.
//

#if MEASURING_BUILD

import Foundation
import VariorumCore

nonisolated struct MeasuringMap: Equatable, Sendable {
    /// The longest note told whole, in blocks.
    static let longestWhole = 16
    /// How many blocks are told from each end of a long run that was touched at once.
    static let ends = 4

    struct Block: Equatable, Sendable {
        /// Counted from 1, as the `change` lines count blocks.
        let place: Int
        let id: String
        let length: Int
        /// On a longer note: whether the slot at the same place is this block's.
        let hasSlot: Bool
    }

    let count: Int
    let blocks: [Block]
    let tail: Int?
    let slotCount: Int
    /// The slots' ids in their order; nil on a longer note, where they are only counted.
    let slots: [String]?

    /// `touched`: the places, counted from 0, that what has just happened concerns.
    init(index: BlockRangeIndex, slots: [Queries.RenderedBlock], touched: Range<Int>?) {
        let entries = index.entries
        let isWhole = max(entries.count, slots.count) <= Self.longestWhole
        count = entries.count
        tail = index.tailLength
        slotCount = slots.count
        blocks = Self.places(touched: touched, of: entries.count, isWhole: isWhole).map { at in
            let entry = entries[at]
            let standsThere = at < slots.count && slots[at].blockID == entry.blockID
            return Block(
                place: at + 1, id: MeasuringAct.short(entry.blockID), length: entry.length,
                hasSlot: standsThere || (isWhole && slots.contains { $0.blockID == entry.blockID }))
        }
        self.slots = isWhole ? slots.map { MeasuringAct.short($0.blockID) } : nil
    }

    /// Which blocks are told: all of a short note's; of a longer one's the touched, a neighbour on each side, and of a
    /// long run its two ends.
    static func places(touched: Range<Int>?, of count: Int, isWhole: Bool) -> [Int] {
        if isWhole { return Array(0..<count) }
        guard let touched = touched?.clamped(to: 0..<count), !touched.isEmpty else { return [] }
        let span = max(0, touched.lowerBound - 1)..<min(count, touched.upperBound + 1)
        guard span.count > 2 * ends else { return Array(span) }
        return Array(span.prefix(ends)) + Array(span.suffix(ends))
    }

    /// Whether this says something the last line written did not. With no block touched on a longer note there are only
    /// the counts to compare.
    func isNews(after last: MeasuringMap?) -> Bool {
        guard let last else { return true }
        if slots == nil, blocks.isEmpty {
            return count != last.count || tail != last.tail || slotCount != last.slotCount
        }
        return self != last
    }

    /// Every block told has its slot.
    var allHaveSlots: Bool { blocks.allSatisfy(\.hasSlot) }

    var words: String {
        let told = blocks.map { "\($0.place) \($0.id) \($0.length)" }.joined(separator: " | ")
        var cells: [String] = []
        if slots == nil {
            cells.append("\(count) blocks" + (told.isEmpty ? "" : ", of them \(told)"))
        } else {
            cells.append(told.isEmpty ? "no blocks" : told)
        }
        cells.append("tail \(tail.map(String.init) ?? "none")")
        if let slots {
            let same = slots == blocks.map(\.id)
            cells.append("slots: \(same ? "the same blocks in the same order as the index" : slots.isEmpty ? "none" : slots.joined(separator: " "))")
        } else {
            cells.append("\(slotCount) slots")
        }
        let without = blocks.filter { !$0.hasSlot }.map(\.id)
        if !without.isEmpty {
            cells.append("\(slots == nil ? "NO SLOT AT ITS PLACE" : "NO SLOT YET"): \(without.joined(separator: " "))")
        }
        return cells.joined(separator: " · ")
    }
}

#endif
