import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// Rounds every device (production's pull → push) until every outbox is empty
/// and every cursor is at the head.
func productionQuiescence(_ clients: [SyncClient], server: FakeSyncServer, maxRounds: Int = 16) async throws {
    for _ in 1...maxRounds {
        for client in clients { _ = try await productionRound(client) }
        let head = await server.headSeq(for: FakeSyncServer.defaultUserID)
        if try clients.allSatisfy({ try $0.outboxCount() == 0 && $0.cursor() == head }) { return }
    }
    throw SyncHarnessError.neverQuiesced(maxRounds: maxRounds)
}

/// The live applications of `note`, as `tag_id`s.
func liveWearings(_ client: SyncClient, note: String) throws -> [String] {
    try client.db.read { db in
        try String.fetchAll(
            db, sql: "SELECT tag_id FROM post_tag WHERE post_id = ? AND deleted_at IS NULL ORDER BY id",
            arguments: [note])
    }
}

/// The tag fold's write side (notes/plans/vx-1186/design.md §4–§5), each
/// edge on the fake server, every outcome asserted on every device.
@Suite("tag.path — the fold's write side: the one dedupe rule")
struct TagFoldDedupeRuleTests {
    /// E19 — R4 by hand. A mints `ideas` (the keeper: the earliest clock); C
    /// pulls it and wears it on the note; B, never having pulled, mints its
    /// own `ideas`, wears it on the same note and pushes. Each device meets
    /// the two applications in its own order — A holds the keeper's and meets
    /// B's under the duplicate, B re-points its own and then meets C's under
    /// the keeper — and every site keeps the SMALLER application, so the note
    /// wears the keeper once everywhere. C's prefix sets the order: its
    /// application is the larger id in one arm (`CC` > `BB`) and the smaller
    /// in the other (`0C` < `BB`).
    @Test(arguments: [true, false])
    func threeDevicesKeepOneWearingWhicheverApplicationIsTheSmaller(keepersApplicationIsTheLarger: Bool) async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let c = try SyncClient(
            name: "C", prefix: keepersApplicationIsTheLarger ? "CC" : "0C", transport: server,
            clockOffset: 500, seed: 3)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b, c], server: server)

        let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await a.push()
        _ = try await c.pull()
        let keepersApplication = try c.with { ops, _ in try ops.applyTag(keeper, toPost: note).id }
        _ = try await c.push()
        let (duplicate, duplicatesApplication) = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            return (tag.id, try ops.applyTag(tag.id, toPost: note).id)
        }
        _ = try await b.push()
        #expect((keepersApplication > duplicatesApplication) == keepersApplicationIsTheLarger)

        try await productionQuiescence([a, b, c], server: server)
        let dump = try a.syncedDump()
        let survivor = min(keepersApplication, duplicatesApplication)
        for client in [a, b, c] {
            #expect(try client.syncedDump() == dump, "\(client.name) converged byte-identical")
            #expect(try client.db.deletedAt("tag", keeper) == nil, "\(client.name): the earlier copy keeps")
            #expect(try client.db.deletedAt("tag", duplicate) != nil)
            #expect(try liveWearings(client, note: note) == [keeper],
                    "\(client.name): the note wears the keeper exactly once")
            #expect(try client.db.fetchString(
                "SELECT tag_id FROM post_tag WHERE id = ? AND deleted_at IS NULL", [survivor]) == keeper,
                "\(client.name): the smaller application is the one that survives, filed under the keeper")
        }
    }
}

/// A tag row's stored colour.
func tagColour(_ client: SyncClient, _ tagID: String) throws -> String? {
    try client.db.fetchString("SELECT color FROM tag WHERE id = ?", [tagID])
}

/// What a tag row says about the fold: its tombstone and its pointer.
func foldPointer(_ client: SyncClient, _ tagID: String) throws -> String? {
    try client.db.fetchString("SELECT folded_into FROM tag WHERE id = ?", [tagID])
}

/// Production rounds on every device with the fake server's clock advanced
/// past its visibility band after each, `rounds` times.
func roundsPastTheBand(_ clients: [SyncClient], server: FakeSyncServer, rounds: Int = 6) async throws {
    for _ in 1...rounds {
        for client in clients {
            _ = try await productionRound(client)
            await server.advanceClock(by: 2)
        }
    }
}

/// Two devices and one note; B's copy of `ideas` minted and pushed first,
/// A's minted after it on a clock 1,000 s behind — so A's is the
/// earlier-created, the keeper — and folded by A's pull.
func foldedTagPair(
    server: FakeSyncServer, bTransport: (any SyncTransport)? = nil
) async throws -> (a: SyncClient, b: SyncClient, note: String, keeper: String, duplicate: String) {
    let a = try SyncClient(name: "A", prefix: "AA", transport: server)
    let b = try SyncClient(name: "B", prefix: "BB", transport: bTransport ?? server, clockOffset: 1000, seed: 2)
    let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
    try await roundsPastTheBand([a, b], server: server, rounds: 2)
    let duplicate = try b.with { ops, _ in try ops.createTag(name: "ideas").id }
    _ = try await b.push()
    await server.advanceClock(by: 2)
    let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
    _ = try await a.pull()
    #expect(try a.db.deletedAt("tag", duplicate) != nil, "A's pull folded B's copy")
    #expect(try foldPointer(a, duplicate) == keeper, "W1: the retirement carries its pointer")
    #expect(try a.outboxContains("tag", duplicate))
    return (a, b, note, keeper, duplicate)
}

func convergedByteIdentical(_ clients: [SyncClient]) throws {
    let dump = try clients[0].syncedDump()
    for client in clients.dropFirst() {
        #expect(try client.syncedDump() == dump, "\(client.name) converged byte-identical")
    }
}

