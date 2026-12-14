import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1085 — THE LANES & TAG COLOUR SCHEMA EVENT (v1_39, SyncSpec §12 lockstep
// marker 15 → 16; the run plan `notes/plans/vx-1085-execution-plan.md` batch
// 2). Two additive nullable columns: `reading.lanes` (a gathering's lanes as
// canonical JSON — ENCRYPTED, a lane's name being her words) and `tag.color`
// (a default's name or a custom `#RRGGBB` — PLAIN, P-1085-B2-1). No new §7
// repair: both are CAS metadata. Red on the pre-event tree by construction:
// neither column existed.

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

        // v1_39 alone: v1_40 (the fold pointer) moves the tag table's
        // machinery on purpose and has its own pins (`TagFoldPointerSchemaTests`).
        try AppDatabase.migrator.migrate(queue, upTo: "v1_39_lanes_and_tag_color")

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
        // v1_40's fold pointer follows the colour on `tag`.
        #expect(Array(tagShape.suffix(2)) == ["color:TEXT:0:nil", "folded_into:TEXT:0:nil"])
    }
}

// MARK: - The mirror artifact, written never run

/// `Server/supabase/19_vx1085_lanes.sql` — WRITTEN by this run, NEVER executed
/// by a session (her R-1085-2: the deploy is hers). These pins hold its shape
/// to 18's (the re-run guard, one transaction, the marker last) and its
/// content to EXACTLY what the client migration added, so the file she runs
/// alone cannot drift from the client that will speak to it.
@Suite("VX-1085 — artifact 19: 18's shape, the client migration's columns exactly")
struct LanesTagColorArtifactTests {
    static func artifact() throws -> String {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // Tests/VariorumCoreTests
            .deletingLastPathComponent()  // Tests
            .deletingLastPathComponent()  // repo root
            .appendingPathComponent("Server/supabase/19_vx1085_lanes.sql")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Comment lines removed, so pins read executable text only.
    static func stripped(_ sql: String) -> String {
        sql.split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("--") }
            .joined(separator: "\n")
    }

    /// The executable statements between `begin;` and the closing `commit;`,
    /// whitespace-collapsed, in order.
    static func transactionStatements(_ sql: String) throws -> [String] {
        let begin = try #require(sql.range(of: "\nbegin;"), "one transaction opens")
        let commit = try #require(sql.range(of: "commit;", options: .backwards), "and commits")
        return sql[begin.upperBound..<commit.lowerBound]
            .split(separator: ";")
            .map { $0.split(whereSeparator: \.isWhitespace).joined(separator: " ") }
            .filter { !$0.isEmpty }
    }

    @Test func theGuardRefusesARerunAndAMissingPrerequisiteBeforeTheTransaction() throws {
        let sql = Self.stripped(try Self.artifact())
        // 18's exact guard, one marker on: the marker at 16+ or either column
        // present (both true only after 19 ran), the override spelled in the
        // file the operator reads, and the prerequisite (18 = marker 15).
        #expect(sql.contains("current_setting('variorum.allow_19_rerun', true)"))
        #expect(sql.contains("override = 'yes-rerun-the-lanes-event'"))
        #expect(sql.contains("if deployed_marker >= 16 or lanes_here or color_here or folded_here then"))
        #expect(sql.contains("VARIORUM_19_ALREADY_DEPLOYED"))
        #expect(sql.contains("if deployed_marker < 15 then"))
        #expect(sql.contains("VARIORUM_19_PREREQUISITE_MISSING"))
        #expect(sql.contains("hint    ="), "the refusal carries the operator's next step")
        #expect(sql.contains("table_name = 'reading'") && sql.contains("column_name = 'lanes'"))
        #expect(sql.contains("table_name = 'tag'") && sql.contains("column_name = 'color'"))
        #expect(sql.contains("column_name = 'folded_into'"), "the fold pointer rides the same guard")
        // The guard runs BEFORE the transaction opens (18's order).
        let guardStart = try #require(sql.range(of: "do $rerun_guard$"))
        let begin = try #require(sql.range(of: "\nbegin;"))
        #expect(guardStart.lowerBound < begin.lowerBound, "the guard precedes the transaction")
    }

