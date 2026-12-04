import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// THE TRASH'S PUT BACK on the wire, end to end over the socket — a note
// (`notes/plans/vx-1168-execution-plan.md`, A-1168-10). `restore_note` lands
// where the client would hold the note at EDIT once it is back, decided on the
// RESTORED rows: the books it returned into
// named only where readable, its receipt opening the note, ONE client-named
// undo sending it back where it stood. Every other dead id — beyond reach once
// back, fenced by a book it returns into, past the window, deleted forever, a
// saved version, a snippet group, naming nothing — answers the one shape, byte
// for byte, with no ask and nothing written; a readable-not-editable one hears
// the rung's words with no ask. A live note takes `put_back`'s posture.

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

private func restore(_ noteID: String) -> [String: Value] { ["note_id": .string(noteID)] }

private let missingID = "00000000-0000-4000-8000-00000000dead"

@Suite("VX-1168 — put a note back from the Trash on the wire", .serialized)
struct MCPRestoreServerTests {
    private func deletedAt(_ h: ServerHarness, _ noteID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT deleted_at FROM container WHERE id = ?", arguments: [noteID])
        }
    }

    private func count(_ h: ServerHarness, _ table: String) throws -> Int {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM \(table)") ?? 0 }
    }

    private func consumedAt(_ h: ServerHarness, _ grantID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT consumed_at FROM mcp_grant WHERE id = ?", arguments: [grantID])
        }
    }

    /// The last Activity row: its act, outcome, target id and title.
    private func lastActivity(_ h: ServerHarness) throws -> [String?] {
        try h.database.read { db in
            let row = try #require(try Row.fetchOne(
                db, sql: "SELECT act, outcome, target_id, target_title FROM mcp_activity ORDER BY id DESC LIMIT 1"))
            return [row["act"], row["outcome"], row["target_id"], row["target_title"]]
        }
    }

    private var notShared: String { MCPRefusalCopy.words(.notShared, .note) }

    private func wingOf(_ h: ServerHarness, _ noteID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne($0, sql: "SELECT wing_id FROM container WHERE id = ?", arguments: [noteID])
        }
    }

    /// The note and its family tombstoned on a stamp `days` before the
    /// harness's own clock (a sync write).
    private func trash(_ h: ServerHarness, _ noteID: String, daysAgo days: Double) throws {
        let now = h.operations.date.now
        try h.database.write { db in
            try h.operations.tombstoneNoteFamily(
                db, id: noteID, now: now, deletedAt: now.addingTimeInterval(-days * 86_400))
        }
    }

    /// "letter" — two blocks — in Alpha (the client's book) and Beta (a book
    /// beyond its reach), then deleted.
    private func trashed(_ h: ServerHarness) throws -> (note: String, alpha: String, beta: String, stamp: String) {
        let ops = h.operations
        let alpha = try ops.createReading(name: "Alpha", kind: .book)
        let beta = try ops.createReading(name: "Beta", kind: .book)
        let note = try ops.createPost(title: "letter")
        _ = try ops.newBlock(in: note.id, text: "Dear reader.", registeringUndo: false)
        _ = try ops.newBlock(in: note.id, text: "Yours.", registeringUndo: false)
        _ = try ops.addPostToReading(note.id, to: alpha.id)
        _ = try ops.addPostToReading(note.id, to: beta.id)
        try ops.deleteContainer(note.id)
        return (note.id, alpha.id, beta.id, try #require(try deletedAt(h, note.id)))
    }

    // MARK: - Landed

    @Test func aNoteComesBackNamingTheBooksItCanReadWithItsReceiptAndOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try trashed(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, w.alpha))
            let depth = h.undoStack.depth

            let landed = try await call(connection, "restore_note", restore(w.note))
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try object(landed)
            #expect(Set(answer.keys) == ["note_id", "restored", "in_books", "beyond_reach"])
            #expect(answer["note_id"] as? String == w.note && answer["restored"] as? Bool == true)
            let books = try #require(answer["in_books"] as? [[String: Any]])
            #expect(books.count == 1 && books.first?["book_id"] as? String == w.alpha
                    && books.first?["name"] as? String == "Alpha", "Beta is beyond reach: neither named nor counted")
            #expect(answer["beyond_reach"] as? String == MCPWriteTools.beyondReachWords)
            #expect(try deletedAt(h, w.note) == nil)

            #expect(h.undoStack.depth == depth + 1 && h.undoStack.topLabel == "claude-code's put back from the Trash")
            let receipt = try #require(h.receipts.value.last)
            #expect(receipt.act == .noteRestore && receipt.targetID == w.note && receipt.targetTitle == "letter")
            #expect(receipt.show == .note(noteID: w.note, blockID: nil, select: nil), "Open › opens what came back")
            #expect(try lastActivity(h) == ["restore_note", "allowed", w.note, "letter"])

            // Her undo sends it back to the Trash where it stood.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's put back from the Trash")
            #expect(try deletedAt(h, w.note) == w.stamp, "its original stamp: the clock unmoved")
            await h.hangUp(connection)
        }
    }

    // MARK: - Dead ids that are not the client's to put back

    /// Each answers the one shape, byte for byte as an id naming nothing, with
    /// no ask raised and the note still in the Trash — decided on the note AS
    /// IT WOULD BE once back (A-1168-10): fenced by a live Private book it
    /// returns into; in a book no grant reaches; past the window; deleted
    /// forever; a saved version; a snippet group.
    @Test func everyDeadIDBeyondReachOnceBackAnswersTheOneShapeAndStaysInTheTrash() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            // Fenced once back: a member of a live PRIVATE book.
            let diary = try ops.createReading(name: "Diary", kind: .book)
            _ = try ops.setBookPrivate(diary.id, true)
            let fenced = try ops.createPost(title: "fenced")
            _ = try ops.addPostToReading(fenced.id, to: diary.id)
            try ops.deleteContainer(fenced.id)
            // Its own Private mark.
            let marked = try ops.createPost(title: "marked")
            _ = try ops.setNotePrivate(marked.id, true)
            try ops.deleteContainer(marked.id)
            // In another wing no grant reaches.
            let attic = try ops.createWing(name: "Attic")
            let away = try ops.createPost(title: "away", wingId: attic.id)
            try ops.deleteContainer(away.id)
            // Past the window.
            let old = try ops.createPost(title: "old")
            try trash(h, old.id, daysAgo: 31)
            // Deleted forever (Delete Now — the intent stands until the purge).
            let gone = try ops.createPost(title: "gone")
            try ops.deleteContainer(gone.id)
            _ = try ops.requestPurge([SyncPurgeTarget(table: "container", rowID: gone.id)])
            // A saved version of a deleted note; a snippet group.
            let kept = try ops.createPost(title: "kept")
            _ = try ops.newBlock(in: kept.id, text: "words", registeringUndo: false)
            let version = try ops.saveNoteVersion(kept.id).post
            try ops.deleteContainer(kept.id)
            let pool = try ops.createPool(title: "scraps")
            try ops.deleteContainer(pool.id)

            let missing = try await call(connection, "restore_note", restore(missingID))
            #expect(missing.isError == true && text(missing) == notShared)
            let outbox = try count(h, "sync_outbox")
            h.asks.setValue([])
            for (label, id) in [("fenced by its book", fenced.id), ("its own mark", marked.id),
                                ("another wing", away.id), ("past the window", old.id), ("deleted forever", gone.id),
                                ("a saved version", version.id), ("a snippet group", pool.id)] {
                let refused = try await call(connection, "restore_note", restore(id))
                #expect(refused.isError == true && text(refused) == text(missing), "\(label): \(text(refused))")
                #expect(try deletedAt(h, id) != nil, "\(label): still in the Trash")
            }
            #expect(h.asks.value.isEmpty, "a dead place is never asked on")
            #expect(try count(h, "sync_outbox") == outbox, "the rollbacks left no outbox row")
            #expect(try lastActivity(h) == ["restore_note", "refused", pool.id, nil], "no title on a refused dead id")
            await h.hangUp(connection)
        }
    }

    /// A note the client would READ once back hears the rung's words — no
    /// asked sentence, no ask (nothing to grant on a dead place) — and stays.
    @Test func aNoteHeldAtReadOnceBackHearsTheRungWithNoAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try trashed(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.read, .book, w.alpha))
            h.asks.setValue([])
            let refused = try await call(connection, "restore_note", restore(w.note))
            #expect(refused.isError == true && text(refused) == "This client may only read here.")
            #expect(h.asks.value.isEmpty)
            #expect(try deletedAt(h, w.note) == w.stamp)
            await h.hangUp(connection)
        }
    }

    /// The decision reads the note's wing AFTER her body re-homes it: a note
    /// whose wing died while it lay in the Trash comes back to Home, so a grant
    /// on Home reaches it and one on the dead wing does not.
    @Test func aNoteWhoseWingDiedIsDecidedInHome() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio")
            let note = try ops.createPost(title: "studio note", wingId: studio.id)
            try ops.deleteContainer(note.id)
            let connection = try await h.connect(as: "claude-code")
            let grant = try #require(try h.approve("claude-code", spec(.edit, .wing, studio.id)))
            try ops.deleteWing(studio.id)
            let refused = try await call(connection, "restore_note", restore(note.id))
            #expect(refused.isError == true && text(refused) == notShared, "its wing is gone: Home decides")
            try ops.revokeMCPGrant(grant)
            _ = try ops.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .wing, ""))
            let landed = try await call(connection, "restore_note", restore(note.id))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try wingOf(h, note.id) == "", "back in Home")
            await h.hangUp(connection)
        }
    }

    // MARK: - A live note (put_back's posture)

    @Test func aLiveNoteIsDecidedAtEditThenSaidNotInTheTrash() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let book = try ops.createReading(name: "Alpha", kind: .book)
            let note = try ops.createPost(title: "here")
            _ = try ops.addPostToReading(note.id, to: book.id)
            let hidden = try ops.createPost(title: "hidden")
            let connection = try await h.connect(as: "claude-code")
            let client = try h.client("claude-code").id
            let readGrant = try #require(try h.approve("claude-code", spec(.read, .book, book.id)))
            h.asks.setValue([])
            let low = try await call(connection, "restore_note", restore(note.id))
            #expect(text(low) == "This client may only read here. " + MCPRefusalCopy.askedSentence)
            #expect(h.asks.value.map(\.scopeKind) == [.note] && h.asks.value.map(\.rung) == [.edit], "her ask at edit")
            try ops.revokeMCPGrant(readGrant)
            _ = try ops.grantMCPAccess(client, spec(.edit, .book, book.id))
            let live = try await call(connection, "restore_note", restore(note.id))
            #expect(live.isError == true && text(live) == MCPWriteTools.noteNotInTrashWords)
            let unreachable = try await call(connection, "restore_note", restore(hidden.id))
            #expect(text(unreachable) == notShared)
            #expect(h.receipts.value.isEmpty && h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - The once grant

    /// A once grant is spent by the landed act alone, inside its transaction:
    /// a refused restore (a note it would not reach) leaves it unspent.
    @Test func aOnceGrantIsSpentOnlyByTheRestoreThatLands() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try trashed(h)
            let other = try h.operations.createPost(title: "elsewhere")
            try h.operations.deleteContainer(other.id)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, w.alpha, .once)))
            let refused = try await call(connection, "restore_note", restore(other.id))
            #expect(text(refused) == notShared)
            #expect(try consumedAt(h, once) == nil, "a refused act spends nothing")
            let landed = try await call(connection, "restore_note", restore(w.note))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try consumedAt(h, once) != nil, "spent by the act that landed")
            await h.hangUp(connection)
        }
    }

    /// The answer's reach is the standing the act's guard decided on, read
    /// before its once grant is spent (`restore_book`'s rule): a book the
    /// client reads only through the once grant this restore spent is named
    /// in `in_books`, and a book beyond reach still is not.
    @Test func aOnceGrantRestoreNamesTheBookItReadForTheAct() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try trashed(h)
            let connection = try await h.connect(as: "claude-code")
            let once = try #require(try h.approve("claude-code", spec(.edit, .book, w.alpha, .once)))
            let landed = try await call(connection, "restore_note", restore(w.note))
            #expect(landed.isError != true, "\(text(landed))")
            #expect(try consumedAt(h, once) != nil, "the act spent its once grant")
            let books = try #require(try object(landed)["in_books"] as? [[String: Any]])
            #expect(books.map { $0["book_id"] as? String } == [w.alpha],
                    "Alpha, read through the grant the act spent, is named; Beta is not")
            #expect(books.first?["name"] as? String == "Alpha")
            await h.hangUp(connection)
        }
    }

    // MARK: - Private, Seal and Own stay hers

    /// A put back writes none of the three: a sealed note comes back sealed,
    /// a Private one stays in the Trash with its mark as it was.
    @Test func aPutBackWritesNoPrivateSealOrOwn() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let sealed = try ops.createPost(title: "sealed")
            try ops.lockPost(sealed.id)
            try ops.deleteContainer(sealed.id)
            let marked = try ops.createPost(title: "marked")
            _ = try ops.setNotePrivate(marked.id, true)
            try ops.deleteContainer(marked.id)
            func marks(_ id: String) throws -> [String?] {
                try h.database.read { db in
                    let row = try #require(try Row.fetchOne(
                        db, sql: "SELECT locked, locked_at, ai_private_at FROM container WHERE id = ?", arguments: [id]))
                    return [String(describing: row["locked"] as Int?), row["locked_at"], row["ai_private_at"]]
                }
            }
            let before = [try marks(sealed.id), try marks(marked.id)]
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, ""))
            #expect(try await call(connection, "restore_note", restore(sealed.id)).isError != true)
            #expect(try await call(connection, "restore_note", restore(marked.id)).isError == true)
            #expect([try marks(sealed.id), try marks(marked.id)] == before)
            await h.hangUp(connection)
        }
    }
}