/// The pointer and the settle (design §5: W1, the settle, W2, W3, W4).
@Suite("tag.path — the fold's write side: the pointer and the settle")
struct TagFoldSettleTests {
    /// E17 — R2 by hand. A folds B's copy and pushes the keeper and the
    /// retirement; then A colours the keeper, so the feed carries the keeper
    /// AFTER the retirement. B wears its copy on the note (unpushed) and pulls:
    /// it meets the retirement first. The retirement cascades nothing, and the
    /// settle moves the wearing to the survivor once the keeper has landed.
    @Test func aWearingOfTheDuplicateSurvivesMeetingItsRetirementBeforeTheKeeper() async throws {
        let server = FakeSyncServer()
        let (a, b, note, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        try a.with { ops, _ in try ops.setTagColor(keeper, .token(.sea)) }
        _ = try await a.push()
        let keeperSeq = try #require(await server.currentSeq(table: "tag", rowID: keeper))
        let retirementSeq = try #require(await server.currentSeq(table: "tag", rowID: duplicate))
        #expect(retirementSeq < keeperSeq, "the feed carries the retirement first")
        let wearing = try b.with { ops, _ in try ops.applyTag(duplicate, toPost: note).id }

        let pulled = try await b.pull()
        #expect(!pulled.stalled && pulled.repairs > 0)
        #expect(try foldPointer(b, duplicate) == keeper)
        #expect(try liveWearings(b, note: note) == [keeper], "the wearing moved to the survivor")
        #expect(try b.outboxContains("post_tag", wearing), "the settle's move pushes")

        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try liveWearings(client, note: note) == [keeper], "\(client.name)")
            #expect(try client.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [wearing]) == keeper)
        }
    }

    /// E18 — R3 by hand: the retirement reaches B as the reject
    /// of B's own push, which carries B's acked copy (dirty: her colour) and a
    /// fresh wearing of it. B has never seen the survivor, so the reject's row
    /// cannot land (its pointer names a row this store lacks) and DEFERS; the
    /// wearing lands on the server live, and at the next pull the retirement
    /// lands with its survivor and the settle moves the wearing.
    @Test func aRetirementMetThroughARejectDefersAndTheWearingAndColourEndOnTheSurvivor() async throws {
        let server = FakeSyncServer()
        let (a, b, note, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        try b.with { ops, _ in try ops.setTagColor(duplicate, .token(.sea)) }
        let wearing = try b.with { ops, _ in try ops.applyTag(duplicate, toPost: note).id }

        let pushed = try await b.push()
        #expect(pushed.deferred >= 1, "the retired row names a survivor B has never seen: deferred")
        #expect(try b.db.deletedAt("tag", duplicate) == nil, "nothing landed by reject")
        #expect(await server.currentRow(table: "post_tag", rowID: wearing)?.isTombstoned == false,
                "the wearing reached the server live")

        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try foldPointer(client, duplicate) == keeper, "\(client.name)")
            #expect(try liveWearings(client, note: note) == [keeper], "\(client.name)")
            // E18's colour half: B's colour rode the merged retirement and
            // the settle carried it to the survivor, then spent it.
            #expect(try tagColour(client, keeper) == "sea", "\(client.name): the colour is on the survivor")
            #expect(try tagColour(client, duplicate) == nil, "\(client.name): the retired copy's is spent")
        }
    }

    /// E20 — the survivor not yet visible. A's colour re-stamps the keeper
    /// inside the server's visibility band while the retirement sits outside
    /// it: B's pull meets a retirement whose survivor neither it nor the batch
    /// holds, so it STALLS there (the pointer is a foreign key) — nothing
    /// lands, nothing dies — and the next round, past the band, lands both.
    @Test func aRetirementWhoseSurvivorIsNotYetVisibleStallsThePullUntilBothLand() async throws {
        let server = FakeSyncServer(visibilityHorizon: 2)
        let (a, b, note, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        await server.advanceClock(by: 2)
        try a.with { ops, _ in try ops.setTagColor(keeper, .token(.sea)) }
        _ = try await a.push()  // the keeper re-stamped inside the band
        let wearing = try b.with { ops, _ in try ops.applyTag(duplicate, toPost: note).id }

        let first = try await b.pull()
        #expect(first.stalled, "the retirement waits for its survivor")
        #expect(first.stall?.table == "tag" && first.stall?.rowID == duplicate)
        #expect(try b.db.deletedAt("tag", duplicate) == nil)
        #expect(try b.db.deletedAt("post_tag", wearing) == nil, "no row died")

        await server.advanceClock(by: 2)
        let second = try await b.pull()
        #expect(!second.stalled)
        #expect(try foldPointer(b, duplicate) == keeper)
        #expect(try liveWearings(b, note: note) == [keeper])

        try await roundsPastTheBand([a, b], server: server)
        try convergedByteIdentical([a, b])
        #expect(try liveWearings(a, note: note) == [keeper])
    }

    /// E21 — her delete of a copy races a fold of the same copy, in both
    /// server orders. B mints `ideas` and wears it on n1; A pulls it and wears
    /// it on n2 (a wearing B never sees); C mints the earlier copy. A's pull
    /// of C's copy folds B's into it (both wearings move); B, offline, deletes
    /// its copy (taking the wearing she saw). Whichever reaches the server
    /// first, the survivor stands, n2 wears it, and n1 wears nothing.
    @Test(arguments: [true, false])
    func herDeleteRacingAFoldLeavesTheSurvivorWithTheWearingsSheNeverSaw(foldReachesTheServerFirst: Bool) async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 500)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let c = try SyncClient(name: "C", prefix: "CC", transport: server, seed: 3)
        let (n1, n2) = try a.with { ops, _ in
            (try ops.createPost(title: "n1", profile: .generic).id, try ops.createPost(title: "n2", profile: .generic).id)
        }
        try await productionQuiescence([a, b, c], server: server)
        let copy = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            _ = try ops.applyTag(tag.id, toPost: n1)
            return tag.id
        }
        _ = try await b.push()
        _ = try await a.pull()
        try a.with { ops, _ in _ = try ops.applyTag(copy, toPost: n2) }
        let survivor = try c.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await c.push()
        _ = try await a.pull()
        #expect(try foldPointer(a, copy) == survivor, "A folded B's copy into C's earlier one")
        #expect(try liveWearings(a, note: n1) == [survivor] && liveWearings(a, note: n2) == [survivor])
        try b.with { ops, _ in try ops.deleteTag(copy, removing: .empty) }

        if foldReachesTheServerFirst {
            _ = try await a.push()
            _ = try await b.push()
        } else {
            _ = try await b.push()
            _ = try await a.push()
        }
        try await productionQuiescence([a, b, c], server: server)
        try convergedByteIdentical([a, b, c])
        for client in [a, b, c] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'ideas' AND deleted_at IS NULL") == survivor, "\(client.name)")
            #expect(try liveWearings(client, note: n2) == [survivor],
                    "\(client.name): the wearing she never saw is on the survivor")
            #expect(try liveWearings(client, note: n1) == [], "\(client.name): her delete took the one she saw")
            // W5's two dead-on-dead pairings land the server's row whole: her
            // delete meeting the retirement lands retired; the retirement
            // meeting her delete lands deleted.
            #expect(try client.db.deletedAt("tag", copy) != nil, "\(client.name)")
            #expect(try foldPointer(client, copy) == (foldReachesTheServerFirst ? survivor : nil),
                    "\(client.name): the server's row won whole")
        }
    }

    /// E22 — her delete of the SURVIVOR while B still holds a wearing filed
    /// under the retired copy: the wearing takes the delete's own stamp,
    /// filed under the survivor, so the delete's undo (by tag and stamp)
    /// finds it.
    @Test func herDeleteOfTheSurvivorTakesTheWearingsStillUnderTheRetiredCopy() async throws {
        let server = FakeSyncServer()
        let (a, b, note, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        let wearing = try b.with { ops, _ in try ops.applyTag(duplicate, toPost: note).id }
        try a.with { ops, _ in try ops.deleteTag(keeper, removing: .empty) }
        _ = try await a.push()

        _ = try await b.pull()
        let stamp = try #require(try b.db.deletedAt("tag", keeper))
        #expect(try b.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [wearing]) == keeper)
        #expect(try b.db.deletedAt("post_tag", wearing) == stamp, "the delete's own stamp")
        #expect(try b.outboxContains("post_tag", wearing))

        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        #expect(try a.db.deletedAt("post_tag", wearing) == stamp)
    }

    /// E23 — three copies, and the latest folded into DIFFERENT survivors on
    /// two devices (into the earliest on A, into the middle on B); the middle
    /// then folds into the earliest. Every device ends with one live root and
    /// every chain ending at it; every wearing is on it.
    @Test func threeCopiesEndWithEveryChainAtTheEarliest() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let c = try SyncClient(name: "C", prefix: "CC", transport: server, clockOffset: 2000, seed: 3)
        let notes = try a.with { ops, _ in try (0..<3).map { try ops.createPost(title: "n\($0)", profile: .generic).id } }
        try await productionQuiescence([a, b, c], server: server)
        let copies = try [a, b, c].enumerated().map { index, client in
            try client.with { ops, _ in
                let tag = try ops.createTag(name: "ideas")
                _ = try ops.applyTag(tag.id, toPost: notes[index])
                return tag.id
            }
        }
        _ = try await c.push()
        _ = try await a.pull()
        _ = try await b.pull()
        #expect(try foldPointer(a, copies[2]) == copies[0] && foldPointer(b, copies[2]) == copies[1],
                "the latest copy folded into different survivors")
        _ = try await b.push()
        _ = try await a.push()
        _ = try await a.pull()
        #expect(try foldPointer(a, copies[2]) == copies[1],
                "W5, two different survivors: A's retirement met B's and the server's row won whole")
        try await productionQuiescence([a, b, c], server: server)
        try convergedByteIdentical([a, b, c])
        for client in [a, b, c] {
            let answers = try await client.db.read { db in try Queries.resolveTags(db, ids: copies) }
            #expect(copies.allSatisfy { answers[$0] == .live(rootID: copies[0]) }, "\(client.name): \(answers)")
            for note in notes { #expect(try liveWearings(client, note: note) == [copies[0]], "\(client.name)") }
        }
    }

    /// E24 — a sub-tag filed under the retired copy is re-parented to the
    /// survivor (its parent pointer only), on both devices; the undo of its
    /// own delete then finds a live parent; a rename and a delete of the
    /// survivor carry it.
    @Test func aSubTagOfTheRetiredCopyFollowsTheSurvivor() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        try await productionQuiescence([a, b], server: server)
        let (duplicate, child) = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            return (tag.id, try ops.createTag(parent: tag.id, name: "sub").id)
        }
        _ = try await b.push()
        let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await a.pull()
        #expect(try foldPointer(a, duplicate) == keeper)
        #expect(try a.db.fetchString("SELECT parent_id FROM tag WHERE id = ?", [child]) == keeper)
        #expect(try a.outboxContains("tag", child), "the re-parent pushes")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        #expect(try b.db.fetchString("SELECT parent_id FROM tag WHERE id = ?", [child]) == keeper)

        try a.with { ops, _ in try ops.deleteTag(child, removing: .empty) }
        let stamp = try #require(try a.db.deletedAt("tag", child))
        let revived = try a.with { ops, _ in
            try ops.revertTagDeletion(Operations.TagDeletionPass(tagIDs: [child], stamp: stamp))
        }
        #expect(revived == [child], "the undo of its delete finds a live parent")
        try a.with { ops, _ in try ops.renameTag(keeper, newName: "thoughts") }
        try await productionQuiescence([a, b], server: server)
        #expect(try b.db.fetchString("SELECT path FROM tag WHERE id = ?", [child]) == "thoughts/sub")
        try a.with { ops, _ in try ops.deleteTag(keeper, removing: .empty) }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        #expect(try b.db.deletedAt("tag", child) != nil, "the survivor's delete carries it")
    }

    /// E27, the first half — a loop injected by hand is inert: the resolver
    /// answers unresolved, and the settle moves nothing and stamps nothing.
    @Test func aLoopIsInert() throws {
        let client = try SyncClient(name: "A", prefix: "AA", transport: FakeSyncServer())
        let note = try client.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        let (first, second, wearing) = try client.with { ops, db in
            let first = try ops.createTag(name: "ideas")
            let second = try ops.createTag(name: "monday")
            let wearing = try ops.applyTag(first.id, toPost: note)
            try db.write { db in
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = '2026-12-01T00:00:00.000Z', folded_into = ? WHERE id = ?",
                    arguments: [second.id, first.id])
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = '2026-12-01T00:00:00.000Z', folded_into = ? WHERE id = ?",
                    arguments: [first.id, second.id])
                try db.execute(sql: "DELETE FROM sync_outbox")
            }
            return (first.id, second.id, wearing.id)
        }
        #expect(try client.db.read { try Queries.resolveTag($0, id: first) } == .unresolved)
        var touched = TouchedRows()
        try client.with { _, db in
            try db.write { db in
                try client.engine().settleFoldedTags(db, [first, second], colour: true, touched: &touched)
            }
        }
        #expect(touched.inlineRepairs == 0)
        #expect(try client.outboxCount() == 0, "nothing written")
        #expect(try client.db.deletedAt("post_tag", wearing) == nil)
        #expect(try client.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [wearing]) == first)
    }

    /// The settle is idempotent: once a fold has settled, a second pass over
    /// the same rows writes nothing.
    @Test func aSecondSettleWritesNothing() async throws {
        let server = FakeSyncServer()
        let (a, b, note, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        _ = try b.with { ops, _ in try ops.applyTag(duplicate, toPost: note) }
        try await productionQuiescence([a, b], server: server)
        #expect(try liveWearings(b, note: note) == [keeper])
        for client in [a, b] {
            var touched = TouchedRows()
            try client.with { _, db in
                try db.write { db in
                    try client.engine().settleFoldedTags(db, [duplicate, keeper], colour: true, touched: &touched)
                }
            }
            #expect(touched.inlineRepairs == 0, "\(client.name)")
            #expect(try client.outboxCount() == 0, "\(client.name): nothing written")
        }
    }
}

