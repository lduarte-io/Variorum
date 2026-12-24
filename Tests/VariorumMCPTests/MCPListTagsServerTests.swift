import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1066 (`notes/plans/vx-1169-execution-plan.md`, A-1169-6) — THE TAGS THE NOTES IN
// REACH WEAR, end to end over a real socket. `list_tags` answers one row per tag that at
// least one note the client can READ wears, on the note or on a block it places, with how
// many such notes wear exactly that tag. Never the wing's vocabulary: a tag nothing in
// reach wears is absent, whether a hidden note wears it or none does. What a hidden wearer
// changes is the two-store catalog's; what a note taken out of reach leaves behind is the
// narrow-and-revoke suite's.

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private typealias Answer = (content: [Tool.Content], isError: Bool?)

private func call(
    _ connection: HarnessConnection, _ arguments: [String: Value] = [:], tool: String = "list_tags"
) async throws -> Answer {
    try await connection.client.callTool(name: tool, arguments: arguments)
}

/// One row of the answer.
private struct TagRow: Equatable, Hashable, CustomStringConvertible {
    var id: String
    var path: String
    var wing: String
    var notes: Int
    var description: String { "#\(path)@\(wing.suffix(4)) ×\(notes)" }
}

private func rows(_ answer: Answer) throws -> [TagRow] {
    try #require(answer.isError != true, "\(text(answer))")
    let tags = try #require(try json(answer)["tags"] as? [[String: Any]], "\(text(answer))")
    return try tags.map { tag in
        #expect(Set(tag.keys) == ["tag_id", "tag", "wing_id", "notes"], "\(tag)")
        return TagRow(
            id: try #require(tag["tag_id"] as? String), path: try #require(tag["tag"] as? String),
            wing: try #require(tag["wing_id"] as? String), notes: try #require(tag["notes"] as? Int))
    }
}

private func tagCursor(_ tagID: String) -> String { Data("t\n0\n\(tagID)".utf8).base64EncodedString() }

@Suite("VX-1066 — list_tags: the tags the notes in reach wear", .serialized)
struct MCPListTagsServerTests {
    private static let beyond = "Tags worn only by notes beyond your reach, if any, are not listed."
    private static let nothing = #"{"beyond_reach":"\#(beyond)","tags":[]}"#

    private func note(_ h: ServerHarness, _ title: String, wing: String = "", wearing tags: [String] = []) throws -> String {
        let note = try h.operations.createPost(title: title, wingId: wing)
        for tag in tags { _ = try h.operations.applyTag(tag, toPost: note.id) }
        return note.id
    }

    @discardableResult
    private func block(_ h: ServerHarness, in note: String, wearing tag: String) throws -> String {
        let made = try h.operations.newBlock(in: note, text: "A line.", registeringUndo: false).block.id
        _ = try h.operations.applyTag(tag, toBlock: made)
        return made
    }

    private func grant(_ h: ServerHarness, _ grants: Operations.MCPGrantSpec..., to name: String = "claude-code") throws {
        _ = try h.approve(name, grants.first)
        let client = try h.client(name).id
        for one in grants.dropFirst() { _ = try h.operations.grantMCPAccess(client, one) }
    }

    // MARK: - The answer

    /// Byte for byte: Home first, then the wings in their own order, each wing's tags by
    /// path. A tag counts the notes wearing exactly it — a note once, however many of its
    /// blocks wear the tag beside it — and never the wearers of a tag under it. A tag no
    /// note wears, a parent only its child's wearers would give, and a tag only a Private
    /// note wears are absent.
    @Test func eachWornTagIsListedOnceWithItsWearers() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id, annex = try ops.createWing(name: "Annex").id
            try ops.placeWing(annex, .before(studio))
            let percy = try ops.createTag(name: "percy").id
            let ptEn = try ops.createTag(parent: percy, name: "pt-en").id
            let life = try ops.createTag(name: "life").id
            let goals = try ops.createTag(parent: life, name: "goals").id
            _ = try ops.createTag(name: "unworn")
            let secret = try ops.createTag(name: "secret").id
            let zebra = try ops.createTag(name: "zebra", wingID: studio).id
            let apple = try ops.createTag(name: "apple", wingID: studio).id
            let annexPercy = try ops.createTag(name: "percy", wingID: annex).id

            _ = try note(h, "itself", wearing: [percy])
            let both = try note(h, "itself and two blocks", wearing: [percy, goals])
            for _ in 0..<2 { try block(h, in: both, wearing: percy) }
            let byBlock = try note(h, "by a block alone")
            try block(h, in: byBlock, wearing: percy)
            try block(h, in: byBlock, wearing: ptEn)
            let hidden = try note(h, "private", wearing: [percy, secret])
            _ = try ops.setNotePrivate(hidden, true)
            _ = try note(h, "studio", wing: studio, wearing: [zebra, apple])
            _ = try note(h, "annex", wing: annex, wearing: [annexPercy])

            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, studio), spec(.read, .wing, ""), spec(.read, .wing, annex))
            func row(_ id: String, _ path: String, _ wing: String, _ notes: Int) -> String {
                #"{"notes":\#(notes),"tag":"\#(path)","tag_id":"\#(id)","wing_id":"\#(wing)"}"#
            }
            let answer = try await call(connection)
            #expect(answer.isError != true)
            #expect(text(answer) == #"{"beyond_reach":"\#(Self.beyond)","tags":["# + [
                row(goals, "life/goals", "", 1), row(percy, "percy", "", 3), row(ptEn, "percy/pt-en", "", 1),
                row(annexPercy, "percy", annex, 1),
                row(apple, "apple", studio, 1), row(zebra, "zebra", studio, 1),
            ].joined(separator: ",") + "]}", "\(text(answer))")

            let wings = try #require(try json(try await call(connection, tool: "list_wings"))["wings"] as? [[String: Any]])
            #expect(wings.map { $0["wing_id"] as? String } == ["", annex, studio], "the order list_wings gives them in")
            await h.hangUp(connection)
        }
    }

    // MARK: - The reach

    /// **Under every kind of standing, exactly what `list_notes` and the tag filter's own
    /// wearer rule say**: the notes that listing gives this client (archived ones too), each
    /// counted under each tag it wears. Nothing is spent and no ask is raised.
    @Test func whateverReachesTheNotesTheTagsAreTheirs() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id
            let homeTags = try ["red", "blue", "green"].map { try ops.createTag(name: $0).id }
            let studioTags = try ["red", "idea"].map { try ops.createTag(name: $0, wingID: studio).id }
            let book = try ops.createReading(name: "Lisbon", kind: .book).id
            let ideas = try ops.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(studioTags[1])), wingId: studio).id
            let member = try note(h, "member", wearing: [homeTags[0]])
            _ = try ops.addPostToReading(member, to: book)
            let second = try note(h, "second member", wearing: [homeTags[0]])
            try block(h, in: second, wearing: homeTags[1])
            _ = try ops.addPostToReading(second, to: book)
            let loose = try note(h, "loose", wearing: [homeTags[1], homeTags[2]])
            let archived = try note(h, "archived", wearing: [homeTags[2]])
            _ = try ops.addPostToReading(archived, to: book)
            try ops.archiveContainer(archived)
            let fenced = try note(h, "private member", wearing: homeTags)
            _ = try ops.addPostToReading(fenced, to: book)
            _ = try ops.setNotePrivate(fenced, true)
            let entry = try ops.createOrOpenJournalEntry(entryDate: "2026-06-30").container.id
            _ = try ops.applyTag(homeTags[0], toPost: entry)
            _ = try ops.saveNoteVersion(second)
            let gathered = try note(h, "gathered", wing: studio, wearing: studioTags)
            _ = try note(h, "studio alone", wing: studio, wearing: [studioTags[0]])

            let standings: [(String, [Operations.MCPGrantSpec], openBook: Bool, rows: Int)] = [
                ("a-book", [spec(.read, .book, book)], false, 3),
                ("a-note", [spec(.edit, .note, loose)], false, 2),
                ("a-journal-entry", [spec(.read, .note, entry, .connection)], false, 1),
                ("a-gathering", [spec(.read, .gathering, ideas)], false, 2),
                ("a-wing", [spec(.suggest, .wing, studio)], false, 2),
                ("home", [spec(.read, .wing, "")], false, 3),
                ("several", [spec(.read, .wing, studio), spec(.read, .note, loose), spec(.read, .book, book),
                             spec(.read, .note, gathered)], false, 5),
                ("once", [spec(.read, .note, loose, .once), spec(.read, .wing, studio, .once)], false, 4),
                ("nothing", [], false, 0),
                ("the-open-book", [], true, 5),
                ("the-open-book-and-a-fenced-note", [spec(.read, .note, fenced, .connection)], true, 5),
            ]
            for (name, grants, openBook, count) in standings {
                try ops.setMCPSwitch(.openBook, on: openBook)
                let connection = try await h.connect(as: name)
                _ = try h.approve(name, nil)
                let client = try h.client(name).id
                for one in grants { _ = try ops.grantMCPAccess(client, one) }
                let listing = try await call(connection, ["include_archived": true, "limit": 200], tool: "list_notes")
                let readable = Set(try #require(try json(listing)["notes"] as? [[String: Any]]).compactMap { $0["id"] as? String })
                let expected = try wearers(h, among: readable)
                let said = try rows(try await call(connection))
                #expect(Dictionary(uniqueKeysWithValues: said.map { ($0.id, $0.notes) }) == expected, "\(name): \(said)")
                #expect(said.count == count, "\(name): \(said)")
                let spent = try await h.database.read {
                    try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_grant WHERE consumed_at IS NOT NULL")
                }
                #expect(spent == 0, "\(name): a listing spends no once grant")
                await h.hangUp(connection)
            }
            #expect(h.asks.value.isEmpty, "a listing raises no ask")
        }
    }

    /// Each live tag's wearers among `notes`, by the tag filter's own rule asked for
    /// exactly that tag; a tag none of them wears is absent.
    private func wearers(_ h: ServerHarness, among notes: Set<String>) throws -> [String: Int] {
        try h.database.read { db in
            var answer: [String: Int] = [:]
            for tag in try Tag.fetchAll(db, sql: "SELECT * FROM tag WHERE deleted_at IS NULL") {
                let wearing = Set(try String.fetchAll(db, sql: Queries.tagWearersSQL, arguments: ["tags": #"["\#(tag.id)"]"#]))
                let count = wearing.intersection(notes).count
                if count > 0 { answer[tag.id] = count }
            }
            return answer
        }
    }

    /// What wears nothing a note does: a removed application, a deleted block, a block
    /// moved out to Snippets, a deleted note, a deleted tag.
    @Test func whatNoLiveNoteWearsIsAbsent() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let tags = try ["removed", "deleted-block", "moved-out", "deleted-note", "deleted-tag", "worn"]
                .map { try ops.createTag(name: $0).id }
            let one = try note(h, "one", wearing: [tags[0], tags[4], tags[5]])
            try ops.removeTag(tags[0], fromPost: one)
            try ops.deleteBlock(try block(h, in: one, wearing: tags[1]))
            let snippets = try ops.createPool(title: "Snippets").id
            try ops.moveBlock(try block(h, in: one, wearing: tags[2]), to: snippets)
            try ops.deleteContainer(try note(h, "two", wearing: [tags[3]]))
            try ops.deleteTag(tags[4], removing: .empty)
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""))
            #expect(try rows(try await call(connection)) == [TagRow(id: tags[5], path: "worn", wing: "", notes: 1)])
            await h.hangUp(connection)
        }
    }

    /// **A tag of another wing is not said** (A-1169-11). Her Blocks mode can put any
    /// wing's tag on a block, and the tag's wing can be one this client reaches nothing
    /// in: its id would name that wing (R-825). A tag counts where it belongs to the
    /// wearing note's own wing, which is also where `list_notes` with that wing_id and
    /// path finds it.
    @Test func aTagOfAnotherWingIsNotSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id, attic = try ops.createWing(name: "Attic").id
            let idea = try ops.createTag(name: "idea", wingID: studio).id
            let atticTopic = try ops.createTag(name: "attic-topic", wingID: attic).id
            let page = try note(h, "page", wing: studio, wearing: [idea])
            try block(h, in: page, wearing: atticTopic)
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, studio))
            for arguments: [String: Value] in [[:], ["wing_id": .string(studio)], ["wing_id": .string(attic)]] {
                let answer = try await call(connection, arguments)
                #expect(!text(answer).contains(attic) && !text(answer).contains(atticTopic), "\(arguments): \(text(answer))")
            }
            #expect(try rows(try await call(connection)) == [TagRow(id: idea, path: "idea", wing: studio, notes: 1)])
            await h.hangUp(connection)
        }
    }

    // MARK: - One wing

    /// `wing_id` keeps the tags of one wing, whatever reaches the notes there — a note's
    /// or a book's own grant included, where `list_notes` with that wing_id would refuse.
    /// Together the wings' answers are the whole one.
    @Test func aWingIDKeepsThatWingsTags() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id, annex = try ops.createWing(name: "Annex").id
            let home = try ops.createTag(name: "idea").id
            let studioIdea = try ops.createTag(name: "idea", wingID: studio).id
            let annexIdea = try ops.createTag(name: "idea", wingID: annex).id
            _ = try note(h, "home", wearing: [home])
            let one = try note(h, "one", wing: studio, wearing: [studioIdea])
            _ = try note(h, "beside it, not shared", wing: studio, wearing: [studioIdea])
            let two = try note(h, "two", wing: annex, wearing: [annexIdea])
            let book = try ops.createReading(name: "Annexed", kind: .book, wingId: annex).id
            _ = try ops.addPostToReading(two, to: book)
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""), spec(.read, .note, one), spec(.read, .book, book))

            var together: [TagRow] = []
            for (wing, tag) in [("", home), (studio, studioIdea), (annex, annexIdea)] {
                let said = try rows(try await call(connection, ["wing_id": .string(wing)]))
                #expect(said == [TagRow(id: tag, path: "idea", wing: wing, notes: 1)], "\(said)")
                together += said
            }
            #expect(try rows(try await call(connection)) == together)
            #expect(try await call(connection, ["wing_id": .string(studio)], tool: "list_notes").isError == true,
                    "premise: no grant on the wing itself")
            await h.hangUp(connection)
        }
    }

    /// A wing the client reaches nothing in, a wing in reach where nothing wears a tag, a
    /// gone wing and an id naming nothing answer the same empty listing, never a refusal
    /// — under the open book too, where a gone wing's notes and tags read as Home's.
    @Test func aWingWithNothingInReachListsNothing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let hidden = try ops.createWing(name: "Hidden").id, bare = try ops.createWing(name: "Bare").id
            let gone = try ops.createWing(name: "Gone").id
            _ = try note(h, "hidden", wing: hidden, wearing: [try ops.createTag(name: "idea", wingID: hidden).id])
            _ = try note(h, "untagged", wing: bare)
            let left = try ops.createTag(name: "left", wingID: gone).id
            _ = try note(h, "left behind", wing: gone, wearing: [left])
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, bare), spec(.read, .wing, gone))
            // As a sync can leave it: the wing's row dead, its rows still pointing at it.
            try await h.database.write {
                try $0.execute(sql: "UPDATE wing SET deleted_at = '2026-06-30T00:00:00.000Z' WHERE id = ?", arguments: [gone])
            }
            for wing in [hidden, bare, gone, "no-such-wing", ""] {
                let said = try await call(connection, ["wing_id": .string(wing)])
                #expect(said.isError != true && text(said) == Self.nothing, "\(wing): \(text(said))")
            }
            try ops.setMCPSwitch(.openBook, on: true)
            for wing in [bare, gone, "no-such-wing"] {
                #expect(text(try await call(connection, ["wing_id": .string(wing)])) == Self.nothing, "\(wing), the open book")
            }
            #expect(try rows(try await call(connection, ["wing_id": ""])) == [TagRow(id: left, path: "left", wing: "", notes: 1)])
            await h.hangUp(connection)
        }
    }

    // MARK: - Pages

    /// A page at a time in the one order, `next_cursor` only while more remain — a page
    /// the listing exactly fills has none. Unasked, a page holds 200.
    @Test func itPagesInOrderAndStopsWhenNothingRemains() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id
            var expected: [String] = []
            for (wing, paths) in [("", ["a", "b", "c"]), (studio, ["a", "b"])] {
                for path in paths {
                    let tag = try ops.createTag(name: path, wingID: wing).id
                    _ = try note(h, path, wing: wing, wearing: [tag])
                    expected.append(tag)
                }
            }
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""), spec(.read, .wing, studio))
            func pages(_ limit: Int, _ base: [String: Value] = [:]) async throws -> [[String]] {
                var pages: [[String]] = []
                var cursor: String?
                repeat {
                    var arguments = base.merging(["limit": .int(limit)]) { $1 }
                    if let cursor { arguments["cursor"] = .string(cursor) }
                    let page = try await call(connection, arguments)
                    pages.append(try rows(page).map(\.id))
                    #expect(try json(page)["beyond_reach"] as? String == Self.beyond)
                    cursor = try json(page)["next_cursor"] as? String
                } while cursor != nil && pages.count < 10
                return pages
            }
            #expect(try await pages(1) == expected.map { [$0] })
            #expect(try await pages(3) == [Array(expected.prefix(3)), Array(expected.suffix(2))], "a page crosses wings")
            #expect(try await pages(5) == [expected], "exactly filled: no cursor")
            #expect(try await pages(0) == expected.map { [$0] }, "clamped to 1")
            #expect(try await pages(500) == [expected], "clamped to 200")
            #expect(try await pages(1, ["wing_id": .string(studio)]) == expected.suffix(2).map { [$0] })

            for index in 0..<200 {
                _ = try note(h, "n", wing: studio, wearing: [try ops.createTag(name: "tag-\(index)", wingID: studio).id])
            }
            let first = try await call(connection)
            #expect(try rows(first).count == 200 && json(first)["next_cursor"] != nil, "200 when nothing is asked")
            await h.hangUp(connection)
        }
    }

    /// The cursor resumes after a tag the listing still holds. One nothing in reach wears
    /// any more, a tag only a hidden note wears, a deleted tag, one outside the asked wing,
    /// an id naming nothing, another listing's cursor and noise all answer the stale
    /// sentence, byte for byte.
    @Test func aCursorResumesOnlyAfterATagInTheListing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id
            var tags: [String: String] = [:], notes: [String: String] = [:]
            for name in ["a-private", "b-untagged", "c-deleted", "d-kept", "e-last", "hidden"] {
                let tag = try ops.createTag(name: name).id
                tags[name] = tag
                notes[name] = try note(h, name, wearing: [tag])
            }
            _ = try ops.setNotePrivate(notes["hidden"]!, true)
            let elsewhere = try ops.createTag(name: "elsewhere", wingID: studio).id
            _ = try note(h, "elsewhere", wing: studio, wearing: [elsewhere])
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""), spec(.read, .wing, studio))
            func page(_ cursor: String) async throws -> Answer {
                try await call(connection, ["wing_id": "", "cursor": .string(cursor)])
            }
            let first = try await call(connection, ["wing_id": "", "limit": 1])
            let minted = try #require(try json(first)["next_cursor"] as? String)
            #expect(minted == tagCursor(tags["a-private"]!), "the tag it ended on and its place in the listing")
            #expect(try rows(try await page(minted)).count == 4)

            _ = try ops.setNotePrivate(notes["a-private"]!, true)
            try ops.removeTag(tags["b-untagged"]!, fromPost: notes["b-untagged"]!)
            try ops.deleteTag(tags["c-deleted"]!, removing: .empty)
            for (name, stale) in [
                ("private since", minted), ("untagged since", tagCursor(tags["b-untagged"]!)),
                ("deleted since", tagCursor(tags["c-deleted"]!)), ("hidden", tagCursor(tags["hidden"]!)),
                ("another wing's", tagCursor(elsewhere)), ("nothing", tagCursor("no-such-tag")),
                ("a note listing's", PageCursor(shape: .recency, key: "0", id: tags["d-kept"]!).encoded),
                ("noise", "not a cursor"),
            ] {
                let refused = try await page(stale)
                #expect(refused.isError == true && text(refused) == MCPReadTools.staleCursorMessage, "\(name): \(text(refused))")
            }
            #expect(try rows(try await page(tagCursor(tags["d-kept"]!))).map(\.id) == [tags["e-last"]!])
            let crossed = try await call(connection, ["cursor": .string(tagCursor(tags["d-kept"]!))], tool: "list_notes")
            #expect(crossed.isError == true && text(crossed) == MCPReadTools.staleCursorMessage, "nor does list_notes take one")
            await h.hangUp(connection)
        }
    }

    // MARK: - The door

    /// A client she has not answered, and one she denied, hear their standing's own words.
    @Test func anUnapprovedClientHearsItsStanding() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            _ = try note(h, "worn", wearing: [try h.operations.createTag(name: "idea").id])
            let connection = try await h.connect(as: "unapproved")
            for words in [MCPRefusalCopy.words(.clientPending, .note), MCPRefusalCopy.words(.clientDenied, .note)] {
                for arguments: [String: Value] in [[:], ["wing_id": ""], ["wing_id": "no-such-wing"]] {
                    let refused = try await call(connection, arguments)
                    #expect(refused.isError == true && text(refused) == words, "\(text(refused))")
                }
                try h.operations.denyMCPClient(try h.client("unapproved").id)
            }
            await h.hangUp(connection)
        }
    }

    /// A malformed call refuses in words before any decision, and is not logged.
    @Test func aMalformedCallRefusesBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""))
            for (arguments, words) in [
                (["wing_id": 3], "wing_id must be a string."), (["limit": "many"], "limit must be an integer."),
                (["cursor": 3], "cursor must be a string."),
            ] as [([String: Value], String)] {
                let refused = try await call(connection, arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let undeclared = try await call(connection, ["tag": "idea"])
            #expect(undeclared.isError == true && text(undeclared).hasPrefix("tag isn't an argument of list_tags"))
            let null = try await call(connection, ["wing_id": "a\u{0}b"])
            #expect(null.isError == true && text(null).hasPrefix("wing_id holds a null character"))
            #expect(try await h.database.read { try Queries.mcpActivityCount($0) } == 0, "nothing logged")
            await h.hangUp(connection)
        }
    }

    /// It writes nothing but its Activity line. `list_my_activity` lists it with the
    /// reads: on the wing the client sent, or on nothing when it sent none.
    @Test func itWritesNothingButItsActivityLine() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            _ = try note(h, "worn", wearing: [try h.operations.createTag(name: "idea").id])
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, ""))
            func applied() throws -> [String] {
                try h.database.read {
                    try String.fetchAll($0, sql: "SELECT id || COALESCE(deleted_at, '') FROM post_tag ORDER BY id")
                        + String.fetchAll($0, sql: "SELECT table_name || row_id || queued_at FROM sync_outbox ORDER BY 1")
                }
            }
            let before = try applied()
            #expect(try rows(try await call(connection)).count == 1)
            #expect(try rows(try await call(connection, ["wing_id": "no-such-wing"])).isEmpty)
            #expect(try applied() == before && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            func acts(_ arguments: [String: Value]) async throws -> [[String: Any]] {
                try #require(try json(try await call(connection, arguments, tool: "list_my_activity"))["acts"] as? [[String: Any]])
                    .filter { $0["tool"] as? String == "list_tags" }
            }
            #expect(try await acts([:]).isEmpty, "a read, listed only when reads are asked for")
            let logged = try await acts(["include_reads": true])
            #expect(logged.map { $0["outcome"] as? String } == ["allowed", "allowed"])
            #expect(logged.map { $0["target_id"] as? String } == ["no-such-wing", nil], "\(logged)")
            #expect(logged.map { $0["target_kind"] as? String } == ["wing", nil] && logged.allSatisfy { $0["title"] == nil })
            await h.hangUp(connection)
        }
    }

    /// Listed under any grant and under the open book, since any of them can reach a note;
    /// never with no grant. A read by its hints; its schema closed; its description saying
    /// what the rows are, what they are not and which tools take what it gives.
    @Test func itIsDeclaredAsAReadThatAnyGrantLists() async throws {
        let declaration = try #require(MCPToolCatalog.declaration(named: "list_tags"))
        #expect(declaration.rung == .read && declaration.scopes == MCPToolDeclaration.everyScope && !declaration.writes)
        #expect(declaration.tool.annotations.readOnlyHint == true && declaration.tool.annotations.idempotentHint == true)
        let schema = try #require(declaration.inputSchema.objectValue)
        #expect(schema["additionalProperties"] == false && schema["required"] == nil)
        #expect(Set(schema["properties"]?.objectValue?.keys.map { $0 } ?? []) == ["wing_id", "limit", "cursor"])
        for said in ["list_wings", "list_notes", "tag_id", "wing_id", "notes", "next_cursor", "beyond_reach", "include_archived",
                     "never the wing's whole vocabulary", "the tags under it too", "only on notes of its own wing"] {
            #expect(declaration.description.contains(said), "\(said)")
        }

        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let book = try ops.createReading(name: "Lisbon", kind: .book).id
            let tag = try ops.createTag(name: "idea").id
            let one = try note(h, "one", wearing: [tag])
            let gathering = try ops.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag))).id
            for (name, grant, lists) in [
                ("on-a-note", spec(.read, .note, one), true), ("on-a-gathering", spec(.read, .gathering, gathering), true),
                ("on-a-book", spec(.read, .book, book), true), ("on-a-wing", spec(.read, .wing, ""), true),
                ("on-nothing", nil, false),
            ] {
                let connection = try await h.connect(as: name)
                _ = try h.approve(name, grant)
                let names = try await connection.client.listTools().tools.map(\.name)
                #expect(names.contains("list_tags") == lists, "\(name)")
                await h.hangUp(connection)
            }
        }
    }
}
