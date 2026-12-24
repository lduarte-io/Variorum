import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-148 (A-1169-4, `notes/plans/vx-1169-execution-plan.md`) — A NOTE'S DELETED COMMENTS
// on `read_note`, end to end over a real socket. `with_deleted_comments: true` adds, on
// each block that has some, the fold her comments panel shows under the live ones: each
// deleted comment's id, words and deletion, newest first — never one she deleted forever,
// never another note's. The id is `restore_comment`'s.

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: .always)
}

private func call(
    _ connection: HarnessConnection, _ arguments: [String: Value], tool: String = "read_note"
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: tool, arguments: arguments)
}

private func blocks(_ answer: [String: Any]) -> [[String: Any]] { answer["blocks"] as? [[String: Any]] ?? [] }

/// Each block's deleted comments' ids, in the answer's order: nil where the key is absent.
private func folds(_ answer: [String: Any]) -> [String: [String]?] {
    Dictionary(uniqueKeysWithValues: blocks(answer).map { block in
        (block["block_id"] as? String ?? "",
         (block["deleted_comments"] as? [[String: Any]])?.compactMap { $0["comment_id"] as? String })
    })
}

@Suite("VX-148 — read_note carries a note's deleted comments when asked", .serialized)
struct MCPReadDeletedCommentsServerTests {
    /// A note in "drafts" of four blocks: `one` with a live comment, two deleted ones and
    /// one deleted FOREVER; `two` with a live comment only; `three` with none; `four` with
    /// one deleted. A second note in the book holds a deleted comment of its own.
    private struct World {
        var book = "", note = "", other = ""
        var one = "", two = "", three = "", four = ""
        var live = "", older = "", newer = "", forever = "", last = "", foreign = ""
    }

    private func build(_ h: ServerHarness) throws -> World {
        let ops = h.operations
        var w = World()
        w.book = try ops.createReading(name: "drafts", kind: .book).id
        w.note = try ops.createPost(title: "discussed").id
        w.other = try ops.createPost(title: "elsewhere").id
        for id in [w.note, w.other] { _ = try ops.addPostToReading(id, to: w.book) }
        func block(_ words: String, in note: String? = nil) throws -> String {
            try ops.newBlock(in: note ?? w.note, text: words, registeringUndo: false).block.id
        }
        func comment(_ words: String, on block: String, deleted: Bool = true) throws -> String {
            let id = try ops.addBlockComment(to: block, text: words).id
            if deleted { try ops.deleteBlockComment(id) }
            return id
        }
        (w.one, w.two, w.three, w.four) = (try block("One."), try block("Two."), try block("Three."), try block("Four."))
        w.live = try comment("kept", on: w.one, deleted: false)
        w.older = try comment("taken back first", on: w.one)
        w.newer = try comment("taken back second", on: w.one)
        w.forever = try comment("gone for good", on: w.one)
        _ = try ops.requestPurge([SyncPurgeTarget(table: "block_comment", rowID: w.forever)])
        _ = try comment("also kept", on: w.two, deleted: false)
        w.last = try comment("on the last block", on: w.four)
        w.foreign = try comment("another note's", on: try block("Elsewhere.", in: w.other))
        return w
    }

