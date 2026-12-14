//
//  TagDeleteActTests.swift
//  VariorumCoreTests
//
//  VX-1326 (notes/plans/vx-1323/design.md D-4): `deleteTag(_:removing:)` —
//  the door hands back the plan it showed; inside the one transaction the
//  plan is read again and only what is in BOTH is written, on the delete's
//  one stamp: a gathering to the Trash, a lanes value without its dead lanes,
//  a tagging list without the entry, a stored group-by cleared. A stopping
//  book is named and never written; no `query_spec` is ever written; with
//  nothing confirmed the delete is the tags alone, byte for byte.
//
//  RED ON OLD by behavioural revert: `writeTagDeletionParts` returning no
//  parts and writing nothing (the API kept) — every "goes", "removed" and
//  "cleared" expectation fails; the parity and "never more" controls stay
//  green. The query_spec pin is checked by a mutation instead (the act
//  clearing the stopping book's rule), since it pins an absence.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1326 D-4 — the delete never removes more than its confirm listed")
struct TagDeleteActTests {
    private typealias Plan = Queries.TagDeletionPlan

    /// A day after the harness clock starts: inside the Trash's window.
    private static let now = Date(timeIntervalSince1970: 1_782_864_000 + 86_400)

    private static func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    private static func plan(_ db: AppDatabase, _ tagID: String) throws -> Plan {
        try db.read { try Queries.tagDeletionPlan($0, tagID: tagID, now: now) }
    }

    /// Every column of every reading row, by id.
    private static func readings(_ db: AppDatabase, excluding: Set<String> = []) throws -> [String: [String: DatabaseValue]] {
        try db.read { db in
            var out: [String: [String: DatabaseValue]] = [:]
            for row in try Row.fetchAll(db, sql: "SELECT * FROM reading") {
                var columns: [String: DatabaseValue] = [:]
                for (column, value) in row where !excluding.contains(column) { columns[column] = value }
                out[row["id"]] = columns
            }
            return out
        }
    }

    private static func column(_ db: AppDatabase, _ column: String, _ readingID: String) throws -> String? {
        try db.fetchString("SELECT \(column) FROM reading WHERE id = ?", [readingID])
    }

    /// The world: walk (with walk/fast) and garden; a note wearing walk;
    ///   · "walks"   — a gathering on walk alone (goes);
    ///   · "outdoors" — a starred gathering with lanes: gardens · walk · fast
    ///     walks · either (walk or garden) — walk and fast walks go;
    ///   · "notebook" — a book whose tagging list is garden, gone (a leftover
    ///     from an earlier delete), walk, and whose group-by is walk;
    ///   · "walk book" — a book collecting walk alone (stops: named only);
    ///   · "keeps" — a gathering on `garden or walk` (still works).
    private struct World {
        let walk: VariorumCore.Tag, fast: VariorumCore.Tag, garden: VariorumCore.Tag, gone: String
        let note: Container
        let walks: Reading, outdoors: Reading, notebook: Reading, walkBook: Reading, keeps: Reading
    }

    private static func world(_ ops: Operations, _ db: AppDatabase) throws -> World {
        let walk = try ops.createTag(name: "walk")
        let fast = try ops.createTag(parent: walk.id, name: "fast")
        let garden = try ops.createTag(name: "garden")
        let gone = try ops.createTag(name: "gone").id
        let note = try ops.createPost(title: "a walk")
        _ = try ops.applyTag(walk.id, toPost: note.id)
        let walks = try ops.createReading(name: "walks", kind: .gathering, querySpec: spec(.tag(walk.id)))
        let outdoors = try ops.createReading(
            name: "outdoors", kind: .gathering, querySpec: spec(.star),
            lanes: [
                .init(name: "gardens", rule: .tag(garden.id)),
                .init(rule: .tag(walk.id)),
                .init(name: "fast walks", rule: .tag(fast.id)),
                .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
            ])
        let notebook = try ops.createReading(
            name: "notebook", kind: .book, groupingTagId: walk.id, autoTagIDs: [garden.id, gone, walk.id])
        let walkBook = try ops.createReading(name: "walk book", kind: .book, querySpec: spec(.tag(walk.id)))
        let keeps = try ops.createReading(
            name: "keeps", kind: .gathering, querySpec: spec(.or([.tag(garden.id), .tag(walk.id)])))
        try ops.deleteTag(gone, removing: .empty)
        return World(
            walk: walk, fast: fast, garden: garden, gone: gone, note: note,
            walks: walks, outdoors: outdoors, notebook: notebook, walkBook: walkBook, keeps: keeps)
    }