/// W5 — the merge overlay for `tag` (design §5).
@Suite("tag.path — the fold's write side: the merge overlay")
struct TagFoldOverlayTests {
    /// A's fold of B's copy races B's edit of that copy (her colour): B's
    /// push lands first, so A's retirement is REJECTED and merges over B's
    /// live, edited row. The tombstone-wins overlay carries the fold pointer
    /// with the tombstone, so the retirement stays a retirement. A then
    /// colours the keeper, so the feed carries the retirement ahead of the
    /// keeper: B, wearing its copy on a second note it has not pushed, meets the
    /// retirement first, and it cascades nothing — that wearing ends on the
    /// keeper. (Without the pointer the merged row is a
    /// plain delete: B's cascade takes the wearing and every device loses it.)
    @Test func aRetirementRacingAnEditOfItsCopyStaysARetirement() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let (note, other) = try a.with { ops, _ in
            (try ops.createPost(title: "n1", profile: .generic).id, try ops.createPost(title: "n2", profile: .generic).id)
        }
        try await productionQuiescence([a, b], server: server)
        let copy = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        _ = try await b.push()
        let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await a.pull()
        #expect(try foldPointer(a, copy) == keeper)
        try b.with { ops, _ in try ops.setTagColor(copy, .token(.sea)) }
        _ = try await b.push()

