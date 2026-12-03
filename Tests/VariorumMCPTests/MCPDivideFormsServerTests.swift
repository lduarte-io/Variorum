import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// `divide_block` GROWN, end to end over the socket (`notes/plans/vx-1166-execution-plan.md`
// §3b and SEAM 2b): the quoted cut's two true sentences where the operation's
// `invalidCut` spoke (P-1166-6, P-1166-7 — red on the tree before them, by
// revert); the presets `takes: "top" | "bottom" | "both"` and the per-take
// `cuts`; each answer's JSON, the call door's form refusals and the entries'
// own, hidden equal to missing, ONE client-named undo, the once grant.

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

private let insideACharacter =
    "second_half_starts_with begins inside a character (a letter and its accent, an emoji) — quote whole "
    + "characters. Nothing was written."
private let beginsThere = "The block already begins there — a divide needs text before the cut."

@Suite("VX-159 — divide_block's presets and per-take cuts on the wire", .serialized)
struct MCPDivideFormsServerTests {
    private func placements(_ h: ServerHarness, _ noteID: String) async throws -> [String] {
        try await h.database.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    /// A block holding `text` as its shown take, plus `others` as further takes.
    private func block(
        _ h: ServerHarness, in noteID: String, _ text: String, others: [String] = []
    ) throws -> (block: String, takes: [String]) {
        let seeded = try h.operations.newBlock(in: noteID, text: text, registeringUndo: false)
        var takes = [seeded.variant.id]
        for other in others {
            let take = try h.operations.newBlankVariant(seeded.block.id)
            if !other.isEmpty { try h.operations.autosave(take.id, text: other, charDelta: 0) }
            takes.append(take.id)
        }
        return (seeded.block.id, takes)
    }

    // MARK: - The quoted cut's true sentences (P-1166-6, P-1166-7)

    /// The one counted occurrence begins INSIDE a character — a combining
    /// accent's, a flag's, a family emoji's joiner (today's rule counts the
    /// joiner once): batch 1's inside-a-character sentence, on a block with
    /// one take and on a fanned one. **RED before P-1166-6:** the operation's
    /// `invalidCut` spoke (this headless host's chain: "Refused: invalidCut(…)").
    @Test func aCutInsideACharacterSaysSo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let cases: [(String, [String], String)] = [
                ("Cafe\u{301} au lait. More.", [], "\u{301} au"),
                ("Our \u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467} home.", [], "\u{200D}"),
                ("Flags \u{1F1FA}\u{1F1F8} here.", ["Another take."], "\u{1F1F8} here"),
                ("Cafe\u{301} au lait. More.", ["Another take."], "\u{301} au"),
            ]
            var blocks: [String] = []
            for (text, others, _) in cases { blocks.append(try block(h, in: note.id, text, others: others).block) }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            for (index, (_, _, words)) in cases.enumerated() {
                let refused = try await call(connection, "divide_block", [
                    "block_id": .string(blocks[index]), "second_half_starts_with": .string(words),
                ])
                #expect(refused.isError == true && text(refused) == insideACharacter, "case \(index): \(text(refused))")
            }
            #expect(try await placements(h, note.id) == blocks)
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    /// Only spaces or line breaks stand before the quoted words: the block
    /// already begins there, on a block with one take and on a fanned one.
    /// **RED before P-1166-7:** the operation's `invalidCut` spoke.
    @Test func quotedWordsAfterOnlySpacesSayTheBlockBeginsThere() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let lone = try block(h, in: note.id, "  \nHello there.")
            let fanned = try block(h, in: note.id, "\n\nHello again.", others: ["Another take."])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            for target in [lone.block, fanned.block] {
                let refused = try await call(connection, "divide_block", [
                    "block_id": .string(target), "second_half_starts_with": .string("Hello"),
                ])
                #expect(refused.isError == true && text(refused) == beginsThere, "\(text(refused))")
            }
            #expect(try await placements(h, note.id) == [lone.block, fanned.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    /// The two sentences replace only what the operation's `invalidCut` said:
    /// a seal, and a locked take on a block with one take, still speak first,
    /// exactly as before (green on both trees — the change's reach, pinned).
    @Test func aSealAndALockedTakeStillSpeakAheadOfTheCutsWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let locked = try block(h, in: note.id, "  Hello there.")
            try h.operations.lockVariant(locked.takes[0])
            let sealedNote = try h.operations.createPost(title: "ch 2")
            let sealed = try block(h, in: sealedNote.id, "Cafe\u{301} au lait.")
            try h.operations.lockPost(sealedNote.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .note, sealedNote.id))
            let lockedAnswer = try await call(connection, "divide_block", [
                "block_id": .string(locked.block), "second_half_starts_with": .string("Hello"),
            ])
            #expect(text(lockedAnswer) == "Refused: \(OperationError.lockedVariant(id: locked.takes[0]))",
                    "\(text(lockedAnswer))")
            let sealedAnswer = try await call(connection, "divide_block", [
                "block_id": .string(sealed.block), "second_half_starts_with": .string("\u{301} au"),
            ])
            #expect(text(sealedAnswer) == "Refused: \(OperationError.lockedPost(id: sealedNote.id))",
                    "\(text(sealedAnswer))")
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }
}