    /// The fold her panel shows, byte for byte: newest deletion first, each with its words
    /// and its stamp; the one deleted forever, the live one and another note's nowhere in
    /// it; a block with none says nothing. Asking implies the JSON form.
    @Test func eachBlockCarriesHerPanelsFold() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            let answer = try await call(connection, ["note_id": .string(w.note), "with_deleted_comments": true])
            try #require(answer.isError != true, "\(text(answer))")
            let stamps = try await h.database.read { db in
                try [w.newer, w.older].map {
                    try String.fetchOne(db, sql: "SELECT deleted_at FROM block_comment WHERE id = ?", arguments: [$0]) ?? ""
                }
            }
            #expect(text(answer).contains(#""deleted_comments":[{"comment_id":"\#(w.newer)","deleted_at":"\#(stamps[0])","#
                + #""text":"taken back second"},{"comment_id":"\#(w.older)","deleted_at":"\#(stamps[1])","#
                + #""text":"taken back first"}]"#), "\(text(answer))")
            let said = try json(answer)
            #expect(folds(said) == [w.one: [w.newer, w.older], w.two: nil, w.three: nil, w.four: [w.last]])
            let hers = try await h.database.read { db in
                try [w.one, w.two, w.three, w.four].map { try Queries.deletedBlockComments(db, blockID: $0).map(\.id) }
            }
            #expect(blocks(said).map { ($0["deleted_comments"] as? [[String: Any]] ?? []).compactMap { $0["comment_id"] as? String } }
                    == hers, "her panel's own read, block by block")
            #expect((blocks(said).first?["comments"] as? [[String: Any]])?.compactMap { $0["comment_id"] as? String } == [w.live])
            #expect(!text(answer).contains("gone for good") && !text(answer).contains("another note's"))
            await h.hangUp(connection)
        }
    }

    /// Asked for by name only: every other form is what it is with the deleted comments
    /// there or gone, and an asked-for note with none answers the bytes of `with_ids`.
    @Test func nothingIsSaidUnlessAsked() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            func read(_ asks: [String: Value]) async throws -> String {
                text(try await call(connection, asks.merging(["note_id": .string(w.note)]) { $1 }))
            }
            for asks in [[:], ["with_ids": true], ["ids_only": true], ["limit": 2], ["with_tray": true],
                         ["with_ids": true, "with_deleted_comments": false]] as [[String: Value]] {
                let said = try await read(asks)
                #expect(!said.contains("deleted_comments") && !said.contains("taken back"), "\(asks): \(said)")
            }
            let resting = try await read(["with_ids": true])
            let asked = try await read(["with_deleted_comments": true])
            #expect(asked != resting)
            _ = try h.operations.requestPurge([w.older, w.newer, w.last].map {
                SyncPurgeTarget(table: "block_comment", rowID: $0)
            })
            #expect(try await read(["with_deleted_comments": true]) == resting, "none left: no key on any block")
            #expect(try await read(["with_ids": true]) == resting)
            await h.hangUp(connection)
        }
    }

    /// The id is `restore_comment`'s: brought back with it, a comment leaves the fold for
    /// the live ones, and deleted again it is back at the top.
    @Test func restoreCommentTakesTheID() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            func said() async throws -> [String: Any] {
                try json(try await call(connection, ["note_id": .string(w.note), "with_deleted_comments": true]))
            }
            let id = try #require(folds(try await said())[w.one]??.last)
            #expect(id == w.older)
            let back = try await call(connection, ["comment_id": .string(id)], tool: "restore_comment")
            #expect(back.isError != true, "\(text(back))")
            let after = try await said()
            #expect(folds(after)[w.one] == [w.newer])
            #expect((blocks(after).first?["comments"] as? [[String: Any]])?.compactMap { $0["comment_id"] as? String }
                    == [w.live, w.older])
            #expect(try await call(connection, ["comment_id": .string(id)], tool: "delete_comment").isError != true)
            #expect(folds(try await said())[w.one] == [w.older, w.newer])
            await h.hangUp(connection)
        }
    }

    /// It rides every form that carries comments: with the digests in place of the takes'
    /// words, through a lens, and page by page, each page saying its own blocks' only.
    @Test func itRidesEveryFormThatCarriesComments() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let lens = try h.operations.createLens(post: w.note, name: "a view")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            let ask: [String: Value] = ["note_id": .string(w.note), "with_deleted_comments": true]
            let whole: [String: [String]?] = [w.one: [w.newer, w.older], w.two: nil, w.three: nil, w.four: [w.last]]
            for extra in [["ids_only": true], ["lens_id": .string(lens.id)], ["include_archived": true]] as [[String: Value]] {
                let answer = try await call(connection, ask.merging(extra) { $1 })
                #expect(folds(try json(answer)) == whole, "\(extra)")
                #expect(text(answer).contains("taken back second"), "a comment keeps its words under \(extra)")
            }
            var paged: [String: [String]?] = [:]
            var cursor: String?
            repeat {
                var asks = ask.merging(["limit": 1]) { $1 }
                if let cursor { asks["cursor"] = .string(cursor) }
                let page = try json(try await call(connection, asks))
                #expect(blocks(page).count == 1)
                paged.merge(folds(page)) { first, _ in first }
                cursor = page["next_cursor"] as? String
            } while cursor != nil && paged.count < 10
            #expect(paged == whole)
            await h.hangUp(connection)
        }
    }

    /// A save copies the live comments only, so a saved version has no deleted ones: its
    /// read refuses nothing and says none.
    @Test func aSavedVersionHasNone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let version = try h.operations.saveNoteVersion(w.note).post.id
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            let moment: [String: Value] = ["note_id": .string(w.note), "version_id": .string(version), "with_ids": true]
            let plain = try await call(connection, moment)
            let asked = try await call(connection, moment.merging(["with_deleted_comments": true]) { $1 })
            #expect(asked.isError != true && text(asked) == text(plain))
            #expect(text(plain).contains("kept") && !text(plain).contains("deleted_comments"))
            await h.hangUp(connection)
        }
    }

    /// The read's own decision: an unshared note and a Private one answer what an id naming
    /// nothing does, asked or not — with the deleted comments of neither.
    @Test func theReadsOwnDecisionAnswersTheAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let unshared = try h.operations.createPost(title: "not shared").id
            let block = try h.operations.newBlock(in: unshared, text: "Unshared.", registeringUndo: false).block.id
            let gone = try h.operations.addBlockComment(to: block, text: "unshared and deleted").id
            try h.operations.deleteBlockComment(gone)
            _ = try h.operations.setNotePrivate(w.other, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            let missing = try await call(connection, ["note_id": "no-such-note"])
            #expect(missing.isError == true)
            for id in [unshared, w.other, "no-such-note"] {
                let asked = try await call(connection, ["note_id": .string(id), "with_deleted_comments": true])
                #expect(asked.isError == true && text(asked) == text(missing), "\(id): \(text(asked))")
            }
            await h.hangUp(connection)
        }
    }

    /// The argument is declared, a boolean, and `read_note`'s alone; each description says
    /// where the id goes and where it comes from.
    @Test func theArgumentIsDeclaredAndTheTwoDescriptionsPointAtEachOther() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.book))
            let wrong = try await call(connection, ["note_id": .string(w.note), "with_deleted_comments": 1])
            #expect(wrong.isError == true && text(wrong) == "with_deleted_comments must be true or false.")
            let exported = try await call(
                connection, ["note_id": .string(w.note), "with_deleted_comments": true], tool: "export_note")
            #expect(exported.isError == true
                    && text(exported) == MCPArgumentSchema.words(tool: "export_note", undeclared: ["with_deleted_comments"]))
            let properties = try #require(MCPToolCatalog.readNote.inputSchema.objectValue?["properties"]?.objectValue)
            #expect(properties["with_deleted_comments"]?.objectValue?["type"] == "boolean")
            for needle in ["with_deleted_comments: true", "deleted_comments", "restore_comment"] {
                #expect(MCPToolCatalog.readNote.description.contains(needle), "read_note says \(needle)")
            }
            for needle in ["read_note", "with_deleted_comments: true"] {
                #expect(MCPToolCatalog.restoreComment.description.contains(needle), "restore_comment says \(needle)")
            }
            await h.hangUp(connection)
        }
    }
}