    @Test func theTransactionIsTheColumnsThenTheMarkerAndNothingElse() throws {
        let sql = Self.stripped(try Self.artifact())
        #expect(try Self.transactionStatements(sql) == [
            "alter table reading add column lanes text",
            "alter table tag add column color text",
            "alter table tag add column folded_into text",
            "insert into sync_meta (key, value) values ('lockstep_version', '16') on conflict (key) do update set value = excluded.value",
        ], "three additive nullable constraint-free columns, then the marker LAST inside the transaction")
        // Nothing server-side beyond them: the file's executable text is the
        // guard, then the transaction — nothing before, between or after —
        // and the guard itself only reads and raises. So no table, function
        // or grant moves: the allowlists, registries and the grant sweep stay
        // as they are.
        let text = sql.trimmingCharacters(in: .whitespacesAndNewlines)
        #expect(text.hasPrefix("do $rerun_guard$"), "nothing executes before the guard")
        #expect(text.hasSuffix("commit;"), "nothing executes after the transaction")
        let guardEnd = try #require(text.range(of: "$rerun_guard$;"))
        let begin = try #require(text.range(of: "\nbegin;"))
        #expect(text[guardEnd.upperBound..<begin.lowerBound]
                    .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "nothing executes between the guard and the transaction")
        let guardBody = text[..<guardEnd.lowerBound].lowercased()
        for write in ["alter ", "update ", "insert ", "delete ", "drop ", "create ", "grant ", "revoke ", "truncate"] {
            #expect(!guardBody.contains(write), "the guard only reads and raises — no `\(write)`")
        }
        let lowered = text.lowercased()
        for forbidden in ["create table", "create or replace", "create function", "drop ", "grant ",
                          "revoke ", "alter function", "truncate", "delete from"] {
            #expect(!lowered.contains(forbidden), "19 carries no `\(forbidden)`")
        }
    }

    /// The binding: the columns 19 gives the mirror are EXACTLY the columns
    /// the client's v1_39 added — computed from the migrator itself (a store
    /// at v1_38 against a fresh one), never listed by hand.
    @Test func theArtifactAddsExactlyTheColumnsTheClientMigrationAdded() throws {
        let older = try DatabaseQueue()
        try AppDatabase.migrator.migrate(older, upTo: "v1_38_owner_adoption_index")
        let fresh = try AppDatabase.inMemory()
        var added: Set<String> = []
        for table in SyncSchema.tables.map(\.name) {
            let before = try older.read { db in
                Set(try Row.fetchAll(db, sql: "PRAGMA table_info(\(table))").map { $0["name"] as String })
            }
            let after = try fresh.read { db in
                Set(try Row.fetchAll(db, sql: "PRAGMA table_info(\(table))").map { $0["name"] as String })
            }
            added.formUnion(after.subtracting(before).map { "\(table).\($0)" })
        }
        // v1_39's two columns and v1_40's fold pointer ride the one event.
        #expect(added == ["reading.lanes", "tag.color", "tag.folded_into"])

        let statements = try Self.transactionStatements(Self.stripped(try Self.artifact()))
        let alters = Set(statements.compactMap { statement -> String? in
            let words = statement.split(separator: " ").map(String.init)
            guard words.count == 7, words[0] == "alter", words[1] == "table",
                  words[3] == "add", words[4] == "column", words[6] == "text"
            else { return nil }
            return "\(words[2]).\(words[5])"
        })
        #expect(alters == added, "the mirror gains exactly the client's new synced columns: \(alters.sorted())")
    }
}

// MARK: - The marker: a marker-16 build meets today's marker-15 mirror

