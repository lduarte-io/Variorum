import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// TAKES MADE BLOCKS END TO END over the socket (`notes/plans/vx-1166-execution-plan.md`
// §3b, `take_to_block`): with a take — her Move Take into a Block Below — and
// with a block — her Turn All Takes into Blocks. Each answer's JSON, the call
// door's form refusals and the operations' own through the one chain, hidden
// equal to missing byte for byte, the edit rung with her ask, ONE client-named
// undo, and a once grant spent by the landed act inside its own transaction and
// never by a refused one. Features: no red-on-old owed (the tool did not exist).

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

@Suite("VX-1049 — take_to_block on the wire", .serialized)
struct MCPTakeToBlockServerTests {
    private func blocks(_ h: ServerHarness, _ noteID: String) async throws -> [String] {
        try await h.database.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    private func status(_ h: ServerHarness, take id: String) async throws -> String? {
        try await h.database.read { db in
            try String.fetchOne(db, sql: "SELECT status FROM variant WHERE id = ?", arguments: [id])
        }
    }

    private func page(_ h: ServerHarness, _ noteID: String) async throws -> [String?] {
        try await h.database.read { try Queries.renderPost($0, containerID: noteID).map(\.text) }
    }

    /// A note with one three-take block: "One." (shown), "Two.", "Three.".
    private func fan(_ h: ServerHarness) throws -> (note: Container, block: String, takes: [String]) {
        let note = try h.operations.createPost(title: "ch 1")
        let seeded = try h.operations.newBlock(in: note.id, text: "One.", registeringUndo: false)
        let two = try h.operations.branchVariant(seeded.block.id, from: seeded.variant.id)
        try h.operations.autosave(two.id, text: "Two.", charDelta: 0)
        let three = try h.operations.newBlankVariant(seeded.block.id)
        try h.operations.autosave(three.id, text: "Three.", charDelta: 0)
        return (note, seeded.block.id, [seeded.variant.id, two.id, three.id])
    }

    // MARK: - take_id

    /// A take the block does not show becomes the block right below; the
    /// answer names the ids and the take the block shows (unchanged); one
    /// receipt opening the new block; ONE undo named for the client.
    @Test func aTakeBecomesTheBlockBelowAndAnswersItsIds() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let landed = try await call(connection, "take_to_block", ["take_id": .string(world.takes[1])])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(Set(answer.keys)
                    == ["note_id", "block_id", "new_block_id", "new_take_id", "archived_take_id", "shown_take_id"])
            let newBlock = try #require(answer["new_block_id"] as? String)
            let newTake = try #require(answer["new_take_id"] as? String)
            #expect(answer["note_id"] as? String == world.note.id && answer["block_id"] as? String == world.block)
            #expect(answer["archived_take_id"] as? String == world.takes[1])
            #expect(answer["shown_take_id"] as? String == world.takes[0], "the block shows what it showed")
            #expect(try await blocks(h, world.note.id) == [world.block, newBlock])
            #expect(try await page(h, world.note.id) == ["One.", "Two."])
            #expect(try await status(h, take: world.takes[1]) == "archived")
            #expect(try await h.database.read { db in
                try String.fetchOne(db, sql: "SELECT block_id FROM variant WHERE id = ?", arguments: [newTake])
            } == newBlock)
            #expect(h.receipts.value.map(\.act) == [.takeToBlock])
            #expect(h.receipts.value.first?.show == .note(noteID: world.note.id, blockID: newBlock, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's move into a block below")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's move into a block below")
            #expect(try await blocks(h, world.note.id) == [world.block])
            #expect(try await status(h, take: world.takes[1]) == "active")
            await h.hangUp(connection)
        }
    }

    /// The SHOWN take moves: the block then shows another of its takes, which
    /// the answer names (PB2-1); the page reads that take, then
    /// the moved words.
    @Test func theShownTakeMovesAndTheAnswerNamesTheTakeTheBlockShowsNow() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let answer = try json(try await call(connection, "take_to_block", ["take_id": .string(world.takes[0])]))
            let shown = try #require(answer["shown_take_id"] as? String)
            #expect(shown != world.takes[0] && world.takes.dropFirst().contains(shown))
            #expect(try await h.database.read { try Queries.shownTake($0, blockID: world.block)?.id } == shown)
            let shownText = try await h.database.read { db in
                try String.fetchOne(db, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [shown])
            }
            #expect(try await page(h, world.note.id) == [shownText, "One."])
            await h.hangUp(connection)
        }
    }

    // MARK: - block_id

    /// Every other take with text becomes a block below in fan order; the
    /// shown take stays; a blank take is skipped and counted; the answer lists
    /// each new block in order; one receipt counting them, opening the source
    /// block; ONE undo named for the client.
    @Test func theFanBecomesBlocksAndTheAnswerListsThemInOrder() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            _ = try h.operations.newBlankVariant(world.block)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let landed = try await call(connection, "take_to_block", ["block_id": .string(world.block)])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(Set(answer.keys) == ["note_id", "block_id", "kept_take_id", "blocks", "skipped_blank_takes"])
            #expect(answer["note_id"] as? String == world.note.id && answer["block_id"] as? String == world.block)
            #expect(answer["kept_take_id"] as? String == world.takes[0])
            #expect(answer["skipped_blank_takes"] as? Int == 1)
            let made = try #require(answer["blocks"] as? [[String: Any]])
            #expect(made.map { Set($0.keys) } == Array(repeating: ["block_id", "take_id", "source_take_id"], count: 2))
            #expect(made.compactMap { $0["source_take_id"] as? String } == Array(world.takes.dropFirst()))
            let minted = made.compactMap { $0["block_id"] as? String }
            #expect(try await blocks(h, world.note.id) == [world.block] + minted)
            #expect(try await page(h, world.note.id) == ["One.", "Two.", "Three."])
            #expect(h.receipts.value.map(\.act) == [.takesToBlocks] && h.receipts.value.first?.count == 2)
            #expect(h.receipts.value.first?.show == .note(noteID: world.note.id, blockID: world.block, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's conversion of takes into blocks")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's conversion of takes into blocks")
            #expect(try await blocks(h, world.note.id) == [world.block])
            await h.hangUp(connection)
        }
    }

    // MARK: - Blank as stored

    /// A take of only spaces or line breaks is blank on both forms: `take_id`
    /// refuses it as her door refuses an empty take, through the one chain;
    /// `block_id` skips it and counts it with the empty one. Nothing else moves.
    @Test func aWhitespaceTakeIsBlankOnBothForms() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            try h.operations.autosave(world.takes[2], text: " \n\n ", charDelta: 0)
            _ = try h.operations.newBlankVariant(world.block)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let refused = try await call(connection, "take_to_block", ["take_id": .string(world.takes[2])])
            #expect(refused.isError == true
                    && text(refused) == "Refused: \(OperationError.emptyTakeCannotBecomeABlock(variantID: world.takes[2]))",
                    "\(text(refused))")
            #expect(try await blocks(h, world.note.id) == [world.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            let landed = try await call(connection, "take_to_block", ["block_id": .string(world.block)])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(answer["skipped_blank_takes"] as? Int == 2, "the whitespace take counts with the empty one")
            let made = try #require(answer["blocks"] as? [[String: Any]])
            #expect(made.compactMap { $0["source_take_id"] as? String } == [world.takes[1]])
            #expect(try await page(h, world.note.id) == ["One.", "Two."])
            #expect(try await status(h, take: world.takes[2]) == "active")
            await h.hangUp(connection)
        }
    }

    // MARK: - Refusals

    /// The form at the call door, before any decision; the operations' own
    /// through the one chain (the headless host has no app table, so the
    /// chain's last word — the error itself — speaks here; the app's door
    /// speaks the author's table, the refusal sweep's walk). Nothing written,
    /// no receipt, no undo entry.
    @Test func takeToBlocksRefusalsAreSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let lone = try h.operations.newBlock(in: note.id, text: "The only take.", registeringUndo: false)
            let blank = try h.operations.newBlankVariant(lone.block.id)
            let setAside = try h.operations.branchVariant(lone.block.id, from: lone.variant.id)
            try h.operations.archiveVariant(setAside.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let door: [([String: Value], String)] = [
                (["take_id": .string(lone.variant.id), "block_id": .string(lone.block.id)],
                 MCPWriteTools.takeToBlockBothWords),
                ([:], MCPWriteTools.takeToBlockNeitherWords),
                (["take_id": .string("")], "take_id is required."),
                (["block_id": .string("")], "block_id is required."),
            ]
            for (arguments, words) in door {
                let refused = try await call(connection, "take_to_block", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let ops: [([String: Value], OperationError)] = [
                (["take_id": .string(blank.id)], .emptyTakeCannotBecomeABlock(variantID: blank.id)),
                (["take_id": .string(setAside.id)], .archivedVariant(id: setAside.id)),
                (["block_id": .string(lone.block.id)], .noConvertibleTakes(blockID: lone.block.id)),
            ]
            for (arguments, error) in ops {
                let refused = try await call(connection, "take_to_block", arguments)
                #expect(refused.isError == true && text(refused) == "Refused: \(error)", "\(arguments): \(text(refused))")
            }
            try h.operations.deleteVariant(blank.id)
            let last = try await call(connection, "take_to_block", ["take_id": .string(lone.variant.id)])
            #expect(text(last) == "Refused: \(OperationError.lastActiveVariant(id: lone.variant.id))", "\(text(last))")
            try h.operations.lockPost(note.id)
            let sealed = try await call(connection, "take_to_block", ["block_id": .string(lone.block.id)])
            #expect(text(sealed) == "Refused: \(OperationError.lockedPost(id: note.id))", "\(text(sealed))")
            #expect(try await blocks(h, note.id) == [lone.block.id])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach: the rung, hidden equal to missing, the once grant

    /// Write new is too low (her ask raised at edit on the note); a take or
    /// block beyond reach answers exactly as an id naming nothing — an
    /// archived take of a hidden note too.
    @Test func theEditRungDecidesAndAHiddenTargetIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try h.operations.newBlock(in: hiddenNote.id, text: "Hidden one.", registeringUndo: false)
            let hiddenTwo = try h.operations.branchVariant(hidden.block.id, from: hidden.variant.id)
            let hiddenArchived = try h.operations.branchVariant(hidden.block.id, from: hidden.variant.id)
            try h.operations.archiveVariant(hiddenArchived.id)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .note, world.note.id))
            for arguments: [String: Value] in [["take_id": .string(world.takes[1])], ["block_id": .string(world.block)]] {
                let low = try await call(writer, "take_to_block", arguments)
                #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
                #expect(h.asks.value.last?.scopeKind == .note && h.asks.value.last?.rung == .edit)
            }

            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .note, world.note.id))
            let nothing = Value.string("00000000-0000-0000-0000-00000000FFFF")
            for (hiddenArgs, missingArgs) in [
                (["take_id": Value.string(hiddenTwo.id)], ["take_id": nothing]),
                (["take_id": Value.string(hiddenArchived.id)], ["take_id": nothing]),
                (["block_id": Value.string(hidden.block.id)], ["block_id": nothing]),
            ] {
                let hiddenAnswer = try await call(editor, "take_to_block", hiddenArgs)
                let missingAnswer = try await call(editor, "take_to_block", missingArgs)
                #expect(hiddenAnswer.isError == true && text(hiddenAnswer) == text(missingAnswer),
                        "\(hiddenArgs): a hidden target reads as missing")
                #expect(text(hiddenAnswer) == MCPRefusalCopy.words(.notShared, .note))
            }
            #expect(try await blocks(h, hiddenNote.id) == [hidden.block.id])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            for connection in [writer, editor] { await h.hangUp(connection) }
        }
    }

    /// A once edit grant is spent by the landed act, inside its transaction —
    /// one act means one act — and a refused act (the operation's own refusal,
    /// rolled back with the grant's stamp) spends nothing.
    @Test func aOnceGrantIsSpentByTheLandedActAndNeverByARefusedOne() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", nil)
            let clientID = try h.client("claude-code").id
            for form in ["take_id", "block_id"] {
                let world = try fan(h)
                let lone = try h.operations.newBlock(in: world.note.id, text: "Alone.", registeringUndo: false)
                let spare = try h.operations.newBlock(in: world.note.id, text: "spare", registeringUndo: false)
                _ = try h.operations.grantMCPAccess(clientID, spec(.edit, .note, world.note.id, .once))
                let refusedArgs: [String: Value] = form == "take_id"
                    ? ["take_id": .string(lone.variant.id)] : ["block_id": .string(lone.block.id)]
                let landedArgs: [String: Value] = form == "take_id"
                    ? ["take_id": .string(world.takes[2])] : ["block_id": .string(world.block)]
                #expect(try await call(connection, "take_to_block", refusedArgs).isError == true)
                let landed = try await call(connection, "take_to_block", landedArgs)
                #expect(landed.isError != true, "\(form): the refused call spent nothing — \(text(landed))")
                let after = try await call(connection, "delete_block", ["block_id": .string(spare.block.id)])
                #expect(after.isError == true, "\(form) spent the once grant — one act means one act")
                #expect(try await h.database.read { try Block.fetchOne($0, key: spare.block.id) }?.deletedAt == nil)
            }
            await h.hangUp(connection)
        }
    }

    /// The published schema is enforced: an argument the tool does not declare
    /// refuses before anything is read.
    @Test func anUndeclaredArgumentRefusesAtTheDoor() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let world = try fan(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, world.note.id))
            let extra = try await call(connection, "take_to_block", [
                "take_id": .string(world.takes[1]), "keep_original": .bool(true),
            ])
            #expect(extra.isError == true && text(extra).contains("keep_original"), "\(text(extra))")
            #expect(try await blocks(h, world.note.id) == [world.block] && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }
}
