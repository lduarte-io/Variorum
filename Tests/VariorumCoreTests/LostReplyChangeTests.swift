import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// VX-1334 — a change made right after an upload whose reply was lost is
/// dropped at the next sync. The upload lands on the server (the row at
/// version 1); the device never hears so (its row stays at version 0, still
/// queued); the device then changes the row; its next pull meets its own
/// landed row above its local version and merges it by SyncSpec §6's
/// metadata rule — the server's row wins whole — so the change is dropped
/// with the queue entry and never uploads. The randomized tag-fold test sets
/// this one state aside from its colour check (`TagPathFoldSoakTests`, the
/// ORACLE's I5); these pins hold the road. Each red assertion is a known
/// issue naming VX-1334, so the day the rule is fixed this suite fails loud.
@Suite("VX-1334 — a change made right after an upload whose reply was lost")
struct LostReplyChangeTests {
    /// The tag-colour road by hand (the randomized test's seed 131): B mints
    /// `monday` and wears it on a note; B's push dies at the `post_tag`
    /// boundary after the tag's row landed; B colours the tag; B's next pull.
    @Test func aColourLaidOnATagWhoseUploadReplyWasLostSurvivesTheNextSync() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let bTransport = FaultInjectingTransport(server: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: bTransport, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        try await productionQuiescence([a, b], server: server)
        let tag = try b.with { ops, _ in
            let tag = try ops.createTag(name: "monday")
            _ = try ops.applyTag(tag.id, toPost: note)
            return tag.id
        }
        await bTransport.armFailNextPush(afterRows: try outboxRowsAhead(of: "post_tag", in: b))
        await #expect(throws: InjectedNetworkFault.self) { try await b.push() }
        #expect(await server.currentRow(table: "tag", rowID: tag)?.syncVersion == 1, "the tag's row landed")
        #expect(try b.db.fetchInt("SELECT sync_version FROM tag WHERE id = ?", [tag]) == 0,
                "B never heard that it landed")
        try b.with { ops, _ in try ops.setTagColor(tag, .token(.clay)) }

        _ = try await b.pull()
        let (colour, queued) = (try tagColour(b, tag), try b.outboxContains("tag", tag))
        withKnownIssue("VX-1334: B's pull merges its own landed row server-wins and drops the colour") {
            #expect(colour == "clay", "her colour survives B's next pull")
            #expect(queued, "and is still waiting to upload")
        }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            #expect(try liveWearings(client, note: note) == [tag], "\(client.name)")
            let colour = try tagColour(client, tag)
            withKnownIssue("VX-1334: the colour never uploaded") {
                #expect(colour == "clay", "\(client.name): her colour")
            }
        }
    }

    /// The CONFIRM pin: the same road for one detail of another table, a
    /// note's title. B makes a note; the whole upload lands but its reply is
    /// lost; B retitles the note before its next sync. Red: the road is every
    /// row's, not the tag colour's alone.
    @Test func aTitleSetOnANoteWhoseUploadReplyWasLostSurvivesTheNextSync() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let bTransport = FaultInjectingTransport(server: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: bTransport, clockOffset: 1000, seed: 2)
        try await productionQuiescence([a, b], server: server)
        let note = try b.with { ops, _ in try ops.createPost(title: "draft", profile: .generic).id }
        await bTransport.armDropAckOnNextPush()
        await #expect(throws: InjectedNetworkFault.self) { try await b.push() }
        #expect(await server.currentRow(table: "container", rowID: note)?.syncVersion == 1, "the note's row landed")
        #expect(try b.db.fetchInt("SELECT sync_version FROM container WHERE id = ?", [note]) == 0,
                "B never heard that it landed")
        try b.with { ops, _ in try ops.renameContainer(note, title: "final") }

        _ = try await b.pull()
        let (title, queued) = (
            try b.db.fetchString("SELECT title FROM container WHERE id = ?", [note]),
            try b.outboxContains("container", note))
        withKnownIssue("VX-1334: B's pull merges its own landed row server-wins and drops the title") {
            #expect(title == "final", "her title survives B's next pull")
            #expect(queued, "and is still waiting to upload")
        }
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
        for client in [a, b] {
            let title = try client.db.fetchString("SELECT title FROM container WHERE id = ?", [note])
            withKnownIssue("VX-1334: the title never uploaded") {
                #expect(title == "final", "\(client.name): her title")
            }
        }
    }
}
