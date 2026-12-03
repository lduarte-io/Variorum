//
//  BookSealFlushFirstTests.swift
//  VariorumTests
//
//  The book's Seal lands her typing in its member notes BEFORE it seals them
//  (A-982-6; the record `notes/plans/fixes/vx-982-editor-take-panel-fixes.md`,
//  batch 2's leg 2b). `sealReading` forks every shared member from its ROWS,
//  then seals every member — insuring dirty buffers from the rows — and a
//  sealed note refuses every later write. So a member's words still in its
//  coordinator's debounce reach neither its row nor the seal's savepoint, and a
//  shared member's sealed fork is copied without them.
//
//  ORACLE: her typing is recorded in the member note's ONE coordinator, as any
//  surface's keystroke leaves it (`record(…, basedOn:)`), still inside the real
//  500 ms debounce; the confirm's act (`BookStateDoors.perform(.sealBook)`)
//  runs. Afterwards the coordinator's own flush lands whatever CAN still land —
//  on the old door, a write the sealed note refuses — so the store is final
//  when read.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("The book's Seal lands her typing in its members first", .serialized)
struct BookSealFlushFirstTests {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1174))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// A note with one block, filed in `books`.
    private static func member(
        _ session: AppSession, in books: [String]
    ) throws -> (postID: String, take: String) {
        let ops = session.operations
        let post = try ops.createPost(title: "a member note")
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

    private static func lastQuietSavepoint(_ db: AppDatabase, _ take: String) throws -> String? {
        try db.read { db in
            try CommitPoint
                .filter(Column("variant_id") == take && Column("kind") == CommitKind.auto.rawValue)
                .order(Column("created_at").desc, Column("id").desc)
                .fetchOne(db)?.text
        }
    }

    private static func isSealed(_ db: AppDatabase, book: String) throws -> Bool {
        try db.read { try Queries.reading($0, id: book)?.sealedAt != nil }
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

    /// **A NOTE ONLY THIS BOOK HOLDS — RED ON OLD.** The seal insured the
    /// note's row before her words landed, then the sealed note refused her
    /// write: her words were on screen and nowhere in the store.
    @Test func sealingABookKeepsHerTypingOnItsSoleMembersRowAndInTheSealsSavepoint() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let note = try Self.member(session, in: [book.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }

            await BookStateDoors(session: session).perform(.sealBook, readingID: book.id)
            await coordinator.flushNow()

            #expect(try Self.isSealed(db, book: book.id), "the book's seal landed")
            #expect(try Self.row(db, note.take) == Self.typed,
                    "RED ON OLD: the sealed member holds the words from before she typed")
            #expect(try Self.lastQuietSavepoint(db, note.take) == Self.typed,
                    "RED ON OLD: the seal's savepoint holds the words from before she typed")
            #expect(!coordinator.isDirty, "RED ON OLD: her write stays refused and pending")
        }
    }

    /// **A SHARED MEMBER — RED ON OLD.** The book forks a note another book also
    /// holds, from its rows: the sealed edition was copied without her last
    /// words (they landed afterwards on the original, which lives on).
    @Test func sealingABookForksASharedMemberWithHerTypingInIt() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let other = try session.operations.createReading(name: "Another book", kind: .book)
            let note = try Self.member(session, in: [book.id, other.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }

            await BookStateDoors(session: session).perform(.sealBook, readingID: book.id)
            await coordinator.flushNow()

            #expect(try Self.isSealed(db, book: book.id), "the book's seal landed")
            let members = try Self.memberTexts(db, book: book.id)
            #expect(members.count == 1 && members[note.postID] == nil,
                    "fixture: the book holds its own fork of the shared note")
            #expect(members.values.first == Self.typed,
                    "RED ON OLD: the sealed fork was copied without her last words")
            #expect(try Self.row(db, note.take) == Self.typed, "the original holds her words")
            #expect(!coordinator.isDirty)
        }
    }

    /// **A MEMBER WRITE THAT CANNOT LAND REFUSES THE SEAL — RED ON OLD.** The
    /// door consults: a take locked under her typing (a lock that arrived
    /// from elsewhere) keeps her write refused, so sealing would freeze the
    /// note with her words stranded; the Seal refuses in the standing
    /// sentence instead (PROVISIONAL P-982-2), and nothing is sealed.
    @Test func aMemberWriteThatCannotLandRefusesTheSeal() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let note = try Self.member(session, in: [book.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            defer { session.releaseAutosave(forPost: note.postID) }
            try session.operations.lockVariant(note.take)

            let landed = await BookStateDoors(session: session).perform(.sealBook, readingID: book.id)

            #expect(!landed, "RED ON OLD: the book sealed over a member write that cannot land")
            #expect(try !Self.isSealed(db, book: book.id), "RED ON OLD: the book is sealed")
            #expect(session.status.current?.kind == .refusal, "RED ON OLD: the line spoke a receipt")
            #expect(session.status.current?.text == OpsRefusalCopy.unsavedChanges,
                    "RED ON OLD: no refusal — the seal's receipt spoke instead")
            #expect(coordinator.isDirty, "her words are still held, never dropped")
        }
    }

    /// **THE SAME REFUSAL WHEN NO SURFACE HOLDS THE NOTE ANY MORE.** A refused
    /// write keeps its bytes after the note's last holder lets go: on the Mac
    /// the release keeps a dirty entry (`AppSession.releaseAutosave`), and
    /// `heldPostIDs` — the session's only named listing — no longer names it.
    /// The door's candidates are the BOOK's members, so it still reaches the
    /// coordinator and refuses. ORACLE: a candidate set drawn from the notes
    /// some surface holds would miss it and seal the note over her stranded
    /// words — this pin is why the member read stays the book's own.
    @Test func aRefusedMemberWriteNoSurfaceHoldsStillRefusesTheSeal() async throws {
        try await Self.withWorld { session, db in
            let book = try session.operations.createReading(name: "Edition", kind: .book)
            let note = try Self.member(session, in: [book.id])
            let coordinator = Self.typeInto(session, postID: note.postID, take: note.take)
            try session.operations.lockVariant(note.take)
            await coordinator.flushNow()
            #expect(coordinator.isDirty, "fixture: the locked take refused her write; the bytes are kept")
            session.releaseAutosave(forPost: note.postID)
            #expect(!session.heldPostIDs.contains(note.postID),
                    "fixture: no surface holds the note any more")
            #expect(session.autosaveHolderCount(forPost: note.postID) == 0)

            let landed = await BookStateDoors(session: session).perform(.sealBook, readingID: book.id)

            #expect(!landed, "the book sealed over a member write that cannot land")
            #expect(try !Self.isSealed(db, book: book.id), "the book is sealed")
            #expect(session.status.current?.text == OpsRefusalCopy.unsavedChanges,
                    "no refusal — the seal went ahead")
            #expect(coordinator.isDirty, "her words are still held, never dropped")
        }
    }
}