        let pushed = try await a.push()
        #expect(pushed.rejected >= 1, "the retirement met B's edit")
        #expect(try a.db.deletedAt("tag", copy) != nil)
        #expect(try foldPointer(a, copy) == keeper, "the overlay carried the pointer with the tombstone")
        #expect(await server.currentRow(table: "tag", rowID: copy)?.columns["folded_into"] == .text(keeper),
                "the merged retirement was re-sent in the same push, pointer and all")
        try a.with { ops, _ in try ops.setTagColor(keeper, .token(.clay)) }
        _ = try await a.push()

        let unseen = try b.with { ops, _ in try ops.applyTag(copy, toPost: other).id }
        _ = try await b.pull()
        #expect(try foldPointer(b, copy) == keeper)
        #expect(try b.db.deletedAt("post_tag", unseen) == nil, "the retirement cascaded nothing")
        #expect(try b.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [unseen]) == keeper)
        try await productionQuiescence([a, b], server: server)
        #expect(try a.syncedDump() == b.syncedDump())
        for client in [a, b] {
            #expect(try liveWearings(client, note: note) == [keeper], "\(client.name)")
            #expect(try liveWearings(client, note: other) == [keeper], "\(client.name): the wearing A never saw")
        }
    }
}

/// The colour (design §5, "The colour"; R-1151-3's carry).
@Suite("tag.path — the fold's write side: the colour")
struct TagFoldColourTests {
    /// VX-1151 pin (b): two copies stamped alike (the sample books' fixed
    /// clock) fall to the smaller id, and the colour only the retired copy
    /// carries is carried onto the keeper — the root enqueued on the device
    /// that carried it — and then spent on the retired copy.
    @Test func equalStampsCarryTheRetiredCopysColourOntoTheSmallerIDKeeper() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "CC", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        try await productionQuiescence([a, b], server: server)
        let larger = try a.with { ops, _ in try ops.createTag(name: "machiavelli").id }
        let smaller = try b.with { ops, _ in try ops.createTag(name: "machiavelli").id }
        try a.with { ops, _ in try ops.setTagColor(larger, .token(.plum)) }
        for (client, id) in [(a, larger), (b, smaller)] {
            try client.with { _, db in
                try db.write { db in
                    try db.execute(
                        sql: "UPDATE tag SET created_at = '1532-01-04T00:00:00.000Z' WHERE id = ?", arguments: [id])
                }
            }
        }
        _ = try await a.push()
        _ = try await b.pull()
        #expect(try foldPointer(b, larger) == smaller, "equal stamps: the smaller id keeps")
        #expect(try tagColour(b, smaller) == "plum", "rule 1 carried the colour")
        #expect(try b.outboxContains("tag", smaller), "the carry pushes")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try tagColour(client, smaller) == "plum", "\(client.name)")
            #expect(try tagColour(client, larger) == nil, "\(client.name): spent once the keeper's colour is the server's")
        }
    }

    /// E25, the first shape: B colours its copy AFTER A's retirement of it
    /// reached the server, not yet knowing of the fold. B's pull lands the
    /// keeper first (A's push sent it ahead of the retirement) while the
    /// batch carries the copy's retirement, so B1 retires the copy
    /// provisionally and runs no colour rule; the copy's own retired row
    /// (colour NULL) then lands with her colour riding it (W5), and the
    /// settle carries the colour to the keeper. The copy keeps it, enqueued,
    /// until the keeper's colour is the server's; then it is spent.
    @Test func aColourSetOnTheCopyAfterItsRetirementElsewhereIsCarried() async throws {
        let server = FakeSyncServer()
        let (a, b, _, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        try b.with { ops, _ in try ops.setTagColor(duplicate, .token(.moss)) }

        _ = try await b.pull()
        #expect(try foldPointer(b, duplicate) == keeper, "the retirement landed")
        #expect(try tagColour(b, keeper) == "moss", "the ride and the carry")
        #expect(try b.outboxContains("tag", keeper), "the carry pushes")
        #expect(try tagColour(b, duplicate) == "moss" && b.outboxContains("tag", duplicate),
                "her colour rode the copy's retired row: kept until the keeper's colour is the server's")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try tagColour(client, keeper) == "moss", "\(client.name)")
            #expect(try tagColour(client, duplicate) == nil, "\(client.name)")
        }
    }

    /// E25, the third shape: once the carry has run and the retired copy's
    /// colour is spent, her clearing of the survivor's colour stands — the
    /// colour is not carried again.
    @Test func aClearingOfTheSurvivorAfterTheCarryStands() async throws {
        let server = FakeSyncServer()
        let (a, b, _, keeper, duplicate) = try await foldedTagPair(server: server)
        _ = try await a.push()
        try b.with { ops, _ in try ops.setTagColor(duplicate, .token(.moss)) }
        try await productionQuiescence([a, b], server: server)
        #expect(try tagColour(a, keeper) == "moss" && tagColour(a, duplicate) == nil)

        try a.with { ops, _ in try ops.setTagColor(keeper, nil) }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try tagColour(client, keeper) == nil, "\(client.name): her clearing stands")
            #expect(try tagColour(client, duplicate) == nil, "\(client.name)")
        }
    }
}

