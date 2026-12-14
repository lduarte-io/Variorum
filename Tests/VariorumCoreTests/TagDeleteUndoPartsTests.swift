//
//  TagDeleteUndoPartsTests.swift
//  VariorumCoreTests
//
//  VX-1326 (notes/plans/vx-1323/design.md D-5): one "Delete Tag" undo puts
//  EVERYTHING back — the tags and their applications, the gathering from the
//  Trash, the lanes, the tagging list, the group-by — in one transaction, all
//  or nothing; a part changed since (by her or by sync) is left alone; the
//  fold's two cautions hold (a tag sync retired since is not revived; a
//  revived child finds its parent through the resolver); the redo removes
//  exactly what the undo returned, and undo · redo · undo round-trips.
//
//  RED ON OLD, each by its own behavioural revert (named in
//  notes/plans/vx-1323-execution-plan.md): the parts' undo emptied; the parts put back in a
//  transaction of their own before the tags; the gathering's stamp guard
//  dropped; the fold pointer's filter dropped; the parent read without the
//  resolver; the redo's confirm emptied.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1326 D-5 — one undo, everything back")
struct TagDeleteUndoPartsTests {
    /// A day after the harness clock starts: inside the Trash's window.
    private static let now = Date(timeIntervalSince1970: 1_782_864_000 + 86_400)

    private static func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    private static func plan(_ db: AppDatabase, _ tagID: String) throws -> Queries.TagDeletionPlan {
        try db.read { try Queries.tagDeletionPlan($0, tagID: tagID, now: now) }
    }

    /// Every row of `tag`, `post_tag`, `block_tag` and `reading`, every
    /// column but those named.
    private static func rows(
        _ db: AppDatabase, excluding: Set<String> = ["updated_at"]
    ) throws -> [String: [String: [String: DatabaseValue]]] {
        try db.read { db in
            var out: [String: [String: [String: DatabaseValue]]] = [:]
            for table in ["tag", "post_tag", "block_tag", "reading"] {
                var byID: [String: [String: DatabaseValue]] = [:]
                for row in try Row.fetchAll(db, sql: "SELECT * FROM \(table)") {
                    var columns: [String: DatabaseValue] = [:]
                    for (column, value) in row where !excluding.contains(column) { columns[column] = value }
                    byID[row["id"]] = columns
                }
                out[table] = byID
            }
            return out
        }
    }

    private static func column(_ db: AppDatabase, _ column: String, _ readingID: String) throws -> String? {
        try db.fetchString("SELECT \(column) FROM reading WHERE id = ?", [readingID])
    }

    /// walk ⊃ walk/fast, garden; a note wearing walk, a block wearing fast;
    /// "walks" (a gathering on walk — goes), "outdoors" (lanes: gardens ·
    /// walk · either — the walk lane goes), "notebook" (tagging list garden,
    /// walk; group-by walk), "walk book" (stops; named only).
    private struct World {
        let walk: VariorumCore.Tag, fast: VariorumCore.Tag, garden: VariorumCore.Tag
        let note: Container, block: String
        let walks: Reading, outdoors: Reading, notebook: Reading
    }

    private static func world(_ ops: Operations) throws -> World {
        let walk = try ops.createTag(name: "walk")
        let fast = try ops.createTag(parent: walk.id, name: "fast")
        let garden = try ops.createTag(name: "garden")
        let note = try ops.createPost(title: "a walk")
        let block = try ops.seedBlock(in: note.id, text: "brisk").block.id
        _ = try ops.applyTag(walk.id, toPost: note.id)
        _ = try ops.applyTag(fast.id, toBlock: block)
        let walks = try ops.createReading(name: "walks", kind: .gathering, querySpec: spec(.tag(walk.id)))
        let outdoors = try ops.createReading(
            name: "outdoors", kind: .gathering, querySpec: spec(.star),
            lanes: [
                .init(name: "gardens", rule: .tag(garden.id)),
                .init(rule: .tag(walk.id)),
                .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
            ])
        let notebook = try ops.createReading(
            name: "notebook", kind: .book, groupingTagId: walk.id, autoTagIDs: [garden.id, walk.id])
        _ = try ops.createReading(name: "walk book", kind: .book, querySpec: spec(.tag(walk.id)))
        return World(
            walk: walk, fast: fast, garden: garden, note: note, block: block,
            walks: walks, outdoors: outdoors, notebook: notebook)
    }

    /// The world, its delete confirmed whole, and the stack holding only it.
    private static func deleted(_ db: AppDatabase) throws -> (Operations, UndoStack, World, String) {
        let stack = UndoStack()
        let ops = Operations(undoStack: stack)
        let w = try world(ops)
        stack.removeAll()
        try ops.deleteTag(w.walk.id, removing: try plan(db, w.walk.id))
        let stamp = try #require(try db.deletedAt("tag", w.walk.id))
        return (ops, stack, w, stamp)
    }

