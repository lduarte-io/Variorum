import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1065 (A-1169-1, `notes/plans/vx-1169-execution-plan.md`) — WHAT IS STARRED,
// on the listings, end to end over a real socket. `list_notes` rows (a book's, a
// wing's, a gathering's, the shared listing, and each by tag) and `list_books` rows
// (books and gatherings) carry `starred: true` while the thing is starred and no key
// otherwise, read from the union her Starred list shows and `set_starred` decides
// `changed` by — so the read and the write agree. A star on a thing beyond reach
// changes nothing said (the two-store catalog pins that byte for byte too).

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

/// Each listed row's id and what it says of its star: nil where the key is absent.
private func stars(_ answer: [String: Any], _ key: String = "notes") -> [String: Bool?] {
    Dictionary(uniqueKeysWithValues: (answer[key] as? [[String: Any]] ?? []).map {
        ($0["id"] as? String ?? "", $0["starred"].map { $0 as? Bool ?? false })
    })
}

@Suite("VX-1065 — the listings say what is starred", .serialized)
struct MCPListingStarsServerTests {
    /// Home's book "drafts" (a READ book grant) holds `a` (starred, #idea), `b` (#idea),
    /// `old` (starred, archived) and `hidden` (starred, PRIVATE); `loose` (starred) is
    /// Home's, on its own READ note grant; Studio (a READ wing grant) holds `s1`
    /// (starred), `s2`, and the gathering "ideas" (#idea) with `g1` (starred) and `g2`.
    private struct World {
        var drafts = "", studio = "", studioBook = "", ideas = ""
        var a = "", b = "", old = "", hidden = "", loose = "", s1 = "", s2 = "", g1 = "", g2 = ""
        var starredNotes: [String] { [a, old, loose, s1, g1] }
    }

    private func build(_ h: ServerHarness) throws -> World {
        let ops = h.operations
        var w = World()
        let idea = try ops.createTag(name: "idea")
        let studio = try ops.createWing(name: "Studio")
        let studioIdea = try ops.createTag(name: "idea", wingID: studio.id)
        w.studio = studio.id
        w.drafts = try ops.createReading(name: "drafts", kind: .book).id
        w.studioBook = try ops.createReading(name: "studio book", kind: .book, wingId: studio.id).id
        w.ideas = try ops.createReading(
            name: "ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(studioIdea.id)),
            wingId: studio.id).id
        func note(_ title: String, wing: String = "", tag: String? = nil, inDrafts: Bool = false) throws -> String {
            let note = try ops.createPost(title: title, wingId: wing)
            _ = try ops.newBlock(in: note.id, text: "\(title) words.", registeringUndo: false)
            if let tag { _ = try ops.applyTag(tag, toPost: note.id) }
            if inDrafts { _ = try ops.addPostToReading(note.id, to: w.drafts) }
            return note.id
        }
        w.a = try note("a", tag: idea.id, inDrafts: true)
        w.b = try note("b", tag: idea.id, inDrafts: true)
        w.old = try note("old", inDrafts: true)
        w.hidden = try note("hidden", inDrafts: true)
        w.loose = try note("loose")
        w.s1 = try note("s1", wing: studio.id)
        w.s2 = try note("s2", wing: studio.id)
        w.g1 = try note("g1", wing: studio.id, tag: studioIdea.id)
        w.g2 = try note("g2", wing: studio.id, tag: studioIdea.id)
        for id in w.starredNotes + [w.hidden] { try ops.setStarred(.post(id), starred: true) }
        _ = try ops.setNotePrivate(w.hidden, true)
        try ops.archiveContainer(w.old)
        return w
    }

    private func grantAll(_ h: ServerHarness, _ w: World) throws {
        _ = try h.approve("claude-code", spec(.read, .book, w.drafts))
        let client = try h.client("claude-code").id
        _ = try h.operations.grantMCPAccess(client, spec(.read, .wing, w.studio))
        _ = try h.operations.grantMCPAccess(client, spec(.read, .note, w.loose))
    }

    // MARK: - list_notes