/// B1 (design §5): the fold never ranks against a rival the batch already
/// says is dead.
@Suite("tag.path — the fold's write side: B1")
struct TagFoldB1Tests {
    /// How a server holds a fold made by a build before K: C made `ideas`
    /// first (the earlier-created) and wore it on the note; D made its own
    /// later — the SMALLER id — and its old build kept that one: D's copy
    /// live, C's a plain tombstone with no pointer, the wearing re-pointed to
    /// D's. Written here as raw rows on D (its outbox captures them) after
    /// this build's own fold, then pushed. C still holds its copy live, with
    /// a wearing D never saw.
    private struct OldFold {
        let server: FakeSyncServer
        let c: SyncClient
        let d: SyncClient
        let earlier: String
        let survivor: String
        let unseen: String
    }

    private func oldFold() async throws -> OldFold {
        let server = FakeSyncServer()
        let c = try SyncClient(name: "C", prefix: "CC", transport: server)
        let d = try SyncClient(name: "D", prefix: "AA", transport: server, clockOffset: 1000, seed: 2)
        let (n1, n2) = try c.with { ops, _ in
            (try ops.createPost(title: "n1", profile: .generic).id, try ops.createPost(title: "n2", profile: .generic).id)
        }
        try await productionQuiescence([c, d], server: server)
        let survivor = try d.with { ops, _ in try ops.createTag(name: "ideas").id }
        let earlier = try c.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            _ = try ops.applyTag(tag.id, toPost: n1)
            return tag.id
        }
        #expect(survivor < earlier, "the old rule's keeper is the smaller id, the later-created")
        _ = try await c.push()
        _ = try await d.pull()
        try d.with { _, db in
            try db.write { db in
                let stamp = "2026-07-01T05:00:00.000Z"
                try db.execute(
                    sql: "UPDATE post_tag SET tag_id = ? WHERE tag_id = ? AND deleted_at IS NULL",
                    arguments: [survivor, earlier])
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = NULL WHERE id = ?",
                    arguments: [stamp, stamp, earlier])
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = NULL, updated_at = ?, folded_into = NULL WHERE id = ?",
                    arguments: [stamp, survivor])
            }
        }
        _ = try await d.push()
        let unseen = try c.with { ops, _ in try ops.applyTag(earlier, toPost: n2).id }
        return OldFold(server: server, c: c, d: d, earlier: earlier, survivor: survivor, unseen: unseen)
    }

    /// The old fold's tombstone reaches the server again AFTER its survivor.
    private func restampTheTombstone(_ world: OldFold) async throws {
        try world.d.with { _, db in
            try db.write { db in
                try db.execute(
                    sql: "UPDATE tag SET updated_at = '2026-07-01T05:00:01.000Z' WHERE id = ?",
                    arguments: [world.earlier])
            }
        }
        _ = try await world.d.push()
    }

    private func theSurvivorStands(_ world: OldFold) throws {
        try convergedByteIdentical([world.c, world.d])
        for client in [world.c, world.d] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'ideas' AND deleted_at IS NULL") == world.survivor,
                "\(client.name): the survivor stands")
            #expect(try foldPointer(client, world.survivor) == nil, "\(client.name): nothing retired the survivor")
            #expect(try client.db.read { try Queries.resolveTag($0, id: world.earlier) } == .deleted(rootID: world.earlier),
                    "\(client.name): the old copy is the old fold's plain tombstone — no loop")
        }
    }

    /// E26, tombstone before survivor: C meets the old tombstone first — an
    /// ordinary delete here — and then the survivor, with no rival.
    @Test func anOldFoldsTombstoneBeforeItsSurvivor() async throws {
        let world = try await oldFold()
        try await productionQuiescence([world.c, world.d], server: world.server)
        try theSurvivorStands(world)
    }

    /// E26, survivor before tombstone: C meets the survivor beside its own
    /// live copy while the batch carries that copy's tombstone. B1: the
    /// survivor lands live and C's copy is retired into it provisionally,
    /// with no outbox row; the wearing C never pushed moves to the survivor;
    /// the tombstone then lands over the provisional row. (K alone would keep
    /// C's earlier copy and retire the survivor into a tag about to arrive
    /// dead — the path gone everywhere.)
    @Test func anOldFoldsSurvivorBeforeItsTombstone() async throws {
        let world = try await oldFold()
        try await restampTheTombstone(world)
        let survivorSeq = try #require(await world.server.currentSeq(table: "tag", rowID: world.survivor))
        let tombstoneSeq = try #require(await world.server.currentSeq(table: "tag", rowID: world.earlier))
        #expect(survivorSeq < tombstoneSeq)
        _ = try await world.c.pull()
        #expect(try world.c.db.deletedAt("tag", world.survivor) == nil)
        #expect(try foldPointer(world.c, world.earlier) == nil, "the tombstone landed over the provisional row")
        #expect(try world.c.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [world.unseen]) == world.survivor)
        #expect(try !world.c.outboxContains("tag", world.earlier), "nothing provisional is ever queued")
        try await productionQuiescence([world.c, world.d], server: world.server)
        try theSurvivorStands(world)
    }

    /// E26, with a stall between: a row between the survivor and the old
    /// tombstone names a parent still in flight (a held server transaction),
    /// so C's pull applies the survivor and stops before the tombstone — B1
    /// still sees it in the download, the copy is retired provisionally (no
    /// outbox row), and the tombstone lands at the next round.
    @Test func anOldFoldsSurvivorAndTombstoneWithAStallBetween() async throws {
        let world = try await oldFold()
        await world.server.holdNextPush()
        try world.d.with { ops, _ in _ = try ops.createTag(name: "days") }
        _ = try await world.d.push()
        try world.d.with { ops, db in
            let parent = try #require(try db.fetchString("SELECT id FROM tag WHERE path = 'days'"))
            _ = try ops.createTag(parent: parent, name: "z")
        }
        _ = try await world.d.push()
        try await restampTheTombstone(world)

        let first = try await world.c.pull()
        #expect(first.stalled, "the child of the held parent stalls the pull")
        #expect(try world.c.db.deletedAt("tag", world.survivor) == nil, "the survivor landed before the stall")
        #expect(try foldPointer(world.c, world.earlier) == world.survivor, "provisionally retired into it")
        #expect(try !world.c.outboxContains("tag", world.earlier), "with no outbox row")
        #expect(try world.c.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ?", [world.unseen]) == world.survivor)
        await world.server.commitHeldPushes()
        try await productionQuiescence([world.c, world.d], server: world.server)
        try theSurvivorStands(world)
    }

    /// E32, B1's test: her Undo of a delete leaves her copy live and dirty at
    /// the deleted row's version; the next pull replays that delete (her own
    /// echo) beside a newer same-path tag made elsewhere. The echo is not
    /// above her row, so B1 does not fire: the ordinary fold by K runs (her
    /// copy is the earlier), and nothing provisional is pushed.
    @Test func anUndoneDeletesEchoBesideANewerTagTakesTheOrdinaryFold() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        try await productionQuiescence([a, b], server: server)
        let hers = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        try await productionQuiescence([a, b], server: server)
        try a.with { ops, _ in try ops.deleteTag(hers, removing: .empty) }
        _ = try await a.push()
        let stamp = try #require(try a.db.deletedAt("tag", hers))
        _ = try a.with { ops, _ in try ops.revertTagDeletion(Operations.TagDeletionPass(tagIDs: [hers], stamp: stamp)) }
        _ = try await b.pull()
        let newer = try b.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await b.push()

        _ = try await a.pull()
        #expect(try a.db.deletedAt("tag", hers) == nil, "her undone copy stands")
        #expect(try foldPointer(a, newer) == hers, "the ordinary fold: K keeps the earlier")
        _ = try await a.push()
        #expect(await server.currentRow(table: "tag", rowID: hers)?.isTombstoned == false,
                "what A pushed is her live copy, never a provisional retirement")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'ideas' AND deleted_at IS NULL") == hers, "\(client.name)")
            #expect(try foldPointer(client, newer) == hers, "\(client.name)")
        }
    }

    /// B1's conditions, read off the server before C's pull: the incoming
    /// tag reaches C ahead of its rival's dead row, and that row stands above
    /// C's local version of the rival.
    private func b1WillDecide(
        server: FakeSyncServer, c: SyncClient, incoming: String, rival: String
    ) async throws {
        let incomingSeq = try #require(await server.currentSeq(table: "tag", rowID: incoming))
        let rivalSeq = try #require(await server.currentSeq(table: "tag", rowID: rival))
        #expect(incomingSeq < rivalSeq, "the incoming tag arrives ahead of the rival's dead row")
        #expect(await server.currentRow(table: "tag", rowID: rival)?.isTombstoned == true)
        let arriving = try #require(await server.currentRow(table: "tag", rowID: rival)?.syncVersion)
        let local = try #require(try c.db.fetchInt("SELECT sync_version FROM tag WHERE id = ?", [rival]))
        #expect(arriving > local, "the rival's dead row stands above C's local version: B1 decides")
    }

    /// B1's colour, the rival arriving RETIRED with her colour on it: C colours its
    /// copy not yet knowing that E folded it into E's earlier copy. C's pull
    /// meets E's copy beside its own live one while the batch carries the
    /// retirement, so B1 retires C's copy provisionally and runs no colour
    /// rule; the retirement's own row (uncoloured — E folded it before the
    /// colour) then lands, her unpushed colour riding it (W5), and the
    /// settle carries the colour to the survivor once that row has landed.
    @Test func aRivalArrivingRetiredHasHerUnpushedColourCarriedOnceItsRowLands() async throws {
        let server = FakeSyncServer()
        let c = try SyncClient(name: "C", prefix: "CC", transport: server, clockOffset: 1000)
        let e = try SyncClient(name: "E", prefix: "EE", transport: server, seed: 3)
        try await productionQuiescence([c, e], server: server)
        let copy = try c.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await c.push()
        let survivor = try e.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await e.pull()
        #expect(try foldPointer(e, copy) == survivor, "E's fold: its own copy is the earlier-created")
        _ = try await e.push()
        try c.with { ops, _ in try ops.setTagColor(copy, .token(.moss)) }
        try await b1WillDecide(server: server, c: c, incoming: survivor, rival: copy)

        _ = try await c.pull()
        #expect(try foldPointer(c, copy) == survivor, "the retirement landed")
        #expect(try tagColour(c, survivor) == "moss", "her colour rode the retirement and was carried")
        #expect(try c.outboxContains("tag", survivor), "the carry pushes")
        try await productionQuiescence([c, e], server: server)
        try convergedByteIdentical([c, e])
        for client in [c, e] {
            #expect(try tagColour(client, survivor) == "moss", "\(client.name)")
            #expect(try tagColour(client, copy) == nil, "\(client.name): spent once the survivor's colour is the server's")
        }
    }

    /// B1's colour, the rival arriving RETIRED with no colour: C holds its copy
    /// coloured, clean; D clears the colour; E, with its own earlier copy,
    /// then folds C's copy (uncoloured by now). C's pull meets E's copy
    /// beside its own while the batch carries the retirement: B1 runs no
    /// colour rule, the retirement's row lands as the server holds it, and
    /// nothing re-colours the survivor with the colour she cleared.
    @Test func herClearingOfTheCopyBeforeAFoldElsewhereStandsWhenTheRetirementArrives() async throws {
        let server = FakeSyncServer()
        let c = try SyncClient(name: "C", prefix: "CC", transport: server, clockOffset: 1000)
        let d = try SyncClient(name: "D", prefix: "DD", transport: server, clockOffset: 500, seed: 2)
        let e = try SyncClient(name: "E", prefix: "EE", transport: server, seed: 3)
        try await productionQuiescence([c, d, e], server: server)
        let copy = try c.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            try ops.setTagColor(tag.id, .token(.clay))
            return tag.id
        }
        _ = try await c.push()
        _ = try await d.pull()
        let survivor = try e.with { ops, _ in try ops.createTag(name: "ideas").id }
        try d.with { ops, _ in try ops.setTagColor(copy, nil) }
        _ = try await d.push()
        _ = try await e.pull()
        #expect(try foldPointer(e, copy) == survivor, "E's fold: its own copy is the earlier-created")
        #expect(try tagColour(e, survivor) == nil, "nothing to carry: the copy was cleared before the fold")
        _ = try await e.push()
        try await b1WillDecide(server: server, c: c, incoming: survivor, rival: copy)

        _ = try await c.pull()
        #expect(try foldPointer(c, copy) == survivor, "the retirement landed")
        #expect(try tagColour(c, survivor) == nil, "the colour she cleared is not carried back")
        #expect(try !c.outboxContains("tag", survivor))
        try await productionQuiescence([c, d, e], server: server)
        try convergedByteIdentical([c, d, e])
        for client in [c, d, e] {
            #expect(try tagColour(client, survivor) == nil, "\(client.name): her clearing stands")
        }
    }

    /// B1's colour, the rival arriving as HER DELETE: C holds `ideas` coloured
    /// (pushed, or not yet); E, which never saw it, makes its own `ideas`
    /// later and pushes; then she deletes C's on D. C's pull meets E's tag
    /// beside its own live copy while the batch carries the delete: B1 lands
    /// E's tag live and retires C's copy provisionally, running no colour
    /// rule; her delete then lands over it. A new tag is new (R-1186-6): it
    /// takes nothing of the deleted tag's colour.
    @Test(arguments: [true, false])
    func herDeleteOfTheRivalLeavesTheNewerTagWithNoColourOfIt(colourPushed: Bool) async throws {
        let server = FakeSyncServer()
        let c = try SyncClient(name: "C", prefix: "CC", transport: server)
        let d = try SyncClient(name: "D", prefix: "DD", transport: server, clockOffset: 500, seed: 2)
        let e = try SyncClient(name: "E", prefix: "EE", transport: server, clockOffset: 1000, seed: 3)
        try await productionQuiescence([c, d, e], server: server)
        let deleted = try c.with { ops, _ in try ops.createTag(name: "ideas").id }
        if colourPushed { try c.with { ops, _ in try ops.setTagColor(deleted, .token(.clay)) } }
        _ = try await c.push()
        _ = try await d.pull()
        if !colourPushed { try c.with { ops, _ in try ops.setTagColor(deleted, .token(.clay)) } }
        let newer = try e.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await e.push()
        try d.with { ops, _ in try ops.deleteTag(deleted, removing: .empty) }
        _ = try await d.push()
        try await b1WillDecide(server: server, c: c, incoming: newer, rival: deleted)

        _ = try await c.pull()
        #expect(try c.db.deletedAt("tag", newer) == nil, "the newer tag stands")
        #expect(try c.db.deletedAt("tag", deleted) != nil)
        #expect(try foldPointer(c, deleted) == nil, "her delete landed over the provisional row")
        #expect(try tagColour(c, newer) == nil, "the newer tag took nothing of the deleted tag's colour")
        #expect(try !c.outboxContains("tag", newer))
        try await productionQuiescence([c, d, e], server: server)
        try convergedByteIdentical([c, d, e])
        for client in [c, d, e] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'ideas' AND deleted_at IS NULL") == newer, "\(client.name)")
            #expect(try tagColour(client, newer) == nil, "\(client.name): a new tag is new")
            #expect(try foldPointer(client, deleted) == nil, "\(client.name): her delete, no pointer")
        }
    }
}

