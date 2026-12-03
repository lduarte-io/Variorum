import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1179 — `merge_blocks` DECIDES THE SECOND BLOCK FIRST, ON EVERY FORM
// (`notes/plans/vx-1166-execution-plan.md`, SEAM 3b; P-1166-9). The mechanism:
// the carry-all road composes the two blocks' takes before the act's
// transaction, so a second block that does not exist (or is dead) beside a
// FANNED first block failed the composition and answered the race sentence,
// while a second block beyond reach composed, ran, and met the guard's
// not-shared shape — hidden and missing told apart (R-825). The second block's
// note is now decided before anything is read or composed, by the guard's own
// rule and words, with no ask raised for it.
//
// RED on the tree before the fix: the fanned first block's missing and dead
// second blocks, today's call and `takes: "all"` (the harness's host:
// "Refused: bufferChangedSinceGesture(…)"). The single-take first block and
// the second block shared at a lower rung answer alike on both trees — the
// class check beside the fix.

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

@Suite("VX-1179 — merge_blocks decides the second block first, on every form", .serialized)
struct MCPMergeSecondBlockReachServerTests {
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
            try h.operations.autosave(take.id, text: other, charDelta: 0)
            takes.append(take.id)
        }
        return (seeded.block.id, takes)
    }

    /// A second block beyond reach, one naming nothing and a dead one answer
    /// the one not-shared shape, byte for byte, beside a fanned first block and
    /// beside a single-take one, in today's call and every preset. Nothing
    /// written.
    @Test func aSecondBlockBeyondReachAMissingOneAndADeadOneAnswerAlike() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(h, in: note.id, "One.", others: ["One, again."])
            let lone = try block(h, in: note.id, "Alone.")
            let dead = try block(h, in: note.id, "Gone.", others: ["Gone, again."])
            try h.operations.deleteBlock(dead.block)
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try block(h, in: hiddenNote.id, "Hidden.", others: ["Hidden, again."])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let notShared = MCPRefusalCopy.words(.notShared, .note)
            let forms: [(String, [String: Value])] = [
                ("today's call", [:]), ("takes all", ["takes": .string("all")]), ("takes shown", ["takes": .string("shown")]),
            ]
            for first in [fanned.block, lone.block] {
                for (form, more) in forms {
                    for second in [hidden.block, "00000000-0000-0000-0000-00000000FFFF", dead.block] {
                        let answer = try await call(connection, "merge_blocks", [
                            "first_block_id": .string(first), "second_block_id": .string(second),
                        ].merging(more) { _, new in new })
                        let shape = first == fanned.block ? "fanned" : "single-take"
                        #expect(answer.isError == true && text(answer) == notShared,
                                "\(shape) first, \(form), \(second): \(text(answer))")
                    }
                }
            }
            #expect(try await placements(h, note.id) == [fanned.block, lone.block])
            #expect(try await placements(h, hiddenNote.id) == [hidden.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0 && h.asks.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    /// A second block in a note the client may only read answers the rung's
    /// words — the guard's, no ask raised for it — beside either first block,
    /// in today's call, every preset and the hand pairing. Nothing written.
    @Test func aSecondBlockSharedAtALowerRungAnswersTheRungsWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(h, in: note.id, "One.", others: ["One, again."])
            let lone = try block(h, in: note.id, "Alone.")
            let readOnly = try h.operations.createPost(title: "read only")
            let readFanned = try block(h, in: readOnly.id, "Read.", others: ["Read, again."])
            let readLone = try block(h, in: readOnly.id, "Read alone.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.read, .note, readOnly.id))
            for first in [fanned, lone] {
                for second in [readFanned, readLone] {
                    for more in [
                        [:], ["takes": .string("all")], ["takes": .string("shown")],
                        ["pairings": .array([.object([
                            "first_take_id": .string(first.takes[0]), "second_take_id": .string(second.takes[0])])])],
                    ] as [[String: Value]] {
                        let answer = try await call(connection, "merge_blocks", [
                            "first_block_id": .string(first.block), "second_block_id": .string(second.block),
                        ].merging(more) { _, new in new })
                        #expect(answer.isError == true && text(answer) == "This client may only read here.",
                                "\(more): \(text(answer))")
                    }
                }
            }
            #expect(try await placements(h, note.id) == [fanned.block, lone.block])
            #expect(try await placements(h, readOnly.id) == [readFanned.block, readLone.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0 && h.asks.value.isEmpty)
            await h.hangUp(connection)
        }
    }
}
