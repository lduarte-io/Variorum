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

    // MARK: - The presets

    private func fanTexts(_ h: ServerHarness, _ blockID: String) async throws -> [String] {
        try await h.database.read { db in
            try String.fetchAll(db, sql: """
                SELECT working_text FROM variant WHERE block_id = ? AND deleted_at IS NULL AND status = 'active'
                ORDER BY fan_position, id
                """, arguments: [blockID])
        }
    }

    /// `takes: "top"` passed is the call without `takes`, byte for byte — on
    /// a block with one take and on a fanned one.
    @Test func topPassedIsTheCallWithoutTakes() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let lone = try block(h, in: note.id, "First half. Second half.")
            let fanned = try block(h, in: note.id, "One. Two.", others: ["Another take entirely.", ""])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let single = try await call(connection, "divide_block", [
                "block_id": .string(lone.block), "second_half_starts_with": .string("Second"), "takes": .string("top"),
            ])
            var after = try await placements(h, note.id)
            #expect(text(single) == """
                {"first_block_id":"\(lone.block)","kept_on_top":0,"note_id":"\(note.id)",\
                "second_block_id":"\(after[1])","stayed_behind":0}
                """)
            let kept = try await call(connection, "divide_block", [
                "block_id": .string(fanned.block), "second_half_starts_with": .string("Two."), "takes": .string("top"),
            ])
            after = try await placements(h, note.id)
            #expect(after.count == 4)
            #expect(text(kept) == """
                {"first_block_id":"\(after[2])","kept_on_top":1,"note_id":"\(note.id)",\
                "second_block_id":"\(after[3])","stayed_behind":1}
                """)
            #expect(h.receipts.value.map(\.act) == [.divide, .divide] && h.undoStack.topLabel == "claude-code's divide")
            await h.hangUp(connection)
        }
    }

    /// `takes: "bottom"` keeps the other takes on the second block, `"both"`
    /// copies them onto both; each answers its counts; ONE undo each, named
    /// for the client; a block with one take is the plain divide.
    @Test func bottomAndBothArrangeTheOtherTakesAndAnswerTheirCounts() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let below = try block(h, in: note.id, "One. Two.", others: ["Another take.", ""])
            let both = try block(h, in: note.id, "Three. Four.", others: ["Third, again.", ""])
            let lone = try block(h, in: note.id, "Five. Six.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))

            let kept = try json(try await call(connection, "divide_block", [
                "block_id": .string(below.block), "second_half_starts_with": .string("Two."), "takes": .string("bottom"),
            ]))
            #expect(Set(kept.keys) == ["note_id", "first_block_id", "second_block_id", "kept_below", "stayed_behind"])
            #expect(kept["kept_below"] as? Int == 1 && kept["stayed_behind"] as? Int == 1)
            let keptFirst = try #require(kept["first_block_id"] as? String)
            let keptSecond = try #require(kept["second_block_id"] as? String)
            #expect(try await fanTexts(h, keptFirst) == ["One."])
            #expect(try await fanTexts(h, keptSecond) == ["Two.", "Another take."])
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's divide")

            let copied = try json(try await call(connection, "divide_block", [
                "block_id": .string(both.block), "second_half_starts_with": .string("Four."), "takes": .string("both"),
            ]))
            #expect(Set(copied.keys) == ["note_id", "first_block_id", "second_block_id", "copied_to_both"])
            #expect(copied["copied_to_both"] as? Int == 2)
            let copiedFirst = try #require(copied["first_block_id"] as? String)
            let copiedSecond = try #require(copied["second_block_id"] as? String)
            #expect(try await fanTexts(h, copiedFirst) == ["Three.", "Third, again.", ""])
            #expect(try await fanTexts(h, copiedSecond) == ["Four.", "Third, again.", ""])

            for preset in ["bottom", "both"] {
                let plain = try json(try await call(connection, "divide_block", [
                    "block_id": .string(lone.block), "second_half_starts_with": .string("Six."),
                    "takes": .string(preset),
                ]))
                #expect(plain["first_block_id"] as? String == lone.block, "\(preset): the plain divide, in place")
                #expect((plain["kept_below"] ?? plain["copied_to_both"]) as? Int == 0)
                #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            }
            #expect(try await placements(h, note.id) == [keptFirst, keptSecond, copiedFirst, copiedSecond, lone.block])
            #expect(h.receipts.value.map(\.act) == [.divide, .divide, .divide, .divide])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: keptFirst, select: nil))
            await h.hangUp(connection)
        }
    }

    // MARK: - The per-take form

    /// Each named take placed — cut where its own words begin, whole to the
    /// first block, whole to the second — and a take not named left with the
    /// original; the answer counts each; ONE undo; on a block with one take,
    /// the plain divide in place (P-1166-5).
    @Test func thePerTakeFormPlacesEachNamedTake() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(
                h, in: note.id, "One. Two.", others: ["Alpha. Beta.", "Whole on top.", "Whole below.", "Left behind."])
            let lone = try block(h, in: note.id, "Five. Six.")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let landed = try await call(connection, "divide_block", [
                "block_id": .string(fanned.block),
                "cuts": .array([
                    .object(["take_id": .string(fanned.takes[0]), "second_half_starts_with": .string("Two.")]),
                    .object(["take_id": .string(fanned.takes[1]), "second_half_starts_with": .string("Beta.")]),
                    .object(["take_id": .string(fanned.takes[2]), "whole_on": .string("first")]),
                    .object(["take_id": .string(fanned.takes[3]), "whole_on": .string("second")]),
                ]),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(Set(answer.keys) == [
                "note_id", "first_block_id", "second_block_id", "cut", "whole_on_first", "whole_on_second",
                "stayed_behind",
            ])
            #expect(answer["cut"] as? Int == 2 && answer["whole_on_first"] as? Int == 1)
            #expect(answer["whole_on_second"] as? Int == 1 && answer["stayed_behind"] as? Int == 1)
            let first = try #require(answer["first_block_id"] as? String)
            let second = try #require(answer["second_block_id"] as? String)
            #expect(try await fanTexts(h, first) == ["One.", "Alpha.", "Whole on top."])
            #expect(try await fanTexts(h, second) == ["Two.", "Beta.", "Whole below."])
            #expect(try await placements(h, note.id) == [first, second, lone.block])
            #expect(h.receipts.value.first?.show == .note(noteID: note.id, blockID: first, select: nil))
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's divide")

            let plain = try json(try await call(connection, "divide_block", [
                "block_id": .string(lone.block),
                "cuts": .array([.object(["take_id": .string(lone.takes[0]), "second_half_starts_with": .string("Six.")])]),
            ]))
            #expect(plain["first_block_id"] as? String == lone.block && plain["cut"] as? Int == 1)
            #expect(plain["whole_on_first"] as? Int == 0 && plain["stayed_behind"] as? Int == 0)
            #expect(try await fanTexts(h, lone.block) == ["Five."])
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            #expect(try await placements(h, note.id) == [fanned.block, lone.block])
            await h.hangUp(connection)
        }
    }

    // MARK: - Refusals

    /// Every form refusal at the call door, before any decision — nothing
    /// read, written, asked or spent; a call with neither form is the call it
    /// always was, missing its words.
    @Test func theCallDoorSaysEveryFormRefusal() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(h, in: note.id, "One. Two.", others: ["Another take."])
            let connection = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.read, .note, note.id))
            let take = Value.string(fanned.takes[0])
            let other = Value.string(fanned.takes[1])
            let block = Value.string(fanned.block)
            func entry(_ fields: [String: Value]) -> Value { .object(fields) }
            let cases: [([String: Value], String)] = [
                (["block_id": block, "second_half_starts_with": .string("Two."),
                  "cuts": .array([entry(["take_id": take, "whole_on": .string("first")])])],
                 MCPWriteTools.divideMixedFormWords),
                (["block_id": block, "takes": .string("both"),
                  "cuts": .array([entry(["take_id": take, "whole_on": .string("first")])])],
                 MCPWriteTools.divideMixedFormWords),
                (["block_id": block, "cuts": .array([])], MCPWriteTools.divideNoEntriesWords),
                (["block_id": block, "cuts": .string("x")], "cuts must be an array."),
                (["block_id": block, "cuts": .array(Array(repeating: entry(["take_id": take, "whole_on": .string("first")]),
                                                         count: 201))],
                 "cuts holds at most 200 entries (this call named 201)."),
                (["block_id": block, "cuts": .array([.string("x")])],
                 "cuts[0] must be an object: {take_id, second_half_starts_with} or {take_id, whole_on}."),
                (["block_id": block, "cuts": .array([entry(["whole_on": .string("first")])])],
                 "cuts[0].take_id is required."),
                (["block_id": block, "cuts": .array([entry([
                    "take_id": take, "second_half_starts_with": .string("Two."), "whole_on": .string("first")])])],
                 "cuts[0] gives both second_half_starts_with and whole_on — an entry either cuts its take or sends "
                    + "it whole."),
                (["block_id": block, "cuts": .array([entry(["take_id": take])])],
                 "cuts[0] needs second_half_starts_with (where its take is cut) or whole_on (\"first\" or "
                    + "\"second\": the block it goes to whole)."),
                (["block_id": block, "cuts": .array([entry(["take_id": take, "whole_on": .string("middle")])])],
                 "cuts[0].whole_on must be \"first\" or \"second\"."),
                (["block_id": block, "cuts": .array([entry(["take_id": take, "second_half_starts_with": .string(" \n")])])],
                 "cuts[0].second_half_starts_with can't be blank: the words the second block begins with, quoted as "
                    + "they stand in the take."),
                (["block_id": block, "cuts": .array([
                    entry(["take_id": take, "second_half_starts_with": .string("Two.")]),
                    entry(["take_id": take, "whole_on": .string("second")])])],
                 "cuts[1].take_id names the same take as cuts[0] — each take goes in one entry."),
                (["block_id": block, "cuts": .array([
                    entry(["take_id": take, "whole_on": .string("first")]),
                    entry(["take_id": other, "whole_on": .string("first")])])],
                 "Every entry in cuts sends its take whole to the first block, so the other block would have no "
                    + "take — cut at least one take (second_half_starts_with), or send one whole to the other block."),
                (["block_id": block, "cuts": .array([entry(["take_id": take, "whole_on": .string("second")])])],
                 "Every entry in cuts sends its take whole to the second block, so the other block would have no "
                    + "take — cut at least one take (second_half_starts_with), or send one whole to the other block."),
                (["block_id": block, "second_half_starts_with": .string("Two."), "takes": .string("middle")],
                 MCPWriteTools.divideTakesWords),
                (["block_id": block], "second_half_starts_with is required."),
                (["block_id": block, "takes": .string("bottom")], "second_half_starts_with is required."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "divide_block", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(text(refused))")
            }
            // The published schema, at the depth it describes: an undeclared
            // key inside an entry (VX-606), and a null character in an
            // entry's id (VX-396).
            let undeclared = try await call(connection, "divide_block", [
                "block_id": block, "cuts": .array([entry(["take_id": take, "whole_on": .string("first"), "colour": .string("red")])]),
            ])
            #expect(undeclared.isError == true && text(undeclared).hasPrefix("cuts[0].colour isn't an argument"),
                    "\(text(undeclared))")
            let nul = try await call(connection, "divide_block", [
                "block_id": block, "cuts": .array([entry(["take_id": .string("x\u{0}y"), "whole_on": .string("first")])]),
            ])
            #expect(nul.isError == true && text(nul).hasPrefix("cuts[0].take_id holds a null character"), "\(text(nul))")
            #expect(h.asks.value.isEmpty, "no form refusal raised an ask")
            #expect(try await placements(h, note.id) == [fanned.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    /// An entry's own refusals, said once the block was allowed, each in its
    /// path's words: a take that is not one of the block's — an id naming
    /// nothing, an archived take of this block and a take of a hidden note
    /// all byte-identical —, an empty take, quoted words found nowhere, more
    /// than once, at the take's start (or after only spaces), or beginning
    /// inside a character. Nothing written.
    @Test func anEntrysOwnRefusalsAreSaidInItsWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(
                h, in: note.id, "One. Two.",
                others: ["", "again and again.", "  Spaced start.", "Cafe\u{301} au lait.", "Set aside."])
            try h.operations.archiveVariant(fanned.takes[5])
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try block(h, in: hiddenNote.id, "Hidden words.", others: ["Hidden again."])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            func refusal(_ entry: [String: Value]) async throws -> String {
                let answer = try await call(connection, "divide_block", [
                    "block_id": .string(fanned.block),
                    "cuts": .array([
                        .object(["take_id": .string(fanned.takes[0]), "second_half_starts_with": .string("Two.")]),
                        .object(entry),
                    ]),
                ])
                #expect(answer.isError == true)
                return text(answer)
            }
            let notATake = MCPWriteTools.divideNotATakeWords("cuts[1]")
            for id in ["00000000-0000-0000-0000-00000000FFFF", fanned.takes[5], hidden.takes[1]] {
                #expect(try await refusal(["take_id": .string(id), "whole_on": .string("first")]) == notATake)
            }
            #expect(try await refusal(["take_id": .string(fanned.takes[1]), "whole_on": .string("second")])
                    == MCPWriteTools.divideEmptyTakeWords("cuts[1]"))
            #expect(try await refusal(["take_id": .string(fanned.takes[2]), "second_half_starts_with": .string("Nowhere")])
                    == MCPWriteTools.divideEntryNowhereWords("cuts[1]"))
            #expect(try await refusal(["take_id": .string(fanned.takes[2]), "second_half_starts_with": .string("again")])
                    == MCPWriteTools.divideEntrySeveralWords("cuts[1]"))
            #expect(try await refusal(["take_id": .string(fanned.takes[2]), "second_half_starts_with": .string("again and")])
                    == MCPWriteTools.divideEntryBeginsWords("cuts[1]"))
            #expect(try await refusal(["take_id": .string(fanned.takes[3]), "second_half_starts_with": .string("Spaced")])
                    == MCPWriteTools.divideEntryBeginsWords("cuts[1]"))
            #expect(try await refusal(["take_id": .string(fanned.takes[4]), "second_half_starts_with": .string("\u{301} au")])
                    == "cuts[1].second_half_starts_with begins inside a character (a letter and its accent, an emoji) — "
                    + "quote whole characters. Nothing was written.")
            #expect(try await placements(h, note.id) == [fanned.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach: the rung, hidden equal to missing, the once grant

    /// Write new is too low for either form (her ask raised at edit on the
    /// note); a block beyond reach answers exactly as an id naming nothing.
    @Test func theEditRungDecidesAndAHiddenBlockIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "ch 1")
            let fanned = try block(h, in: note.id, "One. Two.", others: ["Another take."])
            let hiddenNote = try h.operations.createPost(title: "hidden")
            let hidden = try block(h, in: hiddenNote.id, "Hidden. Words.", others: ["Hidden again."])
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .note, note.id))
            let forms: [[String: Value]] = [
                ["second_half_starts_with": .string("Two."), "takes": .string("both")],
                ["cuts": .array([.object(["take_id": .string(fanned.takes[0]), "second_half_starts_with": .string("Two.")]),
                                 .object(["take_id": .string(fanned.takes[1]), "whole_on": .string("second")])])],
            ]
            for form in forms {
                let low = try await call(writer, "divide_block", form.merging(["block_id": .string(fanned.block)]) { a, _ in a })
                #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
                #expect(h.asks.value.last?.scopeKind == .note && h.asks.value.last?.rung == .edit)
            }
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .note, note.id))
            let hiddenForms: [[String: Value]] = [
                ["second_half_starts_with": .string("Words."), "takes": .string("bottom")],
                ["cuts": .array([.object(["take_id": .string(hidden.takes[0]), "second_half_starts_with": .string("Words.")])])],
            ]
            for form in hiddenForms {
                let hiddenAnswer = try await call(editor, "divide_block", form.merging(["block_id": .string(hidden.block)]) { a, _ in a })
                let missingAnswer = try await call(editor, "divide_block", form.merging([
                    "block_id": .string("00000000-0000-0000-0000-00000000FFFF")]) { a, _ in a })
                #expect(hiddenAnswer.isError == true && text(hiddenAnswer) == text(missingAnswer))
                #expect(text(hiddenAnswer) == MCPRefusalCopy.words(.notShared, .note))
            }
            #expect(try await placements(h, hiddenNote.id) == [hidden.block])
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            for connection in [writer, editor] { await h.hangUp(connection) }
        }
    }

    /// A once edit grant is spent by the landed act inside its transaction —
    /// and never by a refused one (an entry's refusal, a seal).
    @Test func aOnceGrantIsSpentByTheLandedActAndNeverByARefusedOne() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", nil)
            let clientID = try h.client("claude-code").id
            for form in ["bottom", "cuts"] {
                let note = try h.operations.createPost(title: "ch \(form)")
                let fanned = try block(h, in: note.id, "One. Two.", others: ["Another take."])
                let spare = try h.operations.newBlock(in: note.id, text: "spare", registeringUndo: false)
                _ = try h.operations.grantMCPAccess(clientID, spec(.edit, .note, note.id, .once))
                let refusedArgs: [String: Value] = form == "bottom"
                    ? ["block_id": .string(fanned.block), "second_half_starts_with": .string("Nowhere"),
                       "takes": .string("bottom")]
                    : ["block_id": .string(fanned.block), "cuts": .array([
                        .object(["take_id": .string(fanned.takes[0]), "second_half_starts_with": .string("Nowhere")])])]
                let landedArgs: [String: Value] = form == "bottom"
                    ? ["block_id": .string(fanned.block), "second_half_starts_with": .string("Two."),
                       "takes": .string("bottom")]
                    : ["block_id": .string(fanned.block), "cuts": .array([
                        .object(["take_id": .string(fanned.takes[0]), "second_half_starts_with": .string("Two.")]),
                        .object(["take_id": .string(fanned.takes[1]), "whole_on": .string("second")])])]
                #expect(try await call(connection, "divide_block", refusedArgs).isError == true)
                let landed = try await call(connection, "divide_block", landedArgs)
                #expect(landed.isError != true, "\(form): the refused call spent nothing — \(text(landed))")
                let after = try await call(connection, "delete_block", ["block_id": .string(spare.block.id)])
                #expect(after.isError == true, "\(form) spent the once grant — one act means one act")
            }
            await h.hangUp(connection)
        }
    }
}
