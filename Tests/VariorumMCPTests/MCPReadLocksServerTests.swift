import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1065 (`notes/plans/vx-1169-execution-plan.md`) — WHAT IS LOCKED AND
// WHAT IS SEALED, on `read_note`, end to end over a real socket. In its JSON forms a
// take, the tray's too, says `locked: true` while its guard is on, and the note
// `sealed: true` while it is sealed, by her own seal or a sealed book's; neither key
// appears otherwise. A saved version is born sealed by construction, so its read
// carries neither, and the text form is byte-unchanged.

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: .always)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

/// Every take object of an answer, and what it says of its lock: nil where the key is
/// absent.
private func locks(_ answer: [String: Any]) -> [String: Bool?] {
    let takes = (answer["blocks"] as? [[String: Any]] ?? []).flatMap { $0["takes"] as? [[String: Any]] ?? [] }
    return Dictionary(uniqueKeysWithValues: takes.map {
        ($0["take_id"] as? String ?? "", $0["locked"].map { $0 as? Bool ?? false })
    })
}

@Suite("VX-1065 — read_note says what is locked and what is sealed", .serialized)
struct MCPReadLocksServerTests {
    /// A note in Home's book "drafts": block one with its take `first` and a branch
    /// `other`, plus an ARCHIVED branch `shelved`; block two with its take `second`.
    private struct World {
        var book = "", note = "", first = "", other = "", shelved = "", second = ""
    }

    private func build(_ h: ServerHarness) throws -> World {
        let ops = h.operations
        var w = World()
        w.book = try ops.createReading(name: "drafts", kind: .book).id
        let note = try ops.createPost(title: "guarded")
        w.note = note.id
        _ = try ops.addPostToReading(note.id, to: w.book)
        let one = try ops.newBlock(in: note.id, text: "First words.", registeringUndo: false)
        w.first = one.variant.id
        w.other = try ops.branchVariant(one.block.id, from: one.variant.id).id
        try ops.autosave(w.other, text: "Other words.", charDelta: 12)
        w.shelved = try ops.branchVariant(one.block.id, from: one.variant.id).id
        w.second = try ops.newBlock(in: note.id, text: "Second words.", registeringUndo: false).variant.id
        return w
    }

