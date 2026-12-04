import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// THE TRASH'S PUT BACK on the wire, end to end over the socket — a book or a
// gathering, and a chapter (`notes/plans/vx-1168-execution-plan.md`,
// A-1168-10). `restore_book` lands where the client would hold the book (or
// the gathering's place) at EDIT once it is back, decided on the RESTORED
// row: the act brings back every note deleted with the book, the answer lists
// only the ones the client can read, her receipt counts every one, ONE
// client-named undo sends it all back where it stood. Every other dead id —
// fenced, beyond reach once back, past the window, deleted forever, THE daily
// Journal, naming nothing — answers the one shape, byte for byte, with no ask
// and nothing written. A live id takes `put_back`'s posture. `restore_chapter`
// decides the chapter's live book at edit first (her ask), then her
// `restoreSection`: a chapter of a book in the Trash, of a hidden book, or
// naming nothing answers the one shape; a readable gathering its sentence.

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

private func book(_ id: String) -> [String: Value] { ["book_id": .string(id)] }
private func chapter(_ id: String) -> [String: Value] { ["section_id": .string(id)] }

private let missingID = "00000000-0000-4000-8000-00000000dead"

/// The readers both suites share.
private enum Read {
    static func deletedAt(_ h: ServerHarness, _ table: String, _ id: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT deleted_at FROM \(table) WHERE id = ?", arguments: [id])
        }
    }

    static func count(_ h: ServerHarness, _ table: String) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM \(table)") ?? 0 }
    }

    static func consumedAt(_ h: ServerHarness, _ grantID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [grantID])
        }
    }

    /// The last Activity row: its act, outcome, target id and title.
    static func lastActivity(_ h: ServerHarness) throws -> [String?] {
        try h.database.read { db in
            let row = try #require(try Row.fetchOne(
                db, sql: "SELECT act, outcome, target_id, target_title FROM mcp_activity ORDER BY id DESC LIMIT 1"))
            return [row["act"], row["outcome"], row["target_id"], row["target_title"]]
        }
    }

    static var notShared: String { MCPRefusalCopy.words(.notShared, .book) }

    static func write(_ h: ServerHarness, _ body: (Database) throws -> Void) throws {
        try h.database.write(body)
    }

    static func wingOf(_ h: ServerHarness, _ readingID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT wing_id FROM reading WHERE id = ?", arguments: [readingID])
        }
    }

    /// A waiting arrival's why-it-waits, as stored.
    static func arrivalProvenance(_ h: ServerHarness, book: String, note: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: """
                SELECT arrival_provenance FROM reading_post
                WHERE reading_id = ? AND post_id = ? AND status = 'arrival' AND deleted_at IS NULL
                """, arguments: [book, note])
        }
    }
}

