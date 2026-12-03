//
//  OutsideWriteConfirmationRaceTests.swift
//  VariorumTests
//
//  The outside-write ring-end's confirmation (`OutsideWriteConfirmation`)
//  raced by her own landing write — the corner the VX-849 run recorded as R1
//  (`notes/plans/fixes/vx-849-typed-over-rescue.md`, batch 3's sweep) and
//  `notes/plans/fixes/vx-982-editor-take-panel-fixes.md` pins first.
//
//  The seam: a delivery that carries stored words for the live pane's take
//  which the pane does not hold, with nothing of hers unlanded, raises a
//  suspicion; the confirmation reads the take's row FRESH off the main thread
//  and, back on the main actor, ends the ring only if the row still differs
//  from what the pane holds and nothing of hers is unlanded. The corner: her
//  keystroke after the suspicion, and her write starting AND landing while the
//  confirmation's read is out. The read's photograph predates her write; when
//  it comes back her write has landed (nothing unlanded), so the photograph —
//  the outside words her own write has since rescued into a `'conflict'` take
//  — ends her ring though the row holds exactly what her pane holds. No words
//  are lost either way (the rescue keeps both; the pane adopts her own landed
//  words): the corner is the ring's alone.
//
//  ORACLE (deterministic, no sleep decides an order): the confirmation's read
//  is HELD inside SQLite — a profile hook on every reader connection of an
//  on-disk pool store, firing as the read's statement finishes, so the
//  photograph is taken and the read has not returned. Her write then starts
//  and lands through the post's coordinator (the writer commits past an open
//  reader — WAL), and the read is released.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A ring-end confirmation whose read predates her landed write", .serialized)
struct OutsideWriteConfirmationRaceTests {
    private static let base = "The paragraph her ring is in."
    private static let aiWords = "An AI's rewrite of the take, landed while she paused."
    private static let hers = "The paragraph her ring is in. She types on."

    /// A world over an ON-DISK pool store (readers apart from the writer), one
    /// note with one block, the read hold installed before anything reads.
    private static func withPoolWorld(
        _ body: @MainActor (AppSession, AppDatabase, ConfirmationReadHold, String, String, String)
            async throws -> Void
    ) async throws {
        let (db, directory) = try AutosaveCoordinatorTests.poolStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let reads = ConfirmationReadHold()
        try reads.install(on: db)
        defer { reads.releaseAll() }
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 968))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let post = try session.operations.createPost(title: "the note an AI and her typing share")
            let made = try session.operations.newBlock(
                in: post.id, text: Self.base, registeringUndo: false)
            try await body(session, db, reads, post.id, made.block.id, made.variant.id)
        }
    }

    /// The row and the block's other takes, read with SQL the hold never
    /// matches.
    private static func stored(_ db: AppDatabase, _ take: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [take]) }
    }

    private static func cards(_ db: AppDatabase, block: String, besides take: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(
                db,
                sql: """
                SELECT working_text FROM variant
                WHERE block_id = ? AND id != ? AND deleted_at IS NULL ORDER BY fan_position
                """,
                arguments: [block, take])
        }
    }

    /// The predicate holds for the whole window (the confirmation resumes one
    /// main-actor hop after its read returns).
    private static func stays(
        for seconds: TimeInterval = 0.4, _ predicate: @MainActor () -> Bool
    ) async -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if !predicate() { return false }
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
        return predicate()
    }

    /// **RED ON OLD — THE CORNER (TAKES).** An AI's `edit_take` lands while she
    /// paused; the board adopts its delivery (the suspicion raised, the
    /// confirmation spawned); she types; the confirmation's read takes its
    /// photograph of the AI's words and is held; her write starts and lands —
    /// her words keep the row, the AI's become the `'conflict'` take; the read
    /// is released. The confirmation then finds nothing of hers unlanded and a
    /// photograph that differs from what her pane holds, and ends her ring —
    /// though the row holds exactly her pane's words. Read at its own resume,
    /// the row would have dispelled the suspicion, as it does whenever the read
    /// runs after her landing or resumes before it. Now her keystroke after the
    /// suspicion declines the confirmation (A-982-5).
    @Test func aConfirmationWhoseReadPredatesHerLandedWriteLeavesTheRing() async throws {
        try await Self.withPoolWorld { session, db, reads, postID, block, take in
            let suite = "OutsideWriteConfirmationRaceTests-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defaults.removePersistentDomain(forName: suite)
            let model = TakesViewModel(session: session, postID: postID, defaults: defaults)
            model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
            model.focus(TakesViewModel.PaneKey(
                columnID: TakesViewModel.takesMainColumnID, blockID: block, variantID: take))
            #expect(model.focusedPane?.variantID == take, "fixture: her ring is in the take")

            _ = try session.operations.editTakeUnderInsurance(
                take, text: Self.aiWords, expectedText: Self.base, client: "claude-code",
                undoLabel: "claude-code's edit")
            let delivery = try await db.read { try Queries.takesProjection($0, post: postID) }
            reads.arm(take)
            // One main-actor turn: the delivery adopted (suspicion raised, the
            // confirmation's Task spawned, not yet run) and her keystroke.
            model.adopt(delivery)
            model.paneEdited(variantID: take, newText: Self.hers)

            try await reads.waitUntilHolding()
            #expect(reads.caughtSQL?.hasPrefix("SELECT * FROM \"variant\" WHERE \"id\" = ?") == true,
                    "fixture: the held read is the confirmation's by-key read (\(reads.caughtSQL ?? "none"))")
            #expect(model.focusedPane?.variantID == take, "fixture: the ring stands while the read is out")

            // Her write starts and lands while the read is out.
            let coordinator = model.autosave
            await coordinator.flushNow()
            #expect(!coordinator.isUnlanded(take), "fixture: her words have landed")
            #expect(try Self.stored(db, take) == Self.hers, "fixture: her words keep the row (the rescue)")
            #expect(try Self.cards(db, block: block, besides: take) == [Self.aiWords],
                    "fixture: the AI's words are the card")

            reads.releaseAll()
            #expect(await Self.stays { model.focusedPane?.variantID == take },
                    "RED ON OLD: a photograph older than her landed write ended her ring though the row holds her pane's words")
            #expect(try Self.stored(db, take) == Self.hers, "no loss: her words stand")
        }
    }
}