    /// The two JSON shapes a take's words can ride in, whole and page by page, and
    /// through the commit ask: a locked take says so in every one — an archived one too —
    /// and a take that is not locked says nothing.
    @Test func aLockedTakeSaysSoInEveryJSONForm() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            try h.operations.lockVariant(w.other)
            try h.operations.lockVariant(w.shelved)
            try h.operations.archiveVariant(w.shelved)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            func read(_ asks: [String: Value]) async throws -> [String: Any] {
                try json(try await call(connection, "read_note", asks.merging(["note_id": .string(w.note)]) { $1 }))
            }
            let resting: [String: Bool?] = [w.first: nil, w.other: true, w.second: nil]
            for ask in ["with_ids", "ids_only", "with_commits"] {
                #expect(locks(try await read([ask: true])) == resting, "\(ask)")
            }
            let archived = try await read(["include_archived": true])
            #expect(locks(archived) == [w.first: nil, w.other: true, w.shelved: true, w.second: nil])
            for asks in [["limit": 1], ["limit": 1, "ids_only": true]] as [[String: Value]] {
                let page = try await read(asks)
                let next = try #require(page["next_cursor"] as? String)
                let last = try await read(asks.merging(["cursor": .string(next)]) { $1 })
                #expect(locks(page).merging(locks(last)) { first, _ in first } == resting, "page by page")
            }
            await h.hangUp(connection)
        }
    }

    /// The key is the guard `lock_take` and `unlock_take` set: the next read says it, and
    /// says nothing once it is off.
    @Test func theKeyFollowsTheWiresOwnLock() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            func said() async throws -> Bool? {
                try #require(locks(try json(try await call(connection, "read_note", [
                    "note_id": .string(w.note), "with_ids": true,
                ])))[w.first])
            }
            #expect(try await said() == nil)
            #expect(try await call(connection, "lock_take", ["take_id": .string(w.first)]).isError != true)
            #expect(try await said() == true)
            #expect(try await call(connection, "unlock_take", ["take_id": .string(w.first)]).isError != true)
            #expect(try await said() == nil)
            await h.hangUp(connection)
        }
    }

    /// The tray's takes are take objects too. A locked take refuses to be deleted, but the
    /// undo of a client's `add_take` takes its take back whatever she did to it since: one
    /// she had locked lands in the tray locked, says so there, and is still locked once put
    /// back. A take deleted in the ordinary way says nothing.
    @Test func aLockedTakeInTheTraySaysSoToo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            let block = try #require(try await h.database.read {
                try String.fetchOne($0, sql: "SELECT block_id FROM variant WHERE id = ?", arguments: [w.first])
            })
            let added = try json(try await call(connection, "add_take", ["block_id": .string(block), "text": "A suggestion."]))
            let suggested = try #require(added["take_id"] as? String)
            try h.operations.lockVariant(suggested)
            #expect(try h.undoStack.undo(with: h.writeOperations) != nil, "her undo of the client's take")
            try h.operations.deleteVariant(w.other)

            let read = try json(try await call(connection, "read_note", ["note_id": .string(w.note), "with_tray": true]))
            let takes = try #require((read["tray"] as? [String: Any])?["takes"] as? [[String: Any]])
            #expect(Set(takes.compactMap { $0["take_id"] as? String }) == [suggested, w.other])
            #expect(takes.first { $0["take_id"] as? String == suggested }?["locked"] as? Bool == true, "\(takes)")
            #expect(takes.first { $0["take_id"] as? String == w.other }?["locked"] == nil, "\(takes)")

            #expect(try await call(connection, "put_back", ["take_id": .string(suggested)]).isError != true)
            let back = locks(try json(try await call(connection, "read_note", ["note_id": .string(w.note), "with_ids": true])))
            #expect(back[suggested] == true, "back in the fan, still locked")
            await h.hangUp(connection)
        }
    }

    /// `sealed: true` while the note is sealed — by her own seal, or by the seal of a
    /// book that holds it — on every JSON form and every page, and gone with the seal.
    @Test func aSealedNoteSaysSoWhoeverSealedIt() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            func sealed(_ asks: [String: Value]) async throws -> Bool? {
                try json(try await call(
                    connection, "read_note", asks.merging(["note_id": .string(w.note)]) { $1 }))["sealed"] as? Bool
            }
            func expectSealed(_ expected: Bool?, _ why: Comment) async throws {
                for ask in ["with_ids", "ids_only"] { #expect(try await sealed([ask: true]) == expected, why) }
                let first = try json(try await call(connection, "read_note", ["note_id": .string(w.note), "limit": 1]))
                #expect(first["sealed"] as? Bool == expected, why)
                let next = try #require(first["next_cursor"] as? String)
                #expect(try await sealed(["cursor": .string(next)]) == expected, "a later page too")
            }
            try await expectSealed(nil, "an open note says nothing")
            try h.operations.lockPost(w.note)
            try await expectSealed(true, "her own seal")
            try h.operations.unlockPost(w.note)
            try await expectSealed(nil, "unsealed again")
            _ = try h.operations.sealReading(w.book)
            try await expectSealed(true, "the sealed book's seal")
            try h.operations.unsealReading(w.book)
            try await expectSealed(nil, "the book unsealed")
            await h.hangUp(connection)
        }
    }

    /// A saved version is born sealed (its container is locked by the save itself), so a
    /// version's read says neither key, though the live note says both.
    @Test func aSavedVersionsReadCarriesNeither() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            try h.operations.lockVariant(w.first)
            let version = try h.operations.saveNoteVersion(w.note).post.id
            try h.operations.lockPost(w.note)
            #expect(try await h.database.read {
                try Bool.fetchOne($0, sql: "SELECT locked FROM container WHERE id = ?", arguments: [version])
            } == true, "the version's own container is sealed")
            // A locked copy, which no operation makes: the key is the live read's alone.
            try await h.database.write { db in
                try db.execute(
                    sql: """
                        UPDATE variant SET locked = 1 WHERE block_id IN
                          (SELECT block_id FROM container_block WHERE container_id = ?)
                        """,
                    arguments: [version])
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            for ask in ["with_ids", "ids_only"] {
                let live = text(try await call(connection, "read_note", ["note_id": .string(w.note), ask: true]))
                #expect(live.contains(#""sealed":true"#) && live.contains(#""locked":true"#), "\(live)")
                let moment = text(try await call(connection, "read_note", [
                    "note_id": .string(w.note), "version_id": .string(version), ask: true,
                ]))
                #expect(!moment.contains("sealed") && !moment.contains("locked"), "\(moment)")
            }
            await h.hangUp(connection)
        }
    }

    /// Locking and sealing add their one key each and move no other byte of the JSON; the
    /// text form does not move at all.
    @Test func eachKeyIsTheOnlyByteThatMoves() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            func read(_ asks: [String: Value]) async throws -> String {
                text(try await call(connection, "read_note", asks.merging(["note_id": .string(w.note)]) { $1 }))
            }
            let resting = try await read(["with_ids": true])
            let words = try await read([:])
            #expect(!resting.contains("locked") && !resting.contains("sealed"), "\(resting)")
            try h.operations.lockVariant(w.other)
            try h.operations.lockPost(w.note)
            let guarded = try await read(["with_ids": true])
            #expect(guarded.components(separatedBy: #""locked":true"#).count == 2, "one take is locked")
            #expect(guarded.components(separatedBy: #""sealed":true"#).count == 2, "the note is sealed")
            #expect(guarded.replacingOccurrences(of: #""locked":true,"#, with: "")
                .replacingOccurrences(of: #""sealed":true,"#, with: "") == resting, "\(guarded)")
            #expect(try await read([:]) == words, "the text form never says either")
            await h.hangUp(connection)
        }
    }

    /// The description says both keys, and that each is absent otherwise.
    @Test func theDescriptionSaysBothKeys() {
        let words = MCPToolCatalog.readNote.description
        for needle in ["locked: true", "lock_take", "sealed: true"] {
            #expect(words.contains(needle), "the description says \(needle)")
        }
    }
}