/// The push's pre-pass (design §5, the settle's third occasion).
@Suite("tag.path — the fold's write side: the push's pre-pass")
struct TagFoldPrePassTests {
    /// E31: B wears its copy on two notes and takes it off both; A folds B's
    /// copy meanwhile and B learns of it. Both wearings are then revived
    /// under the retired copy by a raw write — standing for a row some road
    /// left in the outbox there, since every operation that puts a wearing
    /// back files it under the survivor itself (`TagFoldPutBackTests`) — with
    /// no batch landing anything. B's next round's push files them under the
    /// survivor before it sends them, so the server and both devices hold
    /// them there.
    @Test func aWearingRevivedLocallyUnderARetiredCopyIsFiledUnderItsSurvivorAtTheNextPush() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let (n1, n2) = try a.with { ops, _ in
            (try ops.createPost(title: "n1", profile: .generic).id, try ops.createPost(title: "n2", profile: .generic).id)
        }
        try await productionQuiescence([a, b], server: server)
        let (copy, undoneOnN1, undoneOnN2) = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            return (tag.id, try ops.applyTag(tag.id, toPost: n1).id, try ops.applyTag(tag.id, toPost: n2).id)
        }
        try b.with { ops, _ in
            try ops.removeTag(copy, fromPost: n1)
            try ops.removeTag(copy, fromPost: n2)
        }
        _ = try await b.push()
        let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await a.pull()
        _ = try await a.push()
        _ = try await b.pull()
        #expect(try foldPointer(b, copy) == keeper, "B learned of the fold")

        try b.with { _, db in
            try db.write { db in
                for wearing in [undoneOnN1, undoneOnN2] {
                    try db.execute(sql: "UPDATE post_tag SET deleted_at = NULL WHERE id = ?", arguments: [wearing])
                }
            }
        }
        #expect(try b.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ? AND deleted_at IS NULL", [undoneOnN1]) == copy,
                "the wearing revived under the retired copy")

        _ = try await productionRound(b)
        for wearing in [undoneOnN1, undoneOnN2] {
            #expect(try b.db.fetchString("SELECT tag_id FROM post_tag WHERE id = ? AND deleted_at IS NULL", [wearing]) == keeper,
                    "B's own round filed it under the survivor")
            #expect(await server.currentRow(table: "post_tag", rowID: wearing)?.columns["tag_id"] == .text(keeper),
                    "and sent it there")
        }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try liveWearings(client, note: n1) == [keeper], "\(client.name)")
            #expect(try liveWearings(client, note: n2) == [keeper], "\(client.name)")
        }
    }
}

