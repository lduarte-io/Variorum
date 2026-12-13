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
