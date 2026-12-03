//
//  VX960CreateTagWingTests.swift
//  VariorumTests (Mac)
//
//  VX-960 (Bug, Suspected; the VX-1151 run, batch 3 — a rider): Settings ▸
//  Tags' New Tag… minted a root tag in the APP's current wing, where the pane
//  shows ANOTHER wing's list in the gesture window VX-889 named. The run
//  record: `notes/plans/vx-1151-execution-plan.md`, BATCH 3 RECORD.
//
//  THE MECHANISM (traced at the code): the pane lists the wing its model last
//  read (`TagsViewModel.shownWing`, R-828-2), re-read only when its keyed task
//  restarts and the new listing LANDS; `createTag` read
//  `session.wing.currentID`. A switch from the main window moves the current
//  wing at once; until the new list lands — and for a Create pressed before
//  the switch whose task runs after it — the pane shows wing A and the tag is
//  born in wing B, unseen.
//
//  RED ON OLD — `aRootTagIsBornInTheWingThePaneLists`, by behavioural revert:
//  `TagsViewModel.createTag`'s wing back to `session.wing.currentID`.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withCreateWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 960))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

@MainActor
@Suite("VX-960 — Settings ▸ Tags' New Tag… mints in the wing the pane lists", .serialized)
struct VX960CreateTagWingTests {
    private func wing(of path: String, _ db: AppDatabase) async throws -> String? {
        try await db.read { try String.fetchOne($0, sql: "SELECT wing_id FROM tag WHERE path = ? AND deleted_at IS NULL", arguments: [path]) }
    }

    /// The pane lists Garden; the app's wing has moved to Kitchen and the new
    /// list has not landed: a root tag is born where the list she sees is.
    @Test func aRootTagIsBornInTheWingThePaneLists() async throws {
        try await withCreateWorld { session, db in
            let ops = session.operations
            let garden = try ops.createWing(name: "Garden")
            let kitchen = try ops.createWing(name: "Kitchen")
            session.wing.switchTo(garden.id)
            let model = TagsViewModel(session: session)
            model.adopt([], wing: .init(id: garden.id, name: "Garden"))

            session.wing.switchTo(kitchen.id)
            await model.createTag(parentID: nil, name: "fig")
            #expect(try await wing(of: "fig", db) == garden.id,
                    "RED ON OLD: the tag was born in the app's wing, not the one the pane lists")
            #expect(model.lastError == nil)
        }
    }

    /// Controls (green on both sides): once the list lands, the wing listed
    /// IS the current one; a model that lists nothing (a host with no pane)
    /// mints in the current wing; a child is born in its parent's wing.
    @Test func theSteadyStatesAreUnchanged() async throws {
        try await withCreateWorld { session, db in
            let ops = session.operations
            let garden = try ops.createWing(name: "Garden")
            session.wing.switchTo(garden.id)

            let listing = TagsViewModel(session: session)
            listing.adopt([], wing: .init(id: garden.id, name: "Garden"))
            await listing.createTag(parentID: nil, name: "fig")
            #expect(try await wing(of: "fig", db) == garden.id)

            let unlisted = TagsViewModel(session: session)
            await unlisted.createTag(parentID: nil, name: "pear")
            #expect(try await wing(of: "pear", db) == garden.id, "no list: the current wing")

            let home = try ops.createTag(name: "trees")
            await listing.createTag(parentID: home.id, name: "oak")
            #expect(try await wing(of: "trees/oak", db) == "", "a child is born in its parent's wing")
        }
    }
}