/// The remaining edges of the VX-1151 memo's table (E1, E11, E12), on the
/// pointer.
@Suite("tag.path — the fold's write side: the memo's remaining edges")
struct TagFoldMemoEdgeTests {
    /// VX-1151 pin (a), E1 — a fresh device joins: the account's older,
    /// coloured tag meets the fresh device's newer copy, which holds the
    /// SMALLER id. The account's tag keeps, its colour stands, and its own
    /// wearing is never rewritten (no outbox row for it on either device; its
    /// server row never re-sent) — in both orders: the fresh device pulling
    /// first, or pushing first.
    @Test(arguments: [true, false])
    func aFreshDevicesNewerCopyRetiresIntoTheAccountsOlderTag(freshDevicePullsFirst: Bool) async throws {
        let server = FakeSyncServer()
        let account = try SyncClient(name: "A", prefix: "AA", transport: server)
        let fresh = try SyncClient(name: "F", prefix: "0F", transport: server, clockOffset: 5000, seed: 2)
        let (note, tag, wearing) = try account.with { ops, _ in
            let note = try ops.createPost(title: "n", profile: .generic)
            let tag = try ops.createTag(name: "ideas")
            try ops.setTagColor(tag.id, .token(.sea))
            return (note.id, tag.id, try ops.applyTag(tag.id, toPost: note.id).id)
        }
        _ = try await account.push()
        let copy = try fresh.with { ops, _ in try ops.createTag(name: "ideas").id }
        #expect(copy < tag, "the fresh copy holds the smaller id")

        if freshDevicePullsFirst {
            _ = try await fresh.pull()
            #expect(try foldPointer(fresh, copy) == tag)
            #expect(try !fresh.outboxContains("post_tag", wearing), "the account's wearing is not rewritten")
        } else {
            _ = try await fresh.push()
            _ = try await account.pull()
            #expect(try foldPointer(account, copy) == tag)
            #expect(try account.outboxContains("tag", copy), "the retirement pushes")
            #expect(try !account.outboxContains("post_tag", wearing), "the account's wearing is not rewritten")
        }
        try await productionQuiescence([account, fresh], server: server)
        try convergedByteIdentical([account, fresh])
        #expect(await server.currentRow(table: "post_tag", rowID: wearing)?.syncVersion == 1,
                "the wearing's server row was never re-sent")
        for client in [account, fresh] {
            #expect(try client.db.deletedAt("tag", tag) == nil, "\(client.name): the account's tag keeps")
            #expect(try tagColour(client, tag) == "sea", "\(client.name): its colour stands")
            #expect(try foldPointer(client, copy) == tag, "\(client.name)")
            #expect(try liveWearings(client, note: note) == [tag], "\(client.name)")
        }
    }

    /// E11 — the clock-skew arm of the memo's trace, pinned: A's clock runs
    /// 5,000 s behind B's. A deletes B's `monday` and makes `monday` again —
    /// the recreation OLDER by its stamp than the tag it replaces — wearing it
    /// on n2; B meanwhile wears its tag on n3, unpushed. The drain sends the
    /// recreation first and the hold does not apply (the live twin precedes
    /// the delete); B folds its tag into the recreation, then her delete
    /// lands over the retired row as a delete. Her delete took the wearing
    /// she saw (n1); the recreation carries n2 and the wearing she never saw
    /// (n3).
    @Test func aRecreationOlderThanTheTagItReplacesKeepsAndTheWearingSheNeverSawFollowsIt() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 5000, seed: 2)
        let notes = try a.with { ops, _ in try (1...3).map { try ops.createPost(title: "n\($0)", profile: .generic).id } }
        try await productionQuiescence([a, b], server: server)
        let old = try b.with { ops, _ in
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: notes[0])
            return tag.id
        }
        try await productionQuiescence([a, b], server: server)
        let recreation = try a.with { ops, _ in
            try ops.deleteTag(old, removing: .empty)
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: notes[1])
            return tag.id
        }
        let (oldStamp, newStamp) = (
            try #require(try a.db.fetchString("SELECT created_at FROM tag WHERE id = ?", [old])),
            try #require(try a.db.fetchString("SELECT created_at FROM tag WHERE id = ?", [recreation])))
        #expect(newStamp < oldStamp, "the recreation is the older by its stamp")
        _ = try b.with { ops, _ in try ops.applyTag(old, toPost: notes[2]) }

        _ = try await a.push()
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try client.db.fetchString(
                "SELECT id FROM tag WHERE path = 'monday' AND deleted_at IS NULL") == recreation, "\(client.name)")
            #expect(try client.db.deletedAt("tag", old) != nil && foldPointer(client, old) == nil,
                    "\(client.name): her delete lands as a delete")
            #expect(try liveWearings(client, note: notes[0]) == [], "\(client.name): her delete took n1's")
            #expect(try liveWearings(client, note: notes[1]) == [recreation], "\(client.name)")
            #expect(try liveWearings(client, note: notes[2]) == [recreation],
                    "\(client.name): the wearing she never saw follows the recreation")
        }
    }

    /// E12 — a third device holds the duplicate live with a wearing the
    /// folding device never saw: it meets the keeper first (the drain sent the
    /// keeper ahead of the retirement), folds the duplicate itself and moves
    /// the wearing.
    @Test func aThirdDeviceWearingTheDuplicateFoldsItAndMovesTheWearing() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let c = try SyncClient(name: "C", prefix: "CC", transport: server, clockOffset: 500, seed: 3)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b, c], server: server)
        let duplicate = try b.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await b.push()
        _ = try await c.pull()
        let unseen = try c.with { ops, _ in try ops.applyTag(duplicate, toPost: note).id }
        let keeper = try a.with { ops, _ in try ops.createTag(name: "ideas").id }
        _ = try await a.pull()
        _ = try await a.push()

        _ = try await c.pull()
        #expect(try foldPointer(c, duplicate) == keeper)
        #expect(try liveWearings(c, note: note) == [keeper], "C moved the wearing A never saw")
        #expect(try c.outboxContains("post_tag", unseen))
        try await productionQuiescence([a, b, c], server: server)
        try convergedByteIdentical([a, b, c])
        for client in [a, b, c] { #expect(try liveWearings(client, note: note) == [keeper], "\(client.name)") }
    }
}
