import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// A BOOK's SETTINGS AND PINS on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md`, batch 1 — A-1168-1, A-1168-2):
// `set_word_target` (a note's target at edit on the note; a book's word target
// and note cap at edit on the book) and `pin_note_in_book` (the book AND the
// note at edit, `move_note_in_book`'s decision). Each: the landed answer, its
// receipt and ONE client-named undo; `changed: false` with nothing written; the
// rung too low with her ask at edit; hidden and missing answering one shape;
// the kind sentences; her ops' refusals; the call door's refusals before any
// decision; the reads (`word_target` on `read_note`, `pinned` on `list_notes`,
// `journal` on `list_books`) present only when they carry a fact; and the reach
// pins — no act here changes a decision of the grant rule.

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

@Suite("VX-1168 batch 1 — a book's settings and pins on the wire", .serialized)
struct MCPBookSettingsServerTests {
    private func row(_ h: ServerHarness, _ table: String, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM \(table) WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    private func activityCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_activity") ?? 0 }
    }

    private func pinStamp(_ h: ServerHarness, _ noteID: String, _ bookID: String) throws -> String? {
        try h.database.read { db in
            try String.fetchOne(
                db,
                sql: """
                    SELECT pinned_at FROM reading_post WHERE post_id = ? AND reading_id = ?
                      AND deleted_at IS NULL AND status = 'member'
                    """,
                arguments: [noteID, bookID])
        }
    }

    /// A note's stored word target (a sync read — the async overload would win
    /// inside the test bodies).
    private func wordTarget(_ h: ServerHarness, _ noteID: String) throws -> Int? {
        try h.database.read { try Container.fetchOne($0, key: noteID)?.wordTarget }
    }

    private func reading(_ h: ServerHarness, _ id: String) throws -> Reading? {
        try h.database.read { try Reading.fetchOne($0, key: id) }
    }

    private func liveGrantID(_ h: ServerHarness) throws -> String? {
        try h.database.read { try String.fetchOne($0, sql: "SELECT id FROM mcp_grant WHERE revoked_at IS NULL") }
    }

    private func notShared(_ noun: String) -> String {
        MCPRefusalCopy.words(.notShared, noun == "book" ? .book : .note)
    }

    // MARK: - set_word_target: a note

