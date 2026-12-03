import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// What the push drain owes the `tag.path` keeper (SyncSpec §7): two live rows
/// of one `(wing_id, path)` meeting on a device keep ONE by rank, whichever
/// arrived first — so the ORDER in which one push's `tag` rows reach
/// `server_seq` decides what a device that still holds one of them live sees
/// first. Every scenario runs production's round shape (pull → push) on the
/// two-client fake server, and every outcome is asserted on both devices.
@Suite("tag.path — what the drain owes the keeper")
struct TagPathDrainConvergenceTests {
    private func liveTags(_ client: SyncClient, path: String) throws -> [String] {
        try client.db.read { db in
            try String.fetchAll(
                db, sql: "SELECT id FROM tag WHERE path = ? AND deleted_at IS NULL ORDER BY id",
                arguments: [path])
        }
    }

    /// The live tag of `path` the note wears, or nil.
    private func wornTag(_ client: SyncClient, note: String, path: String) throws -> String? {
        try client.db.fetchString(
            """
            SELECT pt.tag_id FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
            WHERE pt.post_id = ? AND pt.deleted_at IS NULL AND t.deleted_at IS NULL AND t.path = ?
            """, [note, path])
    }

    private func mintNotes(
        _ a: SyncClient, _ b: SyncClient, server: FakeSyncServer, titles: [String]
    ) async throws -> [String] {
        let ids = try a.with { ops, _ in
            try titles.map { try ops.createPost(title: $0, profile: .generic).id }
        }
        try await productionQuiescence(a, b, server: server)
        return ids
    }

    /// RUN B F-3's contract (`SyncRepairTests` — "re-point the duplicate's
    /// applications to the keeper", no time bound), met through the ORDINARY
    /// feed. Each device makes "ideas" offline and wears it on its own note;
    /// A's copy is the older. B's push half-lands: its tag is accepted, its
    /// application stays stranded in the outbox. A's round then meets B's copy
    /// ALONE and retires it — nothing of B's to re-point yet — and its push
    /// carries that retirement beside A's own still-unpushed copy. B's next
    /// round pulls A's push: if B meets A's copy first, its own collision
    /// repair re-points the stranded application onto it; if B meets the
    /// retirement first, no keeper stands yet, the local cascade takes the
    /// stranded application and B pushes it dead. Both notes must end tagged
    /// on the one keeper, on both devices, whichever copy holds the smaller id.
    @Test(arguments: [true, false])
    func aStrandedApplicationReachesTheKeeperWhenTheRetirementArrivesThroughTheFeed(
        olderCopyHasTheSmallerID: Bool
    ) async throws {
        let server = FakeSyncServer()
        let bFault = FaultInjectingTransport(server: server)
        let a = try SyncClient(
            name: "A", prefix: olderCopyHasTheSmallerID ? "AA" : "CC", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: bFault, clockOffset: 1000, seed: 2)
        let notes = try await mintNotes(a, b, server: server, titles: ["A's note", "B's note"])
        let (noteA, noteB) = (notes[0], notes[1])

        let tagA = try a.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            _ = try ops.applyTag(tag.id, toPost: noteA)
            return tag.id
        }
        let tagB = try b.with { ops, _ in
            let tag = try ops.createTag(name: "ideas")
            _ = try ops.applyTag(tag.id, toPost: noteB)
            return tag.id
        }
        #expect((tagA < tagB) == olderCopyHasTheSmallerID)

