import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1186 — THE FOLD POINTER (v1_40, riding the undeployed marker-16 event;
// the design `notes/plans/vx-1186/design.md` §3). `tag.folded_into` names the
// tag a sync fold retired a row into; the tag cascade gains one condition so a
// tombstone carrying a pointer takes nothing with it. Red on the pre-event
// tree by construction: the column did not exist and the cascade had no
// condition on it.

@Suite("VX-1186 — v1_40: the fold pointer and the tag cascade's added condition")
struct TagFoldPointerSchemaTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let retiredAt = "2026-12-02T00:00:00.000Z"
    private static let previous = "v1_39_lanes_and_tag_color"

    private static func deletedAt(_ db: Database, _ table: String, _ id: String) throws -> String? {
        try String.fetchOne(db, sql: "SELECT deleted_at FROM \(table) WHERE id = ?", arguments: [id])
    }

    private static func triggerSQL(_ db: Database) throws -> String? {
        try String.fetchOne(
            db, sql: "SELECT sql FROM sqlite_master WHERE type = 'trigger' AND name = 'cascade_tag_tombstone'")
    }

    private static func indexSQL(_ db: Database) throws -> String? {
        try String.fetchOne(
            db, sql: "SELECT sql FROM sqlite_master WHERE type = 'index' AND name = 'idx_tag_folded_into'")
    }

    /// Two tags of one path's history (`t1` the copy a fold would retire, `t2`
    /// the survivor), a child tag, a note and a block wearing `t1`.
    private static func seedWorld(_ db: Database) throws {
        try Fixture.tag(db, id: "t1", name: "monday", path: "monday")
        try Fixture.tag(db, id: "t2", name: "monday2", path: "monday2")
        try Fixture.tag(db, id: "t3", name: "early", path: "monday/early", parentId: "t1")
        try Fixture.container(db, id: "c1")
        try Fixture.block(db, id: "b1")
        try Fixture.postTag(db, id: "pt1", tagId: "t1", postId: "c1")
        try Fixture.blockTag(db, id: "bt1", tagId: "t1", blockId: "b1")
    }

    // MARK: The column, the index, the foreign key

    @Test func aFreshStoreCarriesThePointerAsANullableForeignKeyWithAPartialIndex() throws {
        let store = try AppDatabase.inMemory()
        try store.read { (db: Database) throws in
            let columns = try Row.fetchAll(db, sql: "PRAGMA table_info(tag)")
            let column = try #require(columns.first { $0["name"] == "folded_into" })
            #expect(column["type"] == "TEXT")
            #expect(column["notnull"] == 0, "nullable: NULL is a live or deleted tag")
            #expect((column["dflt_value"] as String?) == nil, "no default — a bare ADD COLUMN writes no row")
            let keys = try Row.fetchAll(db, sql: "PRAGMA foreign_key_list(tag)")
            #expect(keys.contains { ($0["from"] as String) == "folded_into" && ($0["table"] as String) == "tag"
                && ($0["to"] as String?) == "id" }, "a declared foreign key to tag(id) (D-2)")
            let index = try #require(try Self.indexSQL(db))
            #expect(index.contains("ON tag(folded_into)") && index.contains("WHERE folded_into IS NOT NULL"),
                    "the partial index serves the reverse walk, ∝ the retired copies")
        }
        let tag = try #require(SyncSchema.table(named: "tag"))
        #expect(tag.plainColumns.contains("folded_into") && !tag.encryptedColumns.contains("folded_into"),
                "PLAIN under E2EE — an id")
    }

    /// The exact state transition: a store at v1_39 holding live, child and
    /// dead tags and their applications migrates to v1_40 — every
    /// pre-existing value byte-identical, the pointer NULL on every row, the
    /// outbox untouched, and the cascade now carrying the added condition.
    @Test func aMigratedStoreGainsThePointerNullAndTheGuardedCascadeAndNothingElseMoves() throws {
        let queue = try DatabaseQueue()
        try AppDatabase.migrator.migrate(queue, upTo: Self.previous)
        try queue.write { (db: Database) throws in
            try Self.seedWorld(db)
            try Fixture.tag(db, id: "t4", name: "gone", path: "gone")
            try Fixture.tombstone(db, table: "tag", id: "t4", at: Self.stamp)
        }
        let oldColumns = try queue.read { (db: Database) throws in
            try Row.fetchAll(db, sql: "PRAGMA table_info(tag)").map { $0["name"] as String }
        }
        #expect(!oldColumns.contains("folded_into"), "red on the pre-event tree: the column did not exist")
        func rows(_ db: Database, _ table: String, _ columns: [String]) throws -> [String] {
            try Row.fetchAll(db, sql: "SELECT \(columns.joined(separator: ", ")) FROM \(table) ORDER BY id")
                .map { row in columns.map { "\($0)=\(String(describing: row[$0] as DatabaseValue))" }.joined(separator: "|") }
        }
        let (tagsBefore, applicationsBefore, outboxBefore, cascadeBefore) = try queue.read { (db: Database) throws in
            (try rows(db, "tag", oldColumns),
             try rows(db, "post_tag", ["id", "tag_id", "post_id", "deleted_at"])
                + rows(db, "block_tag", ["id", "tag_id", "block_id", "deleted_at"]),
             try String.fetchAll(db, sql: "SELECT table_name || '/' || row_id FROM sync_outbox ORDER BY 1"),
             try Self.triggerSQL(db))
        }
        #expect(cascadeBefore?.contains("folded_into") == false)

        try AppDatabase.migrator.migrate(queue)

        try queue.read { (db: Database) throws in
            #expect(try rows(db, "tag", oldColumns) == tagsBefore, "every pre-existing tag value byte-identical")
            #expect(try rows(db, "post_tag", ["id", "tag_id", "post_id", "deleted_at"])
                    + rows(db, "block_tag", ["id", "tag_id", "block_id", "deleted_at"]) == applicationsBefore)
            #expect(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM tag WHERE folded_into IS NULL") == 4,
                    "the pointer arrives NULL on every tag, live and dead")
            #expect(try String.fetchAll(db, sql: "SELECT table_name || '/' || row_id FROM sync_outbox ORDER BY 1")
                    == outboxBefore, "the migration writes no row — nothing new to push")
            let cascade = try #require(try Self.triggerSQL(db))
            #expect(cascade.contains("AND NEW.folded_into IS NULL"), "the cascade carries the added condition")
        }
        // The migrated store's cascade still takes a deleted tag's wearings.
        try queue.write { db in try Fixture.tombstone(db, table: "tag", id: "t1", at: Self.retiredAt) }
        try queue.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "post_tag", "pt1") == Self.retiredAt)
            #expect(try Self.deletedAt(db, "block_tag", "bt1") == Self.retiredAt)
        }
    }

    /// A fresh store runs v1's cascade and then v1_40's replacement, so it
    /// ends holding the same trigger and index a migrated store does.
    @Test func aFreshStoreAndAMigratedStoreHoldTheIdenticalCascadeAndIndex() throws {
        let migrated = try DatabaseQueue()
        try AppDatabase.migrator.migrate(migrated, upTo: Self.previous)
        try migrated.write { db in try Self.seedWorld(db) }
        try AppDatabase.migrator.migrate(migrated)
        let fresh = try AppDatabase.inMemory()
        let freshShape = try fresh.read { db in (try Self.triggerSQL(db), try Self.indexSQL(db)) }
        let migratedShape = try migrated.read { db in (try Self.triggerSQL(db), try Self.indexSQL(db)) }
        #expect(freshShape.0 != nil && freshShape.0 == migratedShape.0, "the cascade is byte-identical")
        #expect(freshShape.1 != nil && freshShape.1 == migratedShape.1, "the index is byte-identical")
        let cascade = try #require(freshShape.0)
        #expect(cascade.contains(
            "WHEN OLD.deleted_at IS NULL AND NEW.deleted_at IS NOT NULL AND NEW.folded_into IS NULL"))
    }

    // MARK: The cascade

    @Test func aDeleteWithNoPointerStillCascadesToItsApplicationsButNotItsSubtree() throws {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in
            try Self.seedWorld(db)
            try Fixture.tombstone(db, table: "tag", id: "t1", at: Self.retiredAt)
        }
        try store.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "post_tag", "pt1") == Self.retiredAt)
            #expect(try Self.deletedAt(db, "block_tag", "bt1") == Self.retiredAt)
            #expect(try Self.deletedAt(db, "tag", "t3") == nil, "a sub-tag is never the trigger's")
        }
    }

    @Test func aRetirementWrittenWithItsPointerInOneStatementCascadesNothing() throws {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in
            try Self.seedWorld(db)
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = ? WHERE id = 't1'",
                arguments: [Self.retiredAt, Self.retiredAt, "t2"])
        }
        try store.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "tag", "t1") == Self.retiredAt)
            #expect(try String.fetchOne(db, sql: "SELECT folded_into FROM tag WHERE id = 't1'") == "t2")
            #expect(try Self.deletedAt(db, "post_tag", "pt1") == nil, "the note keeps its wearing")
            #expect(try Self.deletedAt(db, "block_tag", "bt1") == nil, "the block keeps its wearing")
        }
    }

    @Test func aRetirementLandedBySyncRowApplyCascadesNothing() throws {
        let store = try AppDatabase.inMemory()
        try store.write { db in try Self.seedWorld(db) }
        let table = try #require(SyncSchema.table(named: "tag"))
        var retired = try #require(try store.read { db in try SyncRow.fetch(db, table: table, rowID: "t1") })
        retired.columns["deleted_at"] = .text(Self.retiredAt)
        retired.columns["updated_at"] = .text(Self.retiredAt)
        retired.columns["folded_into"] = .text("t2")
        retired.syncVersion = 3
        try store.applyingRemote { db in try retired.apply(db) }
        try store.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "tag", "t1") == Self.retiredAt, "the row landed dead")
            #expect(try String.fetchOne(db, sql: "SELECT folded_into FROM tag WHERE id = 't1'") == "t2")
            #expect(try Self.deletedAt(db, "post_tag", "pt1") == nil)
            #expect(try Self.deletedAt(db, "block_tag", "bt1") == nil)
        }
    }

    /// The transition is NULL → value on `deleted_at` alone: a row already
    /// dead that gains or loses a pointer, or is re-stamped, fires nothing.
    @Test func aDeadRowGainingOrLosingAPointerFiresNothing() throws {
        let store = try AppDatabase.inMemory()
        try store.write { (db: Database) throws in
            try Self.seedWorld(db)
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, folded_into = 't2' WHERE id = 't1'",
                arguments: [Self.retiredAt])
            try db.execute(sql: "UPDATE tag SET folded_into = NULL WHERE id = 't1'")
            try db.execute(sql: "UPDATE tag SET folded_into = 't2' WHERE id = 't1'")
            try db.execute(sql: "UPDATE tag SET folded_into = NULL WHERE id = 't1'")
            try db.execute(sql: "UPDATE tag SET deleted_at = ? WHERE id = 't1'", arguments: [Self.stamp])
        }
        try store.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "post_tag", "pt1") == nil)
            #expect(try Self.deletedAt(db, "block_tag", "bt1") == nil)
        }
    }

    // MARK: The foreign key

    @Test func theForeignKeyRefusesAPointerToAMissingRow() throws {
        let store = try AppDatabase.inMemory()
        try store.write { db in try Self.seedWorld(db) }
        // An ordinary write checks at once.
        #expect(throws: (any Error).self) {
            try store.write { (db: Database) throws in
                try db.execute(sql: "UPDATE tag SET folded_into = 'missing' WHERE id = 't1'")
            }
        }
        // Under the apply's deferred checks the statement passes and the
        // COMMIT refuses, rolling the whole batch back.
        #expect(throws: (any Error).self) {
            try store.write { (db: Database) throws in
                try db.execute(sql: "PRAGMA defer_foreign_keys = ON")
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = ?, folded_into = 'missing' WHERE id = 't1'",
                    arguments: [Self.retiredAt])
            }
        }
        try store.read { (db: Database) throws in
            #expect(try Self.deletedAt(db, "tag", "t1") == nil, "the refused batch left nothing behind")
            #expect(try String.fetchOne(db, sql: "SELECT folded_into FROM tag WHERE id = 't1'") == nil)
        }
    }

    @Test func theRecordCarriesThePointer() throws {
        let store = try AppDatabase.inMemory()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        try store.write { (db: Database) throws in
            try Tag(id: "k", name: "ideas", path: "ideas", createdAt: now, updatedAt: now).insert(db)
            try Tag(id: "r", name: "ideas", path: "ideas", foldedInto: "k",
                    createdAt: now, updatedAt: now, deletedAt: now).insert(db)
        }
        let retired = try #require(try store.read { db in try Tag.fetchOne(db, key: "r") })
        #expect(retired.foldedInto == "k")
        #expect(try store.read { db in try Tag.fetchOne(db, key: "k") }?.foldedInto == nil)
    }

    // MARK: The purge (E29)

    /// A tag row is outside the purge altogether, so a retired copy and its
    /// survivor stand for as long as anything names them: `tag` is never a
    /// tombstone root, never a purgeable table, never in a family's delete
    /// order, and a dead note's family never takes the tag it wore.
    @Test func aTagIsNeverAPurgeRootNorPartOfAnyFamily() throws {
        #expect(!PurgeFamily.deleteOrder.contains("tag"))
        #expect(!Operations.purgeableTables.contains("tag"))

        let store = try AppDatabase.inMemory()
        let longAgo = "2026-01-01T00:00:00.000Z"
        try store.write { (db: Database) throws in
            try Self.seedWorld(db)
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, folded_into = 't2' WHERE id = 't1'", arguments: [longAgo])
            try Fixture.tombstone(db, table: "tag", id: "t3", at: longAgo)
            try Fixture.tombstone(db, table: "container", id: "c1", at: longAgo)
        }
        let now = Date(timeIntervalSince1970: 1_797_000_000)  // late 2026: both tombstones are past the window
        try store.read { (db: Database) throws in
            let roots = try PurgeJanitor.collectRoots(db, horizon: .max, now: now)
            #expect(roots.contains { $0.root.table == "container" && $0.root.rowID == "c1" },
                    "positive activity: the dead note is a root")
            #expect(!roots.contains { $0.root.table == "tag" }, "a dead tag never is")
            let family = try PurgeFamily.expand(db, roots: roots.map(\.root))
            #expect(family.rows.contains(SyncPurgeTarget(table: "post_tag", rowID: "pt1")),
                    "the note's wearing rides its note")
            #expect(family.ids(in: "tag").isEmpty, "the tag it wore never does")
        }
    }
}
