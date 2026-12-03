import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// The Bookcase's furniture on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md`): `rename_wing` at edit on the
// wing — the landed answer, its receipt and ONE client-named undo;
// `changed: false`; the wing's decision (the rung with her ask on the wing, a
// book grant and a wing beyond reach answering the one shape, a missing id
// byte-identical); Home reached at edit hearing that it keeps its name; a
// duplicate name landing; the call door; the once wing grant spent by the
// landed act alone; a rename changing no decision; the act's Activity rows as
// `list_my_activity` lists them. And `set_book_shelf` at edit on the book or
// gathering place — landed, the same shelf, taken off, its read on
// `list_books` (absent while unshelved, a dangling pointer unshelved too); one
// sentence for every shelf that is not a live shelf of the book's wing, said
// only after the book's decision; finished and sealed books moving; the call
// door; the once grant; no decision moving.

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

private let missingID = "00000000-0000-4000-8000-00000000dead"

@Suite("VX-1168 — the Bookcase's furniture on the wire", .serialized)
struct MCPShelvesServerTests {
    private func wingName(_ h: ServerHarness, _ id: String) throws -> String? {
        try h.database.read { try String.fetchOne($0, sql: "SELECT name FROM wing WHERE id = ?", arguments: [id]) }
    }

    private func wingRow(_ h: ServerHarness, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM wing WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    /// Every wing row as stored (a sync read — the async overload would win
    /// inside the test bodies).
    private func allWings(_ h: ServerHarness) throws -> [String] {
        try h.database.read { try Row.fetchAll($0, sql: "SELECT * FROM wing ORDER BY id").map(\.description) }
    }

    private func activityCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_activity") ?? 0 }
    }

    private func renamed(_ id: String, _ name: String, changed: Bool) -> String {
        #"{"changed":\#(changed),"name":"\#(name)","wing_id":"\#(id)"}"#
    }

    private func shelved(_ id: String, _ shelf: String?, changed: Bool) -> String {
        #"{"book_id":"\#(id)","changed":\#(changed),"shelf_id":\#(shelf.map { "\"\($0)\"" } ?? "null")}"#
    }

    /// Where a reading sits, as stored: its pointer and its "my order" key.
    private func place(_ h: ServerHarness, _ id: String) throws -> [String?] {
        try h.database.read { db in
            let row = try Row.fetchOne(db, sql: "SELECT shelf_id, shelf_position FROM reading WHERE id = ?", arguments: [id])
            return [row?["shelf_id"], row?["shelf_position"]]
        }
    }

