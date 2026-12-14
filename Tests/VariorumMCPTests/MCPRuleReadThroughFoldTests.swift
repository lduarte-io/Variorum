import Foundation
import GRDB
import Testing

@testable import VariorumCore
@testable import VariorumMCP

/// The wire's rule read (`MCPBookFacts` — `list_books`' rule, outflow and
/// lanes) names a tag a sync fold retired by its SURVIVOR's path, as every
/// face does (notes/plans/vx-1186/design.md §7): a client reading a rule
/// sees the tag that stands, never the dead term, and sending the rule back
/// writes the survivor (the wire takes paths). One store, the fold's rows
/// written raw.
@Suite("VX-1186 — the wire reads a retired tag's term as its survivor's path")
struct MCPRuleReadThroughFoldTests {
    @Test func theRuleTheOutflowAndTheLanesNameTheSurvivor() throws {
        let store = try AppDatabase.inMemory()
        let now = Date(timeIntervalSince1970: 1_782_864_000)
        try store.write { db in
            let stamp = "2026-12-01T00:00:00.000Z"
            for (id, path) in [("k", "walk"), ("r", "walk-copy"), ("g", "garden"), ("d", "gone")] {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [id, path, path, stamp, stamp])
            }
            try db.execute(sql: "UPDATE tag SET deleted_at = ?, folded_into = 'k' WHERE id = 'r'", arguments: [stamp])
            try db.execute(sql: "UPDATE tag SET deleted_at = ? WHERE id = 'd'", arguments: [stamp])
            try Reading(
                id: "board", name: "the board", kind: .gathering,
                querySpec: try RuleGrammar.encode(.or([.tag("r"), .not(.tag("g")), .tag("d")])),
                lanes: try GatheringLanes.encode([GatheringLanes.Lane(rule: .tag("r"))]),
                createdAt: now, updatedAt: now
            ).insert(db)
            try Reading(
                id: "book", name: "walks", kind: .book, autoTagIds: Reading.encodeOutflow(["r", "g"]),
                createdAt: now, updatedAt: now
            ).insert(db)
        }
        let (board, book, lanes) = try store.read { db in
            (try MCPBookFacts.facts(db, readingID: "board"), try MCPBookFacts.facts(db, readingID: "book"),
             try MCPBookFacts.lanes(db, readingID: "board"))
        }
        let rule = try #require(board["rule"] as? [String: Any])
        let terms = try #require(rule["or"] as? [Any])
        #expect((terms[0] as? [String: Any])?["tag"] as? String == "walk", "the retired copy reads as its survivor's path")
        #expect(((terms[1] as? [String: Any])?["not"] as? [String: Any])?["tag"] as? String == "garden")
        let deleted = (terms[2] as? [String: Any])?[MCPBookFacts.deletedTagKey] as? [String: Any]
        #expect(deleted?["id"] as? String == "d" && deleted?["name"] as? String == "gone",
                "a deleted tag's term is not a survivor's: it reads as the deleted term with the name it had")
        #expect(book["outflow"] as? [String] == ["walk", "garden"], "the tagging list names the survivor")
        #expect(lanes.count == 1)
        #expect(lanes.first?["heading"] as? String == "walk")
        #expect((lanes.first?["rule"] as? [String: Any])?["tag"] as? String == "walk")
    }
}
