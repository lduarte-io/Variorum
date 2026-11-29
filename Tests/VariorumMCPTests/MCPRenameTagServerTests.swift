import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1050 (the VX-1085 run, batch 6 — her Nov 24 ruling: "c1 - ticket this,
// should be allowed"; the shape put to her: the tag's act, Edit on the whole
// wing, the answer naming nothing hidden) — `rename_tag` end to end over the
// socket: the tag and its subtree renamed at EDIT on the wing, reaching every
// wearer (a Private note's tag too) while the answer names none; one
// client-named undo; the refusals (the rung with her ask, a wing beyond reach
// answering as a missing one, a path naming nothing, a name a tag holds, a name
// holding "/"). Features: no red-on-old owed (the tool did not exist).

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

@Suite("VX-1050 — rename_tag on the wire", .serialized)
struct MCPRenameTagServerTests {
    private func paths(_ h: ServerHarness, _ wing: String) throws -> [String] {
        try h.database.read {
            try String.fetchAll(
                $0, sql: "SELECT path FROM tag WHERE wing_id = ? AND deleted_at IS NULL ORDER BY path", arguments: [wing])
        }
    }

    private func worn(_ h: ServerHarness, _ postID: String) throws -> String? {
        try h.database.read { db in
            try String.fetchOne(db, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                """, arguments: [postID])
        }
    }

    /// The tag and its subtree renamed at edit on the wing — a PRIVATE note
    /// wearing it renamed too (the tag is one row), the answer naming no note;
    /// the receipt and ONE client-named undo; the same name again a no-op.
    @Test func theTagIsRenamedForEveryWearerAndTheAnswerNamesNone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let percy = try h.operations.createTag(name: "percy", wingID: studio.id)
            let child = try h.operations.createTag(parent: percy.id, name: "pt-en", wingID: studio.id)
            let hidden = try h.operations.createPost(title: "hidden", wingId: studio.id)
            _ = try h.operations.applyTag(child.id, toPost: hidden.id)
            _ = try h.operations.setNotePrivate(hidden.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let landed = try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("#percy"), "name": .string("pierce"),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            #expect(text(landed) == #"{"changed":true,"path":"pierce","tag":"percy","tag_id":"\#(percy.id)","wing_id":"\#(studio.id)"}"#)
            #expect(try paths(h, studio.id) == ["pierce", "pierce/pt-en"], "the subtree with it")
            #expect(try worn(h, hidden.id) == "pierce/pt-en", "the hidden wearer's tag renamed too")
            #expect(h.receipts.value.map(\.act) == [.tagRename])
            #expect(h.receipts.value.first?.targetTitle == "pierce" && h.receipts.value.first?.detail == "percy")
            #expect(h.undoStack.topLabel == "claude-code's tag rename")
            let depth = h.undoStack.depth
            let same = try json(try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("pierce"), "name": .string("pierce"),
            ]))
            #expect(same["changed"] as? Bool == false && h.undoStack.depth == depth && h.receipts.value.count == 1)
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try paths(h, studio.id) == ["percy", "percy/pt-en"])
            await h.hangUp(connection)
        }
    }

    /// The WING decides: write new on it is too low (her ask raised at edit on
    /// the wing); a book or note grant reaches no wing's vocabulary; a wing
    /// beyond reach answers exactly as one that doesn't exist.
    @Test func theWingAtEditDecidesAndAHiddenWingIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let attic = try h.operations.createWing(name: "Attic")
            _ = try h.operations.createTag(name: "idea", wingID: studio.id)
            _ = try h.operations.createTag(name: "idea", wingID: attic.id)
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .wing, studio.id))
            let low = try await call(writer, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("idea"), "name": .string("ideas"),
            ])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .wing && h.asks.value.last?.rung == .edit)
            let booked = try await h.connect(as: "booked")
            _ = try h.approve("booked", spec(.edit, .book, book.id))
            let onBook = try await call(booked, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("idea"), "name": .string("ideas"),
            ])
            #expect(onBook.isError == true)
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .wing, studio.id))
            let hidden = try await call(editor, "rename_tag", [
                "wing_id": .string(attic.id), "tag": .string("idea"), "name": .string("ideas"),
            ])
            let missing = try await call(editor, "rename_tag", [
                "wing_id": .string("00000000-0000-0000-0000-00000000FFFF"), "tag": .string("idea"),
                "name": .string("ideas"),
            ])
            #expect(hidden.isError == true && text(hidden) == text(missing), "a hidden wing reads as missing")
            #expect(try paths(h, studio.id) == ["idea"] && (try paths(h, attic.id)) == ["idea"])
            for connection in [writer, booked, editor] { await h.hangUp(connection) }
        }
    }

    /// VX-357 on this door: a new name holding U+0000 is stored without it and
    /// the answer counts it.
    @Test func aNamesNullIsRemovedAndCounted() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            _ = try h.operations.createTag(name: "a", wingID: studio.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let landed = try json(try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("a"), "name": .string("b\u{0}c"),
            ]))
            #expect(landed["path"] as? String == "bc" && landed[MCPNullCharacters.answerKey] as? Int == 1)
            #expect(try paths(h, studio.id) == ["bc"])
            await h.hangUp(connection)
        }
    }

    /// Its own refusals, in words: a path naming no tag in the wing, a name a
    /// tag there already holds, a name holding "/" (said at the parse).
    @Test func itsRefusalsAreSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            _ = try h.operations.createTag(name: "a", wingID: studio.id)
            _ = try h.operations.createTag(name: "b", wingID: studio.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let none = try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("zzz"), "name": .string("y"),
            ])
            #expect(none.isError == true && text(none) == MCPWriteTools.noTagWords("zzz"))
            let taken = try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("a"), "name": .string("b"),
            ])
            #expect(taken.isError == true && text(taken) == MCPWriteTools.takenTagWords("b"))
            let slash = try await call(connection, "rename_tag", [
                "wing_id": .string(studio.id), "tag": .string("a"), "name": .string("c/d"),
            ])
            #expect(slash.isError == true && text(slash) == MCPWriteTools.renameNameWords)
            #expect(try paths(h, studio.id) == ["a", "b"] && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }
}
