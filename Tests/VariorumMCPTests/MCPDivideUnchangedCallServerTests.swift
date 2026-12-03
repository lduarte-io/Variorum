import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// A `divide_block` CALL WITHOUT THE NEW ARGUMENTS ANSWERS EXACTLY AS BEFORE
// (R-1166-3; `notes/plans/vx-1166-execution-plan.md` §4, the unchanged-call
// pins). Written and committed green on the tree before the tool grew, and
// kept unedited after: today's call on a block with one take and on a fanned
// block — the whole answer, byte for byte, its receipt and its one undo — and
// today's three refusal sentences, each writing nothing.

private func spec(_ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: .always)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

@Suite("VX-159 — divide_block without the new arguments answers as before", .serialized)
struct MCPDivideUnchangedCallServerTests {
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

    /// A block with one take divides in place: the block keeps its id as the
    /// first half, one fresh block holds the second.
    @Test func aSingleTakeDivideAnswersByteForByteAsBefore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let lone = try h.operations.newBlock(in: note.id, text: "First half. Second half.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "divide_block", [
                "block_id": .string(lone.block.id), "second_half_starts_with": .string("Second"),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let after = try await placements(h, note.id)
            #expect(after.count == 2 && after.first == lone.block.id)
            let second = try #require(after.last)
            #expect(text(landed) == """
                {"first_block_id":"\(lone.block.id)","kept_on_top":0,"note_id":"\(note.id)",\
                "second_block_id":"\(second)","stayed_behind":0}
                """)
            #expect(try await page(h, note.id) == ["First half.", "Second half."])
            #expect(h.receipts.value.map(\.act) == [.divide])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: lone.block.id, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's divide")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            #expect(try await page(h, note.id) == ["First half. Second half."])
            await h.hangUp(connection)
        }
    }

    /// A fanned block divides keep-on-top: the shown take splits, every other
    /// take with text rides whole onto the first block, an empty take stays
    /// behind with the original — counted.
    @Test func aFannedDivideAnswersByteForByteAsBefore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let seeded = try h.operations.newBlock(in: note.id, text: "One. Two.", registeringUndo: false)
            let other = try h.operations.branchVariant(seeded.block.id, from: seeded.variant.id)
            try h.operations.autosave(other.id, text: "Another take entirely.", charDelta: 0)
            _ = try h.operations.newBlankVariant(seeded.block.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "divide_block", [
                "block_id": .string(seeded.block.id), "second_half_starts_with": .string("Two."),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let after = try await placements(h, note.id)
            #expect(after.count == 2 && !after.contains(seeded.block.id))
            let (first, second) = (try #require(after.first), try #require(after.last))
            #expect(text(landed) == """
                {"first_block_id":"\(first)","kept_on_top":1,"note_id":"\(note.id)",\
                "second_block_id":"\(second)","stayed_behind":1}
                """)
            #expect(try await page(h, note.id) == ["One.", "Two."])
            let firstFan = try await h.database.read { db in
                try String.fetchAll(db, sql: """
                    SELECT working_text FROM variant WHERE block_id = ? AND deleted_at IS NULL ORDER BY fan_position, id
                    """, arguments: [first])
            }
            #expect(firstFan == ["One.", "Another take entirely."])
            #expect(h.receipts.value.map(\.act) == [.divide])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: first, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's divide")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            #expect(try await placements(h, note.id) == [seeded.block.id])
            await h.hangUp(connection)
        }
    }

    /// Today's three refusals, on a block with one take and on a fanned one:
    /// the words found nowhere, found more than once, the block already
    /// beginning there — each its sentence byte for byte, nothing written.
    @Test func todaysThreeRefusalsAreSaidByteForByte() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let lone = try h.operations.newBlock(
                in: note.id, text: "One sentence. Another sentence.", registeringUndo: false)
            let fanned = try h.operations.newBlock(in: note.id, text: "One line. Another line.", registeringUndo: false)
            let other = try h.operations.branchVariant(fanned.block.id, from: fanned.variant.id)
            try h.operations.autosave(other.id, text: "Elsewhere entirely.", charDelta: 0)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let cases: [(String, String, String)] = [
                (lone.block.id, "Nowhere",
                 "second_half_starts_with isn't in the block's shown take (read_note with with_ids: true gives its text)."),
                (lone.block.id, "sentence",
                 "second_half_starts_with appears more than once in the block's shown take — give more of it."),
                (lone.block.id, "One",
                 "The block already begins there — a divide needs text before the cut."),
                (fanned.block.id, "Elsewhere",
                 "second_half_starts_with isn't in the block's shown take (read_note with with_ids: true gives its text)."),
                (fanned.block.id, "line",
                 "second_half_starts_with appears more than once in the block's shown take — give more of it."),
                (fanned.block.id, "One line",
                 "The block already begins there — a divide needs text before the cut."),
            ]
            for (blockID, words, sentence) in cases {
                let refused = try await call(connection, "divide_block", [
                    "block_id": .string(blockID), "second_half_starts_with": .string(words),
                ])
                #expect(refused.isError == true && text(refused) == sentence, "\(words): \(text(refused))")
            }
            #expect(try await placements(h, note.id) == [lone.block.id, fanned.block.id])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }
}
