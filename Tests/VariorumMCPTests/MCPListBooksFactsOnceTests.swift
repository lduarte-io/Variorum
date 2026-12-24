import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore
@testable import VariorumMCP

/// VX-1137 — `list_books` counts what each place holds that the client can read, and asks
/// the grant facts behind every count ONCE a call (A-1169-12,
/// `notes/plans/vx-1169-execution-plan.md`). The facts ask each gathering any live grant
/// names about the notes they are given, so asking them place by place would run one
/// membership statement for each place times each granted gathering.
@Suite("VX-1137 — list_books asks the grant facts once a call")
struct MCPListBooksFactsOnceTests {
    private static let client = "claude-code"

    private struct World {
        let db: AppDatabase
        let tools: MCPReadTools
        /// Granted, each on its own; a note sits in two of them, a Private one in the first.
        let gatherings: [String]
        /// Granted on its own, holding one of the gathered notes and one of its own.
        let book: String
    }

    private func world(gatherings count: Int) throws -> World {
        let db = try AppDatabase.inMemory()
        return try withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(ServerHarness.worldNow)
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(HarnessSeededGenerator(seed: 1137))
        } operation: {
            let ops = Operations(undoStack: nil)
            let tags = try (0..<count).map { try ops.createTag(name: "tag \($0)").id }
            func note(_ title: String, wearing worn: [String]) throws -> String {
                let id = try ops.createPost(title: title).id
                for tag in worn { _ = try ops.applyTag(tag, toPost: id) }
                return id
            }
            let shared = try note("in two", wearing: [tags[0], tags[1]])
            for (index, tag) in tags.enumerated() { _ = try note("only in \(index)", wearing: [tag]) }
            _ = try ops.setNotePrivate(try note("fenced", wearing: [tags[0]]), true)
            func gathering(_ name: String, _ tag: String) throws -> String {
                try ops.createReading(name: name, kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag))).id
            }
            let gatherings = try tags.enumerated().map { try gathering("Gathering \($0)", $1) }
            _ = try gathering("Never shared", tags[0])
            let book = try ops.createReading(name: "Lisbon", kind: .book).id
            for member in [shared, try note("only in the book", wearing: [])] { _ = try ops.addPostToReading(member, to: book) }

            let client = try ops.recordMCPContact(name: Self.client, version: nil).id
            _ = try ops.approveMCPClient(client, granting: .init(rung: .read, scopeKind: .book, scopeID: book, duration: .always))
            for id in gatherings {
                _ = try ops.grantMCPAccess(client, .init(rung: .read, scopeKind: .gathering, scopeID: id, duration: .always))
            }
            return World(db: db, tools: MCPReadTools(database: db, operations: ops), gatherings: gatherings, book: book)
        }
    }

    private func object(_ outcome: MCPReadTools.Outcome) throws -> [String: Any] {
        try #require(!outcome.isError, "\(outcome.text)")
        return try #require(try JSONSerialization.jsonObject(with: Data(outcome.text.utf8)) as? [String: Any])
    }

    /// The facts are read once however many places are listed, and each granted gathering
    /// is asked about its members once — not once for every place.
    @Test(arguments: [2, 5]) func theFactsAreAskedOnceACall(_ gatherings: Int) throws {
        let w = try world(gatherings: gatherings)
        var listed: [String: Any] = [:]
        let work = try StatementWork.of(w.db) {
            listed = try object(w.tools.call("list_books", arguments: nil, clientName: Self.client))
        }
        #expect((listed["books"] as? [Any])?.count == gatherings + 1, "premise: every shared place is listed")
        let asks = try w.db.read { db in
            let reading = try #require(try Reading.fetchOne(db, key: w.gatherings[0]))
            return Queries.mcpGatheringMembersSQL(try #require(try Queries.gatheringMembership(db, reading)).conditions)
        }
        #expect(work.runs(of: asks) == gatherings, "each granted gathering asked once: \(work.runs(of: asks)) asks")
        #expect(work.runs(of: "AS own_journal") == 1, "the facts read once")
    }

    /// …and each number is still what `list_notes(book_id:)` lists: a note in several
    /// places counts in each, a Private one in none.
    @Test func eachCountIsWhatItsListingLists() throws {
        let w = try world(gatherings: 3)
        let books = try #require(try object(w.tools.call("list_books", arguments: nil, clientName: Self.client))["books"]
            as? [[String: Any]])
        #expect(books.map { $0["name"] as? String } == ["Gathering 0", "Gathering 1", "Gathering 2", "Lisbon"])
        #expect(books.map { $0["notes"] as? Int } == [2, 2, 1, 2])
        for book in books {
            let id = try #require(book["id"] as? String)
            let notes = try object(w.tools.call("list_notes", arguments: ["book_id": .string(id)], clientName: Self.client))["notes"]
            #expect((notes as? [Any])?.count == book["notes"] as? Int, "\(book)")
        }
    }
}
