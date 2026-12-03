//
//  PaneSnapshotIfKnownTests.swift
//  VariorumTests
//
//  The Takes and Canvas boards hand the guarded autosave what the board
//  KNOWS the pane shows for a take, and NONE when it knows nothing — never a
//  fabricated empty snapshot (`PaneTextAuthority.shownTextIfKnown`; THE SWEEP
//  FIX in `notes/plans/fixes/vx-849-typed-over-rescue.md` made the Compare
//  board's adoption, and these are its two siblings).
//
//  The mechanism the pins stage: a board's projection that does not carry a
//  take (a take minted after the board's last delivery) answers no stored
//  text for it. A snapshot built as `stored ?? ""` claims the take was empty;
//  the guarded autosave (`Operations.autosave(…, expectedText:)`) then finds
//  the row holding words, reads that as "the row changed under her", and
//  RESCUES: her words keep the row and the take's own stored words become a
//  `'conflict'` take nobody displaced. Nil is the coordinator's "no snapshot"
//  — the unguarded write — so nothing is rescued that was never overwritten.
//
//  ORACLE: no production door reaches a pane on a take its board has not
//  projected (a pane renders from the projection). Each pin calls the board's
//  `paneEdited` directly on such a take — the state Compare's leaving pins
//  reach after `setPeer` restarts that board's observation — and reads the
//  block's takes after her write lands. A KNOWN snapshot still rescues exactly
//  as before (`OutsideWriteRescueCompositionTests`, `PaneTextAuthorityTests`).
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A board's snapshot is what the board knows of the take", .serialized)
struct PaneSnapshotIfKnownTests {
    private static let base = "The paragraph as it stands."
    private static let hers = "The paragraph as it stands, and what she typed into the new take."

    /// One note, one block; the board adopts its projection, THEN a take is
    /// branched from the chosen one (its text the block's text), so the
    /// board's projection does not carry it.
    private static func withWorld(
        _ body: @MainActor (AppSession, AppDatabase, _ postID: String, _ blockID: String,
                            _ chosen: String) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 972))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let post = try session.operations.createPost(title: "the note with a take the board has not seen")
            let made = try session.operations.newBlock(in: post.id, text: Self.base, registeringUndo: false)
            try await body(session, db, post.id, made.block.id, made.variant.id)
        }
    }

    /// The block's live takes, fan-ordered, as (id, text, label).
    private static func takes(
        _ db: AppDatabase, block: String
    ) throws -> [(id: String, text: String, label: String?)] {
        try db.read { db in
            try Row.fetchAll(
                db,
                sql: """
                SELECT id, working_text, label FROM variant
                WHERE block_id = ? AND deleted_at IS NULL ORDER BY fan_position, id
                """,
                arguments: [block]
            ).map { ($0["id"], $0["working_text"], $0["label"]) }
        }
    }

    /// **TAKES — RED ON OLD.** The board built the snapshot as `stored ?? ""`:
    /// on a take its projection does not carry, the guarded autosave read the
    /// branch's own words as displaced and minted a `'conflict'` take of them.
    @Test func aKeystrokeOnATakeTheTakesBoardHasNotSeenMintsNoCard() async throws {
        try await Self.withWorld { session, db, postID, blockID, chosen in
            let suite = "PaneSnapshotIfKnownTests-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defaults.removePersistentDomain(forName: suite)
            let model = TakesViewModel(session: session, postID: postID, defaults: defaults)
            model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
            let branched = try session.operations.branchVariant(blockID, from: chosen)
            #expect(model.projection.fans.values.allSatisfy { !$0.contains { $0.id == branched.id } },
                    "fixture: the board's projection does not carry the new take")

            model.paneEdited(variantID: branched.id, newText: Self.hers)
            #expect(await model.flushPendingText(), "fixture: her typing landed")

            let after = try Self.takes(db, block: blockID)
            #expect(after.first { $0.id == branched.id }?.text == Self.hers, "her words are on the take")
            #expect(after.map(\.id) == [chosen, branched.id],
                    "RED ON OLD: a third take was minted for words nobody displaced")
            #expect(!after.contains { $0.label == "conflict" },
                    "RED ON OLD: the branch's own words came back as a 'conflict' take")
        }
    }

    /// **CANVAS — RED ON OLD.** The same fabricated snapshot on the canvas's
    /// card edit road.
    @Test func aKeystrokeOnATakeTheCanvasHasNotSeenMintsNoCard() async throws {
        try await Self.withWorld { session, db, postID, blockID, chosen in
            let model = CanvasViewModel(session: session, containerID: postID)
            model.adopt(try await db.read { try Queries.canvasProjection($0, container: postID) })
            let branched = try session.operations.branchVariant(blockID, from: chosen)
            #expect(model.projection.fans.values.allSatisfy { !$0.contains { $0.id == branched.id } },
                    "fixture: the canvas's projection does not carry the new take")

            model.paneEdited(blockID: blockID, variantID: branched.id, newText: Self.hers)
            let coordinator = session.autosave(forPost: postID)
            await coordinator.flushNow()
            #expect(!coordinator.isDirty, "fixture: her typing landed")
            session.releaseAutosave(forPost: postID)

            let after = try Self.takes(db, block: blockID)
            #expect(after.first { $0.id == branched.id }?.text == Self.hers, "her words are on the take")
            #expect(after.map(\.id) == [chosen, branched.id],
                    "RED ON OLD: a third take was minted for words nobody displaced")
            #expect(!after.contains { $0.label == "conflict" },
                    "RED ON OLD: the branch's own words came back as a 'conflict' take")
        }
    }
}
