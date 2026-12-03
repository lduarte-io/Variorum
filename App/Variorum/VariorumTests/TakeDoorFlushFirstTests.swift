//
//  TakeDoorFlushFirstTests.swift
//  VariorumTests
//
//  The take card's Lock, Archive and Delete doors land her typing in that
//  take BEFORE they act (`notes/plans/fixes/vx-982-editor-take-panel-fixes.md`,
//  batch 1, piece 3). Each act freezes or removes the very take she is typing
//  in, and the guarded autosave REFUSES a locked, archived or deleted take
//  (`Operations.editableVariant`). So a door that acts first leaves her
//  pending words with nowhere to land: the coordinator keeps them pending
//  (its keep-pending posture), they never reach the store, and a quit or a
//  remount drops them —
//  - Lock: the insurance savepoint holds the row as it stood, without them;
//  - Archive: the archived take holds the row as it stood;
//  - Delete: the tombstoned take holds the row as it stood, so Put back
//    returns it without them.
//  With the flush first, the store holds her words wherever the act keeps
//  text: the row and Lock's savepoint, the archived take, the deleted take
//  that Put back returns.
//
//  The boards' Seal is the same class one door over (batch 2, piece 0): the
//  seal's quiet savepoints are taken from the ROWS (`lockPost`), and the
//  sealed note then refuses her autosave (`ensurePlacementUnlocked`). Unseal
//  is never gated: it is the road that lets a refused write land.
//
//  ORACLE: each probe types through the board model's real edit road
//  (`paneEdited` → the post's one coordinator, `basedOn` the pane's text) and
//  presses the door with her words still in the real 500 ms debounce; a
//  door's runner turn finishes well inside it. After the door,
//  `flushPendingText()` lands whatever CAN still land — on the old door, a
//  refused write that stays pending — so the store is final when read.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("The take card's Lock, Archive and Delete land her typing first", .serialized)
struct TakeDoorFlushFirstTests {
    private static let chosenText = "The take the note shows."
    private static let spareText = "A spare take."
    private static let typed = "A spare take, and the words she typed into it."

