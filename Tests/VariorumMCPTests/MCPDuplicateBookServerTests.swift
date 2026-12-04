import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// HER DUPLICATE BOOK… on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md`, A-1168-8, R-1168-2): `duplicate_book`
// at READ on the book and WRITE NEW on its wing. A plain duplicate pointing at
// every member, hidden ones included, its answer naming only what the client
// reads; a duplicate with copies holding copies of the readable unfenced
// members alone, its answer always carrying the not-copied sentence; her
// receipt and her Activity counting what stayed out; ONE client-named undo;
// each side decided with her ask raised there; hidden and missing answering
// one shape; the gathering sentence, the owned book's sentence naming
// `with_copies` and the name the client can read; the call door; the once
// grants of both sides spent by the landed act alone; no reach widened; and
// `list_my_activity`'s rows.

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

private func object(_ result: (content: [Tool.Content], isError: Bool?)) throws -> [String: Any] {
    try #require(try JSONSerialization.jsonObject(with: Data(text(result).utf8)) as? [String: Any])
}

private func duplicate(_ bookID: String, _ name: String, withCopies: Bool? = nil) -> [String: Value] {
    var arguments: [String: Value] = ["book_id": .string(bookID), "name": .string(name)]
    if let withCopies { arguments["with_copies"] = .bool(withCopies) }
    return arguments
}

private let missingID = "00000000-0000-4000-8000-00000000dead"

@Suite("VX-1168 — duplicate a book on the wire", .serialized)
struct MCPDuplicateBookServerTests {
    private func liveNotes(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE deleted_at IS NULL") ?? -1 }
    }

    private func liveBooks(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM reading WHERE deleted_at IS NULL") ?? -1 }
    }

    private func consumed(_ h: ServerHarness, _ grantID: String?) throws -> Bool {
        try h.database.read { db in
            try String.fetchOne(db, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [grantID]) != nil
        }
    }

    /// The live MEMBER notes of a book, in its stored order.
    private func members(_ h: ServerHarness, _ bookID: String) throws -> [String] {
        try h.database.read { db in
            try String.fetchAll(
                db,
                sql: """
                    SELECT post_id FROM reading_post WHERE reading_id = ? AND deleted_at IS NULL AND status = 'member'
                    ORDER BY position, id
                    """,
                arguments: [bookID])
        }
    }

    /// The activity log's acts, newest first.
    private func loggedActs(_ h: ServerHarness) throws -> [String] {
        try h.database.read { try String.fetchAll($0, sql: "SELECT act FROM mcp_activity ORDER BY id DESC") }
    }

    private func notShared(_ target: MCPRefusalCopy.Target) -> String {
        MCPRefusalCopy.words(.notShared, target)
    }

    /// "Orbit" (Home) with a chapter; three members in order — "first", a
    /// Private "secret", and "third" filed in the chapter and pinned.
    private func world(_ h: ServerHarness) throws -> (book: String, first: String, secret: String, third: String) {
        let ops = h.operations
        let book = try ops.createReading(name: "Orbit", kind: .book)
        let chapter = try ops.createSection(in: book.id, name: "One")
        var ids: [String] = []
        for name in ["first", "secret", "third"] {
            let note = try ops.newPostInReading(book.id, title: name)
            _ = try ops.newBlock(in: note.id, text: "\(name) words.", registeringUndo: false)
            ids.append(note.id)
        }
        _ = try ops.setNotePrivate(ids[1], true)
        try ops.assignPostToSection(ids[2], in: book.id, section: chapter.id)
        try ops.setMembershipPinned(ids[2], in: book.id, pinned: true)
        return (book.id, ids[0], ids[1], ids[2])
    }

    // MARK: - Plain: the same notes

    @Test func aPlainDuplicateLandsPointingAtEveryMemberAndAnswersOnlyWhatItReads() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let notes = try liveNotes(h)