/// Holds ONE fresh read of a take's row — the confirmation's
/// (`Variant.fetchOne(db, key:)`) — on its reader connection, after the row is
/// read and before the read returns. A SQLite profile hook fires as a
/// statement finishes (at its reset, inside the read's transaction), so the
/// held read's photograph is fixed and its caller has not resumed; the pool's
/// writer is never touched.
final class ConfirmationReadHold: @unchecked Sendable {
    private let lock = NSLock()
    private var target: String?
    private var holding = false
    private var released = false
    private var caught: String?
    private let gate = DispatchSemaphore(value: 0)

    /// Hooks every reader connection the pool can open: as many reads as its
    /// reader limit, held open together so each runs on its own connection.
    /// Called before anything else reads the store.
    func install(on db: AppDatabase) throws {
        let count = db.artifactConfiguration().maximumReaderCount
        let inside = DispatchSemaphore(value: 0)
        let leave = DispatchSemaphore(value: 0)
        for _ in 0..<count {
            Thread.detachNewThread { [self] in
                try? db.read { connection in
                    connection.trace(options: .profile) { [self] event in self.observe(event) }
                    inside.signal()
                    leave.wait()
                }
            }
        }
        for _ in 0..<count { inside.wait() }
        for _ in 0..<count { leave.signal() }
    }

    /// The NEXT by-key read of `variantID` is held.
    func arm(_ variantID: String) {
        lock.withLock { target = variantID }
    }

    var isHolding: Bool { lock.withLock { holding } }

    /// The held statement's SQL, unexpanded.
    var caughtSQL: String? { lock.withLock { caught } }

    @MainActor
    func waitUntilHolding() async throws {
        for _ in 0..<2000 {
            if isHolding { return }
            await Task.yield()
            try await Task.sleep(for: .milliseconds(1))
        }
        Issue.record("the confirmation's read never arrived")
    }

    /// Lets the held read return, and disarms for good.
    func releaseAll() {
        let wasHolding: Bool = lock.withLock {
            released = true
            target = nil
            defer { holding = false }
            return holding
        }
        if wasHolding { gate.signal() }
    }

    private func observe(_ event: Database.TraceEvent) {
        guard case let .profile(statement, _) = event else { return }
        let isTheRead: Bool = lock.withLock {
            guard let target, !released,
                  statement.sql.contains("FROM \"variant\""),
                  statement.expandedSQL.contains("'\(target)'")
            else { return false }
            self.target = nil
            holding = true
            self.caught = statement.sql
            return true
        }
        if isTheRead { gate.wait() }
    }
}
