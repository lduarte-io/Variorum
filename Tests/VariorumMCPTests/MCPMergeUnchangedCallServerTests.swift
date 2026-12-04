import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// A `merge_blocks` CALL WITHOUT THE NEW ARGUMENTS ANSWERS EXACTLY AS BEFORE
// (R-1166-3; `notes/plans/vx-1166-execution-plan.md` §4, the unchanged-call
// pins). Written and committed green on the tree before the tool grew, and
// kept unedited after: today's call on two blocks with one take each and on a
// pair where both carry a fan — the whole answer, byte for byte, the merged
// block's takes, its receipt and its one undo — and today's refusals, each
// its sentence byte for byte (the harness's host speaks an operation's
// refusal as "Refused: ‹case›", so those pins name the case and its ids),
// each writing nothing.

private func spec(_ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: .always)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

@Suite("VX-159 — merge_blocks without the new arguments answers as before", .serialized)
struct MCPMergeUnchangedCallServerTests {
    private func placements(_ h: ServerHarness, _ noteID: String) async throws -> [String] {
        try await h.database.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    private func page(_ h: ServerHarness, _ noteID: String) async throws -> [String?] {
        try await h.database.read { try Queries.renderPost($0, containerID: noteID).map(\.text) }
    }

    /// A block's live takes in fan order: text and label.
    private func fan(_ h: ServerHarness, _ blockID: String) async throws -> [String] {
        try await h.database.read { db in
            try Row.fetchAll(db, sql: """
                SELECT working_text, label FROM variant
                WHERE block_id = ? AND deleted_at IS NULL AND status = 'active' ORDER BY fan_position, id
                """, arguments: [blockID]).map { row in
                    let text: String = row["working_text"]
                    let label: String? = row["label"]
                    return label.map { "\(text) [\($0)]" } ?? text
                }
        }
    }

    /// Two blocks with one take each merge by the rendering join into one
    /// fresh block standing where the pair stood; the block after them stays.
    @Test func aPlainMergeAnswersByteForByteAsBefore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try h.operations.newBlock(in: note.id, text: "Alpha.", registeringUndo: false)
            let two = try h.operations.newBlock(in: note.id, text: "Beta.", registeringUndo: false)
            let three = try h.operations.newBlock(in: note.id, text: "Gamma.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block.id), "second_block_id": .string(two.block.id),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let after = try await placements(h, note.id)
            #expect(after.count == 2 && after.last == three.block.id && !after.contains(one.block.id))
            let merged = try #require(after.first)
            #expect(text(landed) == """
                {"block_id":"\(merged)","carried":0,"note_id":"\(note.id)"}
                """)
            #expect(try await page(h, note.id) == ["Alpha.\nBeta.", "Gamma."])
            #expect(try await fan(h, merged) == ["Alpha.\nBeta."])
            #expect(h.receipts.value.map(\.act) == [.merge])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: merged, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's merge")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            #expect(try await placements(h, note.id) == [one.block.id, two.block.id, three.block.id])
            #expect(try await page(h, note.id) == ["Alpha.", "Beta.", "Gamma."])
            await h.hangUp(connection)
        }
    }

    /// Where both blocks carry a fan, every take comes along: the two SHOWN
    /// takes are joined by a newline (the second block shows a take that is
    /// not its first), and every other take — an empty one and a labelled one
    /// included — rides whole, the first block's in fan order, then the
    /// second's. The joined take is the one shown.
    @Test func aFannedMergeAnswersByteForByteAsBefore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try h.operations.newBlock(in: note.id, text: "One.", registeringUndo: false)
            let oneOther = try h.operations.branchVariant(one.block.id, from: one.variant.id)
            try h.operations.autosave(oneOther.id, text: "One, another way.", charDelta: 0)
            try h.operations.setTakeLabel(oneOther.id, label: "bolder")
            _ = try h.operations.newBlankVariant(one.block.id)
            let two = try h.operations.newBlock(in: note.id, text: "Two.", registeringUndo: false)
            let twoOther = try h.operations.branchVariant(two.block.id, from: two.variant.id)
            try h.operations.autosave(twoOther.id, text: "Two, again.", charDelta: 0)
            try h.operations.chooseVariant(two.block.id, variantID: twoOther.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block.id), "second_block_id": .string(two.block.id),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let after = try await placements(h, note.id)
            #expect(after.count == 1 && !after.contains(one.block.id) && !after.contains(two.block.id))
            let merged = try #require(after.first)
            #expect(text(landed) == """
                {"block_id":"\(merged)","carried":3,"note_id":"\(note.id)"}
                """)
            #expect(try await page(h, note.id) == ["One.\nTwo, again."])
            #expect(try await fan(h, merged) == ["One.\nTwo, again.", "One, another way. [bolder]", "", "Two."])
            #expect(h.receipts.value.map(\.act) == [.merge])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: merged, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's merge")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            #expect(try await placements(h, note.id) == [one.block.id, two.block.id])
            #expect(try await page(h, note.id) == ["One.", "Two, again."])
            await h.hangUp(connection)
        }
    }

    /// Today's refusals: a block with itself, an id left out, a pair that is
    /// not adjacent (the wrong order, a block between, two notes), a sealed
    /// note, and a block the client cannot reach on either side — each its
    /// sentence byte for byte, nothing written.
    @Test func todaysRefusalsAreSaidByteForByte() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try h.operations.newBlock(in: note.id, text: "One.", registeringUndo: false)
            let two = try h.operations.newBlock(in: note.id, text: "Two.", registeringUndo: false)
            let three = try h.operations.newBlock(in: note.id, text: "Three.", registeringUndo: false)
            let other = try h.operations.createPost(title: "ch 2")
            let elsewhere = try h.operations.newBlock(in: other.id, text: "Elsewhere.", registeringUndo: false)
            let sealed = try h.operations.createPost(title: "sealed")
            let sealedOne = try h.operations.newBlock(in: sealed.id, text: "Kept.", registeringUndo: false)
            let sealedTwo = try h.operations.newBlock(in: sealed.id, text: "Also kept.", registeringUndo: false)
            try h.operations.lockPost(sealed.id)
            let hidden = try h.operations.createPost(title: "not shared")
            let hiddenBlock = try h.operations.newBlock(in: hidden.id, text: "Hidden.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            for shared in [note, other, sealed] {
                _ = try h.approve("claude-code", spec(.edit, .note, shared.id))
            }
            let notShared =
                "That note isn't shared with this client, or doesn't exist. The author can share it from Variorum \u{25B8} Settings \u{25B8} MCP."
            let cases: [(String, [String: Value], String)] = [
                ("itself", ["first_block_id": .string(one.block.id), "second_block_id": .string(one.block.id)],
                 "A block can't merge with itself."),
                ("no first", ["second_block_id": .string(two.block.id)], "first_block_id is required."),
                ("no second", ["first_block_id": .string(one.block.id)], "second_block_id is required."),
                ("an empty first", ["first_block_id": .string(""), "second_block_id": .string(two.block.id)],
                 "first_block_id is required."),
                ("a number", ["first_block_id": .int(3), "second_block_id": .string(two.block.id)],
                 "first_block_id must be a string."),
                ("the wrong order",
                 ["first_block_id": .string(two.block.id), "second_block_id": .string(one.block.id)],
                 "Refused: blocksNotAdjacent(first: \"\(two.block.id)\", second: \"\(one.block.id)\")"),
                ("a block between",
                 ["first_block_id": .string(one.block.id), "second_block_id": .string(three.block.id)],
                 "Refused: blocksNotAdjacent(first: \"\(one.block.id)\", second: \"\(three.block.id)\")"),
                ("two notes",
                 ["first_block_id": .string(three.block.id), "second_block_id": .string(elsewhere.block.id)],
                 "Refused: blocksNotAdjacent(first: \"\(three.block.id)\", second: \"\(elsewhere.block.id)\")"),
                ("a sealed note",
                 ["first_block_id": .string(sealedOne.block.id), "second_block_id": .string(sealedTwo.block.id)],
                 "Refused: lockedPost(id: \"\(sealed.id)\")"),
                ("a hidden first",
                 ["first_block_id": .string(hiddenBlock.block.id), "second_block_id": .string(one.block.id)],
                 notShared),
                ("a hidden second",
                 ["first_block_id": .string(three.block.id), "second_block_id": .string(hiddenBlock.block.id)],
                 notShared),
                ("a first naming nothing",
                 ["first_block_id": .string("no-such-block"), "second_block_id": .string(one.block.id)],
                 notShared),
                ("a second naming nothing",
                 ["first_block_id": .string(three.block.id), "second_block_id": .string("no-such-block")],
                 notShared),
            ]
            for (what, arguments, sentence) in cases {
                let refused = try await call(connection, "merge_blocks", arguments)
                #expect(refused.isError == true && text(refused) == sentence, "\(what): \(text(refused))")
            }
            #expect(try await placements(h, note.id) == [one.block.id, two.block.id, three.block.id])
            #expect(try await placements(h, other.id) == [elsewhere.block.id])
            #expect(try await placements(h, sealed.id) == [sealedOne.block.id, sealedTwo.block.id])
            #expect(try await placements(h, hidden.id) == [hiddenBlock.block.id])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }
}
