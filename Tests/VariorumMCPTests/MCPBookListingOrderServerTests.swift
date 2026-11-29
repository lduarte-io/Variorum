import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1026 (the VX-1085 run, batch 6 — Confirmed): `list_notes(book_id)` listed
// the book's STORED HAND ORDER (`reading_post.position`) whatever the book shows:
// its saved sort, its pinned notes floating, its chapters. The order she sees is
// the ONE order home's (`Queries.assembleReading` — every mode, the stepper and
// her book view read it), so the wire lists what her book shows, in that order.
//
// The mechanism (traced): `MCPReadTools.bookPage` paged `ORDER BY rp.position,
// c.id` straight off the membership rows — never `sort_field`, never
// `pinned_at`, never the chapters' own order — so a book sorted newest first, a
// pinned note, or a note filed in an earlier chapter all listed where they were
// ADDED. Red on the old tree at each test's order line.

private func readGrant(_ id: String) -> Operations.MCPGrantSpec {
    .init(rung: .read, scopeKind: .book, scopeID: id, duration: .always)
}

private func listed(
    _ connection: HarnessConnection, _ bookID: String, limit: Int = 50, after: String? = nil,
    includeArchived: Bool = false
) async throws -> (ids: [String], sections: [String?], next: String?) {
    var arguments: [String: Value] = ["book_id": .string(bookID), "limit": .int(limit)]
    if let after { arguments["cursor"] = .string(after) }
    if includeArchived { arguments["include_archived"] = .bool(true) }
    let result = try await connection.client.callTool(name: "list_notes", arguments: arguments)
    #expect(result.isError != true, "\(text(result))")
    let object = try json(result)
    let notes = object["notes"] as? [[String: Any]] ?? []
    return (notes.compactMap { $0["id"] as? String }, notes.map { $0["section_id"] as? String },
            object["next_cursor"] as? String)
}

