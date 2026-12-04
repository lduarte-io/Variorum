import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// HER DIVERGE FOR THIS BOOK on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md`, A-1168-9): `diverge_note_for_book`
// at EDIT on the book AND the note. The landed answer (`duplicate_note`'s brief
// shape for the copy, with `book_id` and the chapter), its receipt opening the
// copy, ONE client-named undo that puts the note back; each side decided at
// edit with her ask raised there; a fenced note the client holds per ask
// refusing in `duplicate_note`'s sentence before the book is decided; hidden
// and missing answering one shape; the gathering sentence, her op's refusals
// and `notInBookWords`; the call door; the once grant spent by the landed act
// alone; no client's reach widened; and `list_my_activity`'s rows.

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

private func diverge(_ bookID: String, _ noteID: String) -> [String: Value] {
    ["book_id": .string(bookID), "note_id": .string(noteID)]
}

private let missingID = "00000000-0000-4000-8000-00000000dead"

@Suite("VX-1168 — diverge a note for one book on the wire", .serialized)
struct MCPDivergeServerTests {
    private func activityCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_activity") ?? 0 }
    }

    private func containerCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container") ?? 0 }
    }

    /// Whether a note is live (a sync read — the async overload would win
    /// inside the test bodies).
    private func isLive(_ h: ServerHarness, _ noteID: String) throws -> Bool? {
        try h.database.read { db in
            try Bool.fetchOne(db, sql: "SELECT deleted_at IS NULL FROM container WHERE id = ?", arguments: [noteID])
        }
    }

    /// A grant's `consumed_at` (a sync read).
    private func consumedAt(_ h: ServerHarness, _ grantID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [grantID])
        }
    }

    /// The live MEMBER notes of a book, in its order (`list_notes`' set).
    private func members(_ h: ServerHarness, _ bookID: String) throws -> [String] {
        try h.database.read { try Queries.assembleReading($0, readingID: bookID).map(\.postID) }
    }

    private func notShared(_ noun: String) -> String {
        MCPRefusalCopy.words(.notShared, noun == "book" ? .book : .note)
    }

    private func rungTooLow(_ rung: MCPGrantRule.Rung) -> String {
        "This client may only \(MCPRefusalCopy.rungWords(rung)) here. " + MCPRefusalCopy.askedSentence
    }

    /// A book "Orbit" with a chapter; its first note; and "shared" — two
    /// blocks, the first with a fan of two — filed in the chapter and pinned,
    /// also in a second book.
    private func world(_ h: ServerHarness) throws -> (book: String, chapter: String, note: String, other: String,
                                                       texts: [[String]]) {
        let ops = h.operations
        let book = try ops.createReading(name: "Orbit", kind: .book)
        let chapter = try ops.createSection(in: book.id, name: "One")
        let first = try ops.newPostInReading(book.id, title: "first")
        _ = try ops.newBlock(in: first.id, text: "Opening.", registeringUndo: false)
        let note = try ops.createPost(title: "shared")
        let one = try ops.newBlock(in: note.id, text: "Alpha beta.", registeringUndo: false)
        let alt = try ops.branchVariant(one.block.id, from: one.variant.id)
        try ops.autosave(alt.id, text: "Alpha gamma.", charDelta: 5)
        _ = try ops.newBlock(in: note.id, text: "Second block.", registeringUndo: false)
        _ = try ops.addPostToReading(note.id, to: book.id)
        try ops.assignPostToSection(note.id, in: book.id, section: chapter.id)
        try ops.setMembershipPinned(note.id, in: book.id, pinned: true)
        let other = try ops.createReading(name: "Field Notes", kind: .book)
        _ = try ops.addPostToReading(note.id, to: other.id)
        return (book.id, chapter.id, note.id, other.id, [["Alpha beta.", "Alpha gamma."], ["Second block."]])
    }

    // MARK: - Landed

    @Test func aDivergeLandsWithItsBriefAnswerItsReceiptAndOneUndoThatPutsTheNoteBack() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            let order = try members(h, w.book)
            let slot = try #require(order.firstIndex(of: w.note))

            let landed = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["note_id", "source_note_id", "book_id", "section_id", "block_count",
                                         "take_count", "fan_sha256"], "duplicate_note's brief shape, the book and its chapter")
            let copyID = try #require(answer["note_id"] as? String)
            #expect(copyID != w.note && answer["source_note_id"] as? String == w.note)
            #expect(answer["book_id"] as? String == w.book && answer["section_id"] as? String == w.chapter)
            #expect(answer["block_count"] as? Int == 2 && answer["take_count"] as? Int == 3)
            let sha = MCPTextDigest.sha256
            #expect(answer["fan_sha256"] as? String
                    == sha("*\(sha(w.texts[0][0])) \(sha(w.texts[0][1]))\n*\(sha(w.texts[1][0]))"),
                    "the fan digest spelled as the description says")

            // The copy where the note stood, pinned; the note in its other book.
            let after = try members(h, w.book)
            #expect(after.count == order.count && after[slot] == copyID && !after.contains(w.note))
            #expect(try members(h, w.other).contains(w.note), "the note leaves this book only")
            let listed = try object(try await call(connection, "list_notes", ["book_id": .string(w.book)]))
            let row = try #require((listed["notes"] as? [[String: Any]])?.first { $0["id"] as? String == copyID })
            #expect(row["pinned"] as? Bool == true, "its pin rode with the slot")

            // ONE client-named entry; the receipt names the copy and the book, and opens the copy.
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's diverge for a book")
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .diverge && receipt.targetID == copyID && receipt.targetTitle == "shared")
            #expect(receipt.detail == "Orbit")
            #expect(receipt.show == .note(noteID: copyID, blockID: nil, select: nil))

            // Her undo puts the note back in its place and takes the copy away.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's diverge for a book")
            #expect(try members(h, w.book) == order, "the note back in its exact place")
            #expect(try isLive(h, copyID) == false)
            await h.hangUp(connection)
        }
    }

    /// A membership in no chapter answers no `section_id`.
    @Test func aNoteInNoChapterAnswersNoSection() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Loose", kind: .book)
            let note = try h.operations.newPostInReading(book.id, title: "plain")
            _ = try h.operations.newBlock(in: note.id, text: "Plain words.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let answer = try object(try await call(connection, "diverge_note_for_book", diverge(book.id, note.id)))
            #expect(answer["section_id"] == nil && answer["book_id"] as? String == book.id)
            #expect(answer["block_count"] as? Int == 1 && answer["take_count"] as? Int == 1)
            await h.hangUp(connection)
        }
    }

    // MARK: - The two decisions

    /// The note is decided first, then the book — each at EDIT, each refusal
    /// raising her ask at edit on its own side.
    @Test func eachSideIsDecidedAtEditWithHerAskOnThatSide() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let outside = try h.operations.createPost(title: "outside")
            _ = try h.operations.newBlock(in: outside.id, text: "Outside.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            let client = try h.client("claude-code").id
            // The book at write new; the note itself at edit.
            let bookGrant = try #require(try h.approve("claude-code", spec(.writeNew, .book, w.book)))
            let noteGrant = try h.operations.grantMCPAccess(client, spec(.edit, .note, w.note))
            h.asks.setValue([])
            let lowBook = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            #expect(text(lowBook) == rungTooLow(.writeNew))
            #expect(h.asks.value.map(\.scopeKind) == [.book] && h.asks.value.map(\.rung) == [.edit])
            // The book at edit; a note outside it held at read — the note side.
            try h.operations.revokeMCPGrant(bookGrant)
            try h.operations.revokeMCPGrant(noteGrant)
            _ = try h.operations.grantMCPAccess(client, spec(.edit, .book, w.book))
            _ = try h.operations.grantMCPAccess(client, spec(.read, .note, outside.id))
            h.asks.setValue([])
            let lowNote = try await call(connection, "diverge_note_for_book", diverge(w.book, outside.id))
            #expect(text(lowNote) == rungTooLow(.read))
            #expect(h.asks.value.map(\.scopeKind) == [.note] && h.asks.value.map(\.rung) == [.edit])
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            await h.hangUp(connection)
        }
    }

    /// Under a wing grant at write new both sides fall short: the NOTE is
    /// decided first, and only its ask is raised.
    @Test func theNoteIsDecidedBeforeTheBook() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .wing, ""))
            h.asks.setValue([])
            let low = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            #expect(text(low) == rungTooLow(.writeNew))
            #expect(h.asks.value.map(\.scopeKind) == [.note], "the note's ask alone")
            await h.hangUp(connection)
        }
    }

    @Test func aHiddenOrMissingNoteOrBookAnswersTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let privateMember = try h.operations.newPostInReading(w.book, title: "private member")
            _ = try h.operations.newBlock(in: privateMember.id, text: "Private.", registeringUndo: false)
            _ = try h.operations.setNotePrivate(privateMember.id, true)
            let loose = try h.operations.createPost(title: "loose")
            _ = try h.operations.newBlock(in: loose.id, text: "Loose.", registeringUndo: false)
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
            let before = try containerCount(h)

            let hiddenNote = try await call(connection, "diverge_note_for_book", diverge(w.book, privateMember.id))
            let missingNote = try await call(connection, "diverge_note_for_book", diverge(w.book, missingID))
            let journalEntry = try await call(connection, "diverge_note_for_book", diverge(daily, entry.id))
            for answer in [hiddenNote, missingNote, journalEntry] {
                #expect(answer.isError == true && text(answer) == notShared("note"), "\(text(answer))")
            }
            h.asks.setValue([])
            let hiddenBook = try await call(connection, "diverge_note_for_book", diverge(locket.id, loose.id))
            let missingBook = try await call(connection, "diverge_note_for_book", diverge(missingID, loose.id))
            let dailyBook = try await call(connection, "diverge_note_for_book", diverge(daily, loose.id))
            for answer in [hiddenBook, missingBook, dailyBook] {
                #expect(answer.isError == true && text(answer) == notShared("book"), "\(text(answer))")
            }
            #expect(h.asks.value.isEmpty, "no ask on a fenced book or an id naming nothing")
            #expect(try containerCount(h) == before && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - The fence

    /// A fenced note the client holds per ask refuses in `duplicate_note`'s
    /// sentence — before the book is decided, so a book it cannot reach raises
    /// no ask — and a once grant is not spent by the refusal.
    @Test func aFencedNoteHeldPerAskRefusesInTheDuplicateSentenceBeforeTheBook() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let privateMember = try h.operations.newPostInReading(w.book, title: "private member")
            _ = try h.operations.newBlock(in: privateMember.id, text: "Private words.", registeringUndo: false)
            _ = try h.operations.setNotePrivate(privateMember.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            let once = try h.operations.grantMCPAccess(
                try h.client("claude-code").id, spec(.edit, .note, privateMember.id, .once))
            let before = try containerCount(h)
            h.asks.setValue([])

            let fenced = try await call(connection, "diverge_note_for_book", diverge(w.book, privateMember.id))
            #expect(fenced.isError == true && text(fenced) == MCPWriteTools.duplicateFencedWords, "\(text(fenced))")
            let elsewhere = try await call(connection, "diverge_note_for_book", diverge(missingID, privateMember.id))
            #expect(text(elsewhere) == MCPWriteTools.duplicateFencedWords, "the fence before the book")
            #expect(h.asks.value.isEmpty, "no ask for an act that can never land")
            #expect(try consumedAt(h, once) == nil, "a refusal spends nothing")
            #expect(try containerCount(h) == before && h.undoStack.depth == 0)
            #expect(try members(h, w.book).contains(privateMember.id), "the note stays in its book")
            await h.hangUp(connection)
        }
    }

    // MARK: - Kinds, states, members

    @Test func theKindsStatesAndNonMembersSpeakTheirOwnWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "letters")
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let living = try h.operations.createReading(
                name: "Letters", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)), intakeSeating: .arrivals)
            let waiting = try h.operations.createPost(title: "waiting")
            _ = try h.operations.newBlock(in: waiting.id, text: "Waiting.", registeringUndo: false)
            _ = try h.operations.applyTag(tag.id, toPost: waiting.id)
            let loose = try h.operations.createPost(title: "loose")
            _ = try h.operations.newBlock(in: loose.id, text: "Loose.", registeringUndo: false)
            let finished = try h.operations.createReading(name: "Done", kind: .book)
            let finishedMember = try h.operations.newPostInReading(finished.id, title: "finished member")
            _ = try h.operations.newBlock(in: finishedMember.id, text: "Done.", registeringUndo: false)
            try h.operations.lockReading(finished.id)
            let sealed = try h.operations.createReading(name: "Kept", kind: .book)
            let sealedMember = try h.operations.newPostInReading(sealed.id, title: "sealed member")
            _ = try h.operations.newBlock(in: sealedMember.id, text: "Kept.", registeringUndo: false)
            _ = try h.operations.sealReading(sealed.id)
            let blank = try h.operations.createReading(name: "Blank", kind: .book)
            let blockless = try h.operations.newPostInReading(blank.id, title: "blockless")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let before = try containerCount(h)

            let onGathering = try await call(connection, "diverge_note_for_book", diverge(gathering.id, waiting.id))
            #expect(onGathering.isError == true && text(onGathering) == MCPWriteTools.gatheringWords("Board"))
            for note in [waiting.id, loose.id] {
                let notMember = try await call(connection, "diverge_note_for_book", diverge(living.id, note))
                #expect(text(notMember) == MCPWriteTools.notInBookWords, "an arrival is not a member either")
            }
            let onFinished = try await call(connection, "diverge_note_for_book", diverge(finished.id, finishedMember.id))
            #expect(text(onFinished) == "Refused: \(OperationError.lockedReading(id: finished.id))", "her op's words")
            let onSealed = try await call(connection, "diverge_note_for_book", diverge(sealed.id, sealedMember.id))
            #expect(text(onSealed) == "Refused: \(OperationError.lockedReading(id: sealed.id))")
            let empty = try await call(connection, "diverge_note_for_book", diverge(blank.id, blockless.id))
            #expect(text(empty) == "Refused: \(OperationError.postHasNoBlocks(id: blockless.id))",
                    "her copy's own refusal, in her words")
            #expect(try containerCount(h) == before && h.undoStack.depth == 0 && h.receipts.value.isEmpty)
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
            let before = try activityCount(h)
            let cases: [([String: Value], String)] = [
                (["note_id": .string(w.note)], "book_id is required."),
                (["book_id": .string(w.book)], "note_id is required."),
                (["book_id": .string(w.book), "note_id": .int(3)], "note_id must be a string."),
                (["book_id": .string(w.book), "note_id": .string(w.note), "brief": .bool(true)],
                 MCPArgumentSchema.words(tool: "diverge_note_for_book", undeclared: ["brief"])),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "diverge_note_for_book", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let nul = try await call(connection, "diverge_note_for_book", diverge(w.book, "n\u{0}x"))
            #expect(nul.isError == true && text(nul).hasPrefix("note_id holds a null character"), "\(text(nul))")
            #expect(try activityCount(h) == before && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - The once grant

    /// A once book grant covers both sides (the note is a member it reaches):
    /// a refusal inside the act spends nothing, the landed act spends it once.
    @Test func aOnceBookGrantIsSpentByTheLandedDivergeAlone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, w.book, .once)))
            let consumed = {
                try h.database.read {
                    try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [once])
                }
            }
            try h.operations.lockReading(w.book)
            let refused = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            #expect(text(refused) == "Refused: \(OperationError.lockedReading(id: w.book))")
            #expect(try consumed() == nil, "a refusal inside the act spends nothing (its transaction rolled back)")
            try h.operations.unlockReading(w.book)
            let landed = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try consumed() != nil, "the landed act spent it")
            let copyID = try #require(try object(landed)["note_id"] as? String)
            let again = try await call(connection, "diverge_note_for_book", diverge(w.book, copyID))
            #expect(text(again) == notShared("note"), "once means once")
            await h.hangUp(connection)
        }
    }

    // MARK: - Reach

    /// **No write widens its writer's reach (G-5):** for every client and
    /// rung, the copy is reached only where the note was reached before — a
    /// book grant on this book, the wing, the open book — and never through
    /// a grant on the note itself, on its other book or on a gathering that
    /// collected it by its tags (the copy wears none).
    @Test func theCopyIsReachedOnlyWhereTheNoteWasBefore() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let tag = try h.operations.createTag(name: "board")
            _ = try h.operations.applyTag(tag.id, toPost: w.note)
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let clients: [(String, Operations.MCPGrantSpec)] = [
                ("claude-code", spec(.edit, .book, w.book)), ("winger", spec(.read, .wing, "")),
                ("noter", spec(.edit, .note, w.note)), ("otherbook", spec(.edit, .book, w.other)),
                ("gatherer", spec(.edit, .gathering, gathering.id)),
            ]
            var connections: [HarnessConnection] = []
            for (name, grant) in clients {
                connections.append(try await h.connect(as: name))
                _ = try h.approve(name, grant)
            }
            let decisions = { (noteID: String) throws -> [Bool] in
                try h.database.read { db -> [Bool] in
                    try clients.map(\.0).flatMap { client -> [Bool] in
                        let standing = try MCPGrantAuthority.standing(db, clientName: client)
                        let facts = try Queries.mcpNoteFacts(db, noteID: noteID)
                        return MCPGrantRule.Rung.allCases.map { rung in
                            MCPGrantAuthority.decide(standing, note: facts, rung: rung, consumes: false).isAllowed
                        }
                    }
                }
            }
            let before = try decisions(w.note)
            let landed = try await call(connections[0], "diverge_note_for_book", diverge(w.book, w.note))
            let copyID = try #require(try object(landed)["note_id"] as? String)
            let copy = try decisions(copyID)
            #expect(zip(copy, before).allSatisfy { !$0 || $1 }, "the copy reached only where the note was")
            #expect(copy != before, "the note's own, other-book and gathering grants never reach the copy")
            for connection in connections { await h.hangUp(connection) }
        }
    }

    // MARK: - Activity

    /// `list_my_activity` lists the act's rows as logged: a landed diverge on
    /// the BOOK with its name, a refused one on the side that refused,
    /// titleless.
    @Test func listMyActivityListsTheDivergesRows() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let loose = try h.operations.createPost(title: "loose")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .note, loose.id))
            _ = try await call(connection, "diverge_note_for_book", diverge(w.book, w.note))
            _ = try await call(connection, "diverge_note_for_book", diverge(w.book, loose.id))
            let acts = try object(try await call(connection, "list_my_activity", [:]))["acts"] as? [[String: Any]] ?? []
            #expect(acts.count == 2)
            let refused = try #require(acts.first)
            #expect(refused["tool"] as? String == "diverge_note_for_book" && refused["outcome"] as? String == "refused")
            #expect(refused["target_kind"] as? String == "book" && refused["target_id"] as? String == w.book,
                    "not a member: refused inside the act, logged on the book")
            #expect(refused["title"] == nil)
            let landed = try #require(acts.last)
            #expect(landed["tool"] as? String == "diverge_note_for_book" && landed["outcome"] as? String == "allowed")
            #expect(landed["target_kind"] as? String == "book" && landed["target_id"] as? String == w.book)
            #expect(landed["title"] as? String == "Orbit")
            await h.hangUp(connection)
        }
    }
}
