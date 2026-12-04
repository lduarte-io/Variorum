//
//  BookDeleteWithNotesFlushFirstTests.swift
//  VariorumTests
//
//  An owned book's "delete with its notes" lands her typing in its member
//  notes BEFORE it deletes them — Note delete's posture (`NoteDeletion`):
//  land, not consulted (the record `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`,
//  VX-1197). `deleteReadingWithNotes` tombstones every member note on the
//  book's stamp; a member's words still in its coordinator's debounce then
//  meet a dead take, the guarded autosave refuses them and keeps them pending,
//  and Put back (`restoreReading`) returns the note without them — a delete is
//  reversible only for what landed.
//
//  ORACLE: her typing is recorded in the member note's ONE coordinator, as any
//  surface's keystroke leaves it (`record(…, basedOn:)`), still inside the real
//  500 ms debounce; the confirm's second choice
//  (`BookStateDoors.perform(.deleteBook, alternate: true)`) runs; the
//  coordinator's own flush then lands whatever CAN still land; Put back
//  returns the book and its notes; the member's row is read before anything
//  flushes again.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("An owned book's delete-with-notes lands her typing in its members first", .serialized)
struct BookDeleteWithNotesFlushFirstTests {
    private static let base = "A member note's paragraph."
    private static let typed = "A member note's paragraph, and the words she typed into it."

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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1197))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// An owned book holding one note of its own.
    private static func ownedBookWithMember(
        _ session: AppSession
    ) throws -> (book: String, postID: String, take: String) {
        let ops = session.operations
        let book = try ops.createReading(name: "Edition", kind: .book)
        let post = try ops.createPost(title: "a member note")
        let made = try ops.newBlock(in: post.id, text: Self.base, registeringUndo: false)
        _ = try ops.addPostToReading(post.id, to: book.id)
        _ = try ops.setReadingOwned(book.id, owned: true)
        return (book.id, post.id, made.variant.id)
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

    private static func isDeleted(_ db: AppDatabase, post: String) throws -> Bool {
        try db.read { try Container.fetchOne($0, key: post)?.deletedAt != nil }
    }

    /// **RED ON OLD.** The delete tombstoned the member while her words still
    /// waited in the debounce; her write then met a dead take and stayed
    /// pending, and Put back returned the note without her last words.
    /// RACES the debounce on the old door: a loaded host that lets the
    /// debounce land her words before the delete can fake a green.
    @Test func deletingAnOwnedBookWithItsNotesLandsHerTypingSoPutBackReturnsIt() async throws {
        try await Self.withWorld { session, db in
            let world = try Self.ownedBookWithMember(session)
            let coordinator = Self.typeInto(session, postID: world.postID, take: world.take)
            defer { session.releaseAutosave(forPost: world.postID) }

            let landed = await BookStateDoors(session: session)
                .perform(.deleteBook, readingID: world.book, alternate: true)
            await coordinator.flushNow()

            #expect(landed, "the delete landed")
            #expect(try Self.isDeleted(db, post: world.postID), "fixture: the member note went with the book")
            #expect(!coordinator.isDirty, "RED ON OLD: her write met a dead take and stays pending")

            try session.operations.restoreReading(world.book)
            #expect(try !Self.isDeleted(db, post: world.postID), "fixture: Put back returned the note")
            #expect(try Self.row(db, world.take) == Self.typed,
                    "RED ON OLD: Put back returned the note without her last words")
        }
    }

    /// **GUARD — green on both sides by design: the delete does not consult.**
    /// A member write that can never land (its take locked under her typing,
    /// a lock from elsewhere) does not stop the delete — Note delete's
    /// posture: the flush lands what it can, the delete goes ahead, and the
    /// bytes stay held (a Put back and an unlock land them later).
    @Test func aMemberWriteThatCannotLandDoesNotStopTheDelete() async throws {
        try await Self.withWorld { session, db in
            let world = try Self.ownedBookWithMember(session)
            let coordinator = Self.typeInto(session, postID: world.postID, take: world.take)
            defer { session.releaseAutosave(forPost: world.postID) }
            try session.operations.lockVariant(world.take)

            let landed = await BookStateDoors(session: session)
                .perform(.deleteBook, readingID: world.book, alternate: true)

            #expect(landed, "the delete went ahead")
            #expect(try Self.isDeleted(db, post: world.postID), "the member note went with the book")
            #expect(session.status.current?.kind != .refusal,
                    "no refusal spoke (\(session.status.current?.text ?? ""))")
            #expect(coordinator.isDirty, "her words are still held, never dropped")
        }
    }
}
