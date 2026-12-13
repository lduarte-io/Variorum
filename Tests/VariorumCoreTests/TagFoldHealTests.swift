import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// Runs the heal on each device, as `v1_41_heal_past_tag_folds` runs it once
/// at a store's upgrade — here on stores already holding their history.
private func heal(_ clients: [SyncClient]) throws {
    for client in clients {
        try client.with { _, db in try db.write { db in try healPastTagFolds(db) } }
    }
}

/// A tag row's raw column, as stored.
private func tagColumn(_ client: SyncClient, _ column: String, _ tagID: String) throws -> String? {
    try client.db.fetchString("SELECT \(column) FROM tag WHERE id = ?", [tagID])
}

/// A pair the heal must leave exactly as it is: on every device the deleted
/// copy stays DELETED (no pointer — a reader of a rule naming it sees a dead
/// term) and the live copy keeps its own colour.
private func leftAlone(
    _ clients: [SyncClient], deleted: String, live: String, liveColour: String?
) throws {
    try convergedByteIdentical(clients)
    for client in clients {
        #expect(try foldPointer(client, deleted) == nil, "\(client.name): no pointer written")
        #expect(try client.db.read { try Queries.resolveTag($0, id: deleted) } == .deleted(rootID: deleted),
                "\(client.name): her delete still reads as a delete")
        #expect(try client.db.deletedAt("tag", live) == nil, "\(client.name)")
        #expect(try tagColour(client, live) == liveColour, "\(client.name): no colour carried")
    }
}

/// `v1_41_heal_past_tag_folds` on the migrator's own road: the exact state
/// transition of a store holding one past fold and one pair that fails a test.
@Suite("VX-1186 — v1_41: the heal of past folds, on the migrator's road")
struct TagFoldHealMigrationTests {
    @Test func aPastFoldsTombstoneGainsItsSurvivorAndItsColourAndNothingElseMoves() throws {
        let queue = try DatabaseQueue()
        try AppDatabase.migrator.migrate(queue, upTo: "v1_40_tag_fold_pointer")
        let (created, laterCreated, retiredAt) = (
            "2026-07-01T00:00:00.000Z", "2026-07-02T00:00:00.000Z", "2026-07-03T00:00:00.000Z")
        try queue.write { db in
            func tag(_ id: String, _ path: String, created: String, deleted: String?, color: String?) throws {
                try db.execute(
                    sql: """
                        INSERT INTO tag (id, name, path, color, created_at, updated_at, deleted_at)
                        VALUES (?, ?, ?, ?, ?, ?, ?)
                        """,
                    arguments: [id, path, path, color, created, deleted ?? created, deleted])
            }
            // The fold: T (her coloured copy) retired by the old rule into S
            // (the smaller id, which stood on the server first).
            try tag("T", "walk", created: created, deleted: retiredAt, color: "sea")
            try tag("S", "walk", created: laterCreated, deleted: nil, color: nil)
            // A pair that fails test 3: V reached the server after U's death.
            try tag("U", "monday", created: created, deleted: retiredAt, color: "clay")
            try tag("V", "monday", created: laterCreated, deleted: nil, color: nil)
            for (id, seq) in [("S", 5), ("T", 9), ("U", 6), ("V", 12)] {
                try db.execute(
                    sql: "INSERT INTO sync_row_seq (table_name, row_id, server_seq) VALUES ('tag', ?, ?)",
                    arguments: [id, seq])
            }
            // The note that wore both: the fold tombstoned T's wearing on T's
            // own stamp beside S's live one.
            try Fixture.container(db, id: "n")
            try Fixture.postTag(db, id: "w1", tagId: "T", postId: "n")
            try Fixture.tombstone(db, table: "post_tag", id: "w1", at: retiredAt)
            try Fixture.postTag(db, id: "w2", tagId: "S", postId: "n")
            try db.execute(sql: "DELETE FROM sync_outbox")
        }

        try AppDatabase.migrator.migrate(queue)

        try queue.read { (db: Database) throws in
            func value(_ column: String, _ id: String) throws -> String? {
                try String.fetchOne(db, sql: "SELECT \(column) FROM tag WHERE id = ?", arguments: [id])
            }
            #expect(try value("folded_into", "T") == "S", "the past fold's tombstone names its survivor")
            #expect(try value("color", "S") == "sea", "colour rule 1: the uncoloured survivor takes T's")
            #expect(try value("updated_at", "T") == retiredAt && value("updated_at", "S") == laterCreated,
                    "no updated_at touched")
            #expect(try value("deleted_at", "T") == retiredAt, "still a tombstone — now a retirement")
            #expect(try value("folded_into", "U") == nil && value("color", "V") == nil,
                    "the pair that fails a test is left exactly as it is")
            #expect(try String.fetchAll(db, sql: "SELECT table_name || '/' || row_id FROM sync_outbox ORDER BY 1")
                    == ["tag/S", "tag/T"], "ordinary local writes, enqueued by the triggers")
            #expect(try String.fetchOne(db, sql: "SELECT deleted_at FROM post_tag WHERE id = 'w1'") == retiredAt,
                    "nothing of a wearing moves")
        }
    }
}