/// THE §12 GRAMMAR FOR THIS EVENT (deliverable 6(e)). Production speaks
/// marker 15 today (artifact 18, deployed at the VX-808 window) and keeps
/// speaking it until HER window runs 19 (R-1085-2). Every marker-16 build —
/// main's, from the merge — must REFUSE that mirror visibly: outbox intact,
/// cursor unmoved, nothing of the new columns pushed; and the same client
/// heals with no state surgery the moment the mirror speaks 16. Red on the
/// pre-bump tree: a marker-15 client syncs against a marker-15 mirror.
@Suite("VX-1085 — the marker: a marker-16 build against today's marker-15 mirror")
struct LanesTagColorMarkerTests {
    /// What production's mirror advertises until her window.
    static let productionMarkerToday = 15
    static let thisEventsMarker = 16

    @Test func theClientSpeaksThisEventsMarker() {
        #expect(SyncSchema.lockstepVersion == Self.thisEventsMarker,
                "v1_39's columns ride marker 16 — the constant moves with the event, and only to the next value")
    }

    @Test func bothHalvesRefuseTodaysMirrorWithTheOutboxAndCursorIntactThenHealAtTheWindow() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        // In lockstep first: real synced state and a real cursor.
        try a.with { ops, _ in _ = try ops.createPost(title: "before her window", profile: .generic) }
        _ = try await a.push()
        _ = try await a.pull()
        let cursorBefore = try a.cursor()
        let readingsBefore = await server.rowCount(table: "reading")
        let tagsBefore = await server.rowCount(table: "tag")

        // Written while the mirror still speaks 15: a gathering with lanes
        // and a coloured tag (raw writes — the doors arrive at batches 3/4).
        let ids = try a.with { ops, db -> (gathering: String, tag: String) in
            let tag = try ops.createTag(name: "monday")
            let gathering = try ops.createReading(
                name: "the week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            try db.write { db in
                try db.execute(
                    sql: "UPDATE reading SET lanes = ? WHERE id = ?",
                    arguments: [#"[{"name":"monday","rule":{"tag":"\#(tag.id)"}}]"#, gathering.id])
                try db.execute(sql: "UPDATE tag SET color = 'sage' WHERE id = ?", arguments: [tag.id])
            }
            return (gathering.id, tag.id)
        }
        let outboxBefore = try a.outboxCount()
        #expect(try a.outboxContains("reading", ids.gathering) && a.outboxContains("tag", ids.tag))

        await server.setDeployedLockstepVersion(Self.productionMarkerToday)
        let expected = SyncError.schemaLockstepMismatch(
            client: Self.thisEventsMarker, server: Self.productionMarkerToday)
        await #expect(throws: expected) { _ = try await a.pull() }
        await #expect(throws: expected) { _ = try await a.push() }

        #expect(try a.outboxCount() == outboxBefore, "the refusal keeps the outbox byte-intact")
        #expect(try a.cursor() == cursorBefore, "the refusal never moves the cursor")
        #expect(await server.rowCount(table: "reading") == readingsBefore,
                "nothing of the lanes reached a mirror that has no home for them")
        #expect(await server.rowCount(table: "tag") == tagsBefore)
        #expect(await server.currentRow(table: "reading", rowID: ids.gathering) == nil)

        // HER WINDOW: the mirror runs 19 — the SAME client heals.
        await server.setDeployedLockstepVersion(Self.thisEventsMarker)
        _ = try await a.pull()
        _ = try await a.push()
        #expect(try a.outboxCount() == 0)
        let stored = try #require(await server.currentRow(table: "reading", rowID: ids.gathering))
        guard case .text(let sealed) = stored.columns["lanes"] else {
            Issue.record("after the window the mirror stores the lanes")
            return
        }
        #expect(PayloadCipher.isEncrypted(sealed), "and only as ciphertext")
        #expect(await server.currentRow(table: "tag", rowID: ids.tag)?.columns["color"] == .text("sage"))
    }

    /// The scheduled round (VX-1110's one schema check) refuses before any
    /// other call, with the face of a real refusal — never "offline".
    @Test func theScheduledRoundRefusesAtItsOneSchemaCheck() async throws {
        let world = try VX1110RoundWorld()
        try await world.settle()
        try await world.round()
        try world.a.with { ops, _ in _ = try ops.createPost(title: "written before her window", profile: .generic) }
        let outbox = try world.a.outboxCount()
        let cursor = try world.a.cursor()
        await world.log.clearCalls()
        await world.server.setDeployedLockstepVersion(Self.productionMarkerToday)

        try await world.round()

        #expect(await world.log.calls == ["schema"], "the one schema check, and nothing after it")
        let status = await world.scheduler.status
        #expect(status.lastError == String(describing: SyncError.schemaLockstepMismatch(
            client: Self.thisEventsMarker, server: Self.productionMarkerToday)))
        #expect(status.lastError?.contains("schema versions") == true, "a readable sentence, not a case dump")
        #expect(status.lastErrorIsOffline == false, "a real refusal, never presented as offline")
        #expect(try world.a.outboxCount() == outbox && world.a.cursor() == cursor)
    }
}