        // B's round: an empty pull, then a push that dies at the post_tag
        // boundary — the tag lands, the application stays stranded.
        _ = try await b.pull()
        try await pushSplitAtBoundary(b, table: "post_tag", transport: bFault)
        let stranded = try #require(try b.db.fetchString("SELECT id FROM post_tag WHERE post_id = ?", [noteB]))
        #expect(await server.currentRow(table: "post_tag", rowID: stranded) == nil,
                "the application is stranded on B")
        #expect(await server.currentRow(table: "tag", rowID: tagB) != nil, "B's tag landed")

        // A's round, then B's: B's pull meets A's whole push.
        _ = try await productionRound(a)
        _ = try await productionRound(b)

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump(), "converged devices are byte-identical")
        for client in [a, b] {
            let live = try liveTags(client, path: "ideas")
            #expect(live.count == 1, "\(client.name): one keeper")
            for (name, note) in [("A's note", noteA), ("B's note", noteB)] {
                let worn = try wornTag(client, note: note, path: "ideas")
                #expect(worn == live.first,
                        "\(client.name): \(name) wears the keeper — BOTH notes keep the tag")
            }
        }
    }

    /// One device deletes a tag and makes the same path again, wearing the
    /// recreation on a note, all before one push; the other device still holds
    /// the deleted tag live and wearing the note. Both devices must end with
    /// the recreation live and worn — in both id orders (the recreation the
    /// smaller id, or the larger). A's clock runs ahead of B's, so the
    /// recreation is always the newer row.
    @Test(arguments: [true, false])
    func aDeleteThenRecreateInOnePushLeavesTheRecreationLiveAndWornEverywhere(
        recreationHasTheSmallerID: Bool
    ) async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 5000)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, seed: 2)
        let note = try await mintNotes(a, b, server: server, titles: ["monday's note"])[0]
        // The deleted tag is B's (BB…) when the recreation must be the
        // smaller id, else A's own earlier mint (a smaller counter).
        let minter = recreationHasTheSmallerID ? b : a
        let old = try minter.with { ops, _ in
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence(a, b, server: server)

        let recreation = try a.with { ops, _ in
            try ops.deleteTag(old)
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        #expect((recreation < old) == recreationHasTheSmallerID)
        _ = try await productionRound(a)
        _ = try await productionRound(b)

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump(), "converged devices are byte-identical")
        for client in [a, b] {
            #expect(try liveTags(client, path: "monday") == [recreation],
                    "\(client.name): the recreation is the one live monday")
            #expect(try client.db.deletedAt("tag", old) != nil, "\(client.name): the deleted tag stays deleted")
            #expect(try wornTag(client, note: note, path: "monday") == recreation,
                    "\(client.name): the note wears the recreation")
        }
    }

    /// The delete meets a concurrent edit of the deleted tag (B colours it and
    /// pushes first), so the server REJECTS it; the recreation riding the same
    /// push must not reach `server_seq` ahead of the merged delete, or B meets
    /// the recreation beside its own live, coloured copy before the delete.
    @Test func aRejectedDeleteHoldsTheRecreationBehindIt() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server, clockOffset: 5000)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, seed: 2)
        let note = try await mintNotes(a, b, server: server, titles: ["monday's note"])[0]
        let old = try b.with { ops, _ in
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        try await productionQuiescence(a, b, server: server)

        try b.with { ops, _ in try ops.setTagColor(old, .token(.sea)) }
        let recreation = try a.with { ops, _ in
            try ops.deleteTag(old)
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        // Concurrent rounds: A's pull runs before B's push lands, so A's
        // delete meets B's colour at the server.
        try await runProduction([.pull(a), .pull(b), .push(b)])
        let pushed = try await a.push()
        #expect(pushed.rejected > 0, "the delete met the colour")
        let oldSeq = try #require(await server.currentSeq(table: "tag", rowID: old))
        let newSeq = try #require(await server.currentSeq(table: "tag", rowID: recreation))
        #expect(await server.currentRow(table: "tag", rowID: old)?.isTombstoned == true)
        // Today's drain sends the push's `tag` rows in id order and holds
        // nothing behind a rejected tag delete, so the recreation (the
        // smaller id here) reaches the server first. Under the smaller-id
        // keeper that still converges (below); a keeper that ranks the
        // deleted tag first needs the drain to hold.
        withKnownIssue("the drain does not hold a recreation behind a rejected tag delete") {
            #expect(oldSeq < newSeq, "the recreation reached the server only after the merged delete")
        }

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump(), "converged devices are byte-identical")
        for client in [a, b] {
            #expect(try liveTags(client, path: "monday") == [recreation], "\(client.name)")
            #expect(try wornTag(client, note: note, path: "monday") == recreation, "\(client.name)")
        }
    }
}
