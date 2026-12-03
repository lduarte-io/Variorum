import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// `set_hide_owned` on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md` A-1168-4 and A-1168-12; R-1168-1):
// a gathering's Show or Hide Owned Notes, decided on the gathering's whole
// WING at edit, never its own grant. The landed answer, its receipt and ONE
// client-named undo; `changed: false`; the `hide_owned` read on `list_books`;
// the arms — the gathering's own grant at edit hears why with her ask on the
// wing and its reach unchanged, a client that cannot read the gathering hears
// the one shape with no ask, a readable book hears that the setting is a
// gathering's; the wing's once grant spent by the landed act alone; a flip
// under the wing changes no decision of that client's; and R-VX184-2 on the
// act — every arm leaves every reading's `owned`, `sealed_at` and
// `ai_private_at` as they were.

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

private func object(_ result: (content: [Tool.Content], isError: Bool?)) throws -> [String: Any] {
    try #require(try JSONSerialization.jsonObject(with: Data(text(result).utf8)) as? [String: Any])
}

private let missingID = "00000000-0000-4000-8000-00000000dead"

/// A world for the reach pins: in Home, the gathering Board collecting #board
/// and hiding owned notes; `owned` (#board, held by the owned book Kept),
/// `plain` (#board), `secret` (#board, Private), `loose` (untagged); in the
/// wing Attic, `away` (#board of its own wing).
private struct World {
    var board = "", kept = "", owned = "", plain = "", secret = "", loose = "", attic = "", away = ""
    var notes: [String] { [owned, plain, secret, loose, away] }
}