    @Test func aNotesTargetLandsAtEditWithItsAnswerReceiptOneUndoAndItsRead() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "essay")
            _ = try h.operations.newBlock(in: note.id, text: "Some words.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            // Before: read_note's JSON carries no word_target key (G-12).
            let bare = try object(try await call(connection, "read_note", ["note_id": .string(note.id), "with_ids": .bool(true)]))
            #expect(bare["word_target"] == nil, "absent while the note has none")
            let plainText = text(try await call(connection, "read_note", ["note_id": .string(note.id)]))

            let landed = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .int(500)])
            #expect(landed.isError != true)
            #expect(text(landed) == #"{"changed":true,"note_id":"\#(note.id)","word_target":500}"#)
            #expect(h.receipts.value.map(\.act) == [.noteWordTarget])
            #expect(h.receipts.value.first?.targetTitle == "essay" && h.receipts.value.first?.detail == "500")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's word target")
            let read = try object(try await call(connection, "read_note", ["note_id": .string(note.id), "with_ids": .bool(true)]))
            #expect(read["word_target"] as? Int == 500)
            #expect(text(try await call(connection, "read_note", ["note_id": .string(note.id)])) == plainText,
                    "the text form is unchanged")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try wordTarget(h, note.id) == nil)

            // Clearing answers null.
            _ = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .int(800)])
            let cleared = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .null])
            #expect(text(cleared) == #"{"changed":true,"note_id":"\#(note.id)","word_target":null}"#)
            await h.hangUp(connection)
        }
    }

    @Test func aNotesSameTargetAnswersUnchangedAndWritesNothing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "essay")
            try h.operations.setPostWordTarget(note.id, wordTarget: 500)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id))
            let before = try row(h, "container", note.id)
            let same = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .int(500)])
            #expect(text(same) == #"{"changed":false,"note_id":"\#(note.id)","word_target":500}"#)
            #expect(try row(h, "container", note.id) == before)
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    @Test func aNotesTargetBelowEditRefusesWithHerAskAtEdit() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "essay")
            let connection = try await h.connect(as: "claude-code")
            var grant = try #require(try h.approve("claude-code", spec(.read, .note, note.id)))
            let client = try h.client("claude-code").id
            for rung in [MCPGrantRule.Rung.read, .suggest, .writeNew] {
                if rung != .read {
                    try h.operations.revokeMCPGrant(grant)
                    grant = try h.operations.grantMCPAccess(client, spec(rung, .note, note.id))
                }
                h.asks.setValue([])
                let refused = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .int(10)])
                #expect(refused.isError == true)
                #expect(text(refused) == "This client may only \(MCPRefusalCopy.rungWords(rung)) here. "
                        + MCPRefusalCopy.askedSentence)
                #expect(h.asks.value.map(\.rung) == [.edit] && h.asks.value.map(\.scopeKind) == [.note])
            }
            #expect(try wordTarget(h, note.id) == nil)
            await h.hangUp(connection)
        }
    }

    @Test func aHiddenNoteAndAMissingIdAnswerTheOneShapeAndASealedNoteHerWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let hidden = try h.operations.createPost(title: "private")
            _ = try h.operations.setNotePrivate(hidden.id, true)
            let sealed = try h.operations.createPost(title: "sealed")
            try h.operations.lockPost(sealed.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            h.asks.setValue([])
            let fenced = try await call(connection, "set_word_target", ["note_id": .string(hidden.id), "words": .int(10)])
            let missing = try await call(
                connection, "set_word_target", ["note_id": .string("00000000-0000-4000-8000-00000000dead"), "words": .int(10)])
            #expect(fenced.isError == true && missing.isError == true)
            #expect(text(fenced) == text(missing) && text(fenced) == notShared("note"))
            let sealedAnswer = try await call(connection, "set_word_target", ["note_id": .string(sealed.id), "words": .int(10)])
            #expect(text(sealedAnswer) == "Refused: \(OperationError.lockedPost(id: sealed.id))", "her op's own refusal")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func theCallDoorRefusesABadTargetBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "essay")
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let before = try activityCount(h)
            let cases: [([String: Value], String)] = [
                (["note_id": .string(note.id), "words": .int(0)], MCPWriteTools.extentValueWords("words")),
                (["note_id": .string(note.id), "words": .int(-3)], MCPWriteTools.extentValueWords("words")),
                (["note_id": .string(note.id), "words": .double(2.5)], MCPWriteTools.extentValueWords("words")),
                (["note_id": .string(note.id), "words": .string("ten")], MCPWriteTools.extentValueWords("words")),
                (["note_id": .string(note.id)], MCPWriteTools.noteWordsRequiredWords),
                (["note_id": .string(note.id), "words": .int(5), "max_notes": .int(2)], MCPWriteTools.capOnANoteWords),
                (["book_id": .string(book.id)], MCPWriteTools.bookExtentRequiredWords),
                (["book_id": .string(book.id), "max_notes": .int(0)], MCPWriteTools.extentValueWords("max_notes")),
                (["note_id": .string(note.id), "book_id": .string(book.id), "words": .int(5)], "Pass note_id or book_id, not both."),
                (["words": .int(5)], "Pass note_id (a note) or book_id (a book)."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "set_word_target", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            // A whole-valued double is a whole number.
            let whole = try await call(connection, "set_word_target", ["note_id": .string(note.id), "words": .double(300)])
            #expect(try object(whole)["word_target"] as? Int == 300)
            #expect(try activityCount(h) == before + 1, "the refusals logged nothing; the landed act its one line")
            await h.hangUp(connection)
        }
    }

    // MARK: - set_word_target: a book

    @Test func aBooksTargetAndCapLandInOneUndoAndListBooksReadsThemBack() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let landed = try await call(connection, "set_word_target", [
                "book_id": .string(book.id), "words": .int(80_000), "max_notes": .int(30),
            ])
            #expect(text(landed) == #"{"book_id":"\#(book.id)","changed":true,"max_notes":30,"word_target":80000}"#)
            #expect(h.receipts.value.map(\.act) == [.bookExtent] && h.receipts.value.first?.targetTitle == "Novel")
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's book extent")
            let listed = try object(try await call(connection, "list_books", [:]))
            let entry = try #require((listed["books"] as? [[String: Any]])?.first)
            #expect(entry["word_target"] as? Int == 80_000 && entry["max_notes"] as? Int == 30)

            // Only the cap, then a clear: the word target stays as it is.
            let cap = try await call(connection, "set_word_target", ["book_id": .string(book.id), "max_notes": .int(12)])
            #expect(text(cap) == #"{"book_id":"\#(book.id)","changed":true,"max_notes":12,"word_target":80000}"#)
            let clear = try await call(connection, "set_word_target", ["book_id": .string(book.id), "words": .null])
            #expect(text(clear) == #"{"book_id":"\#(book.id)","changed":true,"max_notes":12,"word_target":null}"#)
            let same = try await call(connection, "set_word_target", ["book_id": .string(book.id), "max_notes": .int(12)])
            #expect(try object(same)["changed"] as? Bool == false)
            #expect(h.undoStack.depth == 3, "one entry per landed act, none for the no-op")
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            _ = try h.undoStack.undo(with: h.writeOperations)
            let stored = try #require(try reading(h, book.id))
            #expect(stored.wordTarget == nil && stored.maxPosts == nil)
            await h.hangUp(connection)
        }
    }

    @Test func aBooksKindsAndStatesSpeakTheirOwnWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "board")
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let finished = try h.operations.createReading(name: "Done", kind: .book)
            try h.operations.lockReading(finished.id)
            let hidden = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(hidden.id, true)
            let entry = try h.operations.createOrOpenJournalEntry(entryDate: "2026-07-01").container
            guard case .shelved(let daily) = h.operations.shelveInDailyJournalBook(entry.id) else {
                Issue.record("the daily door did not file the entry")
                return
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let onGathering = try await call(connection, "set_word_target", ["book_id": .string(gathering.id), "words": .int(5)])
            #expect(onGathering.isError == true && text(onGathering) == MCPWriteTools.gatheringExtentWords("Board"))
            let onFinished = try await call(connection, "set_word_target", ["book_id": .string(finished.id), "words": .int(5)])
            #expect(text(onFinished) == "Refused: \(OperationError.lockedReading(id: finished.id))")
            h.asks.setValue([])
            let missing = try await call(
                connection, "set_word_target", ["book_id": .string("00000000-0000-4000-8000-00000000dead"), "words": .int(5)])
            for fenced in [hidden.id, daily] {
                let answer = try await call(connection, "set_word_target", ["book_id": .string(fenced), "max_notes": .int(5)])
                #expect(answer.isError == true && text(answer) == text(missing), "\(fenced): one shape")
            }
            #expect(text(missing) == notShared("book") && h.asks.value.isEmpty, "no ask on a fenced book")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func aBooksTargetBelowEditRefusesWithHerAskOnTheBook() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, book.id))
            let refused = try await call(connection, "set_word_target", ["book_id": .string(book.id), "words": .int(5)])
            #expect(text(refused) == "This client may only \(MCPRefusalCopy.rungWords(.writeNew)) here. "
                    + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.rung) == [.edit] && h.asks.value.map(\.scopeKind) == [.book])
            await h.hangUp(connection)
        }
    }

    // MARK: - pin_note_in_book

    @Test func aPinLandsWithItsAnswerReceiptOneUndoAndListNotesMarksOnlyThePinned() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let first = try h.operations.newPostInReading(book.id, title: "first")
            let second = try h.operations.newPostInReading(book.id, title: "second")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let unpinnedList = text(try await call(connection, "list_notes", ["book_id": .string(book.id)]))
            #expect(!unpinnedList.contains("pinned"), "absent while nothing is pinned (G-12)")

            let landed = try await call(connection, "pin_note_in_book", [
                "book_id": .string(book.id), "note_id": .string(second.id),
            ])
            #expect(text(landed) == #"{"book_id":"\#(book.id)","changed":true,"note_id":"\#(second.id)","pinned":true}"#,
                    "pinned defaults to true")
            #expect(h.receipts.value.map(\.act) == [.pin])
            #expect(h.receipts.value.first?.targetID == book.id && h.receipts.value.first?.detail == "second")
            #expect(h.undoStack.topLabel == "claude-code's pin")
            let listed = try object(try await call(connection, "list_notes", ["book_id": .string(book.id)]))
            let notes = try #require(listed["notes"] as? [[String: Any]])
            #expect(notes.compactMap { $0["id"] as? String } == [second.id, first.id], "the pin floats")
            #expect(notes[0]["pinned"] as? Bool == true && notes[1]["pinned"] == nil)

            let same = try await call(connection, "pin_note_in_book", [
                "book_id": .string(book.id), "note_id": .string(second.id), "pinned": .bool(true),
            ])
            #expect(try object(same)["changed"] as? Bool == false && h.undoStack.depth == 1)
            let unpinned = try await call(connection, "pin_note_in_book", [
                "book_id": .string(book.id), "note_id": .string(second.id), "pinned": .bool(false),
            ])
            #expect(try object(unpinned)["pinned"] as? Bool == false)
            #expect(h.receipts.value.map(\.act) == [.pin, .unpin] && h.undoStack.topLabel == "claude-code's unpin")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try pinStamp(h, second.id, book.id) != nil, "the undo pins it again")
            await h.hangUp(connection)
        }
    }

    @Test func aPinsKindsStatesAndNonMembersSpeakTheirOwnWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "letters")
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let living = try h.operations.createReading(
                name: "Letters", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)), intakeSeating: .arrivals)
            let waiting = try h.operations.createPost(title: "waiting")
            _ = try h.operations.applyTag(tag.id, toPost: waiting.id)
            let loose = try h.operations.createPost(title: "loose")
            let finished = try h.operations.createReading(name: "Done", kind: .book)
            let member = try h.operations.newPostInReading(finished.id, title: "member")
            try h.operations.lockReading(finished.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let onGathering = try await call(connection, "pin_note_in_book", [
                "book_id": .string(gathering.id), "note_id": .string(waiting.id),
            ])
            #expect(text(onGathering) == MCPWriteTools.gatheringWords("Board"))
            for note in [waiting.id, loose.id] {
                let notMember = try await call(connection, "pin_note_in_book", [
                    "book_id": .string(living.id), "note_id": .string(note),
                ])
                #expect(text(notMember) == MCPWriteTools.notInBookWords, "an arrival is not a member either")
            }
            let onFinished = try await call(connection, "pin_note_in_book", [
                "book_id": .string(finished.id), "note_id": .string(member.id),
            ])
            #expect(text(onFinished) == "Refused: \(OperationError.lockedReading(id: finished.id))")
            let badFlag = try await call(connection, "pin_note_in_book", [
                "book_id": .string(finished.id), "note_id": .string(member.id), "pinned": .string("yes"),
            ])
            #expect(text(badFlag) == "pinned must be true or false.")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func aPinDecidesTheBookAndTheNoteAtEditAndAHiddenMemberIsTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let open = try h.operations.newPostInReading(book.id, title: "open")
            let hidden = try h.operations.newPostInReading(book.id, title: "hidden")
            _ = try h.operations.setNotePrivate(hidden.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, book.id))
            h.asks.setValue([])
            let low = try await call(connection, "pin_note_in_book", ["book_id": .string(book.id), "note_id": .string(open.id)])
            #expect(text(low) == "This client may only \(MCPRefusalCopy.rungWords(.writeNew)) here. "
                    + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.rung) == [.edit])

            try h.operations.revokeMCPGrant(try #require(try liveGrantID(h)))
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .book, book.id))
            let fenced = try await call(connection, "pin_note_in_book", ["book_id": .string(book.id), "note_id": .string(hidden.id)])
            let missing = try await call(connection, "pin_note_in_book", [
                "book_id": .string(book.id), "note_id": .string("00000000-0000-4000-8000-00000000dead"),
            ])
            #expect(text(fenced) == text(missing) && text(fenced) == notShared("note"))
            let hiddenBook = try await call(connection, "pin_note_in_book", [
                "book_id": .string("00000000-0000-4000-8000-00000000beef"), "note_id": .string(open.id),
            ])
            #expect(text(hiddenBook) == notShared("book"))
            #expect(try pinStamp(h, hidden.id, book.id) == nil && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - The reads

    @Test func listBooksSaysJournalOnlyOnABookWithDateStampedEntries() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let trait = try h.operations.createReading(name: "Dream journal", kind: .book, profile: "journal")
            let plain = try h.operations.createReading(name: "Novel", kind: .book)
            let collection = try h.operations.createReading(name: "Kept", kind: .book, profile: "collection")
            let tag = try h.operations.createTag(name: "board")
            _ = try h.operations.createReading(
                name: "Board", kind: .gathering, profile: "journal", querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .wing, ""))
            let listed = try object(try await call(connection, "list_books", [:]))
            let books = try #require(listed["books"] as? [[String: Any]])
            let byID = Dictionary(uniqueKeysWithValues: books.compactMap { entry in
                (entry["id"] as? String).map { ($0, entry) }
            })
            #expect(byID[trait.id]?["journal"] as? Bool == true)
            #expect(byID[plain.id]?["journal"] == nil && byID[collection.id]?["journal"] == nil, "absent when off")
            #expect(books.filter { $0["kind"] as? String == "gathering" }.allSatisfy { $0["journal"] == nil },
                    "a gathering has no such setting")
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach: no act here changes a decision of the grant rule

    /// A word target, a note cap and a pin are no fence key and no membership:
    /// after each lands, every note's facts — the grant rule's whole input —
    /// read exactly as before, and the client's listing is the same set.
    @Test func aTargetACapAndAPinChangeNoDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Novel", kind: .book)
            let first = try h.operations.newPostInReading(book.id, title: "first")
            let second = try h.operations.newPostInReading(book.id, title: "second")
            let hidden = try h.operations.newPostInReading(book.id, title: "hidden")
            _ = try h.operations.setNotePrivate(hidden.id, true)
            let outside = try h.operations.createPost(title: "outside")
            let ids = [first.id, second.id, hidden.id, outside.id]
            let facts = { try h.database.read { try Queries.mcpNoteFacts($0, noteIDs: ids) } }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let before = try facts()
            let listedBefore = try object(try await call(connection, "list_notes", [:]))["notes"] as? [[String: Any]]
            _ = try await call(connection, "set_word_target", ["note_id": .string(first.id), "words": .int(5)])
            _ = try await call(connection, "set_word_target", ["book_id": .string(book.id), "max_notes": .int(1)])
            _ = try await call(connection, "pin_note_in_book", ["book_id": .string(book.id), "note_id": .string(second.id)])
            #expect(h.undoStack.depth == 3, "all three landed")
            #expect(try facts() == before, "every note's facts as before")
            let listedAfter = try object(try await call(connection, "list_notes", [:]))["notes"] as? [[String: Any]]
            #expect(Set((listedAfter ?? []).compactMap { $0["id"] as? String })
                    == Set((listedBefore ?? []).compactMap { $0["id"] as? String }))
            await h.hangUp(connection)
        }
    }

    /// A-1168-3's reach pin, on the act itself (`setJournalTraitForClient`):
    /// the journal trait is no fence key (VX-163 — only THE daily Journal's
    /// marker fences), so flipping it on and off changes no note's facts and
    /// no book's.
    @Test func aJournalFlipChangesNoDecisionForAnyNote() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let member = try h.operations.newPostInReading(book.id, title: "a day")
            let entry = try h.operations.createOrOpenJournalEntry(entryDate: "2026-07-02").container
            _ = try h.operations.addPostToReading(entry.id, to: book.id)
            let outside = try h.operations.createPost(title: "outside")
            let ids = [member.id, entry.id, outside.id]
            let facts = {
                try h.database.read { db in
                    (try Queries.mcpNoteFacts(db, noteIDs: ids), try Queries.mcpBookFacts(db, readingID: book.id))
                }
            }
            let before = try facts()
            for on in [true, false] {
                _ = try h.writeOperations.setJournalTraitForClient(book.id, on: on, undoLabel: "x")
                let after = try facts()
                #expect(after.0 == before.0 && after.1 == before.1, "journal \(on): no decision moves")
            }
        }
    }
}
