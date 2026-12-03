import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// `merge_blocks` GROWN, end to end over the socket (`notes/plans/vx-1166-execution-plan.md`
// §3b): the presets `takes: "all" | "shown"` and the hand
// pairing (`pairings`, `carry_take_ids`); each answer's JSON, the call door's
// form refusals and the entries' own, the second block decided before any
// entry is judged, hidden equal to missing, ONE client-named undo, the once
// grant. The call naming no form is `MCPMergeUnchangedCallServerTests`'.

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

private func pairing(_ first: String, _ second: String, _ join: String? = nil) -> Value {
    var fields: [String: Value] = ["first_take_id": .string(first), "second_take_id": .string(second)]
    if let join { fields["join"] = .string(join) }
    return .object(fields)
}

@Suite("VX-159 — merge_blocks's presets and hand pairing on the wire", .serialized)
struct MCPMergeFormsServerTests {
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

    /// A block's live active takes in fan order, a label after its text.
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

    // MARK: - The presets

    /// `takes: "all"` passed is the call without `takes`, byte for byte — on a
    /// pair with no fan and on a fanned pair.
    @Test func allPassedIsTheCallWithoutTakes() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "Alpha.")
            let two = try block(h, in: note.id, "Beta.")
            let three = try block(h, in: note.id, "One.", others: ["One, again."])
            let four = try block(h, in: note.id, "Two.", others: ["", "Two, again."])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let plain = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block), "second_block_id": .string(two.block), "takes": .string("all"),
            ])
            var after = try await placements(h, note.id)
            #expect(text(plain) == """
                {"block_id":"\(after[0])","carried":0,"note_id":"\(note.id)"}
                """)
            let carried = try await call(connection, "merge_blocks", [
                "first_block_id": .string(three.block), "second_block_id": .string(four.block), "takes": .string("all"),
            ])
            after = try await placements(h, note.id)
            #expect(after.count == 2)
            #expect(text(carried) == """
                {"block_id":"\(after[1])","carried":3,"note_id":"\(note.id)"}
                """)
            #expect(try await fan(h, after[1]) == ["One.\nTwo.", "One, again.", "", "Two, again."])
            #expect(h.receipts.value.map(\.act) == [.merge, .merge] && h.undoStack.topLabel == "claude-code's merge")
            await h.hangUp(connection)
        }
    }

    /// `takes: "shown"` joins only the two SHOWN takes (the second block shows
    /// a take that is not its first); every other take stays with the sources;
    /// it answers its counts; ONE undo, named for the client; on a pair with
    /// no fan it is the plain merge.
    @Test func shownJoinsOnlyTheShownTakesAndAnswersItsCounts() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, another way."])
            let two = try block(h, in: note.id, "Two.", others: ["Two, again.", ""])
            try h.operations.chooseVariant(two.block, variantID: two.takes[1])
            let lone = try block(h, in: note.id, "Alpha.")
            let alsoLone = try block(h, in: note.id, "Beta.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let shown = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block), "second_block_id": .string(two.block), "takes": .string("shown"),
            ])
            #expect(shown.isError != true, "\(text(shown))")
            var after = try await placements(h, note.id)
            #expect(text(shown) == """
                {"block_id":"\(after[0])","carried":0,"note_id":"\(note.id)","paired":1,"stayed_behind":3}
                """)
            #expect(try await fan(h, after[0]) == ["One.\nTwo, again."])
            #expect(try await fan(h, one.block) == ["One.", "One, another way."], "the other takes stay with the source")
            #expect(try await fan(h, two.block) == ["Two.", "Two, again.", ""])
            #expect(h.receipts.value.last?.act == .merge)
            #expect(h.receipts.value.last?.show == .note(noteID: note.id, blockID: after[0], select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's merge")

            let plain = try await call(connection, "merge_blocks", [
                "first_block_id": .string(lone.block), "second_block_id": .string(alsoLone.block),
                "takes": .string("shown"),
            ])
            after = try await placements(h, note.id)
            #expect(text(plain) == """
                {"block_id":"\(after[1])","carried":0,"note_id":"\(note.id)","paired":1,"stayed_behind":0}
                """)
            #expect(try await page(h, note.id) == ["One.\nTwo, again.", "Alpha.\nBeta."])
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            #expect(try await placements(h, note.id) == [one.block, two.block, lone.block, alsoLone.block])
            await h.hangUp(connection)
        }
    }

    // MARK: - The hand pairing

    /// Each pairing joins as asked (the default join is a newline; "space" and
    /// "none" as named), each carried take rides whole with its label, a take
    /// not named stays behind; the pairing of the two shown takes is the one
    /// the merged block shows; on a pair with no fan a newline pairing is the
    /// plain merge's text, and "none" joins bare.
    @Test func thePairingsJoinAsAskedAndTheCarriesRideWhole() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, another way.", "One, kept back."])
            try h.operations.setTakeLabel(one.takes[1], label: "bolder")
            let two = try block(h, in: note.id, "Two.", others: ["Two, again."])
            let lone = try block(h, in: note.id, "Alpha.")
            let alsoLone = try block(h, in: note.id, "Beta.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block), "second_block_id": .string(two.block),
                "pairings": .array([pairing(one.takes[2], two.takes[1], "space"), pairing(one.takes[0], two.takes[0])]),
                "carry_take_ids": .array([.string(one.takes[1])]),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            var after = try await placements(h, note.id)
            #expect(text(landed) == """
                {"block_id":"\(after[0])","carried":1,"note_id":"\(note.id)","paired":2,"stayed_behind":0}
                """)
            #expect(try await fan(h, after[0]) == ["One, kept back. Two, again.", "One.\nTwo.", "One, another way. [bolder]"])
            #expect(try await page(h, note.id).first == "One.\nTwo.", "the pairing of the two shown takes shows")
            #expect(h.receipts.value.last?.show == .note(noteID: note.id, blockID: after[0], select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's merge")

            let bare = try await call(connection, "merge_blocks", [
                "first_block_id": .string(lone.block), "second_block_id": .string(alsoLone.block),
                "pairings": .array([pairing(lone.takes[0], alsoLone.takes[0], "none")]),
            ])
            after = try await placements(h, note.id)
            #expect(text(bare) == """
                {"block_id":"\(after[1])","carried":0,"note_id":"\(note.id)","paired":1,"stayed_behind":0}
                """)
            #expect(try await page(h, note.id) == ["One.\nTwo.", "Alpha.Beta."])
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            let newline = try await call(connection, "merge_blocks", [
                "first_block_id": .string(lone.block), "second_block_id": .string(alsoLone.block),
                "pairings": .array([pairing(lone.takes[0], alsoLone.takes[0], "newline")]),
            ])
            #expect(newline.isError != true, "\(text(newline))")
            #expect(try await page(h, note.id) == ["One.\nTwo.", "Alpha.\nBeta."], "the plain merge's text")
            await h.hangUp(connection)
        }
    }

    /// A carry alone, from either block: the merged block shows the first
    /// carried take in the operation's order (the first block's before the
    /// second's); the rest stay behind.
    @Test func aCarryAloneMergesTheTakesItNames() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, another way."])
            let two = try block(h, in: note.id, "Two.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "merge_blocks", [
                "first_block_id": .string(one.block), "second_block_id": .string(two.block),
                "carry_take_ids": .array([.string(two.takes[0]), .string(one.takes[1])]),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let after = try await placements(h, note.id)
            #expect(text(landed) == """
                {"block_id":"\(after[0])","carried":2,"note_id":"\(note.id)","paired":0,"stayed_behind":1}
                """)
            #expect(try await fan(h, after[0]) == ["One, another way.", "Two."])
            #expect(try await page(h, note.id) == ["One, another way."])
            await h.hangUp(connection)
        }
    }

    // MARK: - The refusals

    /// Every form refusal at the call door, before any decision — nothing
    /// read, written, asked or spent; the schema at the entry's depth (VX-606,
    /// VX-396). A read grant: any refusal past the parse would be the rung's.
    @Test func theCallDoorSaysEveryFormRefusal() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, again."])
            let two = try block(h, in: note.id, "Two.", others: ["Two, again."])
            let connection = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.read, .note, note.id))
            let ends: [String: Value] = ["first_block_id": .string(one.block), "second_block_id": .string(two.block)]
            func args(_ more: [String: Value]) -> [String: Value] { ends.merging(more) { _, new in new } }
            let p = pairing(one.takes[0], two.takes[0])
            let cases: [([String: Value], String)] = [
                (args(["takes": .string("shown"), "pairings": .array([p])]), MCPWriteTools.mergeMixedFormWords),
                (args(["takes": .string("all"), "carry_take_ids": .array([.string(one.takes[1])])]),
                 MCPWriteTools.mergeMixedFormWords),
                (args(["takes": .string("every")]), MCPWriteTools.mergeTakesWords),
                (args(["takes": .int(1)]), "takes must be a string."),
                (args(["pairings": .array([])]), MCPWriteTools.mergeNothingNamedWords),
                (args(["carry_take_ids": .array([])]), MCPWriteTools.mergeNothingNamedWords),
                (args(["pairings": .array([]), "carry_take_ids": .array([])]), MCPWriteTools.mergeNothingNamedWords),
                (args(["pairings": .string("x")]), "pairings must be an array."),
                (args(["carry_take_ids": .string("x")]), "carry_take_ids must be an array."),
                (args(["carry_take_ids": .array([.int(1)])]), "carry_take_ids must hold strings."),
                (args(["pairings": .array(Array(repeating: p, count: 201))]),
                 "pairings holds at most 200 entries (this call named 201)."),
                (args(["carry_take_ids": .array(Array(repeating: .string(one.takes[1]), count: 201))]),
                 "carry_take_ids holds at most 200 entries (this call named 201)."),
                (args(["pairings": .array([.string("x")])]),
                 "pairings[0] must be an object: {first_take_id, second_take_id, join}."),
                (args(["pairings": .array([.object(["second_take_id": .string(two.takes[0])])])]),
                 "pairings[0].first_take_id is required."),
                (args(["pairings": .array([.object(["first_take_id": .string(""), "second_take_id": .string(two.takes[0])])])]),
                 "pairings[0].first_take_id is required."),
                (args(["pairings": .array([.object(["first_take_id": .string(one.takes[0])])])]),
                 "pairings[0].second_take_id is required."),
                (args(["pairings": .array([.object(["first_take_id": .int(3), "second_take_id": .string(two.takes[0])])])]),
                 "pairings[0].first_take_id must be a string."),
                (args(["pairings": .array([pairing(one.takes[0], two.takes[0], "comma")])]),
                 "pairings[0].join must be \"newline\", \"space\" or \"none\"."),
                (args(["pairings": .array([.object([
                    "first_take_id": .string(one.takes[0]), "second_take_id": .string(two.takes[0]), "join": .int(1)])])]),
                 "pairings[0].join must be a string."),
                (args(["pairings": .array([pairing(one.takes[0], one.takes[0])])]),
                 "pairings[0].second_take_id names the same take as pairings[0].first_take_id — a take goes in one "
                    + "pairing or one carry."),
                (args(["pairings": .array([p, pairing(one.takes[1], two.takes[0])])]),
                 "pairings[1].second_take_id names the same take as pairings[0].second_take_id — a take goes in one "
                    + "pairing or one carry."),
                (args(["pairings": .array([p]), "carry_take_ids": .array([.string(one.takes[0])])]),
                 "carry_take_ids[0] names the same take as pairings[0].first_take_id — a take goes in one pairing or "
                    + "one carry."),
                (args(["carry_take_ids": .array([.string(two.takes[1]), .string(two.takes[1])])]),
                 "carry_take_ids[1] names the same take as carry_take_ids[0] — a take goes in one pairing or one carry."),
                // The call door's standing parse speaks first.
                (["first_block_id": .string(one.block), "second_block_id": .string(one.block),
                  "pairings": .array([p])], "A block can't merge with itself."),
                (["first_block_id": .string(one.block), "takes": .string("shown")], "second_block_id is required."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "merge_blocks", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(text(refused))")
            }
            // The published schema, at the depth it describes: an undeclared
            // key inside a pairing (VX-606), and a null character in a take id
            // (VX-396) — a pairing's and a carried one.
            let undeclared = try await call(connection, "merge_blocks", args([
                "pairings": .array([.object([
                    "first_take_id": .string(one.takes[0]), "second_take_id": .string(two.takes[0]),
                    "colour": .string("red")])]),
            ]))
            #expect(undeclared.isError == true && text(undeclared).hasPrefix("pairings[0].colour isn't an argument"),
                    "\(text(undeclared))")
            let nul = try await call(connection, "merge_blocks", args([
                "pairings": .array([pairing("x\u{0}y", two.takes[0])]),
                "carry_take_ids": .array([.string(one.takes[1]), .string("a\u{0}b")]),
            ]))
            #expect(nul.isError == true
                    && text(nul).hasPrefix("carry_take_ids[1] and pairings[0].first_take_id hold null characters"),
                    "\(text(nul))")
            #expect(h.asks.value.isEmpty, "no form refusal raised an ask")
            #expect(try await placements(h, note.id) == [one.block, two.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    /// An entry's own refusals, said once both blocks were allowed, each in
    /// its path's words: a take that is not one of its block's — an id naming
    /// nothing, a take of the OTHER block, an archived take, a take of another
    /// block in the note, a take of a hidden note, an empty carried id — all
    /// byte-identical; then, every take found, the operation's own (the pair
    /// in the wrong order). Nothing written.
    @Test func anEntrysOwnRefusalsAreSaidInItsWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, again.", "One, archived."])
            try h.operations.archiveVariant(one.takes[2])
            let two = try block(h, in: note.id, "Two.", others: ["Two, again.", "Two, archived."])
            try h.operations.archiveVariant(two.takes[2])
            let three = try block(h, in: note.id, "Three.")
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try block(h, in: hiddenNote.id, "Hidden.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            func refusal(_ more: [String: Value]) async throws -> String {
                let answer = try await call(connection, "merge_blocks", [
                    "first_block_id": .string(one.block), "second_block_id": .string(two.block),
                ].merging(more) { _, new in new })
                #expect(answer.isError == true)
                return text(answer)
            }
            let missing = "00000000-0000-0000-0000-00000000FFFF"
            for id in [missing, two.takes[1], one.takes[2], three.takes[0], hidden.takes[0]] {
                #expect(try await refusal(["pairings": .array([pairing(id, two.takes[0])])])
                        == MCPWriteTools.mergeNotATakeWords("pairings[0].first_take_id", "the first block's"), "\(id)")
            }
            for id in [missing, one.takes[1], two.takes[2], three.takes[0], hidden.takes[0]] {
                #expect(try await refusal(["pairings": .array([pairing(one.takes[0], id)])])
                        == MCPWriteTools.mergeNotATakeWords("pairings[0].second_take_id", "the second block's"), "\(id)")
            }
            for id in [missing, one.takes[2], two.takes[2], three.takes[0], hidden.takes[0], ""] {
                #expect(try await refusal(["carry_take_ids": .array([.string(one.takes[0]), .string(id)])])
                        == MCPWriteTools.mergeNotATakeWords("carry_take_ids[1]", "the two blocks'"), "\(id)")
            }
            let wrongOrder = try await call(connection, "merge_blocks", [
                "first_block_id": .string(two.block), "second_block_id": .string(one.block),
                "pairings": .array([pairing(two.takes[0], one.takes[0])]),
            ])
            #expect(text(wrongOrder) == "Refused: blocksNotAdjacent(first: \"\(two.block)\", second: \"\(one.block)\")")
            #expect(try await placements(h, note.id) == [one.block, two.block, three.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach: the rung, the second block decided first, hidden equal to missing

    /// Write new is too low for every new form (her ask raised at edit on the
    /// note). The SECOND block is decided before any entry is judged: beyond
    /// reach — even where the client names that block's real take — it answers
    /// exactly as a block naming nothing, the not-shared shape; in a note read
    /// only, the rung's words, exactly as the call naming no form says them. A hidden
    /// FIRST block is the one shape in every form.
    @Test func theRungDecidesAndTheSecondBlockIsDecidedBeforeAnyEntry() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let one = try block(h, in: note.id, "One.", others: ["One, again."])
            let two = try block(h, in: note.id, "Two.")
            let readOnly = try h.operations.createPost(title: "read only")
            let read = try block(h, in: readOnly.id, "Read.")
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try block(h, in: hiddenNote.id, "Hidden.", others: ["Hidden again."])
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .note, note.id))
            let forms: [[String: Value]] = [
                ["takes": .string("shown")],
                ["pairings": .array([pairing(one.takes[0], two.takes[0])])],
                ["carry_take_ids": .array([.string(one.takes[1])])],
            ]
            for form in forms {
                let low = try await call(writer, "merge_blocks", form.merging([
                    "first_block_id": .string(one.block), "second_block_id": .string(two.block)]) { a, _ in a })
                #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
                #expect(h.asks.value.last?.scopeKind == .note && h.asks.value.last?.rung == .edit)
            }
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .note, note.id))
            _ = try h.operations.grantMCPAccess(try h.client("editor").id, spec(.read, .note, readOnly.id))
            let missing = "00000000-0000-0000-0000-00000000FFFF"
            let notShared = MCPRefusalCopy.words(.notShared, .note)
            for second in [hidden, (block: missing, takes: [missing, missing])] {
                for form in [
                    ["pairings": .array([pairing(one.takes[0], second.takes[0])])],
                    ["pairings": .array([pairing(one.takes[0], two.takes[0])])],
                    ["carry_take_ids": .array([.string(second.takes[1])])],
                    ["takes": .string("shown")],
                ] as [[String: Value]] {
                    let answer = try await call(editor, "merge_blocks", form.merging([
                        "first_block_id": .string(one.block), "second_block_id": .string(second.block)]) { a, _ in a })
                    #expect(answer.isError == true && text(answer) == notShared, "\(form): \(text(answer))")
                }
            }
            for form in [["pairings": .array([pairing(one.takes[0], read.takes[0])])], [:]] as [[String: Value]] {
                let answer = try await call(editor, "merge_blocks", form.merging([
                    "first_block_id": .string(one.block), "second_block_id": .string(read.block)]) { a, _ in a })
                #expect(answer.isError == true && text(answer) == "This client may only read here.", "\(text(answer))")
            }
            for form in [["takes": .string("shown")], ["pairings": .array([pairing(hidden.takes[0], two.takes[0])])]]
                as [[String: Value]] {
                let hiddenFirst = try await call(editor, "merge_blocks", form.merging([
                    "first_block_id": .string(hidden.block), "second_block_id": .string(two.block)]) { a, _ in a })
                let missingFirst = try await call(editor, "merge_blocks", form.merging([
                    "first_block_id": .string(missing), "second_block_id": .string(two.block)]) { a, _ in a })
                #expect(hiddenFirst.isError == true && text(hiddenFirst) == text(missingFirst))
                #expect(text(hiddenFirst) == notShared)
            }
            #expect(try await placements(h, hiddenNote.id) == [hidden.block])
            #expect(try await placements(h, note.id) == [one.block, two.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            for connection in [writer, editor] { await h.hangUp(connection) }
        }
    }

    /// A once edit grant is spent by the landed act inside its transaction —
    /// and never by a refused one (an entry's refusal).
    @Test func aOnceGrantIsSpentByTheLandedActAndNeverByARefusedOne() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", nil)
            let clientID = try h.client("claude-code").id
            for form in ["shown", "pairings"] {
                let note = try h.operations.createPost(title: "ch \(form)")
                let one = try block(h, in: note.id, "One.", others: ["One, again."])
                let two = try block(h, in: note.id, "Two.")
                let spare = try h.operations.newBlock(in: note.id, text: "spare", registeringUndo: false)
                _ = try h.operations.grantMCPAccess(clientID, spec(.edit, .note, note.id, .once))
                let ends: [String: Value] = ["first_block_id": .string(one.block), "second_block_id": .string(two.block)]
                let refusedArgs = ends.merging([
                    "pairings": .array([pairing("00000000-0000-0000-0000-00000000FFFF", two.takes[0])])]) { a, _ in a }
                let landedArgs = form == "shown"
                    ? ends.merging(["takes": .string("shown")]) { a, _ in a }
                    : ends.merging(["pairings": .array([pairing(one.takes[1], two.takes[0], "space")])]) { a, _ in a }
                #expect(try await call(connection, "merge_blocks", refusedArgs).isError == true)
                let landed = try await call(connection, "merge_blocks", landedArgs)
                #expect(landed.isError != true, "\(form): the refused call spent nothing — \(text(landed))")
                let after = try await call(connection, "delete_block", ["block_id": .string(spare.block.id)])
                #expect(after.isError == true, "\(form) spent the once grant — one act means one act")
            }
            await h.hangUp(connection)
        }
    }
}
