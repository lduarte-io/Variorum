import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1085 — THE LANES & TAG COLOUR SCHEMA EVENT (v1_39, SyncSpec §12 lockstep
// marker 15 → 16; the run plan `notes/plans/vx-1085-execution-plan.md` batch
// 2). Two additive nullable columns: `reading.lanes` (a gathering's lanes as
// canonical JSON — ENCRYPTED, a lane's name being her words) and `tag.color`
// (a theme-token name — PLAIN, PROVISIONAL). No new §7 repair: both are CAS
// metadata. Red on the pre-event tree by construction: neither column existed.

// MARK: - The migration, exact

@Suite("VX-1085 — v1_39: the lanes and tag-colour columns arrive born NULL")
struct LanesTagColorMigrationTests {
    private static let stamp = "2026-11-29T00:00:00.000Z"
    private static let previous = "v1_38_owner_adoption_index"

    /// Every column of `table` as name:type:notnull:default.
    private static func shape(_ db: Database, _ table: String) throws -> [String] {
        try Row.fetchAll(db, sql: "PRAGMA table_info(\(table))").map { row in
            let name: String = row["name"]
            let type: String = row["type"]
            let notNull: Int = row["notnull"]
            let dflt: String? = row["dflt_value"]
            return "\(name):\(type):\(notNull):\(dflt ?? "nil")"
        }
    }

    /// The table's indexes and triggers, by name and SQL.
    private static func machinery(_ db: Database, _ table: String) throws -> [String] {
        try Row.fetchAll(
            db, sql: """
                SELECT type, name, COALESCE(sql, '') AS sql FROM sqlite_master
                WHERE tbl_name = ? AND type IN ('index', 'trigger')
                ORDER BY type, name
                """, arguments: [table]
        ).map { "\($0["type"] as String)|\($0["name"] as String)|\($0["sql"] as String)" }
    }

    /// Every row of `table`, every named column, canonical.
    private static func rows(_ db: Database, _ table: String, columns: [String]) throws -> [String] {
        try Row.fetchAll(
            db, sql: "SELECT \(columns.joined(separator: ", ")) FROM \(table) ORDER BY id"
        ).map { row in columns.map { "\($0)=\(String(describing: row[$0] as DatabaseValue))" }.joined(separator: "|") }
    }

    private static func columnNames(_ db: Database, _ table: String) throws -> [String] {
        try Row.fetchAll(db, sql: "PRAGMA table_info(\(table))").map { $0["name"] as String }
    }

    /// An older store holding a book, a gathering (with a rule), a tombstoned
    /// gathering, a live tag, a child tag and a tombstoned tag.
    private static func seedOlderStore(_ queue: DatabaseQueue) throws {
        let s = stamp
        try queue.write { db in
            try db.execute(sql: """
                INSERT INTO tag (id, name, path, created_at, updated_at) VALUES
                  ('t1', 'week', 'week', '\(s)', '\(s)');
                INSERT INTO tag (id, parent_id, name, path, created_at, updated_at, sync_version) VALUES
                  ('t2', 't1', 'monday', 'week/monday', '\(s)', '\(s)', 4);
                INSERT INTO tag (id, name, path, created_at, updated_at, deleted_at) VALUES
                  ('t3', 'gone', 'gone', '\(s)', '\(s)', '\(s)');
                INSERT INTO reading (id, name, kind, created_at, updated_at, sync_version)
                  VALUES ('r1', 'a book', 'book', '\(s)', '\(s)', 2);
                INSERT INTO reading (id, name, kind, query_spec, created_at, updated_at)
                  VALUES ('r2', 'the week', 'gathering', '{"tag":"t1"}', '\(s)', '\(s)');
                INSERT INTO reading (id, name, kind, query_spec, created_at, updated_at, deleted_at)
                  VALUES ('r3', 'a dead one', 'gathering', '{"star":true}', '\(s)', '\(s)', '\(s)');
                """)
        }
    }

    @Test func aFreshStoreCarriesBothColumnsNullableWithNoDefault() throws {
        let db = try AppDatabase.inMemory()
        try db.read { (db: Database) throws in
            for (table, name) in [("reading", "lanes"), ("tag", "color")] {
                let columns = try Row.fetchAll(db, sql: "PRAGMA table_info(\(table))")
                let column = try #require(columns.first { $0["name"] == name }, "\(table).\(name) exists")
                #expect(column["type"] == "TEXT")
                #expect(column["notnull"] == 0, "\(table).\(name) is nullable")
                #expect((column["dflt_value"] as String?) == nil,
                        "\(table).\(name) has no default — NULL means none")
            }
        }
        // A gathering and a tag minted through the ordinary doors are born
        // with both NULL — no door writes either column yet.
        try withOperations { ops, db in
            let tag = try ops.createTag(name: "week")
            let gathering = try ops.createReading(
                name: "the week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM reading WHERE id = ? AND lanes IS NULL", [gathering.id]) == 1)
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM tag WHERE id = ? AND color IS NULL", [tag.id]) == 1)
        }
    }

    /// The exact state transition: a store at v1_38 holding books,
    /// gatherings and tags (live and dead) migrates to v1_39 — every
    /// pre-existing column of every row byte-identical, both new columns NULL
    /// on every row, `sync_version` untouched, the outbox untouched (a bare
    /// ADD COLUMN writes no row), and both tables' indexes and triggers the
    /// same.
    @Test func aMigratedStoreGainsBothColumnsNullAndNothingElseMoves() throws {
        let queue = try DatabaseQueue()
        try AppDatabase.migrator.migrate(queue, upTo: Self.previous)
        try Self.seedOlderStore(queue)
        let (oldReading, oldTag) = try queue.read { db in
            (try Self.columnNames(db, "reading"), try Self.columnNames(db, "tag"))
        }
        #expect(!oldReading.contains("lanes") && !oldTag.contains("color"),
                "red on the pre-event tree: neither column existed")
        let (readingsBefore, tagsBefore, outboxBefore, machineryBefore) = try queue.read { db in
            (try Self.rows(db, "reading", columns: oldReading),
             try Self.rows(db, "tag", columns: oldTag),
             try String.fetchAll(db, sql: "SELECT table_name || '/' || row_id FROM sync_outbox ORDER BY 1"),
             try Self.machinery(db, "reading") + Self.machinery(db, "tag"))
        }

        try AppDatabase.migrator.migrate(queue)

        try queue.read { (db: Database) throws in
            #expect(try Self.rows(db, "reading", columns: oldReading) == readingsBefore,
                    "every pre-existing reading value byte-identical")
            #expect(try Self.rows(db, "tag", columns: oldTag) == tagsBefore,
                    "every pre-existing tag value byte-identical")
            #expect(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM reading WHERE lanes IS NULL") == 3,
                    "lanes arrives NULL on every reading, live and dead")
            #expect(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM tag WHERE color IS NULL") == 3,
                    "color arrives NULL on every tag, live and dead")
            #expect(try String.fetchAll(db, sql: "SELECT table_name || '/' || row_id FROM sync_outbox ORDER BY 1")
                    == outboxBefore, "the migration writes no row — nothing new to push")
            #expect(try Self.machinery(db, "reading") + Self.machinery(db, "tag") == machineryBefore,
                    "no index or trigger on either table moved")
        }
    }

    /// A fresh store and a migrated store agree on both tables' whole shape —
    /// columns, types, nullability, defaults, indexes and triggers.
    @Test func aFreshStoreAndAMigratedStoreAgree() throws {
        let migrated = try DatabaseQueue()
        try AppDatabase.migrator.migrate(migrated, upTo: Self.previous)
        try Self.seedOlderStore(migrated)
        try AppDatabase.migrator.migrate(migrated)
        let fresh = try AppDatabase.inMemory()
        for table in ["reading", "tag"] {
            let freshShape = try fresh.read { try (Self.shape($0, table), Self.machinery($0, table)) }
            let migratedShape = try migrated.read { try (Self.shape($0, table), Self.machinery($0, table)) }
            #expect(freshShape.0 == migratedShape.0, "\(table): the columns agree")
            #expect(freshShape.1 == migratedShape.1, "\(table): the machinery agrees")
        }
        let readingShape = try fresh.read { try Self.shape($0, "reading") }
        let tagShape = try fresh.read { try Self.shape($0, "tag") }
        #expect(readingShape.last == "lanes:TEXT:0:nil", "the column lands last, as ADD COLUMN puts it")
        #expect(tagShape.last == "color:TEXT:0:nil")
    }
}
