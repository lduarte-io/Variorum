import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// `set_book_journal` on the wire, end to end over the socket
// (`notes/plans/vx-1168-execution-plan.md` A-1168-3): her Date-Stamped Entries
// switch whole — the trait, and the order her door sets beside it — at edit
// on the book. The landed answer with the order as stored, its receipt saying
// which way and whether it sorted, ONE client-named undo; `changed: false`
// with nothing written whatever the order reads; the rung too low with her
// ask; a readable gathering's sentence; her op's refusals; the fence's one
// shape; the call door's refusals; and the description's claim about a note
// `create_note` makes there. (The flip's reach pin is on the act:
// `MCPBookSettingsServerTests.aJournalFlipChangesNoDecisionForAnyNote`.)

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

@Suite("VX-1168 — set_book_journal: her Date-Stamped Entries switch on the wire", .serialized)
struct MCPBookJournalServerTests {
    private func row(_ h: ServerHarness, _ id: String) throws -> String {
        try h.database.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM reading WHERE id = ?", arguments: [id])?.description ?? ""
        }
    }

    private func reading(_ h: ServerHarness, _ id: String) throws -> Reading? {
        try h.database.read { try Reading.fetchOne($0, key: id) }
    }

    /// The notes' stored entry dates (a sync read — the async overload would
    /// win inside the test bodies).
    private func entryDates(_ h: ServerHarness, _ ids: [String]) throws -> [String?] {
        try h.database.read { db in
            try ids.map { try String.fetchOne(db, sql: "SELECT entry_date FROM container WHERE id = ?", arguments: [$0]) }
        }
    }

    private func activityCount(_ h: ServerHarness) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM mcp_activity") ?? 0 }
    }

    private func listed(_ connection: HarnessConnection, _ id: String) async throws -> [String: Any]? {
        let books = try object(try await call(connection, "list_books", [:]))["books"] as? [[String: Any]]
        return books?.first { $0["id"] as? String == id }
    }

    private func journalAnswer(_ bookID: String, journal: Bool, changed: Bool, field: String, dir: String) -> String {
        #"{"book_id":"\#(bookID)","changed":\#(changed),"journal":\#(journal),"order":{"sort_dir":"\#(dir)","sort_field":"\#(field)"}}"#
    }

    @Test func turningItOnLandsAtEditSortsTheBookNewestFirstAndIsOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let before = try #require(try await listed(connection, book.id))
            #expect(before["journal"] == nil, "absent while off (G-12)")

            let landed = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(true)])
            #expect(landed.isError != true)
            #expect(text(landed) == journalAnswer(book.id, journal: true, changed: true, field: "entry_date", dir: "desc"))
            #expect(h.receipts.value.map(\.act) == [.journalSetting])
            #expect(h.receipts.value.first?.targetTitle == "Days"
                    && h.receipts.value.first?.detail == MCPBookSettingDetail.journalOnSorted)
            #expect(h.undoStack.depth == 1 && h.undoStack.topLabel == "claude-code's journal setting")
            let after = try #require(try await listed(connection, book.id))
            #expect(after["journal"] as? Bool == true)
            #expect(after["order"] as? [String: String] == ["sort_field": "entry_date", "sort_dir": "desc"])

            _ = try h.undoStack.undo(with: h.writeOperations)
            let undone = try #require(try reading(h, book.id))
            #expect(undone.profile == nil && undone.sortField == .manual && undone.sortDir == .asc, "both come back")
            await h.hangUp(connection)
        }
    }

    @Test func onABookAlreadySortedByEntryDateOnlyTheTraitChanges() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Dated", kind: .book, sortField: .entryDate, sortDir: .asc)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let landed = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(true)])
            #expect(text(landed) == journalAnswer(book.id, journal: true, changed: true, field: "entry_date", dir: "asc"))
            #expect(h.receipts.value.first?.detail == MCPBookSettingDetail.journalOn)
            await h.hangUp(connection)
        }
    }

    @Test func offLeavesTheOrderAndTheTraitAlreadyAsAskedAnswersUnchanged() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(
                name: "Log", kind: .book, profile: Queries.journalTraitProfile, sortField: .createdAt, sortDir: .desc)
            let plain = try h.operations.createReading(name: "Novel", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let off = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(false)])
            #expect(text(off) == journalAnswer(book.id, journal: false, changed: true, field: "created_at", dir: "desc"))
            #expect(h.receipts.value.first?.detail == MCPBookSettingDetail.journalOff)

            let stored = try row(h, book.id)
            let again = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(false)])
            #expect(text(again) == journalAnswer(book.id, journal: false, changed: false, field: "created_at", dir: "desc"))
            #expect(try row(h, book.id) == stored)
            // The trait already off on a book sorted by hand: nothing written,
            // and its order is not set.
            let plainRow = try row(h, plain.id)
            let plainOff = try await call(connection, "set_book_journal", ["book_id": .string(plain.id), "journal": .bool(false)])
            #expect(text(plainOff) == journalAnswer(plain.id, journal: false, changed: false, field: "manual", dir: "asc"))
            #expect(try row(h, plain.id) == plainRow)
            #expect(h.undoStack.depth == 1 && h.receipts.value.count == 1, "nothing for the no-ops")
            await h.hangUp(connection)
        }
    }

    @Test func belowEditRefusesWithHerAskOnTheBook() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, book.id))
            h.asks.setValue([])
            let refused = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(true)])
            #expect(refused.isError == true)
            #expect(text(refused) == "This client may only \(MCPRefusalCopy.rungWords(.writeNew)) here. "
                    + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.rung) == [.edit] && h.asks.value.map(\.scopeKind) == [.book])
            #expect(try reading(h, book.id)?.profile == nil && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func aGatheringAFinishedOrSealedBookAndTheFenceSpeakTheirOwnWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "board")
            let gathering = try h.operations.createReading(
                name: "Board", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let finished = try h.operations.createReading(name: "Done", kind: .book)
            try h.operations.lockReading(finished.id)
            let sealed = try h.operations.createReading(name: "Kept", kind: .book)
            _ = try h.operations.sealReading(sealed.id)
            let hidden = try h.operations.createReading(name: "Locket", kind: .book)
            _ = try h.operations.setBookPrivate(hidden.id, true)
            let entry = try h.operations.createOrOpenJournalEntry(entryDate: "2026-07-01").container
            guard case .shelved(let daily) = h.operations.shelveInDailyJournalBook(entry.id) else {
                Issue.record("the daily door did not file the entry")
                return
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let onGathering = try await call(connection, "set_book_journal", ["book_id": .string(gathering.id), "journal": .bool(true)])
            #expect(onGathering.isError == true && text(onGathering) == MCPWriteTools.gatheringJournalWords("Board"))
            for frozen in [finished.id, sealed.id] {
                let answer = try await call(connection, "set_book_journal", ["book_id": .string(frozen), "journal": .bool(true)])
                #expect(text(answer) == "Refused: \(OperationError.lockedReading(id: frozen))", "her op's refusal")
                #expect(try reading(h, frozen)?.sortField == .manual, "the order is not set either")
            }
            h.asks.setValue([])
            let missing = try await call(
                connection, "set_book_journal", ["book_id": .string("00000000-0000-4000-8000-00000000dead"), "journal": .bool(true)])
            #expect(text(missing) == MCPRefusalCopy.words(.notShared, .book))
            for fenced in [hidden.id, daily] {
                for on in [true, false] {
                    let answer = try await call(connection, "set_book_journal", ["book_id": .string(fenced), "journal": .bool(on)])
                    #expect(answer.isError == true && text(answer) == text(missing), "\(fenced): one shape")
                }
            }
            #expect(h.asks.value.isEmpty, "no ask on a fenced book or a missing id")
            #expect(try reading(h, daily)?.profile == Queries.dailyJournalBookProfile)
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    @Test func theCallDoorRefusesAMissingOrNonBooleanJournalBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let before = try activityCount(h)
            let cases: [([String: Value], String)] = [
                (["book_id": .string(book.id)], MCPWriteTools.journalRequiredWords),
                (["book_id": .string(book.id), "journal": .null], MCPWriteTools.journalRequiredWords),
                (["book_id": .string(book.id), "journal": .string("yes")], "journal must be true or false."),
                (["journal": .bool(true)], "book_id is required."),
            ]
            for (arguments, words) in cases {
                let refused = try await call(connection, "set_book_journal", arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            #expect(try activityCount(h) == before, "nothing logged")
            #expect(try reading(h, book.id)?.profile == nil)
            await h.hangUp(connection)
        }
    }

    /// The description's claim: in a book with date-stamped entries, a note a
    /// client makes with `create_note` carries a date only when it passes
    /// `entry_date` (her own new-note doors there make dated entries).
    @Test func aNoteMadeThereWithCreateNoteIsDatedOnlyWhenItPassesEntryDate() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Days", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            _ = try await call(connection, "set_book_journal", ["book_id": .string(book.id), "journal": .bool(true)])
            let undated = try object(try await call(connection, "create_note", [
                "book_id": .string(book.id), "text": .string("A day."),
            ]))
            let dated = try object(try await call(connection, "create_note", [
                "book_id": .string(book.id), "text": .string("Another day."),
                "entry_date": .string("2026-07-04"),
            ]))
            let ids = [undated["note_id"] as? String ?? "", dated["note_id"] as? String ?? ""]
            #expect(try entryDates(h, ids) == [nil, "2026-07-04"])
            await h.hangUp(connection)
        }
    }
}