/// E33 — the heal's four tests (design §8), one pin per pair that must NOT
/// heal and the one that must, on the two-client fake server. Every history
/// is the one the roads leave; a fold made by the old smaller-id rule is
/// written as the rows an earlier build left (a retired copy with no pointer,
/// its wearing re-pointed), never by reviving old code.
@Suite("VX-1186 — E33: the heal of past folds, the plain case only")
struct TagFoldHealTests {
    /// Her delete, then a re-make on the same device: the re-made tag was
    /// created after her delete (test 2) and reached the server after it
    /// (test 3). Nothing that named the deleted tag attaches to it.
    @Test func herDeleteThenARemakeOnTheSameDeviceIsNotHealed() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        let deleted = try a.with { ops, _ in
            let tag = try ops.createTag(name: "walk")
            try ops.setTagColor(tag.id, .token(.sea))
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence([a, b], server: server)
        let remade = try a.with { ops, _ in
            try ops.deleteTag(deleted)
            let tag = try ops.createTag(name: "walk")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence([a, b], server: server)

        try heal([a, b])
        try await productionQuiescence([a, b], server: server)
        try leftAlone([a, b], deleted: deleted, live: remade, liveColour: nil)
    }

    /// A re-make on a device whose clock lags the deleting one: its stamp
    /// reads earlier than her delete (test 2 passes), and only the server's
    /// order tells it apart — it reached the server after her delete did.
    @Test func aRemakeOnADeviceWhoseClockLagsIsNotHealed() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 5000)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        let deleted = try a.with { ops, _ in
            let tag = try ops.createTag(name: "walk")
            try ops.setTagColor(tag.id, .token(.sea))
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence([a, b], server: server)
        try a.with { ops, _ in try ops.deleteTag(deleted) }
        try await productionQuiescence([a, b], server: server)
        let remade = try b.with { ops, _ in
            let tag = try ops.createTag(name: "walk")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence([a, b], server: server)
        #expect(try tagColumn(b, "created_at", remade)! < tagColumn(b, "deleted_at", deleted)!,
                "the lagging clock stamps the re-make before her delete")

        try heal([a, b])
        try await productionQuiescence([a, b], server: server)
        try leftAlone([a, b], deleted: deleted, live: remade, liveColour: nil)
    }

    /// A sample book's reserved tag, deleted, then restored by an earlier
    /// build's Help ▸ Restore under the book's fixed publication clock: the
    /// restored copy reads as created in 1532, long before her delete, and
    /// the surviving note wears it again — only the server's order tells it
    /// apart.
    @Test func aSampleTagRestoredWithItsOldFixedStampAfterHerDeleteIsNotHealed() async throws {
        let publication = try #require(DateFormatter.variorumISO8601.date(from: "1532-01-04T00:00:00.000Z"))
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        func mintUnderTheBooksClock(_ client: SyncClient) throws -> String {
            try client.with { _, _ in
                try withDependencies { $0.date = .constant(publication) } operation: {
                    try Operations().createTag(name: "machiavelli").id
                }
            }
        }
        let note = try a.with { ops, _ in try ops.createPost(title: "about this text", profile: .generic).id }
        let deleted = try mintUnderTheBooksClock(a)
        _ = try a.with { ops, _ in
            try ops.setTagColor(deleted, .token(.sea))
            return try ops.applyTag(deleted, toPost: note)
        }
        try await productionQuiescence([a, b], server: server)
        try a.with { ops, _ in try ops.deleteTag(deleted) }
        try await productionQuiescence([a, b], server: server)
        let restored = try mintUnderTheBooksClock(b)
        _ = try b.with { ops, _ in try ops.applyTag(restored, toPost: note) }
        try await productionQuiescence([a, b], server: server)
        #expect(try tagColumn(b, "created_at", restored) == "1532-01-04T00:00:00.000Z")

        try heal([a, b])
        try await productionQuiescence([a, b], server: server)
        try leftAlone([a, b], deleted: deleted, live: restored, liveColour: nil)
    }

