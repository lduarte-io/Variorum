//
//  CopyInFlushFirstTests.swift
//  VariorumTests
//
//  The two Copy In doors land the source note's typing BEFORE they copy it
//  (VX-1203). `copyPostIntoReading` — behind the membership choice sheet's
//  Copy In (an owned book meeting a note another book holds) and the Arrivals
//  review's Copy In — makes a full copy of the note from its ROWS, so words
//  still in the note's autosave debounce were missing from the book's copy;
//  they landed afterwards on the original. Each door runs through the copy
//  family's one entry, `AppSession.runCopying(from:)`.
//
//  ORACLE: her typing is recorded in the note's ONE coordinator, as any
//  surface's keystroke leaves it (`record(…, basedOn:)`), still inside the real
//  500 ms debounce, while the door's choice is already on screen; the door's
//  act runs. Afterwards the coordinator's own flush lands whatever can still
//  land, so the store is final when read. Each pin RACES the debounce on the
//  old door: a loaded host that lets her write land before the copy can fake
//  a green.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("The Copy In doors land her typing in the note first", .serialized)
struct CopyInFlushFirstTests {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1203))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// A note with one block, filed in `book`.
    private static func member(
        _ session: AppSession, in book: String
    ) throws -> (postID: String, take: String) {
        let ops = session.operations
        let post = try ops.createPost(title: "a shared note")
        let made = try ops.newBlock(in: post.id, text: Self.base, registeringUndo: false)
        _ = try ops.addPostToReading(post.id, to: book)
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

    /// **THE MEMBERSHIP CHOICE — RED ON OLD.** An owned book's add met a note
    /// another book holds, so the choice sheet is up; she types in the note
    /// (open elsewhere) and answers Copy In. The copy was made from the rows
    /// without her last words.
    @Test func theChoiceSheetsCopyInCarriesHerTyping() async throws {
        try await Self.withWorld { session, db in
            let ops = session.operations
            let mine = try ops.createReading(name: "Mine", kind: .book)
            try ops.setReadingOwned(mine.id, owned: true)
            let other = try ops.createReading(name: "Other", kind: .book)
            let note = try Self.member(session, in: other.id)
            let doors = MembershipDoors(session: session)
            #expect(try await doors.addOrOffer(note.postID, to: mine.id) == false,
                    "fixture: the owned book's add opened the choice")
            let choice = try #require(doors.pending, "fixture: the choice sheet is up")
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }

            let receipt = await doors.copyIn(choice)
            await coordinator.flushNow()

            #expect(receipt == MembershipChoiceCopy.copied(book: "Mine"),
                    "the Copy In landed (\(session.status.current?.text ?? "nil"))")
            let members = try Self.memberTexts(db, book: mine.id)
            #expect(members.count == 1 && members[note.postID] == nil,
                    "fixture: the book holds its own copy of the note")
            #expect(members.values.first == Self.typed,
                    "RED ON OLD: the copy was made without her last words (\(members.values.first ?? "nil"))")
            #expect(try Self.row(db, note.take) == Self.typed, "the original holds her words")
            #expect(!coordinator.isDirty)
        }
    }

    /// **THE ARRIVALS REVIEW — RED ON OLD.** An owned living book belled a
    /// note another book holds; she types in the note (open elsewhere) and
    /// answers the arrival with Copy In. The copy was made from the rows
    /// without her last words.
    @Test func theArrivalsCopyInCarriesHerTyping() async throws {
        try await Self.withWorld { session, db in
            let ops = session.operations
            let tag = try ops.createTag(name: "t")
            let mine = try ops.createReading(
                name: "Mine", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id)))
            try ops.setReadingOwned(mine.id, owned: true)
            let other = try ops.createReading(name: "Other", kind: .book)
            let note = try Self.member(session, in: other.id)
            _ = try ops.applyTag(tag.id, toPost: note.postID)
            let model = BookArrivalsModel(session: session, readingID: mine.id)
            model.adopt(try await db.read { try Queries.bookArrivals($0, readingID: mine.id, limit: 30) })
            let arrival = try #require(model.door.rows.first { $0.postID == note.postID },
                                       "fixture: the owned book belled the note")
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }

            await model.copyIn(arrival, book: mine)
            await coordinator.flushNow()

            #expect(session.status.current?.kind != .refusal,
                    "the Copy In landed (\(session.status.current?.text ?? "nil"))")
            let members = try Self.memberTexts(db, book: mine.id)
            #expect(members.count == 1 && members[note.postID] == nil,
                    "fixture: the book holds its own copy of the note")
            #expect(members.values.first == Self.typed,
                    "RED ON OLD: the copy was made without her last words (\(members.values.first ?? "nil"))")
            #expect(try Self.row(db, note.take) == Self.typed, "the original holds her words")
            #expect(!coordinator.isDirty)
        }
    }
}
