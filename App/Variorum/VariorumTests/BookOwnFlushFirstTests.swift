//
//  BookOwnFlushFirstTests.swift
//  VariorumTests
//
//  A book's Own lands her typing in its member notes BEFORE it forks them
//  (the record `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`, batch
//  4). `setReadingOwned(true)` forks every member another book also holds —
//  a full copy of the note made from its ROWS takes this book's slot, and the
//  original lives on elsewhere. So a shared member's words still in its
//  coordinator's debounce are missing from the book's owned copy; they land
//  afterwards on the original. The Own door takes the Seal's road for this
//  (`BookStateDoors.landMembersTyping`, consulted — `BookSealFlushFirstTests`).
//
//  ORACLE: her typing is recorded in the member note's ONE coordinator, as any
//  surface's keystroke leaves it (`record(…, basedOn:)`), still inside the real
//  500 ms debounce; the confirm's act (`BookStateDoors.perform(.ownBook)`)
//  runs. Afterwards the coordinator's own flush lands whatever CAN still land,
//  so the store is final when read.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A book's Own lands her typing in its members first", .serialized)
struct BookOwnFlushFirstTests {
    private static let base = "A shared note's paragraph."
    private static let typed = "A shared note's paragraph, and the words she typed into it."

    private static func withWorld(
        _ body: @MainActor (AppSession, AppDatabase) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1175))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// A note with one block, filed in `books`.
    private static func member(
        _ session: AppSession, in books: [String]
    ) throws -> (postID: String, take: String) {
        let ops = session.operations
        let post = try ops.createPost(title: "a shared note")
        let made = try ops.newBlock(in: post.id, text: Self.base, registeringUndo: false)
        for book in books { _ = try ops.addPostToReading(post.id, to: book) }
        return (post.id, made.variant.id)
    }

    /// Her typing in the note, still in its coordinator's debounce.
    private static func typeInto(
        _ session: AppSession, postID: String, take: String
    ) -> AutosaveCoordinator {
        let coordinator = session.autosave(forPost: postID)
        coordinator.record(
            variantID: take, text: Self.typed, charDelta: 30, basedOn: Self.base)
        #expect(coordinator.isDirty, "fixture: her typing sits in the debounce")
        return coordinator
    }

    private static func row(_ db: AppDatabase, _ take: String) throws -> String? {
        try db.read { try Variant.fetchOne($0, key: take)?.workingText }
    }

    private static func isOwned(_ db: AppDatabase, book: String) throws -> Bool {
        try db.read { try Queries.reading($0, id: book)?.owned ?? false }
    }

    /// The book's live members after the act, and the first block's text of each.
    private static func memberTexts(_ db: AppDatabase, book: String) throws -> [String: String] {
        try db.read { db in
            let ids = try String.fetchAll(db, sql: """
                SELECT post_id FROM reading_post
                WHERE reading_id = ? AND deleted_at IS NULL AND status = 'member'
                """, arguments: [book])
            var texts: [String: String] = [:]
            for id in ids {
                texts[id] = try Queries.renderPost(db, containerID: id).first?.text ?? ""
            }
            return texts
        }
    }

    /// **A SHARED MEMBER — RED ON OLD.** Owning forks a note another book also
    /// holds, from its rows: the owned copy was made without her last words
    /// (they landed afterwards on the original, which lives on in the other
    /// book). Races the debounce on the old door: a loaded host that lets her
    /// write land before the fork can fake a green.
    @Test func owningABookForksASharedMemberWithHerTypingInIt() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let other = try session.operations.createReading(name: "Another book", kind: .book)
            let note = try Self.member(session, in: [book.id, other.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }

            let landed = await BookStateDoors(session: session).perform(.ownBook, readingID: book.id)
            await coordinator.flushNow()

            #expect(landed, "the Own landed")
            #expect(try Self.isOwned(db, book: book.id), "the book is owned")
            let members = try Self.memberTexts(db, book: book.id)
            #expect(members.count == 1 && members[note.postID] == nil,
                    "fixture: the book holds its own copy of the shared note")
            #expect(members.values.first == Self.typed,
                    "RED ON OLD: the owned copy was made without her last words")
            #expect(try Self.row(db, note.take) == Self.typed, "the original holds her words")
            #expect(!coordinator.isDirty)
        }
    }

    /// **A MEMBER WRITE THAT CANNOT LAND REFUSES THE OWN — RED ON OLD.** The
    /// door consults, as the Seal does: a take locked under her typing (a lock
    /// that arrived from elsewhere) keeps her write refused, so the copy would
    /// be made without words that are on her screen; the Own refuses in the
    /// standing sentence instead (PROVISIONAL P-982-2), and nothing is forked.
    @Test func aMemberWriteThatCannotLandRefusesTheOwn() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let other = try session.operations.createReading(name: "Another book", kind: .book)
            let note = try Self.member(session, in: [book.id, other.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }
            try session.operations.lockVariant(note.take)

            let landed = await BookStateDoors(session: session).perform(.ownBook, readingID: book.id)

            #expect(!landed, "RED ON OLD: the book was owned over a member write that cannot land")
            #expect(try !Self.isOwned(db, book: book.id), "RED ON OLD: the book is owned")
            #expect(session.status.current?.kind == .refusal, "RED ON OLD: the line spoke a receipt")
            #expect(session.status.current?.text == OpsRefusalCopy.unsavedChanges,
                    "RED ON OLD: no refusal — the Own's receipt spoke instead")
            #expect(try Self.memberTexts(db, book: book.id).keys.contains(note.postID),
                    "nothing was forked: the book still holds the original")
            #expect(coordinator.isDirty, "her words are still held, never dropped")
        }
    }
}