    /// The whole confirm: everything it lists is written, in one transaction
    /// on the tags' one stamp; the stopping book is named and not written;
    /// the answer is what it did.
    @Test func theConfirmedPlanIsWrittenOnTheDeletesOneStamp() throws {
        try withOperations { ops, db in
            let w = try Self.world(ops, db)
            let plan = try Self.plan(db, w.walk.id)
            let before = try Self.readings(db)

            let done = try ops.deleteTag(w.walk.id, removing: plan)

            let stamp = try #require(try db.deletedAt("tag", w.walk.id))
            #expect(try db.deletedAt("tag", w.fast.id) == stamp)
            #expect(done.tagIDs == [w.walk.id, w.fast.id])
            #expect(try db.deletedAt("reading", w.walks.id) == stamp, "the gathering goes on the delete's stamp")
            #expect(try db.read { try Queries.isTrashRow($0, book: w.walks.id, now: Self.now) })
            #expect(GatheringLanes.decode(try Self.column(db, "lanes", w.outdoors.id)) == [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "either", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
            ], "the dead lanes leave; the others stay in their order")
            #expect(Reading.decodeOutflow(try Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id, w.gone],
                    "the entry leaves; every other stored id stays exactly as stored, the earlier leftover too")
            #expect(try Self.column(db, "grouping_tag_id", w.notebook.id) == nil, "the group-by is cleared")
            let after = try Self.readings(db)
            #expect(after[w.walkBook.id] == before[w.walkBook.id], "a stopping book is never written")
            #expect(after[w.keeps.id] == before[w.keeps.id], "a rule that still works is never written")
            #expect(plan.gatheringsToTrash.map(\.name) == ["walks"] && plan.lanes.count == 2
                    && plan.taggingListEntries.count == 1 && plan.groupBys.count == 1
                    && plan.stoppingBooks.map(\.name) == ["walk book"], "premise: the plan as the world says")
            #expect(done.removed == plan, "everything it listed still held, and it answers so")
        }
    }

    /// No write of the act touches a stored rule: every reading's
    /// `query_spec` reads byte for byte as before (the gathering that goes
    /// keeps its rule, the stopping book its own).
    @Test func noRuleIsEverWritten() throws {
        try withOperations { ops, db in
            let w = try Self.world(ops, db)
            let rules = try db.read {
                try Row.fetchAll($0, sql: "SELECT id, query_spec FROM reading").map { ($0["id"] as String, $0["query_spec"] as String?) }
            }
            try ops.deleteTag(w.walk.id, removing: try Self.plan(db, w.walk.id))
            for (id, rule) in rules {
                #expect(try Self.column(db, "query_spec", id) == rule, "\(id)")
            }
        }
    }

    /// With nothing confirmed the delete is the tags alone: no reading row changes
    /// by a byte, and only the tags' rows reach the outbox.
    @Test func nothingConfirmedIsTodaysDelete() throws {
        try withOperations { ops, db in
            let w = try Self.world(ops, db)
            let before = try Self.readings(db)
            try db.clearOutbox()
            let done = try ops.deleteTag(w.walk.id, removing: .empty)
            #expect(done == Operations.TagDeletionResult(tagIDs: [w.walk.id, w.fast.id], removed: .empty))
            #expect(try Self.readings(db) == before)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM sync_outbox WHERE table_name = 'reading'") == 0)
        }
    }

    /// Something that became dead after the confirm was drawn is not removed
    /// (a lane added since, a gathering whose rule was narrowed since);
    /// something the confirm listed that is no longer as listed is skipped (a
    /// lane she renamed, a gathering she put in the Trash herself).
    @Test func neverMoreThanTheConfirmListed() throws {
        try withOperations { ops, db in
            let w = try Self.world(ops, db)
            let plan = try Self.plan(db, w.walk.id)
            // Since the confirm was drawn:
            let late = try ops.createReading(
                name: "late", kind: .gathering, querySpec: Self.spec(.star), lanes: [.init(rule: .tag(w.walk.id))])
            try db.write {
                try $0.execute(sql: "UPDATE reading SET query_spec = ? WHERE id = ?",
                               arguments: [try Self.spec(.tag(w.walk.id)), w.keeps.id])
            }
            try ops.setGatheringLanes(w.outdoors.id, lanes: [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "walking", rule: .tag(w.walk.id)),
                .init(name: "fast walks", rule: .tag(w.fast.id)),
                .init(name: "either", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
            ])
            _ = try ops.deleteReading(w.walks.id)
            let trashedStamp = try db.deletedAt("reading", w.walks.id)

            let done = try ops.deleteTag(w.walk.id, removing: plan)

            #expect(try Self.column(db, "lanes", late.id) == (try GatheringLanes.encode([.init(rule: .tag(w.walk.id))])),
                    "a lane that died after the confirm stays, a leftover")
            #expect(try db.deletedAt("reading", w.keeps.id) == nil, "a gathering that died after the confirm stays")
            #expect(GatheringLanes.decode(try Self.column(db, "lanes", w.outdoors.id)) == [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "walking", rule: .tag(w.walk.id)),
                .init(name: "either", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
            ], "the renamed lane is not the lane it listed; the unchanged one goes")
            #expect(try db.deletedAt("reading", w.walks.id) == trashedStamp, "her own Trash stamp is untouched")
            #expect(done.removed.gatheringsToTrash.isEmpty)
            #expect(done.removed.lanes.map(\.heading) == ["fast walks"])
        }
    }

    /// A lane is matched by its exact value, as many times as the confirm
    /// lists it: of two identical dead lanes, a confirm listing one removes
    /// one.
    @Test func aLaneListedOnceGoesOnce() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let twin = GatheringLanes.Lane(name: "twin", rule: .tag(walk.id))
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: Self.spec(.star), lanes: [twin, .init(rule: .star), twin])
            var plan = try Self.plan(db, walk.id)
            #expect(plan.lanes.map(\.index) == [0, 2], "premise: both twins are dead")
            plan.lanes.removeLast()
            try ops.deleteTag(walk.id, removing: plan)
            #expect(GatheringLanes.decode(try Self.column(db, "lanes", gathering.id)) == [.init(rule: .star), twin])
        }
    }

    /// The gatherings that go keep everything on their rows (P-1323-B2-1),
    /// and an archived one goes archived (P-1323-D1).
    @Test func aGatheringGoesWholeAndAnArchivedOneStaysArchived() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, groupingTagId: walk.id, querySpec: Self.spec(.tag(walk.id)),
                lanes: [.init(rule: .tag(walk.id))])
            try ops.archiveReading(gathering.id)
            let before = try Self.readings(db, excluding: ["deleted_at", "updated_at"])
            try ops.deleteTag(walk.id, removing: try Self.plan(db, walk.id))
            #expect(try db.deletedAt("reading", gathering.id) == (try db.deletedAt("tag", walk.id)))
            #expect(try Self.readings(db, excluding: ["deleted_at", "updated_at"]) == before,
                    "nothing but the tombstone: archived, lanes and group-by as they were")
            #expect(try Self.column(db, "archived_at", gathering.id) != nil)
        }
    }

    /// The writes are identity-level: no note is touched, no churn accrues.
    @Test func noNoteIsTouched() throws {
        try withOperations { ops, db in
            let w = try Self.world(ops, db)
            let note = try db.snapshotRow("container", w.note.id)
            try db.clearOutbox()
            try ops.deleteTag(w.walk.id, removing: try Self.plan(db, w.walk.id))
            #expect(try db.snapshotRow("container", w.note.id) == note)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM sync_outbox WHERE table_name = 'container'") == 0)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM sync_outbox WHERE table_name = 'reading'") == 3,
                    "the gathering, the laned gathering and the notebook travel as ordinary row changes")
        }
    }
}