@Suite("VX-1168 — put a book back from the Trash on the wire", .serialized)
struct MCPRestoreBookServerTests {
    /// "Letters" — the client's note "first" and a Private note in it —
    /// granted at `rung` while it stands (a grant names a live place), then
    /// deleted together with its notes. Call after the client connects.
    private func trashedWithNotes(
        _ h: ServerHarness, granting rung: MCPGrantRule.Rung
    ) throws -> (book: String, first: String, hidden: String, stamp: String) {
        let ops = h.operations
        let letters = try ops.createReading(name: "Letters", kind: .book)
        let first = try ops.createPost(title: "first")
        _ = try ops.newBlock(in: first.id, text: "Dear reader.", registeringUndo: false)
        let hidden = try ops.createPost(title: "hidden")
        _ = try ops.newBlock(in: hidden.id, text: "Not yours.", registeringUndo: false)
        _ = try ops.setNotePrivate(hidden.id, true)
        _ = try ops.addPostToReading(first.id, to: letters.id)
        _ = try ops.addPostToReading(hidden.id, to: letters.id)
        _ = try h.approve("claude-code", spec(rung, .book, letters.id))
        _ = try ops.deleteReadingWithNotes(letters.id)
        return (letters.id, first.id, hidden.id, try #require(try Read.deletedAt(h, "reading", letters.id)))
    }

    // MARK: - Landed

    @Test func aBookComesBackListingTheNotesItCanReadWithItsReceiptAndOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            let w = try trashedWithNotes(h, granting: .edit)
            let depth = h.undoStack.depth

            let landed = try await call(connection, "restore_book", book(w.book))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["book_id", "restored", "notes", "note_count", "beyond_reach"])
            #expect(answer["book_id"] as? String == w.book && answer["restored"] as? Bool == true)
            #expect(answer["notes"] as? [String] == [w.first] && answer["note_count"] as? Int == 1,
                    "the Private note came back too, and is neither named nor counted")
            #expect(answer["beyond_reach"] as? String == MCPWriteTools.beyondReachNotesListedWords)
            for id in [w.first, w.hidden] { #expect(try Read.deletedAt(h, "container", id) == nil) }

            #expect(h.undoStack.depth == depth + 1
                    && h.undoStack.topLabel == "claude-code's book put back from the Trash")
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .bookRestore && receipt.targetID == w.book && receipt.targetTitle == "Letters")
            #expect(receipt.count == 2, "her side counts every note that came back")
            #expect(receipt.show == .book(bookID: w.book, sectionID: nil), "Open › opens what came back")
            #expect(try Read.lastActivity(h) == ["restore_book", "allowed", w.book, "Letters"])

            // Her undo sends the book and its notes back where they stood.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's book put back from the Trash")
            for (table, id) in [("reading", w.book), ("container", w.first), ("container", w.hidden)] {
                #expect(try Read.deletedAt(h, table, id) == w.stamp, "\(table) on its original stamp")
            }
            await h.hangUp(connection)
        }
    }

    /// A gathering is decided as a PLACE at edit — here its own grant — and
    /// comes back holding no notes of its own.
    @Test func aGatheringComesBackDecidedAsAPlace() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let tag = try ops.createTag(name: "kept")
            let gathering = try ops.createReading(
                name: "Kept", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .gathering, gathering.id))
            try ops.deleteReading(gathering.id)
            let landed = try await call(connection, "restore_book", book(gathering.id))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(answer["notes"] as? [String] == [] && answer["note_count"] as? Int == 0)
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .gatheringRestore && receipt.count == 0)
            #expect(h.undoStack.topLabel == "claude-code's gathering put back from the Trash")
            await h.hangUp(connection)
        }
    }

    /// The catch-up rings what the book missed — each arrival in the client's
    /// name, so her Arrivals review says who.
    @Test func theCatchUpRingsInTheClientsName() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let work = try ops.createTag(name: "work")
            let living = try ops.createReading(
                name: "Living", kind: .book, querySpec: try RuleGrammar.encode(.tag(work.id)))
            try ops.deleteReading(living.id)
            let gap = try ops.createPost(title: "gap")
            _ = try ops.applyTag(work.id, toPost: gap.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            #expect(try await call(connection, "restore_book", book(living.id)).isError != true)
            let provenance = try #require(try Read.arrivalProvenance(h, book: living.id, note: gap.id))
            #expect(provenance.contains("\"client\":\"claude-code\""), "\(provenance)")
            await h.hangUp(connection)
        }
    }

    // MARK: - Dead ids that are not the client's to put back

    /// Each answers the one shape, byte for byte as an id naming nothing, with
    /// no ask and the book still in the Trash — decided on the book AS IT
    /// WOULD BE once back: Private-marked; in a wing no grant reaches; past the
    /// window; deleted forever; THE daily Journal (a Journal stands, so her
    /// body would return it demoted to an edit holder — the fence keeps the
    /// answer off whether a hidden Journal stands); a gathering in another wing.
    @Test func everyDeadIDBeyondReachOnceBackAnswersTheOneShapeAndStaysInTheTrash() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let diary = try ops.createReading(name: "Diary", kind: .book)
            _ = try ops.setBookPrivate(diary.id, true)
            try ops.deleteReading(diary.id)
            let attic = try ops.createWing(name: "Attic")
            let away = try ops.createReading(name: "Away", kind: .book, wingId: attic.id)
            try ops.deleteReading(away.id)
            let tag = try ops.createTag(name: "attic", wingID: attic.id)
            let awayGathering = try ops.createReading(
                name: "Away gathering", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)),
                wingId: attic.id)
            try ops.deleteReading(awayGathering.id)
            let old = try ops.createReading(name: "Old", kind: .book)
            let now = h.operations.date.now
            try Read.write(h) { db in
                var reading = try #require(try Reading.fetchOne(db, key: old.id))
                try ops.tombstoneReadingRow(db, &reading, now: now, deletedAt: now.addingTimeInterval(-31 * 86_400))
            }
            let gone = try ops.createReading(name: "Gone", kind: .book)
            try ops.deleteReading(gone.id)
            _ = try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: gone.id)])
            let journal = try ops.createReading(name: "Days", kind: .book)
            try ops.setDailyJournalBook(journal.id)
            try ops.deleteReading(journal.id)
            let standing = try ops.createReading(name: "Days again", kind: .book)
            try ops.setDailyJournalBook(standing.id)

            let missing = try await call(connection, "restore_book", book(missingID))
            #expect(missing.isError == true && text(missing) == Read.notShared)
            let outbox = try Read.count(h, "sync_outbox")
            h.asks.setValue([])
            for (label, id) in [("Private", diary.id), ("another wing", away.id), ("past the window", old.id),
                                ("deleted forever", gone.id), ("the daily Journal", journal.id),
                                ("a gathering in another wing", awayGathering.id)] {
                let refused = try await call(connection, "restore_book", book(id))
                #expect(refused.isError == true && text(refused) == text(missing), "\(label): \(text(refused))")
                #expect(try Read.deletedAt(h, "reading", id) != nil, "\(label): still in the Trash")
            }
            #expect(h.asks.value.isEmpty, "a dead place is never asked on")
            #expect(try Read.count(h, "sync_outbox") == outbox, "the rollbacks left no outbox row")
            #expect(try Read.lastActivity(h) == ["restore_book", "refused", awayGathering.id, nil],
                    "no title on a refused dead id")
            await h.hangUp(connection)
        }
    }

    /// A book the client would READ once back hears the rung's words — no
    /// asked sentence, no ask — and stays.
    @Test func aBookHeldAtReadOnceBackHearsTheRungWithNoAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let connection = try await h.connect(as: "claude-code")
            let w = try trashedWithNotes(h, granting: .read)
            h.asks.setValue([])
            let refused = try await call(connection, "restore_book", book(w.book))
            #expect(refused.isError == true && text(refused) == "This client may only read here.")
            #expect(h.asks.value.isEmpty)
            #expect(try Read.deletedAt(h, "reading", w.book) == w.stamp)
            #expect(try Read.deletedAt(h, "container", w.first) == w.stamp, "its notes too")
            await h.hangUp(connection)
        }
    }

    /// The decision reads the book's wing AFTER her body re-homes it: a book
    /// whose wing died while it lay in the Trash comes back to Home, so a
    /// grant on Home reaches it and one on the dead wing does not.
    @Test func aBookWhoseWingDiedIsDecidedInHome() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio")
            let studioBook = try ops.createReading(name: "Studio book", kind: .book, wingId: studio.id)
            try ops.deleteReading(studioBook.id)
            let connection = try await h.connect(as: "claude-code")
            let grant = try #require(try h.approve("claude-code", spec(.edit, .wing, studio.id)))
            try ops.deleteWing(studio.id)
            let refused = try await call(connection, "restore_book", book(studioBook.id))
            #expect(refused.isError == true && text(refused) == Read.notShared, "its wing is gone: Home decides")
            try ops.revokeMCPGrant(grant)
            _ = try ops.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .wing, ""))
            let landed = try await call(connection, "restore_book", book(studioBook.id))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try Read.wingOf(h, studioBook.id) == "", "back in Home")
            await h.hangUp(connection)
        }
    }

    // MARK: - A live book or gathering (put_back's posture)

    @Test func aLiveBookIsDecidedAtEditThenSaidNotInTheTrash() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let here = try ops.createReading(name: "Here", kind: .book)
            let hidden = try ops.createReading(name: "Hidden", kind: .book)
            let studio = try ops.createWing(name: "Studio")
            let tag = try ops.createTag(name: "idea", wingID: studio.id)
            let gathering = try ops.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)), wingId: studio.id)
            let connection = try await h.connect(as: "claude-code")
            let client = try h.client("claude-code").id
            let readGrant = try #require(try h.approve("claude-code", spec(.read, .book, here.id)))
            h.asks.setValue([])
            let low = try await call(connection, "restore_book", book(here.id))
            #expect(text(low) == "This client may only read here. " + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.scopeKind) == [.book] && h.asks.value.map(\.rung) == [.edit], "her ask at edit")
            try ops.revokeMCPGrant(readGrant)
            _ = try ops.grantMCPAccess(client, spec(.edit, .book, here.id))
            _ = try ops.grantMCPAccess(client, spec(.edit, .wing, studio.id))
            let live = try await call(connection, "restore_book", book(here.id))
            #expect(live.isError == true && text(live) == MCPWriteTools.bookNotInTrashWords(gathering: false))
            let liveGathering = try await call(connection, "restore_book", book(gathering.id))
            #expect(text(liveGathering) == MCPWriteTools.bookNotInTrashWords(gathering: true))
            let unreachable = try await call(connection, "restore_book", book(hidden.id))
            #expect(text(unreachable) == Read.notShared)
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - The once grant

    /// A once grant is spent by the landed act alone, inside its transaction:
    /// a refused restore leaves it unspent. The landed answer lists the notes
    /// the grant read for the act, though the act spent it.
    @Test func aOnceGrantIsSpentOnlyByTheRestoreThatLands() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let letters = try ops.createReading(name: "Letters", kind: .book)
            let first = try ops.createPost(title: "first")
            _ = try ops.addPostToReading(first.id, to: letters.id)
            let other = try ops.createReading(name: "Other", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, letters.id, .once)))
            _ = try ops.deleteReadingWithNotes(letters.id)
            try ops.deleteReading(other.id)
            let refused = try await call(connection, "restore_book", book(other.id))
            #expect(text(refused) == Read.notShared)
            #expect(try Read.consumedAt(h, once) == nil, "a refused act spends nothing")
            let landed = try await call(connection, "restore_book", book(letters.id))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try object(landed)["notes"] as? [String] == [first.id])
            #expect(try Read.consumedAt(h, once) != nil, "spent by the act that landed")
            await h.hangUp(connection)
        }
    }

    // MARK: - Private, Seal and Own stay hers

    /// A put back writes none of the three: an owned, sealed book comes back
    /// owned and sealed; a Private one stays in the Trash with its mark.
    @Test func aPutBackWritesNoPrivateSealOrOwn() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let edition = try ops.createReading(name: "Edition", kind: .book)
            let page = try ops.createPost(title: "page")
            _ = try ops.addPostToReading(page.id, to: edition.id)
            _ = try ops.setReadingOwned(edition.id, owned: true)
            _ = try ops.sealReading(edition.id)
            try ops.deleteReading(edition.id)
            let diary = try ops.createReading(name: "Diary", kind: .book)
            _ = try ops.setBookPrivate(diary.id, true)
            try ops.deleteReading(diary.id)
            func marks(_ id: String) throws -> [String?] {
                try h.database.read { db in
                    let row = try #require(try Row.fetchOne(
                        db, sql: "SELECT owned, sealed_at, ai_private_at FROM reading WHERE id = ?", arguments: [id]))
                    return [String(describing: row["owned"] as Int?), row["sealed_at"], row["ai_private_at"]]
                }
            }
            let before = [try marks(edition.id), try marks(diary.id)]
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            #expect(try await call(connection, "restore_book", book(edition.id)).isError != true)
            #expect(try await call(connection, "restore_book", book(diary.id)).isError == true)
            #expect([try marks(edition.id), try marks(diary.id)] == before)
            await h.hangUp(connection)
        }
    }
}