@Suite("VX-1168 — set_hide_owned: a gathering's hide-owned setting, at edit on its whole wing", .serialized)
struct MCPHideOwnedServerTests {
    private func build(_ h: ServerHarness) throws -> World {
        var w = World()
        let ops = h.operations
        let tag = try ops.createTag(name: "board")
        w.board = try ops.createReading(name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id))).id
        try ops.setReadingHideOwned(w.board, true)
        let kept = try ops.createReading(name: "Kept", kind: .book)
        _ = try ops.setReadingOwned(kept.id, owned: true)
        w.kept = kept.id
        for name in ["owned", "plain", "secret", "loose"] {
            let note = try ops.createPost(title: name)
            _ = try ops.newBlock(in: note.id, text: "\(name) words.", registeringUndo: false)
            if name != "loose" { _ = try ops.applyTag(tag.id, toPost: note.id) }
            switch name {
            case "owned": w.owned = note.id
            case "plain": w.plain = note.id
            case "secret": w.secret = note.id
            default: w.loose = note.id
            }
        }
        _ = try ops.addPostToReading(w.owned, to: kept.id)
        _ = try ops.setNotePrivate(w.secret, true)
        let attic = try ops.createWing(name: "Attic")
        w.attic = attic.id
        let atticTag = try ops.createTag(name: "board", wingID: attic.id)
        let away = try ops.createPost(title: "away", wingId: attic.id)
        _ = try ops.applyTag(atticTag.id, toPost: away.id)
        w.away = away.id
        return w
    }

    /// The client's decision over a note at a rung — the real rule, on the
    /// store's current facts (what every serving road consults).
    private func decision(
        _ h: ServerHarness, _ client: String, _ noteID: String, _ rung: MCPGrantRule.Rung
    ) throws -> MCPGrantRule.Decision {
        try h.database.read { db in
            MCPGrantAuthority.decide(
                try MCPGrantAuthority.standing(db, clientName: client),
                note: try Queries.mcpNoteFacts(db, noteID: noteID), rung: rung, consumes: false)
        }
    }

    /// Every decision a client has over every note of the world, at every rung.
    private func decisions(_ h: ServerHarness, _ client: String, _ w: World) throws -> [String] {
        try w.notes.flatMap { note in
            try MCPGrantRule.Rung.allCases.map { rung in "\(note) \(rung): \(try decision(h, client, note, rung))" }
        }
    }

    private func hideOwned(_ h: ServerHarness, _ id: String) throws -> Bool? {
        try h.database.read { try Reading.fetchOne($0, key: id)?.hideOwned }
    }

    private func row(_ h: ServerHarness, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM reading WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    /// The Attic's #board (a sync read — the async overload would win inside
    /// the test bodies).
    private func atticTagID(_ h: ServerHarness, _ w: World) throws -> String? {
        try h.database.read { try String.fetchOne($0, sql: "SELECT id FROM tag WHERE wing_id = ?", arguments: [w.attic]) }
    }

    private func activityCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_activity") ?? 0 }
    }

    private func answer(_ id: String, _ hide: Bool?, changed: Bool) -> String {
        #"{"book_id":"\#(id)","changed":\#(changed),"hide_owned":\#(hide.map { "\($0)" } ?? "null")}"#
    }

    // MARK: - Landed, at edit on the wing

    @Test func itLandsAtEditOnTheWingWithItsAnswerReceiptOneUndoAndItsRead() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "board")
            let board = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let restingList = text(try await call(connection, "list_books", [:]))
            #expect(!restingList.contains("hide_owned"), "absent while it follows the default (G-12)")

            let hidden = try await call(connection, "set_hide_owned", ["book_id": .string(board.id), "hide_owned": .bool(true)])
            #expect(hidden.isError != true && text(hidden) == answer(board.id, true, changed: true))
            #expect(h.receipts.value.map(\.act) == [.hideOwned])
            #expect(h.receipts.value.first?.targetTitle == "Board"
                    && h.receipts.value.first?.detail == MCPBookSettingDetail.hidesOwned)
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's owned-notes setting")
            let books = try object(try await call(connection, "list_books", [:]))["books"] as? [[String: Any]]
            #expect(books?.first { $0["id"] as? String == board.id }?["hide_owned"] as? Bool == true)

            let shown = try await call(connection, "set_hide_owned", ["book_id": .string(board.id), "hide_owned": .bool(false)])
            #expect(text(shown) == answer(board.id, false, changed: true))
            #expect(h.receipts.value.last?.detail == MCPBookSettingDetail.showsOwned)
            let same = try await call(connection, "set_hide_owned", ["book_id": .string(board.id), "hide_owned": .bool(false)])
            #expect(text(same) == answer(board.id, false, changed: false))
            #expect(h.undoStack.depth == 2 && h.receipts.value.count == 2, "nothing for the no-op")
            let followed = try await call(connection, "set_hide_owned", ["book_id": .string(board.id), "hide_owned": .null])
            #expect(text(followed) == answer(board.id, nil, changed: true))
            #expect(h.receipts.value.last?.detail == nil, "no detail: as the app does")
            #expect(text(try await call(connection, "list_books", [:])) == restingList,
                    "back to the default, list_books reads byte for byte as before")

            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try hideOwned(h, board.id) == false)
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try hideOwned(h, board.id) == nil)
            await h.hangUp(connection)
        }
    }

    // MARK: - The gathering's own grant: R-1168-1

    /// Under the gathering's own grant at edit the call writes nothing, the
    /// client hears why with her ask raised at edit on the WING, and its reach
    /// is unchanged: a note an owned book holds, hidden by the gathering, is
    /// beyond it before and after — by the real decision and by `read_note`.
    @Test func underTheGatheringsOwnGrantAtEditItWritesNothingAndTheClientsReachIsUnchanged() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .gathering, w.board))
            #expect(try !decision(h, "claude-code", w.owned, .read).isAllowed, "hidden by the gathering")
            #expect(try decision(h, "claude-code", w.plain, .edit).isAllowed, "the grant reaches what it shows")
            let reach = try decisions(h, "claude-code", w)
            let stored = try row(h, w.board)
            let hiddenRead = text(try await call(connection, "read_note", ["note_id": .string(w.owned)]))
            #expect(hiddenRead == MCPRefusalCopy.words(.notShared, .note))

            for value in [Value.bool(false), .null, .bool(true)] {
                h.asks.setValue([])
                let refused = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": value])
                #expect(refused.isError == true)
                #expect(text(refused) == MCPWriteTools.hideOwnedNeedsTheWingWords("Board") + " "
                        + MCPRefusalCopy.askedSentence)
                #expect(h.asks.value.map(\.scopeKind) == [.wing] && h.asks.value.map(\.rung) == [.edit])
                #expect(h.asks.value.first?.scopeID == "", "her ask names the gathering's wing")
                #expect(try row(h, w.board) == stored, "nothing written")
                #expect(try decisions(h, "claude-code", w) == reach, "every decision as before")
                #expect(text(try await call(connection, "read_note", ["note_id": .string(w.owned)])) == hiddenRead)
            }
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    /// A client that READS the gathering through its wing below edit, or
    /// through the open book, hears the same sentence and her ask on the wing.
    @Test func aReadableGatheringWhoseWingTheClientDoesNotHoldAtEditHearsTheSameSentence() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            var grant = try #require(try h.approve("claude-code", spec(.read, .wing, "")))
            let client = try h.client("claude-code").id
            for rung in [MCPGrantRule.Rung.read, .suggest, .writeNew] {
                if rung != .read {
                    try h.operations.revokeMCPGrant(grant)
                    grant = try h.operations.grantMCPAccess(client, spec(rung, .wing, ""))
                }
                h.asks.setValue([])
                let refused = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": .bool(false)])
                #expect(text(refused) == MCPWriteTools.hideOwnedNeedsTheWingWords("Board") + " "
                        + MCPRefusalCopy.askedSentence, "\(rung)")
                #expect(h.asks.value.map(\.scopeKind) == [.wing] && h.asks.value.map(\.rung) == [.edit])
            }
            try h.operations.revokeMCPGrant(grant)
            try h.operations.setMCPSwitch(.openBook, on: true)
            let throughTheOpenBook = try await call(
                connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": .bool(false)])
            #expect(text(throughTheOpenBook).hasPrefix(MCPWriteTools.hideOwnedNeedsTheWingWords("Board")))
            #expect(try hideOwned(h, w.board) == true)
            await h.hangUp(connection)
        }
    }

    // MARK: - Beyond reach, and a book

    @Test func aGatheringTheClientCannotReadAndAMissingIdAnswerTheOneShapeWithNoAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let atticTag = try #require(try atticTagID(h, w))
            let atticBoard = try h.operations.createReading(
                name: "Attic board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(atticTag)), wingId: w.attic)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            h.asks.setValue([])
            let missing = try await call(connection, "set_hide_owned", ["book_id": .string(missingID), "hide_owned": .bool(false)])
            #expect(missing.isError == true && text(missing) == MCPRefusalCopy.words(.notShared, .book))
            let hidden = try await call(
                connection, "set_hide_owned", ["book_id": .string(atticBoard.id), "hide_owned": .bool(false)])
            #expect(text(hidden) == text(missing), "a gathering beyond reach reads as a missing id")
            #expect(h.asks.value.isEmpty, "no ask: a missing id has no wing to ask on")
            #expect(try hideOwned(h, atticBoard.id) == nil)
            await h.hangUp(connection)
        }
    }

    @Test func aReadableBookHearsThatHideOwnedIsAGatheringsAndAnUnreadableOneTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            h.asks.setValue([])
            let onBook = try await call(connection, "set_hide_owned", ["book_id": .string(w.kept), "hide_owned": .bool(true)])
            #expect(onBook.isError == true && text(onBook) == MCPWriteTools.hideOwnedOnABookWords("Kept"))
            let onPrivate = try await call(connection, "set_hide_owned", ["book_id": .string(locket.id), "hide_owned": .bool(true)])
            #expect(text(onPrivate) == MCPRefusalCopy.words(.notShared, .book))
            #expect(h.asks.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func theCallDoorRefusesAMissingOrWrongValueBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let before = try activityCount(h)
            let cases: [([String: Value], String)] = [
                (["book_id": .string(w.board)], MCPWriteTools.hideOwnedRequiredWords),
                (["book_id": .string(w.board), "hide_owned": .string("yes")], "hide_owned must be true, false or null."),
                (["book_id": .string(w.board), "hide_owned": .int(1)], "hide_owned must be true, false or null."),
                (["hide_owned": .bool(true)], "book_id is required."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "set_hide_owned", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            #expect(try activityCount(h) == before && hideOwned(h, w.board) == true)
            await h.hangUp(connection)
        }
    }

    // MARK: - The guard spends the wing's once grant

    @Test func aOnceWingGrantIsSpentByTheLandedActAloneInsideItsTransaction() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            let low = try #require(try h.approve("claude-code", spec(.writeNew, .wing, "", .once)))
            _ = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": .bool(false)])
            let consumed = { (id: String) in
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [id]) }
            }
            #expect(try consumed(low) == nil, "a refusal spends nothing")
            try h.operations.revokeMCPGrant(low)
            let once = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .wing, "", .once))
            let landed = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": .bool(false)])
            #expect(text(landed) == answer(w.board, false, changed: true))
            #expect(try consumed(once) != nil, "the landed act spent it")
            let after = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": .bool(true)])
            #expect(text(after) == MCPRefusalCopy.words(.notShared, .book),
                    "once means once: with the grant spent, the gathering is beyond reach")
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach under the wing

    /// Under the wing at edit, a flip changes no decision of that client's for
    /// any note: the wing already reaches every unfenced note in it. (Another
    /// client's GATHERING grant moves with the flip — the recorded consequence
    /// P-1168-1 — as it moves when anyone tags a note into the gathering.)
    @Test func underTheWingAtEditAFlipChangesNoDecisionOfThatClientsForAnyNote() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let other = try await h.connect(as: "another-client")
            _ = try h.approve("another-client", spec(.read, .gathering, w.board))
            let reach = try decisions(h, "claude-code", w)
            #expect(try decision(h, "claude-code", w.owned, .edit).isAllowed, "the wing reaches it already")
            #expect(try !decision(h, "another-client", w.owned, .read).isAllowed)
            for (value, othersReach) in [(Value.bool(false), true), (.null, true), (.bool(true), false)] {
                let landed = try await call(connection, "set_hide_owned", ["book_id": .string(w.board), "hide_owned": value])
                #expect(landed.isError != true)
                #expect(try decisions(h, "claude-code", w) == reach, "\(value): no decision of this client's moves")
                #expect(try decision(h, "another-client", w.owned, .read).isAllowed == othersReach,
                        "\(value): a gathering grant follows what the gathering shows")
            }
            await h.hangUp(other)
            await h.hangUp(connection)
        }
    }

    // MARK: - R-VX184-2 on the act (A-1168-12)

    /// Every arm of `set_hide_owned` — landed in each state, the same value,
    /// refused under the gathering's own grant, beyond reach, on a book, on a
    /// missing id, at the call door — leaves every reading's `owned`,
    /// `sealed_at` and `ai_private_at`, and every note's Private mark, exactly
    /// as they were.
    @Test func everyArmLeavesOwnedSealedAndPrivateAsTheyWere() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let sealed = try h.operations.createReading(name: "Kept sealed", kind: .book)
            _ = try h.operations.sealReading(sealed.id)
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            let atticTag = try #require(try atticTagID(h, w))
            let atticBoard = try h.operations.createReading(
                name: "Attic board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(atticTag)), wingId: w.attic)
            let marks = {
                try h.database.read { db in
                    (try Row.fetchAll(db, sql: "SELECT id, owned, sealed_at, ai_private_at FROM reading ORDER BY id"),
                     try Row.fetchAll(db, sql: "SELECT id, ai_private_at FROM container ORDER BY id"))
                }
            }
            let wing = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let narrow = try await h.connect(as: "gathering-client")
            _ = try h.approve("gathering-client", spec(.edit, .gathering, w.board))
            let before = try marks()
            let arms: [(HarnessConnection, [String: Value], Bool)] = [
                (wing, ["book_id": .string(w.board), "hide_owned": .bool(false)], true),
                (wing, ["book_id": .string(w.board), "hide_owned": .bool(false)], true),
                (wing, ["book_id": .string(w.board), "hide_owned": .null], true),
                (wing, ["book_id": .string(w.board), "hide_owned": .bool(true)], true),
                (narrow, ["book_id": .string(w.board), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(atticBoard.id), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(w.kept), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(sealed.id), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(locket.id), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(missingID), "hide_owned": .bool(false)], false),
                (wing, ["book_id": .string(w.board), "hide_owned": .string("off")], false),
            ]
            for (connection, arguments, lands) in arms {
                let result = try await call(connection, "set_hide_owned", arguments)
                #expect((result.isError != true) == lands, "\(arguments): \(text(result))")
                let after = try marks()
                #expect(after.0 == before.0 && after.1 == before.1, "\(arguments): no ownership, seal or Private mark moved")
            }
            while h.undoStack.depth > 0 { _ = try h.undoStack.undo(with: h.writeOperations) }
            let undone = try marks()
            #expect(undone.0 == before.0 && undone.1 == before.1, "nor did any undo")
            await h.hangUp(narrow)
            await h.hangUp(wing)
        }
    }
}
