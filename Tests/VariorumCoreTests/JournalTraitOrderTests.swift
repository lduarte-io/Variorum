//
//  JournalTraitOrderTests.swift
//  VariorumCoreTests
//
//  The order a Date-Stamped Entries switch sets (`JournalTraitOrder`), over
//  every stored order a book can hold: ON sets entry date, newest first,
//  unless the book already sorts by entry date (either direction); OFF sets
//  none (`notes/plans/vx-1168-execution-plan.md` A-1168-3).
//

import Foundation
import Testing
@testable import VariorumCore

@Suite("VX-1168 — the order a Date-Stamped Entries switch sets")
struct JournalTraitOrderTests {
    private static let fields: [SortField] = [.manual, .entryDate, .createdAt, .lastTouched, .lastMajorRevision]
    private static let directions: [SortDirection] = [.asc, .desc]

    @Test func turningItOnSortsByEntryDateNewestFirstUnlessItAlreadySortsByEntryDate() {
        let newestFirst = Queries.ReadingOrder(field: .entryDate, direction: .desc)
        for field in Self.fields {
            for direction in Self.directions {
                let current = Queries.ReadingOrder(field: field, direction: direction)
                let set = JournalTraitOrder.order(turningOn: true, current: current)
                if field == .entryDate {
                    #expect(set == nil, "already by entry date (\(direction)): the order is left as it is")
                } else {
                    #expect(set == newestFirst, "\(field) \(direction): entry date, newest first")
                }
            }
        }
    }

    @Test func turningItOffSetsNoOrder() {
        for field in Self.fields {
            for direction in Self.directions {
                #expect(JournalTraitOrder.order(
                    turningOn: false, current: .init(field: field, direction: direction)) == nil,
                        "\(field) \(direction): off leaves the order")
            }
        }
    }
}
