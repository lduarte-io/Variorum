import Foundation
import GRDB
import Testing

@testable import VariorumCore
@testable import VariorumMCP

/// **What an AI client reads for a deleted tag's term** (VX-1327; PROVISIONAL
/// P-1323-D5; notes/plans/vx-1323/design.md D-8). Every answer that carries a
/// rule or a lane's rule reads it through `MCPBookFacts.encode`: a live tag is
/// `{"tag": path}` (a copy a sync fold retired by its survivor's path), and a
/// term whose tag is deleted, unknown or the dead term `""` is ONE key,
/// `{"deleted_tag": {"id": the stored id, "name": the path it had or null}}`.
///
/// RED ON OLD by construction (VX-1327's confirm pin): the old encoder read
/// every such term as `{"tag": null}`, so no `deleted_tag` key existed and each
/// `deleted_tag` expectation below fails there. One store, rows written raw.
@Suite("VX-1327 — the wire reads a deleted tag's term with the name it had")
struct MCPDeletedTagTermReadTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let now = Date(timeIntervalSince1970: 1_782_864_000)

    /// garden (live), walk (deleted), hike (deleted, then retired into by a
    /// copy `h2`), "ghost" (no row here).
    private func world(querySpec: RuleTerm, lanes: [GatheringLanes.Lane]? = nil, kind: ReadingKind = .book)
        throws -> AppDatabase
    {
        let store = try AppDatabase.inMemory()
        try store.write { db in
            for (id, path) in [("g", "garden"), ("w", "outdoors/walk"), ("h", "hike"), ("h2", "hike-copy")] {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [id, path, path, Self.stamp, Self.stamp])
            }
            try db.execute(sql: "UPDATE tag SET deleted_at = ? WHERE id IN ('w', 'h')", arguments: [Self.stamp])
            try db.execute(sql: "UPDATE tag SET deleted_at = ?, folded_into = 'h' WHERE id = 'h2'", arguments: [Self.stamp])
            try Reading(
                id: "r", name: "the reading", kind: kind, querySpec: try RuleGrammar.encode(querySpec),
                lanes: try lanes.map { try GatheringLanes.encode($0) } ?? nil,
                createdAt: Self.now, updatedAt: Self.now
            ).insert(db)
        }
        return store
    }

    private func deleted(_ term: Any?) -> [String: Any]? {
        (term as? [String: Any])?[MCPBookFacts.deletedTagKey] as? [String: Any]
    }

    @Test func aDeletedTagsTermIsOneKeyWithTheNameItHad() throws {
        let store = try world(querySpec: .or([.tag("g"), .tag("w")]))
        let facts = try store.read { try MCPBookFacts.facts($0, readingID: "r") }
        let terms = try #require((facts["rule"] as? [String: Any])?["or"] as? [Any])
        #expect((terms[0] as? [String: Any])?["tag"] as? String == "garden", "a live tag still reads by its path")
        let dead = try #require(deleted(terms[1]), "the deleted term is {\"deleted_tag\": …}, not {\"tag\": null}")
        #expect(dead["id"] as? String == "w")
        #expect(dead["name"] as? String == "outdoors/walk", "the name is the path the dead row holds")
        #expect((terms[1] as? [String: Any])?.count == 1 && (terms[1] as? [String: Any])?["tag"] == nil,
                "one key: the old {\"tag\": null} is gone")
    }

    @Test func anUnknownIdTheDeadTermAndARetiredCopyOfADeletedTag() throws {
        let store = try world(querySpec: .and([.tag("ghost"), .not(.tag("")), .tag("h2")]))
        let facts = try store.read { try MCPBookFacts.facts($0, readingID: "r") }
        let terms = try #require((facts["rule"] as? [String: Any])?["and"] as? [Any])
        let ghost = try #require(deleted(terms[0]))
        #expect(ghost["id"] as? String == "ghost" && ghost["name"] is NSNull, "no row here: the name is null")
        let empty = try #require(deleted((terms[1] as? [String: Any])?["not"]), "nested under not")
        #expect(empty["id"] as? String == "" && empty["name"] is NSNull, "the dead term \"\" reads with an empty id")
        let retired = try #require(deleted(terms[2]))
        #expect(retired["id"] as? String == "h2", "the STORED id, so it can be sent back as read")
        #expect(retired["name"] as? String == "hike", "a copy retired into a deleted tag reads as that tag's path")
    }

    @Test func aLanesRuleReadsTheSameWay() throws {
        let store = try world(
            querySpec: .or([.tag("g"), .tag("w")]),
            lanes: [GatheringLanes.Lane(rule: .tag("w")), GatheringLanes.Lane(name: "beds", rule: .tag("g"))],
            kind: .gathering)
        let lanes = try store.read { try MCPBookFacts.lanes($0, readingID: "r") }
        #expect(lanes.count == 2)
        let dead = try #require(deleted(lanes[0]["rule"]))
        #expect(dead["id"] as? String == "w" && dead["name"] as? String == "outdoors/walk")
        #expect(lanes[0]["name"] == nil, "a lane's name only when one is set")
        #expect((lanes[1]["rule"] as? [String: Any])?["tag"] as? String == "garden")
        #expect(lanes[1]["name"] as? String == "beds")
    }

    @Test func theOutflowStillListsLiveTagsOnly() throws {
        let store = try AppDatabase.inMemory()
        try store.write { db in
            for (id, path) in [("g", "garden"), ("w", "walk")] {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [id, path, path, Self.stamp, Self.stamp])
            }
            try db.execute(sql: "UPDATE tag SET deleted_at = ? WHERE id = 'w'", arguments: [Self.stamp])
            try Reading(
                id: "r", name: "notebook", kind: .book, autoTagIds: Reading.encodeOutflow(["w", "g"]),
                createdAt: Self.now, updatedAt: Self.now
            ).insert(db)
        }
        let facts = try store.read { try MCPBookFacts.facts($0, readingID: "r") }
        #expect(facts["outflow"] as? [String] == ["garden"], "the outflow's read is unchanged by this batch")
    }
}
