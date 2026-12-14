import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// A DELETED TAG'S TERM, TAKEN BACK (P-1323-D6), end to end over the socket. A
// client that read `{"deleted_tag": {"id", "name"}}` may send it back to
// `set_book_rule` or `set_gathering_lanes` exactly as read: it is kept as the
// same stored id only where the reading's STORED rule (or stored lanes) holds
// that id as a term that does not resolve live. Any other id — another
// reading's, an unknown one, a live tag's — refuses in one sentence naming the
// term's place, and nothing is written; `create_gathering` refuses every such
// term (a new gathering holds none). The undo of a landed write puts the
// earlier value back byte for byte.
//
// RED ON OLD: the old parser refused the key outright ("… names an unknown term
// \"deleted_tag\"."), so every landed arm below fails there and every refusal
// arm fails on its words; the act's own check is proven by its behavioural
// reverts (notes/plans/vx-1323-execution-plan.md).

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

/// An answer as the wire's own `Value`, so a part of it can be sent back as is.
private func answer(_ result: (content: [Tool.Content], isError: Bool?)) throws -> Value {
    try JSONDecoder().decode(Value.self, from: Data(text(result).utf8))
}

private func deletedTerm(_ id: String, name: Value? = nil) -> Value {
    var term: [String: Value] = ["id": .string(id)]
    if let name { term["name"] = name }
    return .object([MCPBookFacts.deletedTagKey: .object(term)])
}

@Suite("VX-1327 — a deleted tag's term, sent back over the door", .serialized)
struct MCPDeletedTagTermServerTests {
    /// Home: walk (deleted), hike (deleted), garden (live).
    ///   · "Walks" — a book collecting `walk or garden`;
    ///   · "Gone"  — a book collecting `walk` alone;
    ///   · "Board" — a gathering, rule `garden or walk`, lanes [walk · "Beds": garden];
    ///   · "Hikes" — a book collecting `hike` (the only reading holding it).
    private struct World {
        let walk: String, hike: String, garden: String
        let walks: String, gone: String, board: String, hikes: String
    }

