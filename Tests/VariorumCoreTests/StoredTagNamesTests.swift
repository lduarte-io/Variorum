import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The name a stored tag id has here (notes/plans/vx-1323/design.md §8):
/// LIVE (its path now, a retired copy read as its survivor's), DELETED (the
/// path the dead root still holds) or UNKNOWN (`""`, an id this store does not
/// hold, a loop). The rows are written raw so each fold shape is exact.
@Suite("VX-1323 — the name a stored tag id has, the deleted included")
struct StoredTagNamesTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let dead = "2026-12-02T00:00:00.000Z"

    private func world(_ body: (Database) throws -> Void) throws -> AppDatabase {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in try body(db) }
        return store
    }

    private static func tag(_ db: Database, _ id: String, path: String) throws {
        try db.execute(
            sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
            arguments: [id, path, path, stamp, stamp])
    }

    /// Writes `id` dead, retired into `into` (nil: deleted, no pointer).
    private static func kill(_ db: Database, _ id: String, into: String? = nil) throws {
        try db.execute(
            sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
            arguments: [dead, into, id])
    }

    private func names(_ store: AppDatabase, _ ids: [String]) throws -> [String: StoredTagName] {
        try store.read { (db: Database) throws in try Queries.storedTagNames(db, ids: ids) }
    }

    @Test func aLiveTagIsItsPathAndARetiredCopyItsSurvivors() throws {
        let store = try world { db in
            try Self.tag(db, "k", path: "outdoors/walk")
            try Self.tag(db, "r", path: "walk-copy")
            try Self.kill(db, "r", into: "k")
        }
        let read = try names(store, ["k", "r"])
        #expect(read["k"] == .live(path: "outdoors/walk"))
        #expect(read["r"] == .live(path: "outdoors/walk"), "a retired copy reads as its survivor's path")
        #expect(read["r"]?.livePath == "outdoors/walk")
        #expect(try store.read { try Queries.tagPaths($0, ids: ["k", "r"]) } == ["k": "outdoors/walk", "r": "outdoors/walk"],
                "the live half agrees with tagPaths")
    }

    @Test func aDeletedTagIsThePathItHad() throws {
        let store = try world { db in
            try Self.tag(db, "d", path: "garden/walk")
            try Self.kill(db, "d")
        }
        let read = try names(store, ["d"])
        #expect(read["d"] == .deleted(path: "garden/walk"))
        #expect(read["d"]?.livePath == nil)
        #expect(try store.read { try Queries.tagPaths($0, ids: ["d"]) }.isEmpty, "tagPaths still answers live tags only")
    }

    @Test func aChainEndingAtADeleteIsTheDeletedRootsPath() throws {
        let store = try world { db in
            try Self.tag(db, "d", path: "walk")
            try Self.tag(db, "r", path: "walk-copy")
            try Self.kill(db, "r", into: "d")
            try Self.kill(db, "d")
        }
        #expect(try names(store, ["r"])["r"] == .deleted(path: "walk"),
                "a retired copy whose survivor was deleted reads as the survivor's path")
    }

    @Test func aRenameBeforeTheDeleteIsTheNameAtDeath() throws {
        try withOperations { ops, store in
            let outdoors = try ops.createTag(name: "outdoors")
            let walk = try ops.createTag(parent: outdoors.id, name: "walk")
            try ops.renameTag(walk.id, newName: "stroll")
            try ops.deleteTag(walk.id, removing: .empty)
            #expect(try names(store, [walk.id])[walk.id] == .deleted(path: "outdoors/stroll"))
        }
    }

    @Test func theDeadTermAnUnknownIdAndALoopAreUnknown() throws {
        let store = try world { db in
            try Self.tag(db, "a", path: "a")
            try Self.tag(db, "b", path: "b")
            try Self.kill(db, "a", into: "b")
            try Self.kill(db, "b", into: "a")
        }
        let read = try names(store, ["", "nowhere", "a"])
        #expect(read[""] == .unknown)
        #expect(read["nowhere"] == .unknown)
        #expect(read["a"] == .unknown, "a loop is never read as a delete")
    }

    @Test func everyAskedIdIsAnsweredOnceAndNothingElse() throws {
        let store = try world { db in
            try Self.tag(db, "k", path: "k")
            try Self.tag(db, "other", path: "other")
            try Self.tag(db, "d", path: "gone")
            try Self.kill(db, "d")
        }
        let read = try names(store, ["k", "d", "k", "missing"])
        #expect(Set(read.keys) == ["k", "d", "missing"], "the asked ids, each once — never the vocabulary")
        #expect(try names(store, []).isEmpty)
    }
}