            let landed = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit again"))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["book_id", "source_book_id", "name", "wing_id", "with_copies", "note_ids",
                                         "note_count", "beyond_reach"])
            let newBook = try #require(answer["book_id"] as? String)
            #expect(answer["source_book_id"] as? String == w.book && answer["name"] as? String == "Orbit again")
            #expect(answer["wing_id"] as? String == "" && answer["with_copies"] as? Bool == false)
            #expect(answer["note_ids"] as? [String] == [w.first, w.third] && answer["note_count"] as? Int == 2,
                    "the members it can read, in order")
            #expect(answer["beyond_reach"] as? String == MCPWriteTools.beyondReachNotesListedWords)
            #expect(try members(h, newBook) == [w.first, w.secret, w.third], "every member rides, the hidden one too")
            #expect(try liveNotes(h) == notes, "nothing copied")
            let acts = try loggedActs(h)
            #expect(acts.first == "duplicate_book", "\(acts)")
            #expect(!acts.contains { $0.hasPrefix(MCPDuplicateBookActivity.copiesActPrefix) },
                    "a plain duplicate writes no line of hers beside its own")

            // G-5: the hidden member is no nearer — not listed, not readable.
            let listed = try object(try await call(connection, "list_notes", ["book_id": .string(newBook)]))
            #expect(Set((listed["notes"] as? [[String: Any]])?.compactMap { $0["id"] as? String } ?? [])
                    == [w.first, w.third])
            let read = try await call(connection, "read_note", ["note_id": .string(w.secret)])
            #expect(read.isError == true && text(read) == notShared(.note))

            // ONE client-named entry; her receipt names both books and opens the new one.
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's book duplicate")
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .bookDuplicate && receipt.targetID == newBook && receipt.targetTitle == "Orbit again")
            #expect(receipt.detail == "Orbit" && receipt.show == .book(bookID: newBook, sectionID: nil))

            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's book duplicate")
            #expect(try members(h, newBook).isEmpty)
            #expect(try members(h, w.book) == [w.first, w.secret, w.third], "the source untouched")
            #expect(try liveNotes(h) == notes)
            await h.hangUp(connection)
        }
    }

    // MARK: - With copies: what it can read, and nothing of the rest

    @Test func aDuplicateWithCopiesCopiesWhatItCanReadAndLeavesTheRestOut() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let notes = try liveNotes(h)

            let landed = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit copied", withCopies: true))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["book_id", "source_book_id", "name", "wing_id", "with_copies", "copies",
                                         "copy_count", "beyond_reach"])
            let newBook = try #require(answer["book_id"] as? String)
            #expect(answer["with_copies"] as? Bool == true)
            #expect(answer["beyond_reach"] as? String == "Notes beyond your reach, if any, were not copied.")
            let copies = try #require(answer["copies"] as? [[String: String]])
            #expect(copies.map { $0["source_note_id"] } == [w.first, w.third], "the readable members' copies, in order")
            #expect(answer["copy_count"] as? Int == 2)
            let copyIDs = copies.compactMap { $0["note_id"] }
            #expect(try members(h, newBook) == copyIDs, "the copies are the members; the secret is not in it at all")
            #expect(try liveNotes(h) == notes + 2, "no copy of the secret was made")

            // Her side says exactly what happened: the receipt and her Activity
            // count the member left out; the client's own log never lists it.
            #expect(h.undoStack.topLabel == "claude-code's book duplicate with copies")
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .bookDuplicateWithCopies && receipt.targetID == newBook && receipt.count == 1)
            #expect(Array(try loggedActs(h).prefix(2)) == ["duplicate_book", "duplicate_book_copies:1"])
            let own = try object(try await call(connection, "list_my_activity", [:]))
            let tools = (own["acts"] as? [[String: Any]] ?? [])
                .compactMap { $0["tool"] as? String }
            #expect(tools.first == "duplicate_book" && !tools.contains { $0.hasPrefix("duplicate_book_copies") },
                    "\(own)")

            // One undo removes the new book and every copy.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's book duplicate with copies")
            #expect(try liveNotes(h) == notes && members(h, newBook).isEmpty)
            await h.hangUp(connection)
        }
    }

    /// Nothing left out: the answer still carries the sentence, and her
    /// Activity line for the copies says nothing is missing.
    @Test func aDuplicateWithCopiesThatLeavesNothingOutStillSaysTheSentence() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Plain", kind: .book)
            let note = try h.operations.newPostInReading(book.id, title: "only")
            _ = try h.operations.newBlock(in: note.id, text: "Only words.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .wing, ""))
            let answer = try object(try await call(connection, "duplicate_book", duplicate(book.id, "Plain copied", withCopies: true)))
            #expect(answer["beyond_reach"] as? String == "Notes beyond your reach, if any, were not copied.")
            #expect(answer["copy_count"] as? Int == 1)
            #expect(h.receipts.value.last?.count == 0)
            #expect(Array(try loggedActs(h).prefix(2)) == ["duplicate_book", "duplicate_book_copies"])
            await h.hangUp(connection)
        }
    }

    // MARK: - The two decisions

    /// A client whose write new is only the BOOK can read it but can't name
    /// where a new book is born: it hears the wing's refusal, and her ask is for
    /// the WING at write new; the refused row names no target on the client's
    /// own log (the wing was resolved, never sent).
    @Test func aBookLevelWriteNewHearsTheWingsRefusalAndAsksForTheWing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, w.book))
            let books = try liveBooks(h)
            h.asks.setValue([])

            let refused = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit again"))
            #expect(refused.isError == true && text(refused) == notShared(.wing), "\(text(refused))")
            #expect(h.asks.value.map(\.scopeKind) == [.wing] && h.asks.value.first?.scopeID == ""
                    && h.asks.value.first?.rung == .writeNew)
            #expect(try liveBooks(h) == books && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            let own = try object(try await call(connection, "list_my_activity", [:]))
            let row = try #require((own["acts"] as? [[String: Any]])?.first)
            #expect(row["tool"] as? String == "duplicate_book" && row["outcome"] as? String == "refused")
            #expect(row["target_kind"] == nil && row["target_id"] == nil, "the resolved wing is never answered")
            await h.hangUp(connection)
        }
    }

    /// The BOOK first, at read: a client that can't reach it hears the one
    /// shape, its ask on the book at read; the wing is not asked for.
    @Test func theBookIsDecidedFirstAtReadWithHerAskThere() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .wing, studio.id))
            h.asks.setValue([])
            let refused = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit again"))
            #expect(refused.isError == true && text(refused) == notShared(.book))
            #expect(h.asks.value.map(\.scopeKind) == [.book] && h.asks.value.first?.rung == .read)
            await h.hangUp(connection)
        }
    }

    @Test func aHiddenOrMissingBookAnswersTheOneShapeWithNoAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            let entry = try h.operations.createOrOpenJournalEntry(entryDate: "2026-07-01").container
            _ = try h.operations.newBlock(in: entry.id, text: "Dear diary.", registeringUndo: false)
            guard case .shelved(let daily) = h.operations.shelveInDailyJournalBook(entry.id) else {
                Issue.record("the daily door did not file the entry")
                return
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let books = try liveBooks(h)
            h.asks.setValue([])
            for id in [locket.id, daily, missingID] {
                for copies in [false, true] {
                    let refused = try await call(connection, "duplicate_book", duplicate(id, "Twin", withCopies: copies))
                    #expect(refused.isError == true && text(refused) == notShared(.book), "\(text(refused))")
                }
            }
            #expect(h.asks.value.isEmpty, "no ask on a fenced book or an id naming nothing")
            #expect(try liveBooks(h) == books && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - Its own sentences

    @Test func aGatheringItCanReadHearsItsSentenceAndOneItCantTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "board")
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let studio = try h.operations.createWing(name: "Studio")
            let studioTag = try h.operations.createTag(name: "board", wingID: studio.id)
            let hidden = try h.operations.createReading(
                name: "Hidden board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(studioTag.id)),
                wingId: studio.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let readable = try await call(connection, "duplicate_book", duplicate(gathering.id, "Board again"))
            #expect(readable.isError == true && text(readable) == MCPWriteTools.gatheringDuplicateWords("Board"))
            let unreadable = try await call(connection, "duplicate_book", duplicate(hidden.id, "Board again"))
            #expect(unreadable.isError == true && text(unreadable) == notShared(.book))
            await h.hangUp(connection)
        }
    }

    /// An OWNED book duplicates with copies only: the plain call hears her op's
    /// refusal in words naming `with_copies`, and nothing lands.
    @Test func anOwnedBookWithoutCopiesHearsWithCopiesNamed() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let vault = try h.operations.createReading(name: "Vault", kind: .book)
            let note = try h.operations.newPostInReading(vault.id, title: "kept")
            _ = try h.operations.newBlock(in: note.id, text: "Kept words.", registeringUndo: false)
            _ = try h.operations.setReadingOwned(vault.id, owned: true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let books = try liveBooks(h)
            let refused = try await call(connection, "duplicate_book", duplicate(vault.id, "Vault again"))
            #expect(refused.isError == true && text(refused) == MCPWriteTools.ownedBookDuplicateWords)
            #expect(text(refused).contains("with_copies"))
            #expect(try liveBooks(h) == books && h.undoStack.depth == 0)
            let landed = try await call(connection, "duplicate_book", duplicate(vault.id, "Vault again", withCopies: true))
            #expect(landed.isError != true, "\(text(landed))")
            await h.hangUp(connection)
        }
    }

    /// The name is checked only among the books this client can READ in the
    /// book's wing: a readable one refuses, a Private one neither refuses nor
    /// is named, and a name holding U+0000 is stored without it and says so.
    @Test func theNameIsCheckedAmongTheBooksItCanReadInTheWing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            _ = try h.operations.createReading(name: "Taken", kind: .book)
            let secret = try h.operations.createReading(name: "Secret", kind: .book)
            _ = try h.operations.setBookPrivate(secret.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))

            let taken = try await call(connection, "duplicate_book", duplicate(w.book, "taken"))
            #expect(taken.isError == true && text(taken).contains("duplicateBookName"), "\(text(taken))")
            let hiddenTwin = try await call(connection, "duplicate_book", duplicate(w.book, "Secret"))
            #expect(hiddenTwin.isError != true, "a book it can't read neither blocks the name nor is named")
            let stripped = try object(try await call(connection, "duplicate_book", duplicate(w.book, "Or\u{0}bit two")))
            #expect(stripped["name"] as? String == "Orbit two" && stripped["null_characters_removed"] as? Int == 1)
            await h.hangUp(connection)
        }
    }

    // MARK: - The call door

    @Test func theCallDoorRefusesBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let noName = try await call(connection, "duplicate_book", ["book_id": .string(w.book)])
            #expect(noName.isError == true && text(noName) == "name is required.")
            let blank = try await call(connection, "duplicate_book", duplicate(w.book, "   "))
            #expect(blank.isError == true && text(blank) == "name is required.")
            var arguments = duplicate(w.book, "x")
            arguments["with_copies"] = .string("yes")
            let notBool = try await call(connection, "duplicate_book", arguments)
            #expect(notBool.isError == true && text(notBool) == "with_copies must be true or false.")
            arguments = duplicate(w.book, "x")
            arguments["deep"] = .bool(true)
            let undeclared = try await call(connection, "duplicate_book", arguments)
            #expect(undeclared.isError == true && text(undeclared).contains("deep"), "\(text(undeclared))")
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    // MARK: - Once grants: both sides as one union; a refused act spends nothing

    @Test func onceGrantsOnBothSidesSpendAsOneAndARefusedActSpendsNothing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            _ = try h.operations.createReading(name: "Taken", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            let bookGrant = try h.approve("claude-code", spec(.read, .book, w.book, .once))
            let wingGrant = try h.operations.grantMCPAccess(
                try h.client("claude-code").id, spec(.writeNew, .wing, "", .once))

            let refused = try await call(connection, "duplicate_book", duplicate(w.book, "Taken", withCopies: true))
            #expect(refused.isError == true)
            #expect(try !consumed(h, bookGrant) && !consumed(h, wingGrant), "a refused act spends nothing")

            let landed = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit once", withCopies: true))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try consumed(h, bookGrant) && consumed(h, wingGrant), "both sides spent, as one")
            #expect(try object(landed)["copy_count"] as? Int == 2,
                    "the members it read through the once grant it spent are copied")
            let again = try await call(connection, "duplicate_book", duplicate(w.book, "Orbit twice"))
            #expect(again.isError == true, "spent is spent")
            await h.hangUp(connection)
        }
    }
}
