//
//  JournalTraitOrder.swift
//  VariorumCore
//
//  **THE ORDER A DATE-STAMPED ENTRIES SWITCH SETS** — the one home of the
//  rule the switch carries beside the trait's own write (`setJournalTrait`
//  writes only the profile): turning the trait ON also sorts the book by
//  entry date, newest first, unless it already sorts by entry date in either
//  direction; turning it OFF sets no order, so the order stays as it is. The
//  sentence the switch turns on says the book sorts by date, so without the
//  order it would say something false of the book. Newest first is the
//  Create Journal Book door's own order.
//
//  The wire's `set_book_journal` reads it (`Operations.setJournalTraitForClient`;
//  `notes/plans/vx-1168-execution-plan.md` A-1168-3).
//

import Foundation

public enum JournalTraitOrder {
    /// The order turning the trait `on` (or off) sets on a book whose stored
    /// order is `current` — nil when it sets none.
    public static func order(turningOn on: Bool, current: Queries.ReadingOrder) -> Queries.ReadingOrder? {
        guard on, current.field != .entryDate else { return nil }
        return Queries.ReadingOrder(field: .entryDate, direction: .desc)
    }
}