// MARK: - Under sync: the lanes travel sealed and converge whole

/// THE CONVERGENCE SUITE (deliverable 6 a–d), on the two-client fake-server
/// harness over ciphertext (every scenario runs under the shared test keys).
/// Both columns are CAS metadata: SERVER-VERSION-WINS (SyncSpec §6) — the
/// value the mirror ACCEPTED first stands, and the other device's offline
/// value is dropped WHOLE (L-2's deliberate choice: a lane list is never
/// merged lane by lane). The writes are raw row writes: no door writes either
/// column until batches 3 (lanes) and 4 (colour).
@Suite("VX-1085 — v1_39 under sync: the lanes seal and converge whole, the colour plain")
struct LanesTagColorSyncTests {
    /// A gathering over two tags, with a starting lane set, synced to both.
    private func sharedGathering(
        _ a: SyncClient, _ b: SyncClient, server: FakeSyncServer
    ) async throws -> (gathering: String, monday: String, tuesday: String) {
        let ids = try a.with { ops, db -> (String, String, String) in
            let monday = try ops.createTag(name: "monday")
            let tuesday = try ops.createTag(name: "tuesday")
            let gathering = try ops.createReading(
                name: "the week", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag(monday.id), .tag(tuesday.id)])))
            try db.write { db in
                try db.execute(
                    sql: "UPDATE reading SET lanes = ? WHERE id = ?",
                    arguments: [#"[{"rule":{"tag":"\#(monday.id)"}}]"#, gathering.id])
            }
            return (gathering.id, monday.id, tuesday.id)
        }
        try await syncToQuiescence(a, b, server: server)
        return (ids.0, ids.1, ids.2)
    }

    /// A's offline edit: three lanes, two named in her words, one an `or`.
    private static func lanesA(_ monday: String, _ tuesday: String) -> String {
        #"[{"name":"monday mornings","rule":{"tag":"\#(monday)"}},"#
            + #"{"name":"tuesday","rule":{"tag":"\#(tuesday)"}},"#
            + #"{"name":"either","rule":{"or":[{"tag":"\#(monday)"},{"tag":"\#(tuesday)"}]}}]"#
    }

    /// B's offline edit: two lanes, one with a `not`, one unnamed.
    private static func lanesB(_ monday: String, _ tuesday: String) -> String {
        #"[{"name":"the long weekend","rule":{"and":[{"tag":"\#(tuesday)"},{"not":{"star":true}}]}},"#
            + #"{"rule":{"tag":"\#(monday)"}}]"#
    }

    private func setLanes(_ client: SyncClient, _ readingID: String, _ value: String?) throws {
        try client.with { _, db in
            try db.write { db in
                try db.execute(sql: "UPDATE reading SET lanes = ? WHERE id = ?", arguments: [value, readingID])
            }
        }
    }

    private func lanes(_ client: SyncClient, _ readingID: String) throws -> String? {
        try client.db.fetchString("SELECT lanes FROM reading WHERE id = ?", [readingID])
    }

    private func setColor(_ client: SyncClient, _ tagID: String, _ token: String?) throws {
        try client.with { _, db in
            try db.write { db in
                try db.execute(sql: "UPDATE tag SET color = ? WHERE id = ?", arguments: [token, tagID])
            }
        }
    }

    private func color(_ client: SyncClient, _ tagID: String) throws -> String? {
        try client.db.fetchString("SELECT color FROM tag WHERE id = ?", [tagID])
    }

    // MARK: (d) the sealed round trip

    /// The mirror stores the lanes ONLY as `e1:` ciphertext — never a lane's
    /// name, never a tag id from a rule — while the colour travels as its
    /// bare token; the other device opens the lanes back byte-exact. The
    /// sync seam never reads the JSON: a MALFORMED value rides sealed and
    /// opens byte-exact too (failing closed is each consumer's, never the
    /// wire's).
    @Test func theLanesSealOnTheWireTheColourIsPlainAndBothRoundTripByteExact() async throws {
        let (a, b, server) = try furniturePair()
        let world = try await sharedGathering(a, b, server: server)
        let value = Self.lanesA(world.monday, world.tuesday)
        try setLanes(a, world.gathering, value)
        try setColor(a, world.monday, "sage")
        try await a.push()

        let stored = try #require(await server.currentRow(table: "reading", rowID: world.gathering))
        guard case .text(let sealed) = stored.columns["lanes"] else {
            Issue.record("the mirror must store the lanes")
            return
        }
        #expect(PayloadCipher.isEncrypted(sealed), "ENCRYPTED: the mirror holds ciphertext only")
        #expect(!sealed.contains("monday") && !sealed.contains("either") && !sealed.contains(world.monday),
                "never a lane's name, nor a rule's tag id")
        #expect(try SyncTestKeys.open(sealed, table: "reading", rowID: world.gathering, column: "lanes") == value,
                "the AAD-bound value opens to exactly her lanes")
        #expect(await server.currentRow(table: "tag", rowID: world.monday)?.columns["color"] == .text("sage"),
                "PLAIN: the colour crosses as its bare token")

        try await b.pull()
        #expect(try lanes(b, world.gathering) == value, "opened back to exactly her lanes")
        #expect(try color(b, world.monday) == "sage")

        // The wire never parses the lanes: a malformed value rides sealed and
        // opens byte-exact.
        let malformed = #"[{"name":"half a thought","rule":"#
        try setLanes(a, world.gathering, malformed)
        try await a.push()
        try await b.pull()
        #expect(try lanes(b, world.gathering) == malformed)
        try await syncToQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
    }

    // MARK: (a) two offline lane edits converge WHOLE

    /// Both devices rewrite one gathering's lanes offline. The value the
    /// mirror accepted first stands WHOLE on both devices — the other's is
    /// dropped whole, never merged lane by lane — in either push order. The
    /// loser meets the winner on the PUSH-REJECT road (the CAS rebase opens
    /// the server's ciphertext before the merge), and lands plaintext: the
    /// merge never sees ciphertext.
    @Test(arguments: [true, false])
    func twoOfflineLaneEditsConvergeWholeToTheFirstAcceptedOnThePushRejectRoad(aPushesFirst: Bool) async throws {
        let (a, b, server) = try furniturePair()
        let world = try await sharedGathering(a, b, server: server)
        let valueA = Self.lanesA(world.monday, world.tuesday)
        let valueB = Self.lanesB(world.monday, world.tuesday)
        try setLanes(a, world.gathering, valueA)
        try setLanes(b, world.gathering, valueB)
        let (first, second) = aPushesFirst ? (a, b) : (b, a)
        let winner = aPushesFirst ? valueA : valueB

        try await first.push()   // accepted: the mirror now holds the winner's whole list
        try await second.push()  // rejected: the CAS rebase lands the server's row
        let landed = try #require(try lanes(second, world.gathering))
        #expect(landed == winner, "the rejected device holds the first-accepted list, whole")
        #expect(!PayloadCipher.isEncrypted(landed), "the reject merge opened the ciphertext first")

        try await syncToQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try lanes(client, world.gathering) == winner, "\(client.name) converged to one whole list")
        }
    }

    /// The same race met on the PULL road: the loser pulls the winner's row
    /// over its own dirty one. Server-wins lands the whole value, and — the
    /// merged row equalling the server's wholesale — the outbox entry
    /// CLEARS, so the dropped list never echoes back (SyncSpec §5).
    @Test func aDirtyLocalListMeetsTheWinnersOnThePullAndNeverEchoes() async throws {
        let (a, b, server) = try furniturePair()
        let world = try await sharedGathering(a, b, server: server)
        let valueA = Self.lanesA(world.monday, world.tuesday)
        try setLanes(a, world.gathering, valueA)
        try setLanes(b, world.gathering, Self.lanesB(world.monday, world.tuesday))
        #expect(try b.outboxContains("reading", world.gathering))

        try await a.push()
        try await b.pull()
        let landed = try #require(try lanes(b, world.gathering))
        #expect(landed == valueA, "server-wins: B holds A's whole list")
        #expect(!PayloadCipher.isEncrypted(landed), "the pull opened the ciphertext before the merge")
        #expect(try !b.outboxContains("reading", world.gathering),
                "nothing of B's intent is left to push — no echo")

        try await syncToQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
    }

    /// Clearing the lanes is a whole-value edit like any other: NULL wins
    /// whole when it is accepted first, and a NULL-vs-list race converges.
    @Test func clearingTheLanesConvergesLikeAnyWholeValue() async throws {
        let (a, b, server) = try furniturePair()
        let world = try await sharedGathering(a, b, server: server)
        try setLanes(a, world.gathering, nil)
        try setLanes(b, world.gathering, Self.lanesB(world.monday, world.tuesday))
        try await syncToQuiescence(a, b, server: server)  // A pushes first: NULL is accepted first
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try lanes(client, world.gathering) == nil, "\(client.name): the lanes are cleared everywhere")
        }
    }

    // MARK: (c) the colour: server-wins, and the tag.path duplicate repair

    @Test(arguments: [true, false])
    func twoOfflineColoursConvergeToTheFirstAccepted(aPushesFirst: Bool) async throws {
        let (a, b, server) = try furniturePair()
        let world = try await sharedGathering(a, b, server: server)
        try setColor(a, world.monday, "sage")
        try setColor(b, world.monday, "rose")
        if !aPushesFirst { try await b.push() }
        try await syncToQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try color(client, world.monday) == (aPushesFirst ? "sage" : "rose"))
        }
    }

    /// VX-1151 pin (c): two devices create the same tag path offline, each
    /// colouring its own. The fold keeps the EARLIER-CREATED copy — A's (its
    /// clock runs 1,000 s behind B's) — WITH ITS OWN COLOUR; B's copy retires
    /// into it, and once the keeper's colour is the server's the retired
    /// copy's own colour is spent (NULL), so it can never be carried later
    /// (notes/plans/vx-1186/design.md §5, "The colour"). Deterministic on both
    /// sides, every repair write pushed.
    @Test func bothColouredTheKeeperKeepsItsOwnAndTheRetiredCopysIsSpent() async throws {
        let (a, b, server) = try furniturePair()
        try a.with { ops, _ in _ = try ops.createPost(title: "a note", profile: .generic) }
        try await productionQuiescence(a, b, server: server)
        let tagA = try a.with { ops, _ in try ops.createTag(name: "monday").id }
        let tagB = try b.with { ops, _ in try ops.createTag(name: "monday").id }
        try setColor(a, tagA, "sage")
        try setColor(b, tagB, "rose")

        // Concurrent production rounds: the mirror accepts both duplicates
        // (§2) before either device meets the other's.
        try await runProduction([.pull(a), .pull(b), .push(a), .push(b)])
        try await b.pull()
        #expect(try b.db.deletedAt("tag", tagB) != nil)
        #expect(try b.outboxContains("tag", tagB), "the repair's retirement pushes")

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try client.db.deletedAt("tag", tagA) == nil)
            #expect(try color(client, tagA) == "sage", "\(client.name): the keeper keeps its own colour")
            #expect(try client.db.deletedAt("tag", tagB) != nil)
            #expect(try color(client, tagB) == nil, "\(client.name): the retired copy's colour is spent")
        }
    }

    /// VX-1151 pin (h), the opposite of the colour lost with its row: when
    /// ONLY the retired copy carries a colour, the fold CARRIES it onto the
    /// uncoloured keeper (rule 1, byte for byte), deterministically on both
    /// devices, the carry pushed; then the retired copy's is spent.
    @Test func aColourOnlyTheRetiredCopyCarriesIsCarriedOntoTheKeeperOnBothDevices() async throws {
        let (a, b, server) = try furniturePair()
        try a.with { ops, _ in _ = try ops.createPost(title: "a note", profile: .generic) }
        try await productionQuiescence(a, b, server: server)
        let tagA = try a.with { ops, _ in try ops.createTag(name: "monday").id }
        let tagB = try b.with { ops, _ in try ops.createTag(name: "monday").id }
        try setColor(b, tagB, "rose")

        try await runProduction([.pull(a), .pull(b), .push(a), .push(b)])
        try await b.pull()
        #expect(try color(b, tagA) == "rose", "B's fold carried its copy's colour to the keeper")
        #expect(try b.outboxContains("tag", tagA), "the carry pushes")
        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'monday' AND deleted_at IS NULL") == tagA)
            #expect(try color(client, tagA) == "rose", "\(client.name): the keeper wears the carried colour")
            #expect(try color(client, tagB) == nil, "\(client.name): spent on the retired copy")
        }
    }

    // MARK: (b) the keeper repairs: the keeper's columns ride

    /// Two devices each mint THE daily Journal offline; SyncSpec §7's keeper
    /// repair keeps the smaller id. Lanes are gatherings-only by the
    /// operations, so lanes on a BOOK row are a peer's bug — written raw here
    /// to pin that the keeper's own value rides unchanged and the loser's
    /// dies with its row, deterministically on both devices.
    @Test func theJournalKeeperKeepsItsOwnLanesValueAndTheLosersDiesWithIt() async throws {
        let (a, b, server) = try furniturePair()
        func mint(_ client: SyncClient, day: String) throws -> String {
            try client.with { ops, _ in
                let entry = try ops.createOrOpenJournalEntry(entryDate: day)
                guard case .shelved(let readingID) = ops.shelveInDailyJournalBook(entry.container.id) else {
                    Issue.record("the day's entry shelves")
                    return ""
                }
                return readingID
            }
        }
        let journalA = try mint(a, day: "2026-11-28")
        let journalB = try mint(b, day: "2026-11-29")
        #expect(journalA < journalB, "A's Journal is the deterministic keeper")
        try setLanes(a, journalA, #"[{"name":"A's","rule":{"star":true}}]"#)
        try setLanes(b, journalB, #"[{"name":"B's","rule":{"star":true}}]"#)

        try await assertFurnitureConverged(a, b, server)
        for client in [a, b] {
            #expect(try client.db.deletedAt("reading", journalA) == nil)
            #expect(try client.db.deletedAt("reading", journalB) != nil)
            #expect(try lanes(client, journalA) == #"[{"name":"A's","rule":{"star":true}}]"#,
                    "\(client.name): the keeper's value rides unchanged")
            #expect(try lanes(client, journalB) == #"[{"name":"B's","rule":{"star":true}}]"#,
                    "\(client.name): the loser's dies with its row")
        }
    }
}