    /// A note with one fanned block: the chosen take and a spare one she
    /// types in (the spare, because Delete refuses the take the note shows).
    private static func withWorld(
        _ body: @MainActor (AppSession, AppDatabase, _ postID: String, _ blockID: String, _ spare: String)
            async throws -> Void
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 9821))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let post = try session.operations.createPost(title: "the note with a spare take")
            let made = try session.operations.newBlock(
                in: post.id, text: Self.chosenText, registeringUndo: false)
            let spare = try session.operations.newBlankVariant(made.block.id)
            try session.operations.autosave(spare.id, text: Self.spareText, charDelta: 13)
            try await body(session, db, post.id, made.block.id, spare.id)
        }
    }

    private static func board(_ session: AppSession, _ postID: String) async throws -> TakesViewModel {
        let suite = "TakeDoorFlushFirstTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let model = TakesViewModel(session: session, postID: postID, defaults: defaults)
        model.adopt(try await session.database.read { try Queries.takesProjection($0, post: postID) })
        return model
    }

    /// Her typing in the spare take's live pane, still in the debounce.
    private static func typeIntoTheSpare(
        _ model: TakesViewModel, blockID: String, spare: String,
        columnID: String = TakesViewModel.takesFanColumnID
    ) {
        model.focus(TakesViewModel.PaneKey(columnID: columnID, blockID: blockID, variantID: spare))
        model.paneEdited(variantID: spare, newText: Self.typed)
        #expect(model.autosave.isDirty, "fixture: her typing sits in the debounce")
    }

    /// The take's row, tombstoned or not.
    private static func row(_ db: AppDatabase, _ take: String) throws -> Variant? {
        try db.read { try Variant.fetchOne($0, key: take) }
    }

    private static func isSealed(_ db: AppDatabase, _ postID: String) throws -> Bool {
        try db.read { try Container.fetchOne($0, key: postID)?.locked == true }
    }

    private static func lastQuietSavepoint(_ db: AppDatabase, _ take: String) throws -> String? {
        try db.read { db in
            try CommitPoint
                .filter(Column("variant_id") == take && Column("kind") == CommitKind.auto.rawValue)
                .order(Column("created_at").desc, Column("id").desc)
                .fetchOne(db)?.text
        }
    }

    /// **LOCK — RED ON OLD.** The lock's insurance savepoint read the row
    /// before her words landed, then the locked take refused her autosave:
    /// her words were on screen and nowhere in the store.
    @Test func lockingTheTakeSheIsTypingInKeepsHerWordsOnTheRowAndInTheSavepoint() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare)

            await model.setTakeLocked(spare, locked: true)
            _ = await model.flushPendingText()

            let take = try #require(try Self.row(db, spare))
            #expect(take.locked, "the lock landed")
            #expect(take.workingText == Self.typed,
                    "RED ON OLD: the locked take holds the words from before she typed")
            #expect(try Self.lastQuietSavepoint(db, spare) == Self.typed,
                    "RED ON OLD: the lock's savepoint holds the words from before she typed")
            #expect(!model.autosave.isDirty, "nothing of hers is left pending")
            #expect(model.status?.isRefusal != true)
        }
    }

    /// **ARCHIVE — RED ON OLD.** The archived take refused her autosave.
    @Test func archivingTheTakeSheIsTypingInKeepsHerWordsOnTheArchivedTake() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare)

            await model.archiveTake(spare)
            _ = await model.flushPendingText()

            let take = try #require(try Self.row(db, spare))
            #expect(take.status == .archived, "the archive landed")
            #expect(take.workingText == Self.typed,
                    "RED ON OLD: the archived take holds the words from before she typed")
            #expect(!model.autosave.isDirty, "nothing of hers is left pending")
            #expect(model.status?.isRefusal != true)
        }
    }

    /// **DELETE — RED ON OLD.** The tombstoned take refused her autosave, so
    /// Put back returned the take without her words.
    @Test func deletingTheTakeSheIsTypingInKeepsHerWordsForPutBack() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare)

            await model.deleteTake(spare)
            _ = await model.flushPendingText()

            let take = try #require(try Self.row(db, spare))
            #expect(take.deletedAt != nil, "the delete landed")
            #expect(take.workingText == Self.typed,
                    "RED ON OLD: the deleted take holds the words from before she typed")
            #expect(!model.autosave.isDirty, "nothing of hers is left pending")
            #expect(model.status?.isRefusal != true)

            _ = try session.operations.restoreVariant(spare)
            #expect(try Self.row(db, spare)?.workingText == Self.typed,
                    "RED ON OLD: Put back returns the take without her words")
        }
    }

    /// **⌘⇧A FROM WRITE'S TAKE PANEL — RED ON OLD.** The panel is its own
    /// board model on the post's one coordinator; the archive key routes
    /// through the same door, so it lands her typing first too.
    @Test func thePanelsArchiveKeyKeepsHerWordsOnTheArchivedTake() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            model.writePanelBlockID = blockID
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare, columnID: "write-panel")
            #expect(model.focusedPane?.variantID == spare, "fixture: the panel's pane is live")

            await model.archiveFocusedTake()
            _ = await model.flushPendingText()

            let take = try #require(try Self.row(db, spare))
            #expect(take.status == .archived, "the archive landed")
            #expect(take.workingText == Self.typed,
                    "RED ON OLD: the archived take holds the words from before she typed")
            #expect(!model.autosave.isDirty, "nothing of hers is left pending")
            #expect(model.status?.isRefusal != true)
        }
    }

    /// **SEAL ON THE BOARD — RED ON OLD.** The Takes bar's Seal, and the routed
    /// Seal on the Takes and Lenses boards, run this one model door. The seal's
    /// quiet savepoint read the take's row before her words landed, then the
    /// sealed note refused her autosave: her words were on screen and nowhere
    /// in the store.
    @Test func sealingTheNoteSheIsTypingInKeepsHerWordsOnTheRowAndInTheSealsSavepoint() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare)

            await model.toggleSeal()
            _ = await model.flushPendingText()

            #expect(try Self.isSealed(db, postID), "the seal landed")
            #expect(try Self.row(db, spare)?.workingText == Self.typed,
                    "RED ON OLD: the sealed take holds the words from before she typed")
            #expect(try Self.lastQuietSavepoint(db, spare) == Self.typed,
                    "RED ON OLD: the seal's savepoint holds the words from before she typed")
            #expect(!model.autosave.isDirty, "nothing of hers is left pending")
            #expect(model.status?.isRefusal != true)
        }
    }

    /// **UNSEAL IS NEVER GATED — a guard, green on both sides.** A seal that
    /// lands from elsewhere while she types leaves her write refused and
    /// pending; Unseal is the road that lets it land, so it acts with that
    /// write still pending, and her words then land on the reopened note.
    @Test func unsealingWithARefusedWritePendingActsAndHerWordsThenLand() async throws {
        try await Self.withWorld { session, db, postID, blockID, spare in
            let model = try await Self.board(session, postID)
            Self.typeIntoTheSpare(model, blockID: blockID, spare: spare)
            try session.operations.lockPost(postID)
            #expect(await model.flushPendingText() == false,
                    "fixture: the note sealed elsewhere refuses her write")
            model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
            #expect(model.projection.sealed, "fixture: the board knows the note is sealed")

            await model.toggleSeal()

            #expect(try !Self.isSealed(db, postID), "the unseal acted with her write still pending")
            #expect(await model.flushPendingText(), "her words land on the reopened note")
            #expect(try Self.row(db, spare)?.workingText == Self.typed)
            #expect(!model.autosave.isDirty)
        }
    }
}
