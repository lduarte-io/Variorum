import Foundation
import GRDB
import Testing

@testable import VariorumCore
@testable import VariorumMCP

/// **`collecting` told honestly** (VX-1295's wire half; notes/plans/vx-1323/
/// design.md D-8). `list_books` — and `set_book_rule`'s answer — say a book is
/// collecting only where an applying act can still bring a note in
/// (`RuleGrammar.collects`, a term dead where its fold class does not resolve
/// live) beside the standing conditions (a readable rule, not finished, not
/// archived). A rule made only of exclusions does not collect (PROVISIONAL
/// P-1323-D7).
///
/// RED ON OLD by behavioural revert (the record's R-B5-4): the old fact read
/// only the standing conditions, so every rule below with a readable rule on an
/// open book answered `collecting: true` — the dead-only rule, `garden and
/// walk` with walk deleted, the rule of exclusions and the contradiction
/// through a retired copy fail there; the controls stay green.
@Suite("VX-1295 — the wire's collecting fact reads whether the rule can still collect")
struct MCPCollectingFactTests {
    private static let stamp = "2026-12-01T00:00:00.000Z"
    private static let now = Date(timeIntervalSince1970: 1_782_864_000)

    /// garden (live), walk (deleted), k (live) and r (a copy retired into k).
    private func collecting(
        _ rule: RuleTerm?, querySpec: String? = nil, locked: Bool = false, archived: Bool = false
    ) throws -> Bool? {
        let store = try AppDatabase.inMemory()
        try store.write { db in
            for (id, path) in [("garden", "garden"), ("walk", "walk"), ("k", "outdoors"), ("r", "outdoors-copy")] {
                try db.execute(
                    sql: "INSERT INTO tag (id, name, path, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [id, path, path, Self.stamp, Self.stamp])
            }
            try db.execute(sql: "UPDATE tag SET deleted_at = ? WHERE id = 'walk'", arguments: [Self.stamp])
            try db.execute(sql: "UPDATE tag SET deleted_at = ?, folded_into = 'k' WHERE id = 'r'", arguments: [Self.stamp])
            try Reading(
                id: "b", name: "the book", kind: .book, querySpec: try querySpec ?? RuleGrammar.encode(rule),
                locked: locked, archivedAt: archived ? Self.now : nil, createdAt: Self.now, updatedAt: Self.now
            ).insert(db)
        }
        return try store.read { try MCPBookFacts.facts($0, readingID: "b") }["collecting"] as? Bool
    }

    @Test func aRuleThatCanNoLongerCollectSaysSo() throws {
        #expect(try collecting(RuleTerm.tag("walk")) == false, "a rule naming only a deleted tag")
        #expect(try collecting(RuleTerm.and([.tag("garden"), .tag("walk")])) == false, "garden and walk, walk deleted")
        #expect(try collecting(RuleTerm.or([.tag("walk"), .star])) == true, "walk or star, walk deleted: the star still collects")
        #expect(try collecting(RuleTerm.not(.tag("garden"))) == false,
                "a rule made only of exclusions (P-1323-D7): the only tagging it hears makes it false")
    }

    @Test func aDeadTermIsDecidedThroughFolds() throws {
        #expect(try collecting(RuleTerm.tag("r")) == true, "a copy a fold retired collects as its live survivor")
        #expect(try collecting(RuleTerm.and([.tag("r"), .not(.tag("k"))])) == false,
                "the retired copy and its survivor are ONE term: r and not k can never match")
    }

    @Test func theStandingConditionsStillHold() throws {
        #expect(try collecting(RuleTerm.tag("garden")) == true)
        #expect(try collecting(RuleTerm.or([.tag("garden"), .tag("walk")])) == true, "a longer rule that still works")
        #expect(try collecting(RuleTerm.and([.tag("garden"), .not(.tag("walk"))])) == true)
        #expect(try collecting(RuleTerm.tag("garden"), locked: true) == false, "finished")
        #expect(try collecting(RuleTerm.tag("garden"), archived: true) == false, "archived")
        #expect(try collecting(nil) == false, "no rule")
        #expect(try collecting(nil, querySpec: "{bad") == false, "an unreadable rule")
    }
}