    /// A same-named tag made offline elsewhere BEFORE her delete, and pushed
    /// after her delete reached the server: its stamp is earlier than the
    /// delete (test 2 passes) and her delete took no wearing (test 4 passes);
    /// only the server's order tells it apart.
    @Test func aSameNamedTagMadeOfflineElsewhereAndPushedAfterHerDeleteIsNotHealed() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 1000)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, seed: 2)
        let deleted = try a.with { ops, _ in
            let tag = try ops.createTag(name: "walk")
            try ops.setTagColor(tag.id, .token(.sea))
            return tag.id
        }
        _ = try await productionRound(a)
        let made = try b.with { ops, _ in try ops.createTag(name: "walk").id }  // B has never pulled
        try a.with { ops, _ in try ops.deleteTag(deleted) }
        _ = try await productionRound(a)
        _ = try await productionRound(b)  // B meets her delete, then pushes its copy
        try await productionQuiescence([a, b], server: server)
        #expect(try tagColumn(b, "created_at", made)! < tagColumn(b, "deleted_at", deleted)!,
                "made before her delete")
        #expect(await server.currentSeq(table: "tag", rowID: made)! > server.currentSeq(table: "tag", rowID: deleted)!,
                "and reached the server after it")

        try heal([a, b])
        try await productionQuiescence([a, b], server: server)
        try leftAlone([a, b], deleted: deleted, live: made, liveColour: nil)
    }

    /// Her delete took a wearing that the same-named tag does not have
    /// (test 4): a copy made elsewhere before her delete and on the server
    /// before her delete reached it — her device's pull had not yet seen it
    /// (the visibility band) — passes tests 1–3. Her delete's cascade took
    /// the note's wearing on its own stamp; a fold would have moved it.
    @Test func aDeleteThatTookWearingsIsNotHealed() async throws {
        let server = FakeSyncServer(visibilityHorizon: 2)
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 1000)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        let (deleted, wearing) = try a.with { ops, _ in
            let tag = try ops.createTag(name: "walk")
            try ops.setTagColor(tag.id, .token(.sea))
            return (tag.id, try ops.applyTag(tag.id, toPost: note).id)
        }
        _ = try await productionRound(a)
        let made = try b.with { ops, _ in try ops.createTag(name: "walk").id }
        _ = try await productionRound(b)  // A's rows are inside the band: B sees none of them
        try a.with { ops, _ in try ops.deleteTag(deleted) }
        _ = try await productionRound(a)  // B's copy is inside the band: A sees nothing of it
        try await roundsPastTheBand([a, b], server: server)
        #expect(try tagColumn(a, "created_at", made)! < tagColumn(a, "deleted_at", deleted)!, "test 2 passes")
        for client in [a, b] {
            #expect(try client.db.fetchInt(
                "SELECT server_seq FROM sync_row_seq WHERE table_name = 'tag' AND row_id = ?", [made])!
                < client.db.fetchInt(
                    "SELECT server_seq FROM sync_row_seq WHERE table_name = 'tag' AND row_id = ?", [deleted])!,
                "\(client.name): test 3 passes")
            #expect(try client.db.deletedAt("post_tag", wearing) == tagColumn(client, "deleted_at", deleted),
                    "\(client.name): her delete took the wearing on its own stamp")
        }

        try heal([a, b])
        try await roundsPastTheBand([a, b], server: server)
        try leftAlone([a, b], deleted: deleted, live: made, liveColour: nil)
    }

    /// THE PLAIN CASE, which MUST heal: a fresh install's copy (the smaller
    /// id, the later-created) met the account's coloured tag and an earlier
    /// build kept the smaller id — the account's tag a plain tombstone, its
    /// wearing re-pointed, its colour gone, and the gathering's rule, its lane
    /// and the book's tagging list naming a dead term. The fresh install's
    /// copy reached the server first, unchanged since. After the heal, on both
    /// devices: the retired copy names its survivor, the rule, the lane and
    /// the tagging list read and act as the survivor, and the survivor wears
    /// the retired copy's colour.
    @Test func aFreshInstallsFoldMadeByTheOldRuleIsHealedAndWhatNamedTheRetiredCopyFollows() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let fresh = try SyncClient(name: "F", prefix: "0F", transport: server, clockOffset: 5000, seed: 3)
        let (note, retired, gathering, book) = try a.with { ops, _ in
            let note = try ops.createPost(title: "n", profile: .generic).id
            let tag = try ops.createTag(name: "walk")
            try ops.setTagColor(tag.id, .token(.sea))
            _ = try ops.applyTag(tag.id, toPost: note)
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)),
                lanes: [GatheringLanes.Lane(name: nil, rule: .tag(tag.id))])
            let book = try ops.createReading(name: "b", kind: .book, autoTagIDs: [tag.id])
            return (note, tag.id, gathering.id, book.id)
        }
        try await productionQuiescence([a, b], server: server)
        // The fresh install's copy, made before it ever pulled, on the server first.
        let survivor = try fresh.with { ops, _ in try ops.createTag(name: "walk").id }
        _ = try await fresh.push()
        #expect(survivor < retired, "the old rule's keeper: the smaller id")

        // The old rule's fold on A, as an earlier build left it: this build's
        // pull folds the other way; the rows are then written as the old
        // build's — the survivor back to the server's bytes (and not re-sent),
        // the account's copy a plain tombstone, its wearing re-pointed.
        _ = try await a.pull()
        let stamp = "2026-07-01T05:00:00.000Z"
        try a.with { _, db in
            try db.write { db in
                let created = try String.fetchOne(db, sql: "SELECT created_at FROM tag WHERE id = ?", arguments: [survivor])!
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = NULL WHERE id = ?",
                    arguments: [stamp, stamp, retired])
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = NULL, updated_at = ?, folded_into = NULL WHERE id = ?",
                    arguments: [created, survivor])
                try db.execute(
                    sql: "UPDATE post_tag SET tag_id = ?, deleted_at = NULL WHERE post_id = ? AND tag_id = ?",
                    arguments: [survivor, note, retired])
                try db.execute(sql: "DELETE FROM sync_outbox WHERE table_name = 'tag' AND row_id = ?", arguments: [survivor])
            }
        }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try foldPointer(client, retired) == nil && client.db.deletedAt("tag", retired) == stamp,
                    "\(client.name): the old fold's plain tombstone")
            #expect(try tagColour(client, survivor) == nil, "\(client.name): its colour gone")
            #expect(try await client.db.read { try Queries.storedRule($0, Queries.reading($0, id: gathering)?.querySpec) }
                    == .rule(.tag(retired)), "\(client.name): the rule names a dead term")
        }

        func readsAsTheSurvivor(_ client: SyncClient) throws {
            try client.db.read { db in
                let reading = try #require(try Queries.reading(db, id: gathering))
                #expect(try Queries.storedRule(db, reading.querySpec) == .rule(.tag(survivor)),
                        "\(client.name): the rule reads as the survivor")
                #expect(try Queries.storedLanes(db, reading.lanes).map(\.rule) == [.tag(survivor)],
                        "\(client.name): the lane reads as the survivor")
                #expect(try Queries.assembleReading(db, readingID: gathering).map(\.postID) == [note],
                        "\(client.name): the gathering shows the note again")
                let tagging = try #require(try Queries.reading(db, id: book)).autoTagIDs
                #expect(tagging == [retired], "\(client.name): the tagging list stored as it was")
                #expect(try Queries.tagIDsReadThroughFolds(db, tagging) == [survivor],
                        "\(client.name): and read as the survivor")
            }
        }
        try heal([a, b])
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try foldPointer(client, retired) == survivor, "\(client.name): the retired copy names its survivor")
            #expect(try tagColumn(client, "updated_at", retired) == stamp, "\(client.name): its own bytes untouched")
            #expect(try client.db.deletedAt("tag", survivor) == nil)
            #expect(try tagColour(client, survivor) == "sea", "\(client.name): the retired copy's colour carried")
            try readsAsTheSurvivor(client)
        }
        let written = try b.with { ops, _ in try ops.newPostInReading(book, title: "written here").id }
        #expect(try liveWearings(b, note: written) == [survivor], "a note written in the book wears the survivor")
    }
}

