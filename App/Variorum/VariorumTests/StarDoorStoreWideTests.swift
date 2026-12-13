//
//  StarDoorStoreWideTests.swift
//  VariorumTests (Mac)
//
//  **A star door answers from the store, not from the list Starred shows.**
//  Every star door (the Open list's rows, the Library's rows and cards, the
//  Pool, the book rows, ⌘K's Toggle Star) asks `StarsModel.isStarred`, and
//  Starred in the sidebar shows only some stars — this wing's, or every wing's
//  taking part. A door that asked the list AS SHOWN said "Star" on a row of a
//  note starred in a wing the list leaves out, and its press set a star that
//  was already set: the note could be neither seen as starred nor un-starred
//  from that row. The model now holds every live star in the store beside the
//  rows it shows, and the door reads that.
//  RED ON OLD — its one revert: in `StarsModel.isStarred`,
//  `starredTargets.contains(target)` → `items.contains { $0.target == target }`.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withStarDoorWorld(
    _ body: @MainActor (AppSession, _ field: String, _ kitchen: String,
                        _ home: String, _ fieldNote: String, _ kitchenNote: String,
                        _ fieldBook: String) async throws -> Void
) async throws {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1087))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let field = try ops.createWing(name: "Field")
        let kitchen = try ops.createWing(name: "Kitchen")
        let home = try ops.createPost(title: "this week")
        let fieldNote = try ops.createPost(title: "tide tables", wingId: field.id)
        let kitchenNote = try ops.createPost(title: "sourdough", wingId: kitchen.id)
        let fieldBook = try ops.createReading(name: "the ferry log", kind: .book, wingId: field.id)
        for target in [StarTarget.post(home.id), .post(fieldNote.id), .post(kitchenNote.id),
                       .reading(fieldBook.id)] {
            try ops.setStarred(target, starred: true)
        }
        try await body(session, field.id, kitchen.id, home.id, fieldNote.id, kitchenNote.id, fieldBook.id)
    }
}

/// Poll until a condition holds (the observation hops through the store).
@MainActor
private func settle(within seconds: Double = 3, _ condition: () -> Bool) async {
    let deadline = Date().addingTimeInterval(seconds)
    while Date() < deadline {
        if condition() { return }
        try? await Task.sleep(nanoseconds: 10_000_000)
    }
}

@MainActor
@Suite("VX-1087 — a star door answers from the store, whatever Starred shows", .serialized)
struct StarDoorStoreWideTests {
    private func starredInStore(_ session: AppSession) async throws -> Set<StarTarget> {
        Set(try await session.database.read { try Queries.starred($0) }.map(\.target))
    }

    /// Standing in Home with Starred on "This wing": a row of a note starred
    /// in Field — an Open row, an All Wings Library row — says Unstar, and its
    /// press un-stars it; a note never starred still says Star.
    @Test func aRowOfANoteStarredInAWingTheListLeavesOutSaysUnstarAndUnstarsIt() async throws {
        try await withStarDoorWorld { session, _, _, home, fieldNote, _, fieldBook in
            let stars = StarsModel(session: session)
            let observing = Task { await stars.start() }
            defer { observing.cancel() }
            await settle { stars.items.map(\.target) == [.post(home)] }
            #expect(stars.items.map(\.target) == [.post(home)], "premise: Starred shows Home's star alone")

            let door = StarDoor(isStarred: { stars.isStarred($0) }, toggle: { _ in })
            #expect(door.title(for: .post(fieldNote)) == StarCopy.unstarRow,
                    "Field's starred note says Unstar")
            #expect(door.title(for: .reading(fieldBook)) == StarCopy.unstarRow,
                    "Field's starred book says Unstar")
            let never = try session.operations.createPost(title: "never starred")
            #expect(door.title(for: .post(never.id)) == StarCopy.starRow, "a note never starred says Star")

            await stars.toggle(.post(fieldNote))
            #expect(!(try await starredInStore(session)).contains(.post(fieldNote)),
                    "the press un-stars it in the store")
            await settle { !stars.isStarred(.post(fieldNote)) }
            #expect(door.title(for: .post(fieldNote)) == StarCopy.starRow, "and the door says Star again")
        }
    }

    /// On "All wings" with Kitchen switched out of all-wings Starred: Kitchen's
    /// starred note is not listed, and its row's door still says Unstar.
    @Test func aWingSwitchedOutOfStarredKeepsItsRowsDoorsTrue() async throws {
        try await withStarDoorWorld { session, _, kitchen, _, fieldNote, kitchenNote, _ in
            let ops = session.operations
            try ops.setStarredScope(.all)
            try ops.setWingShownInAllStarred(kitchen, false)
            let stars = StarsModel(session: session)
            let observing = Task { await stars.start() }
            defer { observing.cancel() }
            await settle { stars.items.map(\.target).contains(.post(fieldNote)) }
            #expect(!stars.items.map(\.target).contains(.post(kitchenNote)), "premise: Kitchen's is not listed")
            #expect(stars.isStarred(.post(kitchenNote)), "its door answers starred")
            await stars.toggle(.post(kitchenNote))
            #expect(!(try await starredInStore(session)).contains(.post(kitchenNote)), "and un-stars it")
        }
    }
}