    /// Every shape of the listing says it: a book's rows (archived ones too), a wing's,
    /// a gathering's, the shared listing's, each of them by tag, and every page — on the
    /// starred notes `starred: true`, on the others no key at all.
    @Test func everyShapeOfListNotesSaysWhichNotesAreStarred() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            try grantAll(h, w)
            func rows(_ arguments: [String: Value]) async throws -> [String: Bool?] {
                stars(try json(try await call(connection, "list_notes", arguments)))
            }
            #expect(try await rows(["book_id": .string(w.drafts)]) == [w.a: true, w.b: nil])
            #expect(try await rows(["book_id": .string(w.drafts), "include_archived": true])
                    == [w.a: true, w.b: nil, w.old: true])
            #expect(try await rows(["wing_id": .string(w.studio)]) == [w.s1: true, w.s2: nil, w.g1: true, w.g2: nil])
            #expect(try await rows(["book_id": .string(w.ideas)]) == [w.g1: true, w.g2: nil])
            #expect(try await rows([:])
                    == [w.a: true, w.b: nil, w.loose: true, w.s1: true, w.s2: nil, w.g1: true, w.g2: nil])
            #expect(try await rows(["tag": "idea"]) == [w.a: true, w.b: nil, w.g1: true, w.g2: nil])
            #expect(try await rows(["book_id": .string(w.drafts), "tag": "idea"]) == [w.a: true, w.b: nil])
            #expect(try await rows(["wing_id": .string(w.studio), "tag": "idea"]) == [w.g1: true, w.g2: nil])
            #expect(try await rows(["book_id": .string(w.ideas), "tag": "idea"]) == [w.g1: true, w.g2: nil])
            // Page by page, each page's own rows.
            var said: [String: Bool?] = [:]
            var cursor: String?
            repeat {
                var arguments: [String: Value] = ["limit": 1]
                if let cursor { arguments["cursor"] = .string(cursor) }
                let page = try json(try await call(connection, "list_notes", arguments))
                said.merge(stars(page)) { first, _ in first }
                cursor = page["next_cursor"] as? String
            } while cursor != nil && said.count < 20
            #expect(said == [w.a: true, w.b: nil, w.loose: true, w.s1: true, w.s2: nil, w.g1: true, w.g2: nil])
            await h.hangUp(connection)
        }
    }

    // MARK: - list_books

    /// A book and a gathering say it by the UNION her Starred list reads: the reading's
    /// own column alone, the starred list alone, or both.
    @Test func listBooksSaysWhichBooksAndGatheringsAreStarredByEitherStore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let column = try h.operations.createReading(name: "column only", kind: .book, wingId: w.studio)
            let list = try h.operations.createReading(name: "list only", kind: .book, wingId: w.studio)
            try h.operations.setStarred(.reading(w.ideas), starred: true)
            try await h.database.write { db in
                try db.execute(sql: "UPDATE reading SET starred = 1 WHERE id = ?", arguments: [column.id])
                let stored = try Queries.starredTargets(db).map(\.key) + [StarTarget.reading(list.id).key]
                try db.execute(
                    sql: "UPDATE setting SET value = ? WHERE key = 'starred'",
                    arguments: [String(decoding: try JSONEncoder().encode(stored), as: UTF8.self)])
            }
            let connection = try await h.connect(as: "claude-code")
            try grantAll(h, w)
            let listed = stars(try json(try await call(connection, "list_books", [:])), "books")
            #expect(listed == [w.drafts: nil, w.studioBook: nil, w.ideas: true, column.id: true, list.id: true])
            await h.hangUp(connection)
        }
    }

    // MARK: - The read and the write agree

    /// What a row says is what `set_starred` decides `changed` by: asked for the star the
    /// row already says, it answers `changed: false`; asked for the other, it lands and
    /// the next read says so — a note, a book and a gathering, both ways.
    @Test func aRowsStarIsTheStarSetStarredDecidesChangedBy() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            try h.operations.setStarred(.reading(w.studioBook), starred: true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            func said(_ target: StarTarget) async throws -> Bool {
                let answer = target.kind == .post
                    ? stars(try json(try await call(connection, "list_notes", ["wing_id": .string(w.studio)])))
                    : stars(try json(try await call(connection, "list_books", [:])), "books")
                let row = try #require(answer[target.id], "listed")
                return row ?? false
            }
            for target in [StarTarget.post(w.s1), .post(w.s2), .reading(w.studioBook), .reading(w.ideas)] {
                let key = target.kind == .post ? "note_id" : "book_id"
                func set(_ starred: Bool) async throws -> Bool? {
                    try json(try await call(connection, "set_starred", [
                        key: .string(target.id), "starred": .bool(starred),
                    ]))["changed"] as? Bool
                }
                let before = try await said(target)
                #expect(try await set(before) == false, "\(target.key): the row's own answer is no change")
                #expect(try await set(!before) == true)
                #expect(try await said(target) == !before, "\(target.key): the next read says the act")
            }
            await h.hangUp(connection)
        }
    }

    // MARK: - Nothing set, nothing said

    /// With nothing starred both listings answer the bytes they always did (written out
    /// here), and a star adds its one key to its one row, every other byte the same.
    @Test func withNothingStarredTheListingsAreByteUnchanged() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let one = try h.operations.createPost(title: "one")
            let two = try h.operations.createPost(title: "two", entryDate: "2026-07-02")
            for note in [one, two] { _ = try h.operations.addPostToReading(note.id, to: book.id) }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, book.id))
            func notes() async throws -> String {
                text(try await call(connection, "list_notes", ["book_id": .string(book.id)]))
            }
            func books() async throws -> String { text(try await call(connection, "list_books", [:])) }
            let edited = try await h.database.read { db in
                try [one.id, two.id].map {
                    try String.fetchOne(
                        db, sql: "SELECT COALESCE(last_touched_at, created_at) FROM container WHERE id = ?",
                        arguments: [$0]) ?? ""
                }
            }
            func row(_ id: String, _ title: String, _ edited: String, _ day: String) -> String {
                #"{"book_ids":["\#(book.id)"],"edited":"\#(edited)","entry_date":\#(day),"id":"\#(id)","#
                    + #""tag_ids":[],"tags":[],"title":"\#(title)","wing_id":""}"#
            }
            let restingNotes = try await notes()
            #expect(restingNotes == #"{"chapters":[],"notes":[\#(row(one.id, "one", edited[0], "null")),"#
                    + #"\#(row(two.id, "two", edited[1], #""2026-07-02""#))]}"#, "\(restingNotes)")
            let restingBooks = try await books()
            #expect(!restingBooks.contains("starred"), "\(restingBooks)")

            try h.operations.setStarred(.post(two.id), starred: true)
            try h.operations.setStarred(.reading(book.id), starred: true)
            let starredNotes = try await notes()
            #expect(starredNotes == restingNotes.replacingOccurrences(
                of: #""id":"\#(two.id)","#, with: #""id":"\#(two.id)","starred":true,"#), "\(starredNotes)")
            let starredBooks = try await books()
            #expect(starredBooks.components(separatedBy: #""starred":true"#).count == 2)
            #expect(starredBooks.replacingOccurrences(of: #""starred":true,"#, with: "") == restingBooks,
                    "\(starredBooks)")

            // Un-starred again, each is back to its resting bytes.
            try h.operations.setStarred(.post(two.id), starred: false)
            try h.operations.setStarred(.reading(book.id), starred: false)
            #expect(try await notes() == restingNotes)
            #expect(try await books() == restingBooks)
            await h.hangUp(connection)
        }
    }

    // MARK: - The catalog

    /// Both descriptions say the key, that it is absent otherwise, and the tool that sets it.
    @Test func theDescriptionsSayTheStar() {
        for declaration in [MCPToolCatalog.listNotes, MCPToolCatalog.listBooks] {
            #expect(declaration.description.contains("starred: true"), "\(declaration.name)")
            #expect(declaration.description.contains("set_starred"), "\(declaration.name)")
        }
    }
}
