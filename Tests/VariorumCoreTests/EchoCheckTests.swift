import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The echo check (`EchoCheckHook`): every row this device sent comes back in
/// its next download, clean and at the version it holds, and the two copies
/// digest the same. `SyncClient` wires the check on every device of every
/// suite and fails on a difference; these pins are the check's own.
@Suite("The echo check — a row sent comes back the row it was")
struct EchoCheckTests {
    /// Records what a device's downloads reported.
    private final class Recorder: Sendable {
        let saves = LockIsolated<[[EchoCheckHook.Echo]]>([])
        var hook: EchoCheckHook { EchoCheckHook { [saves] echoes in saves.withValue { $0.append(echoes) } } }
        var echoes: [EchoCheckHook.Echo] { saves.value.flatMap(\.self) }
    }

    @Test func anEngineNobodyWiredComparesNothing() {
        #expect(SyncEngine(transport: FakeSyncServer()).echoCheck == nil, "nil = inert, the default")
    }

    /// The everyday round on the wire-shaped road: what a device uploaded
    /// echoes in its next download, one report for the save, every table the
    /// upload carried, and nothing differs — the note's churn, a REAL here
    /// and an integer in the answer, among them.
    @Test func everyRowSentEchoesAsTheRowHeld() async throws {
        let device = try SyncClient(name: "A", prefix: "AA", transport: WireShapedTransport(FakeSyncServer()))
        let recorder = Recorder()
        device.echoCheck = recorder.hook
        try device.with { ops, _ in
            let post = try ops.createPost(title: "n", profile: .journal)
            _ = try ops.newBlock(in: post.id, text: "Words.", at: .end)
            _ = try ops.applyTag(try ops.createTag(name: "ideas").id, toPost: post.id)
        }
        let pushed = try await device.push()
        #expect(recorder.saves.value.isEmpty, "an upload compares nothing")

        _ = try await device.pull()
        #expect(recorder.saves.value.count == 1, "one report for the save")
        #expect(recorder.echoes.count == pushed.accepted, "every accepted row came back")
        #expect(Set(recorder.echoes.map(\.table)).isSuperset(
            of: ["container", "block", "variant", "container_block", "tag", "post_tag", "setting"]))
        #expect(recorder.echoes.allSatisfy { $0.differingColumns.isEmpty })

        _ = try await device.pull()
        #expect(recorder.saves.value.count == 1, "nothing arrived: nothing was saved, nothing compared")
    }

    /// Another device's rows are not echoes, and a row with a change waiting
    /// is not compared: it differs from its echo because she changed it.
    @Test func onlyACleanRowAtTheVersionHeldIsCompared() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let note = try a.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        _ = try await a.push()
        let recorder = Recorder()
        b.echoCheck = recorder.hook
        _ = try await b.pull()
        #expect(recorder.echoes.filter { $0.table == "container" }.isEmpty, "A's note is news on B")

        try a.with { ops, _ in try ops.renameContainer(note, title: "changed since") }
        let own = Recorder()
        a.echoCheck = own.hook
        _ = try await a.pull()
        #expect(!own.echoes.isEmpty, "A's other rows came back")
        #expect(own.echoes.allSatisfy { $0.table != "container" && $0.differingColumns.isEmpty })
    }

    /// The teeth: a clean row altered under the version it was accepted at is
    /// named by its table and its columns, and by nothing it says.
    @Test func aRowThatDiffersFromItsEchoIsNamedByTableAndColumns() async throws {
        let device = try SyncClient(name: "A", prefix: "AA", transport: WireShapedTransport(FakeSyncServer()))
        let recorder = Recorder()
        device.echoCheck = recorder.hook
        let note = try device.with { ops, _ in try ops.createPost(title: "n", profile: .generic).id }
        _ = try await device.push()
        try await device.db.write { db in
            try db.execute(sql: "INSERT INTO _sync_applying (applying) VALUES (1)")
            try db.execute(
                sql: "UPDATE container SET title = 'altered', churn_accumulator = 0.5 WHERE id = ?", arguments: [note])
            try db.execute(sql: "DELETE FROM _sync_applying")
        }
        _ = try await device.pull()
        #expect(recorder.echoes.filter { !$0.differingColumns.isEmpty }
            == [EchoCheckHook.Echo(table: "container", differingColumns: ["churn_accumulator", "title"])])
    }

    /// A parent's tombstone arriving ahead of a child's echo takes the local
    /// child with it in the same save, unqueued. The rows are compared before
    /// any of them lands, so that is no difference.
    @Test func aCascadeInTheSameSaveIsNoDifference() async throws {
        let server = FakeSyncServer()
        let a = try SyncClient(name: "A", prefix: "AA", transport: server)
        let b = try SyncClient(name: "B", prefix: "BB", transport: server, clockOffset: 1000, seed: 2)
        let (note, tag) = try a.with { ops, _ in
            (try ops.createPost(title: "n", profile: .generic).id, try ops.createTag(name: "ideas").id)
        }
        try await productionQuiescence([a, b], server: server)
        try a.with { ops, _ in try ops.deleteContainer(note) }
        _ = try await a.push()
        let wearing = try b.with { ops, _ in try ops.applyTag(tag, toPost: note).id }
        _ = try await b.push()
        #expect(try b.outboxCount() == 0 && b.db.deletedAt("container", note) == nil, "B has not heard of the delete")
        let parent = try #require(await server.currentSeq(table: "container", rowID: note))
        let child = try #require(await server.currentSeq(table: "post_tag", rowID: wearing))
        #expect(parent < child, "the tombstone arrives first")

        let compared = b.echoesCompared.value
        _ = try await b.pull()
        #expect(try b.db.deletedAt("post_tag", wearing) == a.db.deletedAt("container", note),
                "the cascade took the child in this save")
        #expect(b.echoesCompared.value > compared, "its echo was compared, and the harness's check saw no difference")
        try await productionQuiescence([a, b], server: server)
        try convergedByteIdentical([a, b])
    }
}
