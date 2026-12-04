import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// THE PASSAGE ACTS END TO END over the socket (`notes/plans/vx-1166-execution-plan.md`
// §3b): `extract_block` — her Extract, the passage named by where it starts or
// ends (R-1166-4) — and `move_span_to_take` — her "Move into a New Take", the
// passage quoted whole. Each answer's JSON, every refusal's words, hidden equal
// to missing byte for byte, the edit rung with her ask, ONE client-named undo,
// and a once grant spent by the landed act inside its own transaction and never
// by a refused one. Features: no red-on-old owed (the tools did not exist).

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

@Suite("VX-1047 / VX-1048 — extract_block and move_span_to_take on the wire", .serialized)
struct MCPPassageActsServerTests {
    private func stored(_ h: ServerHarness, take id: String) async throws -> String? {
        try await h.database.read { db in
            try String.fetchOne(db, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [id])
        }
    }

    private func blocks(_ h: ServerHarness, _ noteID: String) async throws -> [String] {
        try await h.database.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    private func rendered(_ h: ServerHarness, _ noteID: String) async throws -> String {
        try await h.database.read { try Queries.renderedText($0, containerID: noteID) }
    }

    // MARK: - extract_block

    /// `starts_with`: the passage from the quoted words to the take's END
    /// becomes the block right after; the answer names the ids and where it
    /// stands; one receipt opening the new block; ONE undo named for the client.
    @Test func anExtractOfTheEndLandsAfterAndAnswersItsIds() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(
                in: note.id, text: "Keep this. Move this away.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "extract_block", [
                "block_id": .string(seeded.block.id), "starts_with": .string("Move this"),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            let newBlock = try #require(answer["new_block_id"] as? String)
            let newTake = try #require(answer["new_take_id"] as? String)
            #expect(Set(answer.keys)
                    == ["note_id", "block_id", "new_block_id", "new_take_id", "placed", "other_takes_untouched"])
            #expect(answer["note_id"] as? String == note.id && answer["block_id"] as? String == seeded.block.id)
            #expect(answer["placed"] as? String == "after" && answer["other_takes_untouched"] as? Int == 0)
            #expect(try await blocks(h, note.id) == [seeded.block.id, newBlock])
            #expect(try await stored(h, take: seeded.variant.id) == "Keep this.")
            #expect(try await stored(h, take: newTake) == "Move this away.")
            #expect(h.receipts.value.map(\.act) == [.extract])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: newBlock, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's extract")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's extract")
            #expect(try await rendered(h, note.id) == "Keep this. Move this away.")
            #expect(try await blocks(h, note.id) == [seeded.block.id])
            await h.hangUp(connection)
        }
    }

    /// `ends_with`: the passage from the take's START through the quoted words
    /// becomes the block right before; only the shown take is cut — the other
    /// take keeps its copy, counted.
    @Test func anExtractOfTheStartLandsBeforeAndLeavesTheOtherTakesTheirs() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(
                in: note.id, text: "A title.\n\nThe body goes on.", registeringUndo: false)
            let other = try h.operations.branchVariant(seeded.block.id, from: seeded.variant.id)
            let page = try await rendered(h, note.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let answer = try json(try await call(connection, "extract_block", [
                "block_id": .string(seeded.block.id), "ends_with": .string("title."),
            ]))
            let newBlock = try #require(answer["new_block_id"] as? String)
            #expect(answer["placed"] as? String == "before" && answer["other_takes_untouched"] as? Int == 1)
            #expect(try await blocks(h, note.id) == [newBlock, seeded.block.id])
            #expect(try await stored(h, take: seeded.variant.id) == "The body goes on.")
            #expect(try await stored(h, take: other.id) == "A title.\n\nThe body goes on.", "the other take keeps its own")
            #expect(try await rendered(h, note.id) == page, "the blank line stays with the earlier block")
            await h.hangUp(connection)
        }
    }

    /// Every form refusal is said at the call door, before any decision; every
    /// locator refusal after the decision, in words; nothing written, no
    /// receipt, no undo entry.
    @Test func extractsRefusalsAreSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(
                in: note.id, text: "Once said. Twice said. Cafe\u{0301} au lait.\n", registeringUndo: false)
            let blank = try h.operations.newBlock(in: note.id, text: "Words first.   \n  ", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let block = Value.string(seeded.block.id)
            let cases: [([String: Value], String)] = [
                (["block_id": block, "starts_with": .string("Twice"), "ends_with": .string("Once")],
                 MCPWriteTools.extractBothFormsWords),
                (["block_id": block], MCPWriteTools.extractNoFormWords),
                (["block_id": block, "starts_with": .string("")], MCPWriteTools.emptyLocatorWords("starts_with")),
                (["block_id": block, "ends_with": .string("never written")],
                 MCPWriteTools.locatorCountWords("ends_with", occurrences: 0, in: "the block's shown take")),
                (["block_id": block, "starts_with": .string("said.")],
                 MCPWriteTools.locatorCountWords("starts_with", occurrences: 2, in: "the block's shown take")),
                (["block_id": block, "starts_with": .string("Once")], MCPWriteTools.extractWholeTakeWords),
                (["block_id": block, "ends_with": .string("au lait.")], MCPWriteTools.extractWholeTakeWords),
                (["block_id": block, "ends_with": .string("Cafe")],
                 MCPWriteTools.insideACharacterWords("ends_with", edge: "ends")),
                (["block_id": block, "starts_with": .string("\u{0301} au")],
                 MCPWriteTools.insideACharacterWords("starts_with", edge: "begins")),
                (["block_id": .string(blank.block.id), "starts_with": .string("   \n")],
                 MCPWriteTools.blankPassageWords(.startsWith("   \n"))),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "extract_block", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            #expect(try await stored(h, take: seeded.variant.id) == "Once said. Twice said. Cafe\u{0301} au lait.\n")
            #expect(try await blocks(h, note.id) == [seeded.block.id, blank.block.id])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - move_span_to_take

    /// The passage leaves the take exactly as quoted and a new take holds it;
    /// the answer carries both digests and the savepoint the act wrote — and,
    /// on a take whose latest commit already holds its words, no savepoint.
    @Test func aSpanMoveLandsAndAnswersBothDigestsAndItsSavepoint() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(in: note.id, text: "Keep this. Move me.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "move_span_to_take", [
                "take_id": .string(seeded.variant.id), "passage": .string("Move me."),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(Set(answer.keys) == ["note_id", "block_id", "take_id", "sha256", "new_take_id", "new_take_sha256",
                                         "savepoint_commit_id"])
            let newTake = try #require(answer["new_take_id"] as? String)
            let savepoint = try #require(answer["savepoint_commit_id"] as? String)
            #expect(answer["note_id"] as? String == note.id && answer["block_id"] as? String == seeded.block.id)
            #expect(answer["take_id"] as? String == seeded.variant.id)
            #expect(answer["sha256"] as? String == MCPTextDigest.sha256("Keep this. "))
            #expect(answer["new_take_sha256"] as? String == MCPTextDigest.sha256("Move me."))
            #expect(try await stored(h, take: seeded.variant.id) == "Keep this. ", "exactly as quoted — nothing trimmed")
            #expect(try await stored(h, take: newTake) == "Move me.")
            #expect(try await h.database.read { db in
                try String.fetchOne(db, sql: "SELECT text FROM commit_point WHERE id = ?", arguments: [savepoint])
            } == "Keep this. Move me.")
            #expect(h.receipts.value.map(\.act) == [.spanMove])
            #expect(h.receipts.value.first?.show == .takes(noteID: note.id, blockID: seeded.block.id))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's move into a new take")

            // Deduped: her commit already holds the take's words.
            try h.operations.commit(seeded.variant.id, message: "hers")
            let deduped = try json(try await call(connection, "move_span_to_take", [
                "take_id": .string(seeded.variant.id), "passage": .string("this"),
            ]))
            #expect(deduped["savepoint_commit_id"] == nil, "absent, never null: \(deduped)")
            #expect(deduped["sha256"] as? String == MCPTextDigest.sha256("Keep . "))

            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's move into a new take")
            #expect(try await stored(h, take: seeded.variant.id) == "Keep this. ")
            await h.hangUp(connection)
        }
    }

    /// The span move's refusals, in words: the form at the call door; the
    /// passage's count, an edge inside a character and a take it would leave
    /// blank after the decision (P-1166-2); the op's own (a locked take).
    @Test func spanMovesRefusalsAreSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(
                in: note.id, text: "Once said. Twice said. Cafe\u{0301}.", registeringUndo: false)
            let locked = try h.operations.newBlock(in: note.id, text: "Locked words.", registeringUndo: false)
            try h.operations.lockVariant(locked.variant.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let take = Value.string(seeded.variant.id)
            let cases: [([String: Value], String)] = [
                (["take_id": take], MCPWriteTools.passageRequiredWords),
                (["take_id": take, "passage": .string("")], MCPWriteTools.emptyLocatorWords("passage")),
                (["take_id": take, "passage": .string("thrice")],
                 MCPWriteTools.locatorCountWords("passage", occurrences: 0, in: "the take's current text")),
                (["take_id": take, "passage": .string("said.")],
                 MCPWriteTools.locatorCountWords("passage", occurrences: 2, in: "the take's current text")),
                (["take_id": take, "passage": .string("Cafe")],
                 MCPWriteTools.insideACharacterWords("passage", edge: "begins or ends")),
                (["take_id": take, "passage": .string("Once said. Twice said. Cafe\u{0301}.")],
                 MCPWriteTools.spanMoveBlankWords),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "move_span_to_take", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let frozen = try await call(connection, "move_span_to_take", [
                "take_id": .string(locked.variant.id), "passage": .string("words."),
            ])
            #expect(frozen.isError == true
                    && text(frozen) == "Refused: \(OperationError.lockedVariant(id: locked.variant.id))",
                    "the op's own refusal, through the chain: \(text(frozen))")
            #expect(try await stored(h, take: seeded.variant.id) == "Once said. Twice said. Cafe\u{0301}.")
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach: the rung, hidden equal to missing, the once grant

    /// Write new is too low (her ask raised at edit on the note); a block or
    /// take beyond reach answers exactly as an id naming nothing — and the
    /// locator's words are never spoken about text the client cannot reach.
    @Test func theEditRungDecidesAndAHiddenTargetIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "shared")
            let mine = try h.operations.newBlock(in: note.id, text: "Keep. Move me.", registeringUndo: false)
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try h.operations.newBlock(in: hiddenNote.id, text: "Keep. Move me.", registeringUndo: false)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .note, note.id))
            let low = try await call(writer, "extract_block", [
                "block_id": .string(mine.block.id), "starts_with": .string("Move"),
            ])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .note && h.asks.value.last?.rung == .edit)
            let lowMove = try await call(writer, "move_span_to_take", [
                "take_id": .string(mine.variant.id), "passage": .string("Move me."),
            ])
            #expect(lowMove.isError == true && text(lowMove).contains(MCPRefusalCopy.askedSentence))

            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .note, note.id))
            for (tool, hiddenArgs, missingArgs) in [
                ("extract_block",
                 ["block_id": Value.string(hidden.block.id), "starts_with": .string("Move")],
                 ["block_id": Value.string("00000000-0000-0000-0000-00000000FFFF"), "starts_with": .string("Move")]),
                ("extract_block",
                 ["block_id": Value.string(hidden.block.id), "starts_with": .string("not in it")],
                 ["block_id": Value.string("00000000-0000-0000-0000-00000000FFFF"), "starts_with": .string("not in it")]),
                ("move_span_to_take",
                 ["take_id": Value.string(hidden.variant.id), "passage": .string("Move me.")],
                 ["take_id": Value.string("00000000-0000-0000-0000-00000000FFFF"), "passage": .string("Move me.")]),
                ("move_span_to_take",
                 ["take_id": Value.string(hidden.variant.id), "passage": .string("not in it")],
                 ["take_id": Value.string("00000000-0000-0000-0000-00000000FFFF"), "passage": .string("not in it")]),
            ] {
                let hiddenAnswer = try await call(editor, tool, hiddenArgs)
                let missingAnswer = try await call(editor, tool, missingArgs)
                #expect(hiddenAnswer.isError == true && text(hiddenAnswer) == text(missingAnswer),
                        "\(tool): a hidden target reads as missing")
                #expect(text(hiddenAnswer) == MCPRefusalCopy.words(.notShared, .note))
            }
            #expect(try await stored(h, take: hidden.variant.id) == "Keep. Move me.")
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            for connection in [writer, editor] { await h.hangUp(connection) }
        }
    }

    /// A once edit grant is spent by the landed act, inside its transaction —
    /// one act means one act — and a refused act (a passage found nowhere)
    /// spends nothing.
    @Test func aOnceGrantIsSpentByTheLandedActAndNeverByARefusedOne() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", nil)
            let clientID = try h.client("claude-code").id
            for tool in ["extract_block", "move_span_to_take"] {
                let note = try h.operations.createPost(title: tool)
                let seeded = try h.operations.newBlock(in: note.id, text: "Keep. Move me.", registeringUndo: false)
                let spare = try h.operations.newBlock(in: note.id, text: "spare", registeringUndo: false)
                _ = try h.operations.grantMCPAccess(clientID, spec(.edit, .note, note.id, .once))
                let refusedArgs: [String: Value] = tool == "extract_block"
                    ? ["block_id": .string(seeded.block.id), "starts_with": .string("nowhere")]
                    : ["take_id": .string(seeded.variant.id), "passage": .string("nowhere")]
                let landedArgs: [String: Value] = tool == "extract_block"
                    ? ["block_id": .string(seeded.block.id), "starts_with": .string("Move")]
                    : ["take_id": .string(seeded.variant.id), "passage": .string("Move me.")]
                #expect(try await call(connection, tool, refusedArgs).isError == true)
                let landed = try await call(connection, tool, landedArgs)
                #expect(landed.isError != true, "\(tool): the refused call spent nothing — \(text(landed))")
                let after = try await call(connection, "delete_block", ["block_id": .string(spare.block.id)])
                #expect(after.isError == true, "\(tool) spent the once grant — one act means one act")
                #expect(try await h.database.read { try Block.fetchOne($0, key: spare.block.id) }?.deletedAt == nil)
            }
            await h.hangUp(connection)
        }
    }

    /// The published schema is enforced: an argument either tool does not
    /// declare refuses before anything is read.
    @Test func anUndeclaredArgumentRefusesAtTheDoor() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(in: note.id, text: "Keep. Move me.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let extra = try await call(connection, "extract_block", [
                "block_id": .string(seeded.block.id), "starts_with": .string("Move"), "snap": .bool(true),
            ])
            let alsoExtra = try await call(connection, "move_span_to_take", [
                "take_id": .string(seeded.variant.id), "passage": .string("Move me."), "old_str": .string("x"),
            ])
            #expect(extra.isError == true && text(extra).contains("snap"), "\(text(extra))")
            #expect(alsoExtra.isError == true && text(alsoExtra).contains("old_str"), "\(text(alsoExtra))")
            #expect(try await stored(h, take: seeded.variant.id) == "Keep. Move me." && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }
}