    /// One undo returns the tag, its sub-tag, their applications, the
    /// gathering, the lanes, the tagging list and the group-by: every row of
    /// the four tables as it was but for `updated_at`.
    @Test func oneUndoReturnsEverything() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try Self.world(ops)
            stack.removeAll()
            let before = try Self.rows(db)
            try ops.deleteTag(w.walk.id, removing: try Self.plan(db, w.walk.id))
            #expect(stack.depth == 1 && stack.topLabel == "Delete Tag")
            #expect(try db.deletedAt("reading", w.walks.id) != nil, "premise: the gathering went")

            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome == UndoStack.Outcome(label: "Delete Tag", changed: true))
            #expect(try Self.rows(db) == before)
            #expect(stack.depth == 0 && stack.redoDepth == 1)
        }
    }

    /// A live tag holding the path refuses the undo (`duplicateTagPath`):
    /// NOTHING comes back — not the gathering, not the lanes — and the entry
    /// stays; renamed, the undo lands whole.
    @Test func aDuplicatePathRefusalReturnsNothingAndKeepsTheEntry() throws {
        try withOperations { _, db in
            let (ops, stack, w, stamp) = try Self.deleted(db)
            let afterDelete = try Self.rows(db)
            let mine = try ops.createTag(name: "walk")
            let beforeUndo = try Self.rows(db)
            #expect(throws: OperationError.duplicateTagPath(path: "walk")) {
                try stack.undo(with: ops)
            }
            #expect(try Self.rows(db) == beforeUndo, "nothing came back")
            #expect(try db.deletedAt("reading", w.walks.id) == stamp)
            #expect(stack.depth == 1, "the entry stays for retry")
            _ = afterDelete

            try ops.renameTag(mine.id, newName: "walking")
            _ = try stack.undo(with: ops)
            #expect(try db.deletedAt("reading", w.walks.id) == nil)
            #expect(try db.deletedAt("tag", w.walk.id) == nil)
            #expect(Reading.decodeOutflow(try Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id, w.walk.id])
        }
    }

    /// A lanes value she edited since the delete is left alone (her newer
    /// edit stands); everything else comes back.
    @Test func aLanesValueSheEditedSinceStands() throws {
        try withOperations { _, db in
            let (ops, stack, w, _) = try Self.deleted(db)
            let hers: [GatheringLanes.Lane] = [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "anything", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
            ]
            try ops.setGatheringLanes(w.outdoors.id, lanes: hers)
            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome?.changed == true)
            #expect(GatheringLanes.decode(try Self.column(db, "lanes", w.outdoors.id)) == hers)
            #expect(try db.deletedAt("reading", w.walks.id) == nil, "the gathering came back")
            #expect(Reading.decodeOutflow(try Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id, w.walk.id])
            #expect(try Self.column(db, "grouping_tag_id", w.notebook.id) == w.walk.id)
            #expect(try db.deletedAt("tag", w.walk.id) == nil)
        }
    }

    /// A gathering put back by hand since is left alone — the undo neither
    /// refuses on it nor writes it; everything else comes back.
    @Test func aGatheringPutBackByHandIsLeftAlone() throws {
        try withOperations { _, db in
            let (ops, stack, w, _) = try Self.deleted(db)
            try ops.restoreReading(w.walks.id)
            let putBack = try db.snapshotRow("reading", w.walks.id, excluding: [])
            _ = try stack.undo(with: ops)
            #expect(try db.snapshotRow("reading", w.walks.id, excluding: []) == putBack)
            #expect(try db.deletedAt("tag", w.walk.id) == nil)
            #expect(try Self.column(db, "grouping_tag_id", w.notebook.id) == w.walk.id)
        }
    }

    /// The Trash's Put back answers for a gathering gone for good (a purge
    /// intent standing): the undo leaves it there and returns the rest.
    @Test func aGatheringGoneForGoodIsLeftAlone() throws {
        try withOperations { _, db in
            let (ops, stack, w, stamp) = try Self.deleted(db)
            try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: w.walks.id)])
            _ = try stack.undo(with: ops)
            #expect(try db.deletedAt("reading", w.walks.id) == stamp)
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM purge_intent WHERE row_id = ? AND deleted_at IS NULL", [w.walks.id]) == 1,
                    "her purge intent stands")
            #expect(try db.deletedAt("tag", w.walk.id) == nil)
        }
    }

    /// A live reading of the same name standing in the wing does not wedge
    /// the undo: the gathering comes back beside it, as the Trash's Put back
    /// would bring it (the name guard is a naming door's, never a recovery's).
    @Test func aSameNamedReadingDoesNotWedgeTheUndo() throws {
        try withOperations { _, db in
            let (ops, stack, w, _) = try Self.deleted(db)
            let twin = try ops.createReading(name: "walks", kind: .gathering, querySpec: Self.spec(.star))
            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome?.changed == true)
            #expect(try db.deletedAt("reading", w.walks.id) == nil)
            #expect(try db.deletedAt("reading", twin.id) == nil)
        }
    }

    /// **The fold's first caution.** A tag sync retired since the delete
    /// (its row now carries `folded_into`) is not revived: it lives on as its
    /// survivor.
    @Test func aTagSyncRetiredSinceIsNotRevived() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let walk = try ops.createTag(name: "walk")
            let note = try ops.createPost(title: "n")
            _ = try ops.applyTag(walk.id, toPost: note.id)
            stack.removeAll()
            try ops.deleteTag(walk.id, removing: .empty)
            let stamp = try #require(try db.deletedAt("tag", walk.id))
            // Sync retired the dead row into a survivor (renamed since, so no
            // path stands in the undo's way).
            let survivor = try ops.createTag(name: "walking")
            try db.write {
                try $0.execute(sql: "UPDATE tag SET folded_into = ? WHERE id = ?", arguments: [survivor.id, walk.id])
            }
            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome == UndoStack.Outcome(label: "Delete Tag", changed: false), "quiet: nothing of the act's")
            #expect(try db.deletedAt("tag", walk.id) == stamp, "the retired copy stays retired")
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM post_tag WHERE tag_id = ? AND deleted_at IS NULL", [walk.id]) == 0)
        }
    }

    /// **The fold's second caution.** A revived tag whose stored parent is a
    /// copy sync retired takes its parent through the resolver: the
    /// survivor's path, and the survivor as its parent.
    @Test func aRevivedChildFindsItsParentThroughTheResolver() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let outdoor = try ops.createTag(name: "outdoor")
            let walk = try ops.createTag(parent: outdoor.id, name: "walk")
            stack.removeAll()
            try ops.deleteTag(walk.id, removing: .empty)
            // Sync retired the parent into a survivor at its path.
            try db.write {
                try $0.execute(sql: "UPDATE tag SET deleted_at = '2026-07-01T09:00:00.000Z' WHERE id = ?",
                               arguments: [outdoor.id])
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at)
                    VALUES ('outdoor-2', 'outdoor', 'outdoor', '', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z')
                    """)
                try $0.execute(sql: "UPDATE tag SET folded_into = 'outdoor-2' WHERE id = ?", arguments: [outdoor.id])
            }
            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome?.changed == true)
            let revived = try #require(try db.read { try VariorumCore.Tag.fetchOne($0, key: walk.id) })
            #expect(revived.deletedAt == nil)
            #expect(revived.parentId == "outdoor-2")
            #expect(revived.path == "outdoor/walk")
        }
    }

    /// The redo removes exactly what the undo returned: the lanes she edited
    /// in between came back with nothing, so the redo leaves her lanes be,
    /// though they still hold a dead lane; the gathering, the tagging list and
    /// the group-by go again, on a fresh stamp.
    @Test func theRedoRemovesExactlyWhatTheUndoReturned() throws {
        try withOperations { _, db in
            let (ops, stack, w, stamp) = try Self.deleted(db)
            let hers: [GatheringLanes.Lane] = [
                .init(name: "walking", rule: .tag(w.walk.id)),
                .init(name: "gardens", rule: .tag(w.garden.id)),
            ]
            try ops.setGatheringLanes(w.outdoors.id, lanes: hers)
            _ = try stack.undo(with: ops)
            let redone = try stack.redoReporting(with: ops)
            #expect(redone == UndoStack.Outcome(label: "Delete Tag", changed: true))
            let fresh = try #require(try db.deletedAt("tag", w.walk.id))
            #expect(fresh != stamp, "a fresh stamp")
            #expect(try db.deletedAt("reading", w.walks.id) == fresh, "the gathering goes again, on the redo's stamp")
            #expect(GatheringLanes.decode(try Self.column(db, "lanes", w.outdoors.id)) == hers,
                    "her lanes came back with nothing, so the redo takes nothing from them")
            #expect(Reading.decodeOutflow(try Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id])
            #expect(try Self.column(db, "grouping_tag_id", w.notebook.id) == nil)
        }
    }

    /// Undo, redo, undo: the second undo returns every row the first did;
    /// the redo leaves every row as the delete did but for its stamps.
    @Test func undoRedoUndoRoundTrips() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try Self.world(ops)
            stack.removeAll()
            let before = try Self.rows(db)
            try ops.deleteTag(w.walk.id, removing: try Self.plan(db, w.walk.id))
            let afterDelete = try Self.rows(db, excluding: ["updated_at", "deleted_at"])
            let deadAfterDelete = try Self.rows(db).mapValues { $0.mapValues { $0["deleted_at"]?.isNull == false } }

            _ = try stack.undo(with: ops)
            #expect(try Self.rows(db) == before)
            _ = try stack.redo(with: ops)
            #expect(try Self.rows(db, excluding: ["updated_at", "deleted_at"]) == afterDelete)
            #expect(try Self.rows(db).mapValues { $0.mapValues { $0["deleted_at"]?.isNull == false } } == deadAfterDelete,
                    "the same rows are dead as after the delete")
            _ = try stack.undo(with: ops)
            #expect(try Self.rows(db) == before)
            #expect(stack.depth == 0 && stack.redoDepth == 1)
        }
    }
}