@Suite("VX-1168 — bring back a deleted chapter on the wire", .serialized)
struct MCPRestoreChapterServerTests {
    /// "Letters" with "Part one" holding a note, the chapter deleted.
    private func deletedChapter(_ h: ServerHarness) throws -> (book: String, chapter: String, stamp: String) {
        let ops = h.operations
        let letters = try ops.createReading(name: "Letters", kind: .book)
        let part = try ops.createSection(in: letters.id, name: "Part one")
        let note = try ops.createPost(title: "first")
        _ = try ops.addPostToReading(note.id, to: letters.id)
        try ops.assignPostToSection(note.id, in: letters.id, section: part.id)
        try ops.deleteSection(part.id)
        return (letters.id, part.id, try #require(try Read.deletedAt(h, "reading_section", part.id)))
    }

    @Test func aDeletedChapterComesBackWithItsReceiptAndOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try deletedChapter(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            let landed = try await call(connection, "restore_chapter", chapter(w.chapter))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["section_id", "book_id", "restored"])
            #expect(answer["section_id"] as? String == w.chapter && answer["book_id"] as? String == w.book
                    && answer["restored"] as? Bool == true)
            #expect(try Read.deletedAt(h, "reading_section", w.chapter) == nil)
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .chapterRestore && receipt.targetID == w.book && receipt.targetTitle == "Letters"
                    && receipt.detail == "Part one")
            #expect(receipt.show == .book(bookID: w.book, sectionID: w.chapter), "Open › opens the chapter")
            #expect(try Read.lastActivity(h) == ["restore_chapter", "allowed", w.book, "Letters"])
            #expect(h.undoStack.topLabel == "claude-code's chapter restore")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's chapter restore")
            #expect(try Read.deletedAt(h, "reading_section", w.chapter) == w.stamp, "deleted again on its own stamp")
            await h.hangUp(connection)
        }
    }

    /// The book is decided first, so every arm depends only on what the
    /// client reaches: the one shape for a chapter of a book in the Trash (never
    /// asked on), of a hidden book, and an id naming nothing, byte for byte; a book
    /// held at read the rung's words and her ask at edit; past the decision a
    /// live chapter's sentence and a finished book's refusal. A refused row of
    /// `list_my_activity` names no target (its book was resolved, not sent).
    @Test func everyArmDependsOnlyOnWhatTheClientReaches() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let connection = try await h.connect(as: "claude-code")
            let w = try deletedChapter(h)
            _ = try h.approve("claude-code", spec(.edit, .book, w.book))
            let client = try h.client("claude-code").id
            let live = try ops.createSection(in: w.book, name: "Standing")
            // Granted while it stands (a grant names a live place), then deleted.
            let trashed = try ops.createReading(name: "Trashed", kind: .book)
            _ = try ops.grantMCPAccess(client, spec(.edit, .book, trashed.id))
            let withIt = try ops.createSection(in: trashed.id, name: "With it")
            try ops.deleteSection(withIt.id)
            try ops.deleteReading(trashed.id)
            let hidden = try ops.createReading(name: "Hidden", kind: .book)
            let hiddenPart = try ops.createSection(in: hidden.id, name: "Hidden part")
            try ops.deleteSection(hiddenPart.id)
            let readOnly = try ops.createReading(name: "Read only", kind: .book)
            let readPart = try ops.createSection(in: readOnly.id, name: "Read part")
            try ops.deleteSection(readPart.id)
            let done = try ops.createReading(name: "Done", kind: .book)
            let donePart = try ops.createSection(in: done.id, name: "Done part")
            try ops.deleteSection(donePart.id)
            try ops.lockReading(done.id)
            _ = try ops.grantMCPAccess(client, spec(.read, .book, readOnly.id))
            _ = try ops.grantMCPAccess(client, spec(.edit, .book, done.id))
            h.asks.setValue([])

            let missing = try await call(connection, "restore_chapter", chapter(missingID))
            #expect(missing.isError == true && text(missing) == Read.notShared)
            for (label, id) in [("its book in the Trash", withIt.id), ("a hidden book", hiddenPart.id)] {
                let refused = try await call(connection, "restore_chapter", chapter(id))
                #expect(text(refused) == text(missing), "\(label): \(text(refused))")
                #expect(try Read.deletedAt(h, "reading_section", id) != nil)
            }
            // Her side only: the snapshot queues its quiet ask on a LIVE book it
            // does not reach (`rename_chapter`'s posture); a book in the Trash is
            // never asked on.
            #expect(h.asks.value.map(\.scopeID) == [hidden.id], "\(h.asks.value.map(\.scopeID))")
            h.asks.setValue([])
            let low = try await call(connection, "restore_chapter", chapter(readPart.id))
            #expect(text(low) == "This client may only read here. " + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.scopeID) == [readOnly.id] && h.asks.value.map(\.rung) == [.edit])
            let standing = try await call(connection, "restore_chapter", chapter(live.id))
            #expect(standing.isError == true && text(standing) == MCPWriteTools.chapterNotDeletedWords)
            let finished = try await call(connection, "restore_chapter", chapter(donePart.id))
            #expect(finished.isError == true
                    && text(finished) == "Refused: \(OperationError.lockedReading(id: done.id))", "her op's refusal")
            #expect(try Read.deletedAt(h, "reading_section", donePart.id) != nil)
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)

            let activity = try await call(connection, "list_my_activity", [:])
            let entries = try #require(try object(activity)["acts"] as? [[String: Any]])
            let refusedRows = entries.filter { $0["tool"] as? String == "restore_chapter" }
            #expect(refusedRows.count == 6 && refusedRows.allSatisfy {
                $0["outcome"] as? String == "refused" && $0["target_id"] == nil && $0["target_kind"] == nil
            }, "\(refusedRows)")
            await h.hangUp(connection)
        }
    }

    /// A gathering left with a dead chapter (a laned bind undone) hears the
    /// gathering's sentence where the client can read it.
    @Test func aReadableGatheringsChapterHearsTheGatheringSentence() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let tag = try ops.createTag(name: "idea")
            let shell = try ops.createReading(name: "Ideas", kind: .book)
            let part = try ops.createSection(in: shell.id, name: "Lane one")
            try ops.deleteSection(part.id)
            try Read.write(h) { db in
                try db.execute(sql: "UPDATE reading SET kind = 'gathering', query_spec = ? WHERE id = ?",
                               arguments: [try RuleGrammar.encode(.tag(tag.id)), shell.id])
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            let refused = try await call(connection, "restore_chapter", chapter(part.id))
            #expect(refused.isError == true && text(refused) == MCPWriteTools.gatheringWords("Ideas"))
            #expect(try Read.deletedAt(h, "reading_section", part.id) != nil)
            await h.hangUp(connection)
        }
    }

    /// A once grant on the book is spent by the landed act alone: a refusal
    /// past the decision (a live chapter) rolls its spend back.
    @Test func aOnceGrantIsSpentOnlyByTheRestoreThatLands() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try deletedChapter(h)
            let live = try h.operations.createSection(in: w.book, name: "Standing")
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, w.book, .once)))
            let refused = try await call(connection, "restore_chapter", chapter(live.id))
            #expect(text(refused) == MCPWriteTools.chapterNotDeletedWords)
            #expect(try Read.consumedAt(h, once) == nil, "a refused act spends nothing")
            let landed = try await call(connection, "restore_chapter", chapter(w.chapter))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try Read.consumedAt(h, once) != nil, "spent by the act that landed")
            await h.hangUp(connection)
        }
    }
}