/// B2 — a loop is broken by rank (design §8; E27's second half). A loop is
/// written by hand on one device (two retired copies naming each other —
/// the shape a heal pointer meets a K-ordered fold in) and lands on the
/// other, where its landing is the repair's occasion.
@Suite("VX-1186 — B2: a fold loop is broken by rank")
struct TagFoldLoopRepairTests {
    /// Two copies of `walk` naming each other on A; the later one worn on a
    /// note. Returns (earlier, later, wearing).
    private func loop(on a: SyncClient, note: String) throws -> (earlier: String, later: String, wearing: String) {
        try a.with { ops, db in
            let earlier = try ops.createTag(name: "walk").id
            let later = try ops.createTag(name: "walk-later").id
            let wearing = try ops.applyTag(later, toPost: note).id
            try db.write { db in
                let stamp = "2026-07-02T00:00:00.000Z"
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = ? WHERE id = ?",
                    arguments: [stamp, stamp, later, earlier])
                try db.execute(
                    sql: """
                        UPDATE tag SET name = 'walk', path = 'walk', deleted_at = ?, updated_at = ?, folded_into = ?
                        WHERE id = ?
                        """,
                    arguments: [stamp, stamp, earlier, later])
            }
            return (earlier, later, wearing)
        }
    }

    /// The loop lands on B: the member K ranks first (the earlier-created) is
    /// made live again, the other stays retired into it, and the wearing
    /// filed under the other moves to it — on both devices.
    @Test func aLoopOnTwoDevicesConvergesWithTheFirstRankedMemberLive() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b], server: server)
        let (earlier, later, wearing) = try loop(on: a, note: note)
        #expect(try await a.db.read { try Queries.resolveTag($0, id: earlier) } == .unresolved, "a loop")
        #expect(try tagColumn(a, "created_at", earlier)! < tagColumn(a, "created_at", later)!)

        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try client.db.deletedAt("tag", earlier) == nil && foldPointer(client, earlier) == nil,
                    "\(client.name): the first-ranked member lives")
            #expect(try foldPointer(client, later) == earlier, "\(client.name)")
            #expect(try client.db.fetchString(
                "SELECT tag_id FROM post_tag WHERE id = ? AND deleted_at IS NULL", [wearing]) == earlier,
                "\(client.name): the wearing follows the live member")
            #expect(try client.db.fetchInt("SELECT COUNT(*) FROM tag WHERE path = 'walk' AND deleted_at IS NULL") == 1)
        }
    }

    /// The same loop with a third live copy at the path: the first-ranked
    /// member is pointed at the live copy instead of revived, so the
    /// live-unique index never refuses the repair, and one live tag stands.
    @Test func aLoopWithAThirdLiveCopyAtThePathPointsTheFirstRankedMemberAtIt() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b], server: server)
        let (earlier, later, wearing) = try loop(on: a, note: note)
        let third = try a.with { ops, _ in try ops.createTag(name: "walk").id }

        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try client.db.fetchString("SELECT id FROM tag WHERE path = 'walk' AND deleted_at IS NULL") == third,
                    "\(client.name): one live tag — the third copy")
            #expect(try foldPointer(client, earlier) == third, "\(client.name): the first-ranked member points at it")
            #expect(try foldPointer(client, later) == earlier, "\(client.name)")
            #expect(try client.db.fetchString(
                "SELECT tag_id FROM post_tag WHERE id = ? AND deleted_at IS NULL", [wearing]) == third,
                "\(client.name): the wearing follows the live copy")
        }
    }
}
