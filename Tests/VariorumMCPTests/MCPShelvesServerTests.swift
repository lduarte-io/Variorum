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
// door; the once grant; no decision moving. And the shelf family: `list_shelves`
// under `list_notes(wing_id:)`'s decision (a once wing grant never spent, the
// open book reading any wing); `create_shelf` at edit on the wing (her glyph
// rule refusing the whole call before anything is minted); every act on an
// existing shelf at edit on the SHELF'S wing — the rung with her ask on the
// wing, a shelf beyond reach, a deleted one and an id naming nothing the one
// shape with no ask; each act's answer, receipt, one undo and no-op; the
// move's one anchor sentence; the delete naming no book; the call door, the
// once grant, no decision moving, and `list_my_activity`'s rows.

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

    // MARK: - The shelf family

    /// `list_shelves`' entries, as the wire answered them.
    private func shelves(_ connection: HarnessConnection, _ wing: String) async throws -> [[String: Any]]? {
        try object(try await call(connection, "list_shelves", ["wing_id": .string(wing)]))["shelves"] as? [[String: Any]]
    }

    private func shelfRow(_ h: ServerHarness, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM shelf WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    private func allShelves(_ h: ServerHarness) throws -> [String] {
        try h.database.read { try Row.fetchAll($0, sql: "SELECT * FROM shelf ORDER BY id").map(\.description) }
    }

    /// One call of each act on a shelf, for the walks that try every act.
    private func shelfActs(_ shelfID: String, anchor: String) -> [(String, [String: Value])] {
        [("rename_shelf", ["shelf_id": .string(shelfID), "name": .string("Lab")]),
         ("set_shelf_glyph", ["shelf_id": .string(shelfID), "glyph": .string("\u{25C6}")]),
         ("move_shelf", ["shelf_id": .string(shelfID), "after_shelf_id": .string(anchor)]),
         ("delete_shelf", ["shelf_id": .string(shelfID)])]
    }

    /// `list_notes(wing_id:)`'s decision: the wing at read, a deleted shelf
    /// absent, each glyph only where set; a wing beyond reach — another wing,
    /// a book grant's wing, an id naming nothing — is the one shape.
    @Test func listShelvesListsAWingsShelvesInStripOrderUnderListNotesDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let a = try h.operations.createShelf(name: "A")
            let b = try h.operations.createShelf(name: "B")
            try h.operations.setShelfGlyph(b.id, glyph: "\u{263E}")
            let c = try h.operations.createShelf(name: "C")
            try h.operations.moveShelf(c.id, to: .start)
            let gone = try h.operations.createShelf(name: "Gone")
            try h.operations.deleteShelf(gone.id)
            let studio = try h.operations.createWing(name: "Studio")
            _ = try h.operations.createShelf(name: "Studio shelf", wingID: studio.id)
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .wing, ""))
            let listed = try #require(try await shelves(reader, ""))
            #expect(listed.map { $0["shelf_id"] as? String } == [c.id, a.id, b.id], "strip order, the dead one absent")
            #expect(listed.map { $0["name"] as? String } == ["C", "A", "B"])
            #expect(listed.map { $0["glyph"] as? String } == [nil, nil, "\u{263E}"] && listed[0].keys.sorted() == ["name", "shelf_id"],
                    "a glyph only where set")
            let other = try await call(reader, "list_shelves", ["wing_id": .string(studio.id)])
            let missing = try await call(reader, "list_shelves", ["wing_id": .string(missingID)])
            #expect(other.isError == true && text(other) == text(missing) && text(other) == MCPRefusalCopy.words(.notShared, .wing))
            let booked = try await h.connect(as: "booked")
            _ = try h.approve("booked", spec(.edit, .book, book.id))
            let onBook = try await call(booked, "list_shelves", ["wing_id": .string(studio.id)])
            #expect(onBook.isError == true && text(onBook) == MCPRefusalCopy.words(.notShared, .wing),
                    "a book grant reaches no wing's furniture")
            #expect(h.asks.value.isEmpty, "a listing raises no ask")
            for connection in [reader, booked] { await h.hangUp(connection) }
        }
    }

    /// The once wing grant lists and is never spent by a listing (as
    /// `list_notes(wing_id:)`); the open book reads any wing's shelves.
    @Test func aOnceWingGrantListsShelvesUnspentAndTheOpenBookReadsAnyWing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let studio = try h.operations.createWing(name: "Studio")
            let loft = try h.operations.createShelf(name: "Loft", wingID: studio.id)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.read, .wing, "", .once)))
            for _ in 0..<2 {
                #expect(try await shelves(connection, "")?.map { $0["shelf_id"] as? String } == [desk.id])
            }
            let consumed = {
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [once]) }
            }
            #expect(try consumed() == nil, "a listing never spends a once grant")
            try h.operations.setMCPSwitch(.openBook, on: true)
            #expect(try await shelves(connection, studio.id)?.map { $0["shelf_id"] as? String } == [loft.id])
            #expect(try await shelves(connection, missingID)?.isEmpty == true, "the open book reads an empty wing")
            await h.hangUp(connection)
        }
    }

    @Test func aShelfIsMadeAtEditOnTheWingWithItsAnswerReceiptAndOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let first = try h.operations.createShelf(name: "First", wingID: studio.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let landed = try await call(connection, "create_shelf", [
                "wing_id": .string(studio.id), "name": .string(" Desk "), "glyph": .string("\u{263E}"),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let made = try object(landed)
            let id = try #require(made["shelf_id"] as? String)
            #expect(text(landed) == #"{"glyph":"☾","name":"Desk","shelf_id":"\#(id)","wing_id":"\#(studio.id)"}"#)
            #expect(try await shelves(connection, studio.id)?.map { $0["shelf_id"] as? String } == [first.id, id],
                    "at the strip's end")
            #expect(h.receipts.value.map(\.act) == [.shelf] && h.receipts.value.first?.targetID == id
                    && h.receipts.value.first?.targetTitle == "Desk")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's shelf")
            let plain = try object(try await call(connection, "create_shelf", [
                "wing_id": .string(studio.id), "name": .string("De\u{0}sk"), "glyph": .null,
            ]))
            #expect(plain["glyph"] == nil && plain["name"] as? String == "Desk", "no glyph key when none (G-12)")
            #expect(plain[MCPNullCharacters.answerKey] as? Int == 1, "a name's U+0000 removed and counted")
            let counted = try object(try await call(connection, "create_shelf", [
                "wing_id": .string(studio.id), "name": .string("Shelf"), "glyph": .string("\u{0}\u{2767}"),
            ]))
            #expect(counted["glyph"] as? String == "\u{2767}" && counted[MCPNullCharacters.answerKey] as? Int == 1)
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try await shelves(connection, studio.id)?.map { $0["shelf_id"] as? String } == [first.id])
            _ = try h.undoStack.redo(with: h.writeOperations)
            #expect(try await shelves(connection, studio.id)?.map { $0["shelf_id"] as? String } == [first.id, id],
                    "the redo revives it")
            await h.hangUp(connection)
        }
    }

    /// Her glyph rule refuses the whole call: nothing minted, no entry, no
    /// receipt, a once grant unspent; her words through the one chain.
    @Test func aBadGlyphRefusesTheWholeCreateAndNothingIsMade() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .wing, "", .once)))
            let before = try allShelves(h)
            for glyph in ["ab", "\u{1F600}"] {
                let refused = try await call(connection, "create_shelf", [
                    "wing_id": .string(""), "name": .string("Desk"), "glyph": .string(glyph),
                ])
                #expect(refused.isError == true
                        && text(refused) == "Refused: \(OperationError.invalidShelfGlyph(value: glyph))", "\(text(refused))")
            }
            #expect(try allShelves(h) == before && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            let consumed = {
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [once]) }
            }
            #expect(try consumed() == nil, "a refusal inside the act spends nothing")
            await h.hangUp(connection)
        }
    }

    /// The WING decides `create_shelf` at edit: write new on it is too low
    /// (her ask on the wing); a book grant reaches no wing; a wing beyond
    /// reach answers as an id naming nothing; Home under a Home grant lands;
    /// a wing deleted since its grant hears her op's words.
    @Test func createShelfDecidesTheWingAtEdit() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let attic = try h.operations.createWing(name: "Attic")
            let gone = try h.operations.createWing(name: "Gone")
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            let before = try allShelves(h)
            let writer = try await h.connect(as: "writer")
            _ = try h.approve("writer", spec(.writeNew, .wing, studio.id))
            let low = try await call(writer, "create_shelf", ["wing_id": .string(studio.id), "name": .string("Desk")])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .wing && h.asks.value.last?.scopeID == studio.id
                    && h.asks.value.last?.rung == .edit)
            let booked = try await h.connect(as: "booked")
            _ = try h.approve("booked", spec(.edit, .book, book.id))
            let onBook = try await call(booked, "create_shelf", ["wing_id": .string(studio.id), "name": .string("Desk")])
            #expect(text(onBook) == MCPRefusalCopy.words(.notShared, .wing))
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .wing, studio.id))
            let hidden = try await call(editor, "create_shelf", ["wing_id": .string(attic.id), "name": .string("Desk")])
            let missing = try await call(editor, "create_shelf", ["wing_id": .string(missingID), "name": .string("Desk")])
            #expect(hidden.isError == true && text(hidden) == text(missing)
                    && text(missing) == MCPRefusalCopy.words(.notShared, .wing))
            #expect(try allShelves(h) == before && h.undoStack.depth == 0)
            let homeEditor = try await h.connect(as: "home-editor")
            _ = try h.approve("home-editor", spec(.edit, .wing, ""))
            let home = try object(try await call(homeEditor, "create_shelf", ["wing_id": .string(""), "name": .string("Desk")]))
            #expect(home["wing_id"] as? String == "" && home["name"] as? String == "Desk")
            _ = try h.operations.grantMCPAccess(try h.client("editor").id, spec(.edit, .wing, gone.id))
            try h.operations.deleteWing(gone.id)
            let dead = try await call(editor, "create_shelf", ["wing_id": .string(gone.id), "name": .string("Desk")])
            #expect(dead.isError == true && text(dead) == "Refused: \(OperationError.wingNotFound(id: gone.id))")
            for connection in [writer, booked, editor, homeEditor] { await h.hangUp(connection) }
        }
    }

    /// Every act on an existing shelf decides the shelf's WING at edit: a
    /// wing read or written below edit hears the rung with her ask on the
    /// wing; a shelf of a wing beyond reach, a deleted shelf and an id naming
    /// nothing are the one shape, byte for byte, with no ask; a book grant in
    /// the wing reaches none of its shelves.
    @Test func aShelfActDecidesTheShelfsWingAtEditAndAHiddenShelfIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let attic = try h.operations.createWing(name: "Attic")
            let desk = try h.operations.createShelf(name: "Desk", wingID: studio.id)
            let anchor = try h.operations.createShelf(name: "Anchor", wingID: studio.id)
            let loft = try h.operations.createShelf(name: "Loft", wingID: attic.id)
            let gone = try h.operations.createShelf(name: "Gone", wingID: studio.id)
            try h.operations.deleteShelf(gone.id)
            let book = try h.operations.createReading(name: "Book", kind: .book, wingId: studio.id)
            let before = try allShelves(h)
            for (name, rung) in [("reader", MCPGrantRule.Rung.read), ("writer", .writeNew)] {
                let low = try await h.connect(as: name)
                _ = try h.approve(name, spec(rung, .wing, studio.id))
                for (tool, arguments) in shelfActs(desk.id, anchor: anchor.id) {
                    let asks = h.asks.value.count
                    let refused = try await call(low, tool, arguments)
                    #expect(refused.isError == true && text(refused)
                            == MCPRefusalCopy.words(.rungTooLow(granted: rung), .wing, asked: true), "\(name) \(tool)")
                    #expect(h.asks.value.count == asks + 1 && h.asks.value.last?.scopeKind == .wing
                            && h.asks.value.last?.scopeID == studio.id && h.asks.value.last?.rung == .edit)
                }
                await h.hangUp(low)
            }
            let editor = try await h.connect(as: "editor")
            _ = try h.approve("editor", spec(.edit, .wing, studio.id))
            let booked = try await h.connect(as: "booked")
            _ = try h.approve("booked", spec(.edit, .book, book.id))
            let asks = h.asks.value.count
            for (connection, shelfID) in [(editor, loft.id), (editor, gone.id), (editor, missingID), (booked, desk.id)] {
                for (tool, arguments) in shelfActs(shelfID, anchor: anchor.id) {
                    let refused = try await call(connection, tool, arguments)
                    #expect(refused.isError == true && text(refused) == MCPRefusalCopy.words(.notShared, .wing),
                            "\(tool) \(shelfID): \(text(refused))")
                }
            }
            #expect(h.asks.value.count == asks, "a shelf beyond reach raises no ask (hidden is missing)")
            #expect(try allShelves(h) == before && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            for connection in [editor, booked] { await h.hangUp(connection) }
        }
    }

    @Test func aShelfRenameLandsWithItsAnswerReceiptOneUndoAndTheSameNameSaysSo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            _ = try h.operations.createShelf(name: "Study")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let renamed = try await call(connection, "rename_shelf", ["shelf_id": .string(desk.id), "name": .string(" Study ")])
            #expect(text(renamed) == #"{"changed":true,"name":"Study","shelf_id":"\#(desk.id)"}"#,
                    "a duplicate name lands, trimmed: \(text(renamed))")
            #expect(h.receipts.value.map(\.act) == [.shelfRename] && h.receipts.value.first?.targetTitle == "Study"
                    && h.receipts.value.first?.detail == "Desk")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's shelf rename")
            let same = try await call(connection, "rename_shelf", ["shelf_id": .string(desk.id), "name": .string("Study")])
            #expect(text(same) == #"{"changed":false,"name":"Study","shelf_id":"\#(desk.id)"}"#)
            #expect(h.undoStack.depth == 1 && h.receipts.value.count == 1, "nothing for the no-op")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try await shelves(connection, "")?.first?["name"] as? String == "Desk")
            await h.hangUp(connection)
        }
    }

    @Test func aShelfGlyphIsSetClearedOrRefusedInHerRulesWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let set = try await call(connection, "set_shelf_glyph", ["shelf_id": .string(desk.id), "glyph": .string("\u{263E}")])
            #expect(text(set) == #"{"changed":true,"glyph":"☾","shelf_id":"\#(desk.id)"}"#, "\(text(set))")
            #expect(h.receipts.value.last?.act == .shelfGlyph && h.receipts.value.last?.detail == "\u{263E}"
                    && h.receipts.value.last?.targetTitle == "Desk")
            let same = try await call(connection, "set_shelf_glyph", ["shelf_id": .string(desk.id), "glyph": .string(" \u{263E} ")])
            #expect(text(same) == #"{"changed":false,"glyph":"☾","shelf_id":"\#(desk.id)"}"#)
            let stored = try shelfRow(h, desk.id)
            let refused = try await call(connection, "set_shelf_glyph", ["shelf_id": .string(desk.id), "glyph": .string("ab")])
            #expect(refused.isError == true && text(refused) == "Refused: \(OperationError.invalidShelfGlyph(value: "ab"))")
            #expect(try shelfRow(h, desk.id) == stored)
            let cleared = try await call(connection, "set_shelf_glyph", ["shelf_id": .string(desk.id), "glyph": .null])
            #expect(text(cleared) == #"{"changed":true,"glyph":null,"shelf_id":"\#(desk.id)"}"#)
            #expect(h.receipts.value.last?.act == .shelfGlyph && h.receipts.value.last?.detail == nil, "cleared")
            #expect(h.undoStack.depth == 2 && h.undoStack.topLabel == "claude-code's shelf glyph")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try await shelves(connection, "")?.first?["glyph"] as? String == "\u{263E}")
            await h.hangUp(connection)
        }
    }

    /// `move_chapter`'s grammar: after, before, start, end; a place it already
    /// holds says `changed: false`; an anchor that is not a live shelf of the
    /// moving shelf's wing — another wing's (one the client cannot read
    /// included), a deleted one, an id naming nothing — is one sentence.
    @Test func aShelfMovesInItsStripAndAnAnchorOfAnotherWingIsOneSentence() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let a = try h.operations.createShelf(name: "A", wingID: studio.id)
            let b = try h.operations.createShelf(name: "B", wingID: studio.id)
            let c = try h.operations.createShelf(name: "C", wingID: studio.id)
            let home = try h.operations.createShelf(name: "Home shelf")
            let gone = try h.operations.createShelf(name: "Gone", wingID: studio.id)
            try h.operations.deleteShelf(gone.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let order = { try await self.shelves(connection, studio.id)?.compactMap { $0["shelf_id"] as? String } }
            let moved = try await call(connection, "move_shelf", ["shelf_id": .string(c.id), "at": .string("start")])
            #expect(text(moved) == #"{"changed":true,"shelf_id":"\#(c.id)","wing_id":"\#(studio.id)"}"#, "\(text(moved))")
            #expect(try await order() == [c.id, a.id, b.id])
            #expect(h.receipts.value.map(\.act) == [.shelfMove] && h.receipts.value.first?.targetTitle == "C")
            #expect(h.undoStack.topLabel == "claude-code's shelf move")
            for arguments: [String: Value] in [["at": .string("start")], ["before_shelf_id": .string(a.id)]] {
                let same = try await call(connection, "move_shelf", arguments.merging(["shelf_id": .string(c.id)]) { $1 })
                #expect(text(same) == #"{"changed":false,"shelf_id":"\#(c.id)","wing_id":"\#(studio.id)"}"#)
            }
            #expect(h.undoStack.depth == 1 && h.receipts.value.count == 1, "nothing for the no-op")
            _ = try await call(connection, "move_shelf", ["shelf_id": .string(a.id), "after_shelf_id": .string(b.id)])
            _ = try await call(connection, "move_shelf", ["shelf_id": .string(b.id), "at": .string("end")])
            #expect(try await order() == [c.id, a.id, b.id])
            let stored = try allShelves(h)
            for anchor in [home.id, gone.id, missingID] {
                for key in ["after_shelf_id", "before_shelf_id"] {
                    let refused = try await call(connection, "move_shelf", ["shelf_id": .string(c.id), key: .string(anchor)])
                    #expect(refused.isError == true && text(refused) == MCPWriteTools.notAShelfOfThisWingWords,
                            "\(key) \(anchor): \(text(refused))")
                }
            }
            #expect(try allShelves(h) == stored)
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try await order() == [c.id, a.id, b.id], "each undo restores its move's exact key")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try await order() == [a.id, b.id, c.id], "back where they stood")
            await h.hangUp(connection)
        }
    }

    /// The act is the shelf's and reaches every book on it, hidden ones
    /// included; the answer names none. Its books read unshelved on
    /// `list_books` until the undo, which puts them back on it.
    @Test func aShelfDeleteNamesNoBookAndItsBooksReadUnshelvedUntilTheUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            for book in [novel.id, locket.id] { try h.operations.setReadingShelf(book, shelf: desk.id) }
            let books = try [novel.id, locket.id].map { try readingRow(h, $0) }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let deleted = try await call(connection, "delete_shelf", ["shelf_id": .string(desk.id)])
            #expect(text(deleted) == #"{"deleted":true,"shelf_id":"\#(desk.id)","wing_id":""}"#, "\(text(deleted))")
            #expect(try [novel.id, locket.id].map { try readingRow(h, $0) } == books, "no book is touched")
            #expect(h.receipts.value.map(\.act) == [.shelfDelete] && h.receipts.value.first?.count == 2,
                    "her receipt counts every book the shelf held")
            #expect(h.undoStack.topLabel == "claude-code's shelf deletion")
            let row = try #require(try await listed(connection, novel.id))
            #expect(row["shelf_id"] == nil && row["shelf"] == nil, "unshelved")
            #expect(try await shelves(connection, "")?.isEmpty == true)
            let again = try await call(connection, "delete_shelf", ["shelf_id": .string(desk.id)])
            #expect(text(again) == MCPRefusalCopy.words(.notShared, .wing), "a deleted shelf is the one shape")
            _ = try h.undoStack.undo(with: h.writeOperations)
            let back = try #require(try await listed(connection, novel.id))
            #expect(back["shelf_id"] as? String == desk.id && back["shelf"] as? String == "Desk", "back on it")
            await h.hangUp(connection)
        }
    }

    @Test func theShelfFamilysCallDoorRefusesBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let other = try h.operations.createShelf(name: "Other")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let before = try activityCount(h)
            let stored = try allShelves(h)
            let s = { (id: String) in Value.string(id) }
            let cases: [(String, [String: Value], String)] = [
                ("list_shelves", [:], "wing_id is required (\"\" is Home)."),
                ("create_shelf", ["name": .string("x")], "wing_id is required (\"\" is Home)."),
                ("create_shelf", ["wing_id": .string("")], "name is required."),
                ("create_shelf", ["wing_id": .string(""), "name": .string(" \u{0} ")], "name is required."),
                ("create_shelf", ["wing_id": .string(""), "name": .string("x"), "glyph": .int(3)], "glyph must be a string."),
                ("rename_shelf", ["name": .string("x")], "shelf_id is required."),
                ("rename_shelf", ["shelf_id": s(desk.id), "name": .string("  ")], "name is required."),
                ("set_shelf_glyph", ["shelf_id": s(desk.id)], MCPWriteTools.shelfGlyphRequiredWords),
                ("set_shelf_glyph", ["glyph": .null], "shelf_id is required."),
                ("move_shelf", ["shelf_id": s(desk.id)], "Pass exactly one of after_shelf_id, before_shelf_id or at."),
                ("move_shelf", ["shelf_id": s(desk.id), "at": .string("end"), "after_shelf_id": s(other.id)],
                 "Pass exactly one of after_shelf_id, before_shelf_id or at."),
                ("move_shelf", ["shelf_id": s(desk.id), "at": .string("middle")], "at must be \"start\" or \"end\"."),
                ("move_shelf", ["shelf_id": s(desk.id), "before_shelf_id": s(desk.id)], "A shelf can't move next to itself."),
                ("delete_shelf", [:], "shelf_id is required."),
            ]
            for (tool, arguments, words) in cases {
                let refused = try await call(connection, tool, arguments)
                #expect(refused.isError == true && text(refused) == words, "\(tool) \(arguments): \(text(refused))")
            }
            for (tool, arguments, key) in [
                ("delete_shelf", ["shelf_id": s("s\u{0}x")], "shelf_id"),
                ("move_shelf", ["shelf_id": s(desk.id), "after_shelf_id": s("s\u{0}x")], "after_shelf_id"),
                ("move_shelf", ["shelf_id": s(desk.id), "before_shelf_id": s("s\u{0}x")], "before_shelf_id"),
            ] as [(String, [String: Value], String)] {
                let nul = try await call(connection, tool, arguments)
                #expect(nul.isError == true && text(nul).hasPrefix("\(key) holds a null character"), "\(text(nul))")
            }
            let undeclared = try await call(connection, "delete_shelf", ["shelf_id": s(desk.id), "name": .string("x")])
            #expect(undeclared.isError == true, "the schema is closed (VX-606)")
            #expect(try activityCount(h) == before && allShelves(h) == stored)
            await h.hangUp(connection)
        }
    }

    /// A refusal inside the act spends nothing; the landed act spends the
    /// once wing grant; once means once.
    @Test func aOnceWingGrantIsSpentByALandedShelfActAlone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .wing, "", .once)))
            let consumed = {
                try h.database.read { try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [once]) }
            }
            let refused = try await call(connection, "move_shelf", ["shelf_id": .string(desk.id), "after_shelf_id": .string(missingID)])
            #expect(text(refused) == MCPWriteTools.notAShelfOfThisWingWords)
            #expect(try consumed() == nil, "a refusal inside the act spends nothing (its transaction rolled back)")
            let landed = try await call(connection, "rename_shelf", ["shelf_id": .string(desk.id), "name": .string("Study")])
            #expect(landed.isError != true)
            #expect(try consumed() != nil, "the landed act spent it")
            let after = try await call(connection, "delete_shelf", ["shelf_id": .string(desk.id)])
            #expect(text(after) == MCPRefusalCopy.words(.notShared, .wing), "once means once")
            await h.hangUp(connection)
        }
    }

    /// A shelf is no fence key and no grant place: no shelf act moves any
    /// client's decision over any note or book — a delete over a shelf a
    /// hidden Private book sits on included.
    @Test func theShelfActsChangeNoDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let desk = try h.operations.createShelf(name: "Desk")
            let other = try h.operations.createShelf(name: "Other")
            let novel = try h.operations.createReading(name: "Novel", kind: .book)
            let locket = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(locket.id, true)
            for book in [novel.id, locket.id] { try h.operations.setReadingShelf(book, shelf: desk.id) }
            var notes: [String] = []
            for name in ["member", "secret"] {
                let note = try h.operations.createPost(title: name)
                notes.append(note.id)
                _ = try h.operations.addPostToReading(note.id, to: name == "secret" ? locket.id : novel.id)
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .book, novel.id))
            let decisions = {
                try h.database.read { db in
                    try ["claude-code", "reader"].flatMap { client in
                        let standing = try MCPGrantAuthority.standing(db, clientName: client)
                        return try notes.flatMap { note in
                            try MCPGrantRule.Rung.allCases.map { rung in
                                "\(client) \(note) \(rung): " + String(describing: MCPGrantAuthority.decide(
                                    standing, note: try Queries.mcpNoteFacts(db, noteID: note), rung: rung, consumes: false))
                            }
                        } + [novel.id, locket.id].flatMap { book in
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
            let calls: [(String, [String: Value])] = [
                ("create_shelf", ["wing_id": .string(""), "name": .string("New"), "glyph": .string("\u{2736}")]),
                ("rename_shelf", ["shelf_id": .string(desk.id), "name": .string("Study")]),
                ("set_shelf_glyph", ["shelf_id": .string(desk.id), "glyph": .string("\u{263E}")]),
                ("move_shelf", ["shelf_id": .string(desk.id), "after_shelf_id": .string(other.id)]),
                ("delete_shelf", ["shelf_id": .string(desk.id)]),
            ]
            for (tool, arguments) in calls {
                let landed = try await call(connection, tool, arguments)
                #expect(landed.isError != true, "\(tool): \(text(landed))")
                #expect(try decisions() == reach, "\(tool): every decision as before")
            }
            for connection in [connection, reader] { await h.hangUp(connection) }
        }
    }

    /// `list_my_activity` lists the family's rows as logged: a made shelf on
    /// the wing under the shelf's name; a shelf act on the shelf the client
    /// SENT, landed under its name, refused titleless; `list_shelves` on the
    /// wing, with the reads.
    @Test func listMyActivityListsTheShelfFamilysRows() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, studio.id))
            let made = try object(try await call(connection, "create_shelf", [
                "wing_id": .string(studio.id), "name": .string("Desk"),
            ]))
            let id = try #require(made["shelf_id"] as? String)
            _ = try await call(connection, "rename_shelf", ["shelf_id": .string(id), "name": .string("Study")])
            _ = try await call(connection, "delete_shelf", ["shelf_id": .string(missingID)])
            _ = try await call(connection, "list_shelves", ["wing_id": .string(studio.id)])
            let acts = try object(try await call(connection, "list_my_activity", [:]))["acts"] as? [[String: Any]] ?? []
            #expect(acts.count == 3, "a listing is a read")
            let refused = try #require(acts.first)
            #expect(refused["tool"] as? String == "delete_shelf" && refused["outcome"] as? String == "refused")
            #expect(refused["target_kind"] as? String == "shelf" && refused["target_id"] as? String == missingID)
            #expect(refused["title"] == nil, "a refused row never carries a title")
            #expect(acts[1]["tool"] as? String == "rename_shelf" && acts[1]["target_kind"] as? String == "shelf"
                    && acts[1]["target_id"] as? String == id && acts[1]["title"] as? String == "Study")
            #expect(acts[2]["tool"] as? String == "create_shelf" && acts[2]["target_kind"] as? String == "wing"
                    && acts[2]["target_id"] as? String == studio.id && acts[2]["title"] as? String == "Desk")
            let withReads = try object(try await call(connection, "list_my_activity", ["include_reads": .bool(true)]))
            let read = try #require((withReads["acts"] as? [[String: Any]])?.first)
            #expect(read["tool"] as? String == "list_shelves" && read["target_kind"] as? String == "wing"
                    && read["target_id"] as? String == studio.id)
            await h.hangUp(connection)
        }
    }
}
