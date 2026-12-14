import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The fold resolver (notes/plans/vx-1186/design.md §7): a stored tag id →
/// LIVE(root) · DELETED(root) · UNRESOLVED, following `folded_into` by
/// primary key from a dead row, stopping at the first live row (F1), and
/// reading a loop or an over-long chain as unresolved, never as a delete
/// (F3). Rows are written raw: no production road writes a pointer yet.
@Suite("VX-1186 — the fold resolver: a retired tag is read as its root")
struct TagFoldResolutionTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let dead = "2026-12-02T00:00:00.000Z"

    private func world(_ body: (Database) throws -> Void) throws -> AppDatabase {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in try body(db) }
        return store
    }

    private static func tag(_ db: Database, _ id: String, path: String? = nil) throws {
        try db.execute(
            sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
            arguments: [id, path ?? id, path ?? id, stamp, stamp])
    }

    /// Writes `id` dead, retired into `into` (nil: deleted, no pointer).
    private static func kill(_ db: Database, _ id: String, into: String?) throws {
        try db.execute(
            sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
            arguments: [dead, into, id])
    }

    private func resolve(_ store: AppDatabase, _ id: String) throws -> TagResolution {
        try store.read { (db: Database) throws in try Queries.resolveTag(db, id: id) }
    }

    @Test func aLiveIdResolvesToItself() throws {
        let store = try world { db in try Self.tag(db, "k") }
        #expect(try resolve(store, "k") == .live(rootID: "k"))
        #expect(try resolve(store, "k").liveRootID == "k")
    }

    @Test func aRetiredIdResolvesToItsLiveSurvivor() throws {
        let store = try world { db in
            try Self.tag(db, "k")
            try Self.tag(db, "r", path: "r-copy")
            try Self.kill(db, "r", into: "k")
        }
        #expect(try resolve(store, "r") == .live(rootID: "k"))
    }

    @Test func aChainOfTwoHopsResolvesToTheLiveRoot() throws {
        let store = try world { db in
            try Self.tag(db, "k")
            try Self.tag(db, "m", path: "m-copy")
            try Self.tag(db, "r", path: "r-copy")
            try Self.kill(db, "m", into: "k")
            try Self.kill(db, "r", into: "m")
        }
        #expect(try resolve(store, "r") == .live(rootID: "k"))
        #expect(try resolve(store, "m") == .live(rootID: "k"))
    }

    @Test func aDeletedIdOrAChainEndingAtADeleteResolvesDeleted() throws {
        let store = try world { db in
            try Self.tag(db, "d")
            try Self.tag(db, "r", path: "r-copy")
            try Self.kill(db, "d", into: nil)
            try Self.kill(db, "r", into: "d")
        }
        #expect(try resolve(store, "d") == .deleted(rootID: "d"), "her delete: no pointer")
        #expect(try resolve(store, "r") == .deleted(rootID: "d"), "a class whose root is deleted is deleted")
        #expect(try resolve(store, "r").liveRootID == nil)
    }

    @Test func anUnknownIdIsUnresolved() throws {
        let store = try world { db in try Self.tag(db, "k") }
        #expect(try resolve(store, "nowhere") == .unresolved)
    }

    /// F3: a loop is never read as a delete.
    @Test func aLoopIsUnresolved() throws {
        let store = try world { db in
            try Self.tag(db, "a")
            try Self.tag(db, "b", path: "b-copy")
            try Self.tag(db, "s", path: "s-self")
            try Self.kill(db, "a", into: "b")
            try Self.kill(db, "b", into: "a")
            try Self.kill(db, "s", into: "s")
        }
        #expect(try resolve(store, "a") == .unresolved)
        #expect(try resolve(store, "b") == .unresolved)
        #expect(try resolve(store, "s") == .unresolved, "a row pointing at itself")
    }

    /// A chain of exactly the bound resolves; one hop more reads as
    /// unresolved, never as a delete.
    @Test func theHopBound() throws {
        let bound = Queries.tagFoldHopBound
        let ids = (0...(bound + 1)).map { String(format: "t%03d", $0) }
        let store = try world { db in
            for id in ids { try Self.tag(db, id) }
            // t000 → t001 → … → t(bound+1), the last one live.
            for (from, to) in zip(ids.dropLast(), ids.dropFirst()) { try Self.kill(db, from, into: to) }
        }
        #expect(try resolve(store, ids[1]) == .live(rootID: ids[bound + 1]), "exactly \(bound) hops resolve")
        #expect(try resolve(store, ids[0]) == .unresolved, "\(bound + 1) hops run past the bound")
    }

    /// F1: a pointer is read only on a dead row — a live row carrying one is
    /// the tag itself.
    @Test func aLiveRowCarryingAStrayPointerResolvesToItself() throws {
        let store = try world { db in
            try Self.tag(db, "k")
            try Self.tag(db, "x", path: "x-copy")
            try db.execute(sql: "UPDATE tag SET folded_into = 'k' WHERE id = 'x'")
            try Self.tag(db, "r", path: "r-copy")
            try Self.kill(db, "r", into: "x")
        }
        #expect(try resolve(store, "x") == .live(rootID: "x"))
        #expect(try resolve(store, "r") == .live(rootID: "x"), "the walk stops at the first live row")
    }

    @Test func theBatchFormAnswersEachDistinctIdByTheSameRule() throws {
        let store = try world { db in
            try Self.tag(db, "k")
            try Self.tag(db, "r", path: "r-copy")
            try Self.tag(db, "d", path: "d-copy")
            try Self.kill(db, "r", into: "k")
            try Self.kill(db, "d", into: nil)
        }
        let answers = try store.read { (db: Database) throws in
            try Queries.resolveTags(db, ids: ["k", "r", "d", "nowhere", "r"])
        }
        #expect(answers == [
            "k": .live(rootID: "k"),
            "r": .live(rootID: "k"),
            "d": .deleted(rootID: "d"),
            "nowhere": .unresolved,
        ])
        for (id, answer) in answers {
            #expect(try resolve(store, id) == answer, "\(id): one rule for one id and many")
        }
        #expect(try store.read { (db: Database) throws in try Queries.resolveTags(db, ids: [String]()) }.isEmpty)
    }
}