    private func readingRow(_ h: ServerHarness, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM reading WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    /// `list_books`' row for one reading.
    private func listed(_ connection: HarnessConnection, _ id: String) async throws -> [String: Any]? {
        let books = try object(try await call(connection, "list_books", [:]))["books"] as? [[String: Any]]
        return books?.first { $0["id"] as? String == id }
    }

    // MARK: - rename_wing

    @Test func aWingRenameLandsAtEditWithItsAnswerReceiptOneUndoAndListWingsReadsIt() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let landed = try await call(connection, "rename_wing", [
                "wing_id": .string(studio.id), "name": .string("  Workshop "),
            ])
            #expect(landed.isError != true && text(landed) == renamed(studio.id, "Workshop", changed: true),
                    "her body's trim: \(text(landed))")
            #expect(try wingName(h, studio.id) == "Workshop")
            #expect(h.receipts.value.map(\.act) == [.wingRename])
            #expect(h.receipts.value.first?.targetID == studio.id && h.receipts.value.first?.targetTitle == "Workshop"
                    && h.receipts.value.first?.detail == "Studio", "the wing as it now reads, the old name beside it")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's wing rename")
            let wings = try object(try await call(connection, "list_wings", [:]))["wings"] as? [[String: Any]]
            #expect(wings?.first { $0["wing_id"] as? String == studio.id }?["name"] as? String == "Workshop")

            for again in ["Workshop", " Workshop"] {
                let same = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string(again)])
                #expect(text(same) == renamed(studio.id, "Workshop", changed: false))
            }
            #expect(h.undoStack.depth == 1 && h.receipts.value.count == 1, "nothing for the no-op")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try wingName(h, studio.id) == "Studio")
            _ = try h.undoStack.redo(with: h.writeOperations)
            #expect(try wingName(h, studio.id) == "Workshop")
            await h.hangUp(connection)
        }
    }

    /// The WING decides: write new on it is too low (her ask raised at edit on
    /// the wing); a book grant reaches no wing's name; a wing beyond reach
    /// answers exactly as an id that names nothing.
    @Test func theWingAtEditDecidesAndAHiddenWingIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let attic = try h.operations.createWing(name: "Attic")
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .wing, studio.id))
            let low = try await call(writer, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Lab")])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .wing && h.asks.value.last?.scopeID == studio.id
                    && h.asks.value.last?.rung == .edit)
            let booked = try await h.connect(as: "booked")
            _ = try h.approve("booked", spec(.edit, .book, book.id))
            let onBook = try await call(booked, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Lab")])
            #expect(onBook.isError == true && text(onBook) == MCPRefusalCopy.words(.notShared, .wing))
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .wing, studio.id))
            let hidden = try await call(editor, "rename_wing", ["wing_id": .string(attic.id), "name": .string("Lab")])
            let missing = try await call(editor, "rename_wing", ["wing_id": .string(missingID), "name": .string("Lab")])
            #expect(hidden.isError == true && text(hidden) == text(missing), "a hidden wing reads as missing")
            #expect(text(missing) == MCPRefusalCopy.words(.notShared, .wing))
            #expect(try wingName(h, studio.id) == "Studio" && wingName(h, attic.id) == "Attic")
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            for connection in [writer, booked, editor] { await h.hangUp(connection) }
        }
    }

    /// Home has no row and is never renamed: reached at edit it says so in
    /// words, nothing written; beyond reach it is the one shape, like any wing.
    @Test func homeReachedAtEditKeepsItsNameAndBeyondReachIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let homeEditor = try await h.connect(as: "home-editor")
            _ = try h.approve("home-editor", spec(.edit, .wing, ""))
            let before = try allWings(h)
            let home = try await call(homeEditor, "rename_wing", ["wing_id": .string(""), "name": .string("Lobby")])
            #expect(home.isError == true && text(home) == MCPWriteTools.homeKeepsItsNameWords)
            let outsider = try await h.connect(as: "outsider")
            _ = try h.approve("outsider", spec(.edit, .wing, studio.id))
            let beyond = try await call(outsider, "rename_wing", ["wing_id": .string(""), "name": .string("Lobby")])
            let missing = try await call(outsider, "rename_wing", ["wing_id": .string(missingID), "name": .string("Lobby")])
            #expect(beyond.isError == true && text(beyond) == text(missing)
                    && text(beyond) == MCPRefusalCopy.words(.notShared, .wing))
            #expect(try allWings(h) == before)
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            for connection in [homeEditor, outsider] { await h.hangUp(connection) }
        }
    }

    /// Duplicate names are legal (nothing checked or said) — another wing's
    /// name, a hidden wing's, and Home's land; a name's U+0000 is stored
    /// without it and counted (VX-357).
    @Test func aDuplicateNameLandsAndANamesNullIsRemovedAndCounted() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            _ = try h.operations.createWing(name: "Attic")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            for name in ["Attic", "Home", "attic"] {
                let landed = try object(try await call(connection, "rename_wing", [
                    "wing_id": .string(studio.id), "name": .string(name),
                ]))
                #expect(landed["changed"] as? Bool == true && landed["name"] as? String == name)
            }
            let stripped = try object(try await call(connection, "rename_wing", [
                "wing_id": .string(studio.id), "name": .string("St\u{0}udio"),
            ]))
            #expect(stripped["name"] as? String == "Studio" && stripped[MCPNullCharacters.answerKey] as? Int == 1)
            #expect(try wingName(h, studio.id) == "Studio")
            await h.hangUp(connection)
        }
    }

    /// A wing deleted since its grant was made, reached at edit, refuses in
    /// her op's words.
    @Test func aDeadWingReachedAtEditRefusesInHerOpsWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let gone = try h.operations.createWing(name: "Gone")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, gone.id))
            try h.operations.deleteWing(gone.id)
            let refused = try await call(connection, "rename_wing", ["wing_id": .string(gone.id), "name": .string("Back")])
            #expect(refused.isError == true && text(refused) == "Refused: \(OperationError.wingNotFound(id: gone.id))")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func theCallDoorRefusesAMissingWingOrABlankNameBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let before = try activityCount(h)
            let stored = try wingRow(h, studio.id)
            let cases: [([String: Value], String)] = [
                (["name": .string("Lab")], "wing_id is required (\"\" is Home)."),
                (["wing_id": .string(studio.id)], "name is required."),
                (["wing_id": .string(studio.id), "name": .string("   ")], "name is required."),
                (["wing_id": .string(studio.id), "name": .string("\u{0}")], "name is required."),
                (["wing_id": .string(studio.id), "name": .int(3)], "name must be a string."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "rename_wing", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let undeclared = try await call(connection, "rename_wing", [
                "wing_id": .string(studio.id), "name": .string("Lab"), "glyph": .string("x"),
            ])
            #expect(undeclared.isError == true, "the schema is closed (VX-606)")
            #expect(try activityCount(h) == before && wingRow(h, studio.id) == stored)
            await h.hangUp(connection)
        }
    }

    @Test func aOnceWingGrantIsSpentByTheLandedActAloneInsideItsTransaction() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            let low = try #require(try h.approve("claude-code", spec(.writeNew, .wing, studio.id, .once)))
            _ = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Lab")])
            let consumed = { (id: String) in
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [id]) }
            }
            #expect(try consumed(low) == nil, "a refusal spends nothing")
            try h.operations.revokeMCPGrant(low)
            let once = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .wing, studio.id, .once))
            let landed = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Lab")])
            #expect(text(landed) == renamed(studio.id, "Lab", changed: true))
            #expect(try consumed(once) != nil, "the landed act spent it")
            let after = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Den")])
            #expect(text(after) == MCPRefusalCopy.words(.notShared, .wing), "once means once")
            #expect(try wingName(h, studio.id) == "Lab")
            await h.hangUp(connection)
        }
    }

    /// A wing's name is no fence key and no grant's address (grants hold the
    /// wing's id), so a rename changes no decision of the renaming client's —
    /// or another's — over any note or book of the wing.
    @Test func aRenameChangesNoDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            var notes: [String] = []
            for name in ["plain", "secret", "member"] {
                let note = try h.operations.createPost(title: name, wingId: studio.id)
                notes.append(note.id)
                if name == "secret" { _ = try h.operations.setNotePrivate(note.id, true) }
                if name == "member" { _ = try h.operations.addPostToReading(note.id, to: book.id) }
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .book, book.id))
            let decisions = {
                try h.database.read { db in
                    try ["claude-code", "reader"].flatMap { client in
                        let standing = try MCPGrantAuthority.standing(db, clientName: client)
                        return try notes.flatMap { note in
                            try MCPGrantRule.Rung.allCases.map { rung in
                                "\(client) \(note) \(rung): " + String(describing: MCPGrantAuthority.decide(
                                    standing, note: try Queries.mcpNoteFacts(db, noteID: note), rung: rung, consumes: false))
                            }
                        } + MCPGrantRule.Rung.allCases.map { rung in
                            "\(client) book \(rung): " + String(describing: MCPGrantAuthority.decide(
                                standing, book: try Queries.mcpBookFacts(db, readingID: book.id), rung: rung, consumes: false))
                        }
                    }
                }
            }
            let reach = try decisions()
            _ = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Workshop")])
            #expect(try wingName(h, studio.id) == "Workshop")
            #expect(try decisions() == reach, "every decision as before")
            for connection in [connection, reader] { await h.hangUp(connection) }
        }
    }

    // MARK: - set_book_shelf

    @Test func aBookGoesOnAShelfAtEditWithItsAnswerReceiptOneUndoAndItsRead() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let fiction = try h.operations.createShelf(name: "Fiction")
            let poetry = try h.operations.createShelf(name: "Poetry")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            try h.operations.setReadingShelf(novel.id, shelf: fiction.id)
            try h.operations.placeReading(novel.id, at: .top)
            let placed = try place(h, novel.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, novel.id))
            let resting = try #require(try await listed(connection, novel.id))
            #expect(resting["shelf_id"] as? String == fiction.id && resting["shelf"] as? String == "Fiction")

            let moved = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string(poetry.id),
            ])
            #expect(moved.isError != true && text(moved) == shelved(novel.id, poetry.id, changed: true), "\(text(moved))")
            #expect(try place(h, novel.id) == [poetry.id, nil], "her body: it arrives at the end of the shelf")
            #expect(h.receipts.value.map(\.act) == [.bookShelf])
            #expect(h.receipts.value.first?.targetTitle == "Novel" && h.receipts.value.first?.detail == "Poetry")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's book shelving")
            let now = try #require(try await listed(connection, novel.id))
            #expect(now["shelf_id"] as? String == poetry.id && now["shelf"] as? String == "Poetry")

            let same = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string(poetry.id),
            ])
            #expect(text(same) == shelved(novel.id, poetry.id, changed: false))
            #expect(h.undoStack.depth == 1 && h.receipts.value.count == 1, "nothing for the no-op")

            let off = try await call(connection, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .null])
            #expect(text(off) == shelved(novel.id, nil, changed: true))
            #expect(h.receipts.value.last?.act == .bookShelf && h.receipts.value.last?.detail == nil, "taken off")
            let unshelved = try #require(try await listed(connection, novel.id))
            #expect(unshelved["shelf_id"] == nil && unshelved["shelf"] == nil, "absent while unshelved (G-12)")

            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try place(h, novel.id) == [poetry.id, nil])
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try place(h, novel.id) == placed, "back on Fiction at its exact earlier key")
            await h.hangUp(connection)
        }
    }

    /// A gathering is a shelf citizen too, decided as a PLACE at edit — its
    /// own grant or its wing's (never a note or book grant).
    @Test func aGatheringGoesOnAShelfAtEditOnItsPlace() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let tag = try h.operations.createTag(name: "idea")
            let board = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .gathering, board.id))
            let low = try await call(reader, "set_book_shelf", ["book_id": .string(board.id), "shelf_id": .string(shelf.id)])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .gathering && h.asks.value.last?.rung == .edit)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .gathering, board.id))
            let landed = try await call(connection, "set_book_shelf", [
                "book_id": .string(board.id), "shelf_id": .string(shelf.id),
            ])
            #expect(text(landed) == shelved(board.id, shelf.id, changed: true))
            #expect(h.receipts.value.map(\.act) == [.gatheringShelf])
            #expect(h.undoStack.topLabel == "claude-code's gathering shelving")
            let row = try #require(try await listed(connection, board.id))
            #expect(row["kind"] as? String == "gathering" && row["shelf_id"] as? String == shelf.id
                    && row["shelf"] as? String == "Desk")
            for connection in [reader, connection] { await h.hangUp(connection) }
        }
    }

    /// ONE sentence for every shelf id that is not a live shelf of the book's
    /// own wing — another wing's, a deleted one, an id naming nothing, an
    /// empty one — byte for byte, nothing written.
    @Test func aShelfNotOfTheBooksWingAnswersOneSentenceWhateverTheReason() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let attic = try h.operations.createWing(name: "Attic")
            let away = try h.operations.createShelf(name: "Away", wingID: attic.id)
            let gone = try h.operations.createShelf(name: "Gone")
            try h.operations.deleteShelf(gone.id)
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let stored = try readingRow(h, novel.id)
            for shelfID in [away.id, gone.id, missingID, ""] {
                let refused = try await call(connection, "set_book_shelf", [
                    "book_id": .string(novel.id), "shelf_id": .string(shelfID),
                ])
                #expect(refused.isError == true && text(refused) == MCPWriteTools.notAShelfOfTheBooksWingWords,
                        "\(shelfID): \(text(refused))")
            }
            #expect(try readingRow(h, novel.id) == stored && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    /// The BOOK decides first: the rung with her ask on the book; a book
    /// beyond reach is the one shape whatever shelf is named — a good shelf
    /// or a bad one — byte-identical to an id naming nothing.
    @Test func theBookDecidesFirstAndAHiddenBookIsTheOneShapeWhateverTheShelf() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .book, novel.id))
            let low = try await call(writer, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .string(shelf.id)])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .book && h.asks.value.last?.scopeID == novel.id
                    && h.asks.value.last?.rung == .edit)
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .wing, ""))
            var answers: [String] = []
            for (book, shelfID) in [(locket.id, Value.string(shelf.id)), (locket.id, .string(missingID)),
                                    (locket.id, .null), (missingID, .string(shelf.id)), (missingID, .null)] {
                let refused = try await call(editor, "set_book_shelf", ["book_id": .string(book), "shelf_id": shelfID])
                #expect(refused.isError == true)
                answers.append(text(refused))
            }
            #expect(Set(answers) == [MCPRefusalCopy.words(.notShared, .book)], "\(answers)")
            #expect(try place(h, locket.id) == [nil, nil] && place(h, novel.id) == [nil, nil])
            for connection in [writer, editor] { await h.hangUp(connection) }
        }
    }

    /// Where a book sits is no part of its text: a finished or sealed book
    /// moves, as at her door.
    @Test func aFinishedOrSealedBookMovesBetweenShelves() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let done = try h.operations.createReading(name: "Done", kind: .book)
            try h.operations.lockReading(done.id)
            let sealed = try h.operations.createReading(name: "Sealed", kind: .book)
            _ = try h.operations.sealReading(sealed.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            for book in [done.id, sealed.id] {
                let landed = try await call(connection, "set_book_shelf", [
                    "book_id": .string(book), "shelf_id": .string(shelf.id),
                ])
                #expect(text(landed) == shelved(book, shelf.id, changed: true), "\(text(landed))")
            }
            await h.hangUp(connection)
        }
    }

    /// A pointer to a shelf deleted since reads UNSHELVED: `list_books`
    /// carries no shelf, and taking the book off its shelf writes nothing.
    @Test func aDanglingPointerReadsUnshelvedOnTheWire() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let gone = try h.operations.createShelf(name: "Gone")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            try h.operations.setReadingShelf(novel.id, shelf: gone.id)
            try h.operations.placeReading(novel.id, at: .top)
            try h.operations.deleteShelf(gone.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, novel.id))
            let row = try #require(try await listed(connection, novel.id))
            #expect(row["shelf_id"] == nil && row["shelf"] == nil)
            let stored = try readingRow(h, novel.id)
            let off = try await call(connection, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .null])
            #expect(text(off) == shelved(novel.id, nil, changed: false))
            #expect(try readingRow(h, novel.id) == stored && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    @Test func theCallDoorRefusesAMissingOrWrongShelfBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, novel.id))
            let before = try activityCount(h)
            let cases: [([String: Value], String)] = [
                (["book_id": .string(novel.id)], MCPWriteTools.shelfRequiredWords),
                (["book_id": .string(novel.id), "shelf_id": .int(3)], "shelf_id must be a string."),
                (["shelf_id": .null], "book_id is required."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "set_book_shelf", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let nul = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string("s\u{0}x"),
            ])
            #expect(nul.isError == true && text(nul).hasPrefix("shelf_id holds a null character"), "\(text(nul))")
            #expect(try activityCount(h) == before && place(h, novel.id) == [nil, nil])
            await h.hangUp(connection)
        }
    }

    @Test func aOnceBookGrantIsSpentByTheLandedShelvingAlone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, novel.id, .once)))
            let consumed = { (id: String) in
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [id]) }
            }
            let refused = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string(missingID),
            ])
            #expect(text(refused) == MCPWriteTools.notAShelfOfTheBooksWingWords)
            #expect(try consumed(once) == nil, "a refusal inside the act spends nothing (its transaction rolled back)")
            let landed = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string(shelf.id),
            ])
            #expect(text(landed) == shelved(novel.id, shelf.id, changed: true))
            #expect(try consumed(once) != nil, "the landed act spent it")
            let after = try await call(connection, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .null])
            #expect(text(after) == MCPRefusalCopy.words(.notShared, .book), "once means once")
            await h.hangUp(connection)
        }
    }

    /// A shelf is no fence key and no grant place: shelving changes no
    /// decision of any client's over any note or book. A book-grant holder
    /// places its book on any live shelf of the book's wing whose id it has
    /// (P-1168-3), a shelf no book it reads sits on included.
    @Test func shelvingChangesNoDecisionAndABookGrantReachesItsWingsShelves() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let hers = try h.operations.createReading(name: "Hers", kind: .book)
            try h.operations.setReadingShelf(hers.id, shelf: shelf.id)
            var notes: [String] = []
            for name in ["member", "secret"] {
                let note = try h.operations.createPost(title: name)
                notes.append(note.id)
                _ = try h.operations.addPostToReading(note.id, to: novel.id)
                if name == "secret" { _ = try h.operations.setNotePrivate(note.id, true) }
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, novel.id))
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .wing, ""))
            let decisions = {
                try h.database.read { db in
                    try ["claude-code", "reader"].flatMap { client in
                        let standing = try MCPGrantAuthority.standing(db, clientName: client)
                        return try notes.flatMap { note in
                            try MCPGrantRule.Rung.allCases.map { rung in
                                "\(client) \(note) \(rung): " + String(describing: MCPGrantAuthority.decide(
                                    standing, note: try Queries.mcpNoteFacts(db, noteID: note), rung: rung, consumes: false))
                            }
                        } + [novel.id, hers.id].flatMap { book in
                            try MCPGrantRule.Rung.allCases.map { rung in
                                "\(client) \(book) \(rung): " + String(describing: MCPGrantAuthority.decide(
                                    standing, book: try Queries.mcpBookFacts(db, readingID: book), rung: rung,
                                    consumes: false))
                            }
                        }
                    }
                }
            }
            let reach = try decisions()
            let landed = try await call(connection, "set_book_shelf", [
                "book_id": .string(novel.id), "shelf_id": .string(shelf.id),
            ])
            #expect(text(landed) == shelved(novel.id, shelf.id, changed: true))
            #expect(try decisions() == reach, "every decision as before")
            for connection in [connection, reader] { await h.hangUp(connection) }
        }
    }

    /// `list_my_activity` lists the act's rows as logged: the book the client
    /// sent, landed with its name, refused (a shelf of another wing) titleless.
    @Test func listMyActivityListsTheShelvingsRows() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let shelf = try h.operations.createShelf(name: "Desk")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, novel.id))
            _ = try await call(connection, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .string(shelf.id)])
            _ = try await call(connection, "set_book_shelf", ["book_id": .string(novel.id), "shelf_id": .string(missingID)])
            let acts = try object(try await call(connection, "list_my_activity", [:]))["acts"] as? [[String: Any]] ?? []
            #expect(acts.count == 2)
            let refused = try #require(acts.first)
            #expect(refused["tool"] as? String == "set_book_shelf" && refused["outcome"] as? String == "refused")
            #expect(refused["target_kind"] as? String == "book" && refused["target_id"] as? String == novel.id)
            #expect(refused["title"] == nil)
            let landed = try #require(acts.last)
            #expect(landed["tool"] as? String == "set_book_shelf" && landed["outcome"] as? String == "allowed")
            #expect(landed["target_id"] as? String == novel.id && landed["title"] as? String == "Novel")
            await h.hangUp(connection)
        }
    }

    /// `list_my_activity` lists the act's rows as logged: the wing the client
    /// sent, a landed row under the wing's new name, a refused one titleless.
    @Test func listMyActivityListsTheRenamesRows() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            _ = try await call(connection, "rename_wing", ["wing_id": .string(studio.id), "name": .string("Workshop")])
            _ = try await call(connection, "rename_wing", ["wing_id": .string(missingID), "name": .string("Lab")])
            let acts = try object(try await call(connection, "list_my_activity", [:]))["acts"] as? [[String: Any]] ?? []
            #expect(acts.count == 2)
            let refused = try #require(acts.first)
            #expect(refused["tool"] as? String == "rename_wing" && refused["outcome"] as? String == "refused")
            #expect(refused["target_kind"] as? String == "wing" && refused["target_id"] as? String == missingID)
            #expect(refused["title"] == nil, "a refused row never carries a title")
            let landed = try #require(acts.last)
            #expect(landed["tool"] as? String == "rename_wing" && landed["outcome"] as? String == "allowed")
            #expect(landed["target_kind"] as? String == "wing" && landed["target_id"] as? String == studio.id)
            #expect(landed["title"] as? String == "Workshop", "logged under its new name, as a renamed book is")
            await h.hangUp(connection)
        }
    }
}