@Suite("VX-1026 — list_notes on a book answers the order she sees", .serialized)
struct MCPBookListingOrderServerTests {
    /// A book SORTED (entry date, newest first) lists in that order — the
    /// assembly's — never the order its notes were added.
    @Test func aSortedBookListsInItsSort() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let days = ["2020-01-01", "2022-06-01", "2021-03-01"]
            var added: [String] = []
            for (index, day) in days.enumerated() {
                let note = try h.operations.createPost(title: "n\(index)", entryDate: day)
                _ = try h.operations.addPostToReading(note.id, to: book.id)
                added.append(note.id)
            }
            try h.operations.setReadingSort(book.id, field: .entryDate, direction: .desc)
            let seen = try await h.database.read { db in
                try Queries.assembleReading(db, readingID: book.id).map(\.postID)
            }
            #expect(seen == [added[1], added[2], added[0]], "the fixture: newest first")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", readGrant(book.id))
            let answer = try await listed(connection, book.id)
            #expect(answer.ids == seen, "VX-1026 ORDER: the listing is the order she sees")
            await h.hangUp(connection)
        }
    }

    /// PINS float and CHAPTERS frame: a pinned note leads its chapter, the
    /// chapters come in their own order, the unfiled trail — and each listed
    /// note still says its chapter.
    @Test func pinsFloatAndChaptersFrameTheListing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Parts", kind: .book)
            var notes: [String] = []
            for index in 0..<4 {
                let note = try h.operations.createPost(title: "n\(index)")
                _ = try h.operations.addPostToReading(note.id, to: book.id)
                notes.append(note.id)
            }
            let first = try h.operations.createSection(in: book.id, name: "First")
            let second = try h.operations.createSection(in: book.id, name: "Second")
            try h.operations.assignPostToSection(notes[0], in: book.id, section: second.id)
            try h.operations.assignPostToSection(notes[1], in: book.id, section: first.id)
            try h.operations.assignPostToSection(notes[3], in: book.id, section: first.id)
            try h.operations.setMembershipPinned(notes[3], in: book.id, pinned: true)
            let seen = try await h.database.read { db in
                try Queries.assembleReading(db, readingID: book.id).map(\.postID)
            }
            #expect(seen == [notes[3], notes[1], notes[0], notes[2]], "the fixture: pinned, chapters, unfiled")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", readGrant(book.id))
            let answer = try await listed(connection, book.id)
            #expect(answer.ids == seen, "VX-1026 ORDER: pins float, chapters frame")
            #expect(answer.sections == [first.id, first.id, second.id, nil], "each note's chapter rides with it")
            await h.hangUp(connection)
        }
    }

    /// Pages tile the order she sees, the cursor resuming by its note (VX-859).
    @Test func pagesTileTheOrderSheSees() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            for index in 0..<5 {
                let note = try h.operations.createPost(title: "n\(index)", entryDate: "202\(index)-01-01")
                _ = try h.operations.addPostToReading(note.id, to: book.id)
            }
            try h.operations.setReadingSort(book.id, field: .entryDate, direction: .desc)
            let seen = try await h.database.read { db in
                try Queries.assembleReading(db, readingID: book.id).map(\.postID)
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", readGrant(book.id))
            var tiled: [String] = []
            var next: String?
            for _ in 0..<5 {
                let page = try await listed(connection, book.id, limit: 2, after: next)
                tiled += page.ids
                guard let resume = page.next else { break }
                next = resume
            }
            #expect(tiled == seen, "VX-1026 ORDER: the pages tile the sorted book, every note once")
            await h.hangUp(connection)
        }
    }

    /// A book whose note limit was lowered below its notes (legal — further
    /// adds refuse) lists EVERY member, in the order she sees, and `list_books`
    /// counts the same set (round 1 F2: the count IS what `list_notes` emits).
    /// R-825: the cap must not let a member the client cannot reach take a slot
    /// from one it can — here a Private member, first in the book's order.
    @Test func aBookOverItsCapListsEveryReadableMemberInItsOrder() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Capped", kind: .book)
            let hidden = try h.operations.createPost(title: "hidden", entryDate: "2023-01-01")
            _ = try h.operations.setNotePrivate(hidden.id, true)
            _ = try h.operations.addPostToReading(hidden.id, to: book.id)
            var readable: [String] = []
            for (index, day) in ["2020-01-01", "2022-01-01"].enumerated() {
                let note = try h.operations.createPost(title: "n\(index)", entryDate: day)
                _ = try h.operations.addPostToReading(note.id, to: book.id)
                readable.append(note.id)
            }
            try h.operations.setReadingSort(book.id, field: .entryDate, direction: .desc)
            try h.operations.setReadingMaxPosts(book.id, maxPosts: 2)
            let shown = try await h.database.read { db in
                try Queries.assembleReading(db, readingID: book.id).map(\.postID)
            }
            #expect(shown == [hidden.id, readable[1]], "the fixture: her book shows two, the hidden one first")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", readGrant(book.id))
            let answer = try await listed(connection, book.id)
            #expect(answer.ids == [readable[1], readable[0]], "VX-1026 ORDER + R-825: every readable member, her order")
            let books = try json(try await connection.client.callTool(name: "list_books", arguments: [:]))
            let entry = (books["books"] as? [[String: Any]] ?? []).first { $0["id"] as? String == book.id }
            #expect(entry?["notes"] as? Int == answer.ids.count, "list_books counts what list_notes lists")
            await h.hangUp(connection)
        }
    }

    /// An ARCHIVED member lists only under `include_archived`, after the notes
    /// the book shows — her archived line's place (archive hides a note from a
    /// book's index and outline; it stays a member).
    @Test func anArchivedMemberTrailsTheOrderSheSees() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            var notes: [String] = []
            for (index, day) in ["2020-01-01", "2022-01-01", "2021-01-01"].enumerated() {
                let note = try h.operations.createPost(title: "n\(index)", entryDate: day)
                _ = try h.operations.addPostToReading(note.id, to: book.id)
                notes.append(note.id)
            }
            try h.operations.setReadingSort(book.id, field: .entryDate, direction: .desc)
            try h.operations.archiveContainer(notes[1])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", readGrant(book.id))
            let resting = try await listed(connection, book.id)
            #expect(resting.ids == [notes[2], notes[0]], "the book's sort, the archived note out")
            let all = try await listed(connection, book.id, includeArchived: true)
            #expect(all.ids == [notes[2], notes[0], notes[1]], "VX-1026 ORDER: the archived note trails")
            await h.hangUp(connection)
        }
    }
}
