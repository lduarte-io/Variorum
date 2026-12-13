import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// Putting a wearing back after a fold (notes/plans/vx-1186/design.md §7,
/// edge E31's put-back arm): a dead application keeps the tag id it died
/// under, and a fold since retired that tag. Every road that puts the row
/// back — a note's Put back, a block's, and the undo halves that revive a tag
/// application by its id — files it under the retired copy's SURVIVOR in the
/// same write, so the note comes back wearing the tag it wore, on both
/// devices. Before this, each road required the row's own tag to be live and
/// the wearing stayed dead.
@Suite("VX-1186 — a wearing put back after a fold comes back under the survivor")
struct TagFoldPutBackTests {
    /// B mints "walk" and `build`s on it (the wearing dies there); A, earlier
    /// by its clock, mints its own; at quiescence B's copy is retired into
    /// A's on both devices. Answers the survivor and the world.
    private func foldAfter<World>(
        _ build: (Operations, AppDatabase, _ walk: String) throws -> World
    ) async throws -> (a: SyncClient, b: SyncClient, server: FakeSyncServer, retired: String, survivor: String, world: World) {
        let (a, b, server) = try furniturePair()
        let (walk, world) = try b.with { ops, db in
            let walk = try ops.createTag(name: "walk").id
            return (walk, try build(ops, db, walk))
        }
        let survivor = try a.with { ops, _ in try ops.createTag(name: "walk").id }
        try await productionQuiescence(a, b, server: server)
        for client in [a, b] {
            #expect(try client.db.fetchString("SELECT folded_into FROM tag WHERE id = ?", [walk]) == survivor,
                    "\(client.name): the premise — B's walk is retired into A's")
        }
        return (a, b, server, walk, survivor, world)
    }

    private func liveWearings(_ client: SyncClient, _ table: String, _ column: String, _ target: String) throws -> [String] {
        try client.db.read { db in
            try String.fetchAll(
                db, sql: "SELECT tag_id FROM \(table) WHERE \(column) = ? AND deleted_at IS NULL ORDER BY tag_id",
                arguments: [target])
        }
    }

    private static func stamp(_ db: AppDatabase, _ table: String, _ id: String) throws -> String? {
        try db.fetchString("SELECT deleted_at FROM \(table) WHERE id = ?", [id])
    }

    @Test func aNotePutBackAfterAFoldWearsTheSurvivor() async throws {
        let f = try await foldAfter { ops, _, walk in
            let note = try ops.createPost(title: "a walk")
            let wearing = try ops.applyTag(walk, toPost: note.id)
            try ops.deleteContainer(note.id)
            return (note: note.id, wearing: wearing.id)
        }
        try f.b.with { ops, _ in try ops.restoreContainer(f.world.note) }
        try await productionQuiescence(f.a, f.b, server: f.server)
        #expect(try f.a.syncedDump() == f.b.syncedDump())
        for client in [f.a, f.b] {
            #expect(try client.db.deletedAt("container", f.world.note) == nil)
            #expect(try liveWearings(client, "post_tag", "post_id", f.world.note) == [f.survivor],
                    "\(client.name): the note came back wearing the survivor, once")
            #expect(try client.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [f.world.wearing]) == f.survivor,
                    "\(client.name): its own wearing, filed under the survivor")
        }
    }

    @Test func aBlockPutBackAfterAFoldWearsTheSurvivor() async throws {
        let f = try await foldAfter { ops, _, walk in
            let note = try ops.createPost(title: "a note")
            let block = try ops.newBlock(in: note.id, text: "a walk", registeringUndo: false).block.id
            _ = try ops.newBlock(in: note.id, text: "stays", registeringUndo: false)
            _ = try ops.applyTag(walk, toBlock: block)
            try ops.deleteBlock(block)
            return block
        }
        _ = try f.b.with { ops, _ in try ops.restoreBlock(f.world) }
        try await productionQuiescence(f.a, f.b, server: f.server)
        #expect(try f.a.syncedDump() == f.b.syncedDump())
        for client in [f.a, f.b] {
            #expect(try liveWearings(client, "block_tag", "block_id", f.world) == [f.survivor],
                    "\(client.name): the block came back wearing the survivor")
        }
    }

    /// One live wearing per tag and note: a note put back already wearing the
    /// survivor keeps the wearing it has, and two retired copies of one class
    /// revive ONE wearing — the smaller id. (One store, the fold's rows
    /// written raw, so each case is reached deliberately.)
    @Test func aPutBackRevivesOneWearingPerSurvivor() throws {
        try withOperations { ops, db in
            let keeper = try ops.createTag(name: "walk")
            let copies = try ["walk-copy-1", "walk-copy-2"].map { try ops.createTag(name: $0) }
            let beside = try ops.createPost(title: "already wears the survivor")
            let both = try ops.createPost(title: "wears both copies")
            let kept = try ops.applyTag(keeper.id, toPost: beside.id).id
            let besideCopy = try ops.applyTag(copies[0].id, toPost: beside.id).id
            let first = try ops.applyTag(copies[0].id, toPost: both.id).id
            let second = try ops.applyTag(copies[1].id, toPost: both.id).id
            try ops.deleteContainer(beside.id)
            try ops.deleteContainer(both.id)
            try db.write { db in
                for copy in copies {
                    try db.execute(
                        sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
                        arguments: ["2026-12-02T00:00:00.000Z", keeper.id, copy.id])
                }
            }
            try ops.restoreContainer(beside.id)
            try ops.restoreContainer(both.id)
            let live = { (note: String) in
                try db.read { db in
                    try String.fetchAll(db, sql: "SELECT id FROM post_tag WHERE post_id = ? AND deleted_at IS NULL", arguments: [note])
                }
            }
            #expect(try live(beside.id) == [kept], "the survivor's own wearing stands; the copy's stays dead")
            #expect(try db.deletedAt("post_tag", besideCopy) != nil)
            let smaller = min(first, second)
            #expect(try live(both.id) == [smaller], "two copies of one class revive one wearing — the smaller id")
            #expect(try db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [smaller]) == keeper.id)
        }
    }

    /// The wire's `remove_tag` undo (and `apply_tag`'s redo) half: the
    /// application it revives by id comes back under the survivor.
    @Test func theWiresUntagUndoneAfterAFoldPutsTheSurvivorBack() async throws {
        let f = try await foldAfter { ops, db, walk in
            let note = try ops.createPost(title: "a walk")
            let wearing = try ops.applyTag(walk, toPost: note.id).id
            _ = try ops.removeTagForClient(path: "walk", fromNote: note.id, undoLabel: "claude-code's untag")
            return (note: note.id, wearing: wearing, stamp: try Self.stamp(db, "post_tag", wearing))
        }
        #expect(try f.b.with { ops, _ in try ops.reapplyAppliedTag(f.world.wearing, undoneOn: f.world.stamp) },
                "the undo half put the wearing back")
        try await productionQuiescence(f.a, f.b, server: f.server)
        for client in [f.a, f.b] {
            #expect(try liveWearings(client, "post_tag", "post_id", f.world.note) == [f.survivor],
                    "\(client.name): the note wears the survivor again")
        }
    }

    /// `replace_tag`'s undo half, the same revival by id.
    @Test func theWiresTagSwapUndoneAfterAFoldPutsTheSurvivorBack() async throws {
        let f = try await foldAfter { ops, db, walk in
            let note = try ops.createPost(title: "a walk")
            let wearing = try ops.applyTag(walk, toPost: note.id).id
            let stamp = try db.write { db in try ops.tombstoneTagApplication(db, wearing) }
            return (note: note.id, wearing: wearing, stamp: stamp)
        }
        #expect(try f.b.with { ops, db in
            try db.write { db in try ops.reviveTagApplication(db, f.world.wearing, deadOn: f.world.stamp) }
        }, "the undo half put the wearing back")
        try await productionQuiescence(f.a, f.b, server: f.server)
        for client in [f.a, f.b] {
            #expect(try liveWearings(client, "post_tag", "post_id", f.world.note) == [f.survivor],
                    "\(client.name): the note wears the survivor again")
        }
    }

    /// A lane move's undo: the tag the move took off — retired since — comes
    /// back as the survivor, and the note files in its lane again.
    @Test func aLaneMoveUndoneAfterAFoldPutsTheSurvivorBack() async throws {
        let f = try await foldAfter { ops, db, walk in
            let garden = try ops.createTag(name: "garden").id
            let note = try ops.createPost(title: "a walk").id
            _ = try ops.applyTag(walk, toPost: note)
            let board = try ops.createReading(
                name: "the board", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(walk), .tag(garden)])),
                lanes: [GatheringLanes.Lane(rule: .tag(walk)), GatheringLanes.Lane(rule: .tag(garden))]).id
            let (_, rows) = try db.write { db in
                try ops.moveNoteToLaneRows(db, note, in: board, to: .lane(1), allowRemoving: [walk])
            }
            return (note: note, garden: garden, board: board, rows: try #require(rows))
        }
        #expect(try f.b.with { ops, _ in try ops.revertLaneMove(f.world.rows) } != nil, "the undo changed the rows")
        try await productionQuiescence(f.a, f.b, server: f.server)
        let (board, note) = (f.world.board, f.world.note)
        for client in [f.a, f.b] {
            #expect(try liveWearings(client, "post_tag", "post_id", note) == [f.survivor],
                    "\(client.name): the note wears the survivor again, and garden is off")
            let lane = try await client.db.read { db in
                try Queries.assembleReading(db, readingID: board).first { $0.postID == note }?.laneIndex
            }
            #expect(lane == 0, "\(client.name): it files in its lane again")
        }
    }
}