    private func world(_ h: ServerHarness) throws -> World {
        let ops = h.operations
        let walk = try ops.createTag(name: "walk").id
        let hike = try ops.createTag(name: "hike").id
        let garden = try ops.createTag(name: "garden").id
        let walks = try ops.createReading(
            name: "Walks", kind: .book, querySpec: try RuleGrammar.encode(.or([.tag(walk), .tag(garden)]))).id
        let gone = try ops.createReading(name: "Gone", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk))).id
        let board = try ops.createReading(
            name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.or([.tag(garden), .tag(walk)]))).id
        try ops.setGatheringLanes(board, lanes: [.init(rule: .tag(walk)), .init(name: "Beds", rule: .tag(garden))])
        let hikes = try ops.createReading(name: "Hikes", kind: .book, querySpec: try RuleGrammar.encode(.tag(hike))).id
        try ops.deleteTag(walk, removing: .empty)
        try ops.deleteTag(hike, removing: .empty)
        return World(walk: walk, hike: hike, garden: garden, walks: walks, gone: gone, board: board, hikes: hikes)
    }

    private func column(_ h: ServerHarness, _ column: String, _ id: String) throws -> String? {
        try h.database.read { try String.fetchOne($0, sql: "SELECT \(column) FROM reading WHERE id = ?", arguments: [id]) }
    }

    private func tagCount(_ h: ServerHarness) throws -> Int? {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM tag") }
    }

    private func readingCount(_ h: ServerHarness) throws -> Int? {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM reading") }
    }

    private func listed(_ connection: HarnessConnection, _ id: String) async throws -> [String: Value] {
        let books = try answer(try await call(connection, "list_books", [:])).objectValue?["books"]?.arrayValue ?? []
        return try #require(books.compactMap(\.objectValue).first { $0["id"]?.stringValue == id })
    }

    // MARK: - set_book_rule

    @Test func aRuleReadAndSentBackUnchangedLandsAsANoOp() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let row = try await listed(connection, w.walks)
            let rule = try #require(row["rule"])
            let read = rule.objectValue?["or"]?.arrayValue?.first?.objectValue?[MCPBookFacts.deletedTagKey]?.objectValue
            #expect(read?["id"]?.stringValue == w.walk && read?["name"]?.stringValue == "walk", "the read: \(rule)")
            #expect(row["collecting"]?.boolValue == true, "garden still collects")
            let before = try column(h, "query_spec", w.walks)

            let sent = try await call(connection, "set_book_rule", ["book_id": .string(w.walks), "rule": rule])
            #expect(sent.isError != true, "\(text(sent))")
            let said = try answer(sent).objectValue
            #expect(said?["changed"]?.boolValue == false, "sent back as read: nothing to change")
            #expect(said?["rule"] == rule, "the answer reads the rule exactly as list_books did")
            #expect(try column(h, "query_spec", w.walks) == before, "the stored rule's bytes are untouched")
            #expect(h.undoStack.depth == 0, "nothing to undo")
            await h.hangUp(connection)
        }
    }

    @Test func aRuleChangedAroundTheLeftoverKeepsItsStoredIDAndTheUndoPutsItBack() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let before = try column(h, "query_spec", w.walks)

            let sent = try await call(connection, "set_book_rule", [
                "book_id": .string(w.walks),
                "rule": .object(["or": .array([
                    deletedTerm(w.walk, name: .string("walk")), .object(["tag": .string("garden")]),
                    .object(["star": .bool(true)]),
                ])]),
            ])
            #expect(sent.isError != true, "\(text(sent))")
            #expect(try answer(sent).objectValue?["changed"]?.boolValue == true)
            let stored = try #require(try column(h, "query_spec", w.walks))
            #expect(RuleGrammar.decode(stored) == RuleTerm.or([.tag(w.walk), .tag(w.garden), .star]),
                    "the leftover is stored as the SAME id it was")
            #expect(h.undoStack.topLabel == "claude-code's book rule")

            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's book rule")
            #expect(try column(h, "query_spec", w.walks) == before, "the undo restores the earlier rule byte for byte")
            await h.hangUp(connection)
        }
    }

    @Test func anIDTheStoredRuleDoesNotHoldRefusesAndWritesNothing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let rule = try column(h, "query_spec", w.walks)
            let outflow = try column(h, "auto_tag_ids", w.walks)
            let tags = try tagCount(h)

            // Another reading's deleted tag, an id naming nothing, the dead
            // term no stored rule here holds, and a LIVE tag's id: one sentence,
            // the place alone — and nothing minted beside it, nothing written.
            for (id, place) in [(w.hike, "rule.or[1].deleted_tag"), ("nowhere", "rule.or[1].deleted_tag"),
                                ("", "rule.or[1].deleted_tag"), (w.garden, "rule.or[1].deleted_tag")] {
                let refused = try await call(connection, "set_book_rule", [
                    "book_id": .string(w.walks), "outflow": .array([.string("fresh")]),
                    "rule": .object(["or": .array([.object(["tag": .string("brand-new")]), deletedTerm(id)])]),
                ])
                #expect(refused.isError == true && text(refused) == MCPBookFacts.deletedTagNotHeldWords(place),
                        "\(id): \(text(refused))")
            }
            #expect(try column(h, "query_spec", w.walks) == rule)
            #expect(try column(h, "auto_tag_ids", w.walks) == outflow)
            #expect(try tagCount(h) == tags, "no path the refused call named was minted")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func theCollectingFactSaysWhetherTheRuleCanStillCollect() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            #expect(try await listed(connection, w.gone)["collecting"]?.boolValue == false,
                    "a book whose rule names only a deleted tag is not collecting (VX-1295)")
            #expect(try await listed(connection, w.walks)["collecting"]?.boolValue == true)
            await h.hangUp(connection)
        }
    }

    /// Two DIFFERENT deleted tags' terms in one rule. The door lists the
    /// sent-back terms in its parse's order and the act takes them in its
    /// mapping's order, so each place receives the id the client named THERE:
    /// read and sent back in order, a no-op. The act checks each id against
    /// the stored rule's dead ids as a SET, never by position: sent back with
    /// the two swapped, the call lands and stores each id where the client put
    /// it (the stored rule changes; both ids stay ids it already held), and
    /// the undo puts the earlier bytes back. RED under R-C-1 (the act taking
    /// them in the reverse order): both arms swap.
    @Test func twoDeletedTermsRideInTheOrderTheClientNamesThem() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let walk = try ops.createTag(name: "walk").id
            let hike = try ops.createTag(name: "hike").id
            let garden = try ops.createTag(name: "garden").id
            let both = try ops.createReading(
                name: "Both", kind: .book,
                querySpec: try RuleGrammar.encode(.or([.tag(walk), .tag(garden), .not(.tag(hike))]))).id
            try ops.deleteTag(walk, removing: .empty)
            try ops.deleteTag(hike, removing: .empty)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let rule = try #require(try await listed(connection, both)["rule"])
            let terms = try #require(rule.objectValue?["or"]?.arrayValue)
            let walkTerm = try #require(terms.first?.objectValue?[MCPBookFacts.deletedTagKey], "\(rule)")
            let hikeTerm = try #require(
                terms.last?.objectValue?["not"]?.objectValue?[MCPBookFacts.deletedTagKey], "\(rule)")
            #expect(walkTerm.objectValue?["id"]?.stringValue == walk && hikeTerm.objectValue?["id"]?.stringValue == hike)
            let before = try column(h, "query_spec", both)

            let same = try await call(connection, "set_book_rule", ["book_id": .string(both), "rule": rule])
            #expect(same.isError != true, "\(text(same))")
            #expect(try answer(same).objectValue?["changed"]?.boolValue == false, "sent back in order: nothing to change")
            #expect(try column(h, "query_spec", both) == before)
            #expect(h.undoStack.depth == 0)

            let swapped = try await call(connection, "set_book_rule", [
                "book_id": .string(both),
                "rule": .object(["or": .array([
                    .object([MCPBookFacts.deletedTagKey: hikeTerm]),
                    .object(["tag": .string("garden")]),
                    .object(["not": .object([MCPBookFacts.deletedTagKey: walkTerm])]),
                ])]),
            ])
            #expect(swapped.isError != true, "\(text(swapped))")
            #expect(try answer(swapped).objectValue?["changed"]?.boolValue == true, "\(text(swapped))")
            let stored = try #require(try column(h, "query_spec", both))
            #expect(RuleGrammar.decode(stored) == RuleTerm.or([.tag(hike), .tag(garden), .not(.tag(walk))]),
                    "each place stores the id the client named there")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's book rule")
            #expect(try column(h, "query_spec", both) == before, "the undo restores the earlier rule byte for byte")
            await h.hangUp(connection)
        }
    }

    // MARK: - set_gathering_lanes

    @Test func lanesReadAndSentBackAreANoOpAndAChangeAroundTheLeftoverKeepsIt() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let read = try #require(try await listed(connection, w.board)["lanes"]?.arrayValue)
            let dead = read.first?.objectValue?["rule"]?.objectValue?[MCPBookFacts.deletedTagKey]?.objectValue
            #expect(dead?["id"]?.stringValue == w.walk && dead?["name"]?.stringValue == "walk", "\(read)")
            let asRead: [Value] = read.compactMap(\.objectValue).map { lane in
                var sent: [String: Value] = ["rule": lane["rule"] ?? .null]
                if let name = lane["name"] { sent["name"] = name }
                return .object(sent)
            }
            let before = try column(h, "lanes", w.board)

            let same = try await call(connection, "set_gathering_lanes", ["book_id": .string(w.board), "lanes": .array(asRead)])
            #expect(same.isError != true, "\(text(same))")
            #expect(try answer(same).objectValue?["changed"]?.boolValue == false)
            #expect(try column(h, "lanes", w.board) == before)
            #expect(h.undoStack.depth == 0)

            let swapped = try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.board), "lanes": .array(asRead.reversed()),
            ])
            #expect(swapped.isError != true, "\(text(swapped))")
            let lanes = GatheringLanes.decode(try column(h, "lanes", w.board))
            #expect(lanes.map(\.rule) == [RuleTerm.tag(w.garden), RuleTerm.tag(w.walk)],
                    "the leftover lane moved, its stored id kept")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's gathering lanes")
            #expect(try column(h, "lanes", w.board) == before, "the undo restores the lanes byte for byte")

            let refused = try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.board),
                "lanes": .array([.string("garden"), .object(["rule": deletedTerm(w.hike)])]),
            ])
            #expect(refused.isError == true
                    && text(refused) == MCPBookFacts.deletedTagNotHeldWords("lanes[1].rule.deleted_tag"),
                    "\(text(refused))")
            #expect(try column(h, "lanes", w.board) == before)
            await h.hangUp(connection)
        }
    }

    // MARK: - create_gathering, the closed object, and the blank path

    @Test func createGatheringRefusesEveryDeletedTermAndMintsNothing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let readings = try readingCount(h)
            let inRule = try await call(connection, "create_gathering", [
                "name": .string("Again"), "wing_id": .string(""), "rule": deletedTerm(w.walk),
            ])
            #expect(inRule.isError == true && text(inRule) == MCPBookFacts.deletedTagNotHeldWords("rule.deleted_tag"),
                    "\(text(inRule))")
            let inLanes = try await call(connection, "create_gathering", [
                "name": .string("Again"), "wing_id": .string(""), "rule": .object(["tag": .string("garden")]),
                "lanes": .array([.object(["rule": deletedTerm(w.walk)])]),
            ])
            #expect(inLanes.isError == true
                    && text(inLanes) == MCPBookFacts.deletedTagNotHeldWords("lanes[0].rule.deleted_tag"),
                    "\(text(inLanes))")
            #expect(try readingCount(h) == readings)
            await h.hangUp(connection)
        }
    }

    @Test func theTermIsAClosedObjectAndABlankPathRefusesAtTheParse() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let rule = try column(h, "query_spec", w.walks)
            let shapes: [Value] = [
                .object([MCPBookFacts.deletedTagKey: .object(["id": .string(w.walk), "path": .string("walk")])]),
                .object([MCPBookFacts.deletedTagKey: .object(["name": .string("walk")])]),
                .object([MCPBookFacts.deletedTagKey: .object(["id": .string(w.walk), "name": .int(5)])]),
                .object([MCPBookFacts.deletedTagKey: .string(w.walk)]),
            ]
            for shape in shapes {
                let refused = try await call(connection, "set_book_rule", ["book_id": .string(w.walks), "rule": shape])
                #expect(refused.isError == true && text(refused) == MCPBookFacts.deletedTagShapeWords("rule.deleted_tag"),
                        "\(shape): \(text(refused))")
            }
            // A path blank once its `#` is dropped refuses at the parse, in the
            // blank path's own words (it never reaches the act as `""`).
            for blank in ["#", "# "] {
                let refused = try await call(connection, "set_book_rule", [
                    "book_id": .string(w.walks), "rule": .object(["tag": .string(blank)]),
                ])
                #expect(refused.isError == true && text(refused) == "rule.tag must be a tag's path, e.g. \"percy/pt-en\".",
                        "\(blank): \(text(refused))")
            }
            // A name sent as null is the read's own shape for an unknown name.
            let nullName = try await call(connection, "set_book_rule", [
                "book_id": .string(w.walks),
                "rule": .object(["or": .array([deletedTerm(w.walk, name: .null), .object(["tag": .string("garden")])])]),
            ])
            #expect(nullName.isError != true, "\(text(nullName))")
            if nullName.isError != true {
                #expect(try answer(nullName).objectValue?["changed"]?.boolValue == false, "sent back as read")
            }
            #expect(try column(h, "query_spec", w.walks) == rule)
            await h.hangUp(connection)
        }
    }
}
