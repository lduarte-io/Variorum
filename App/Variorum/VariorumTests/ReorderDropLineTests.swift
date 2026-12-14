//
//  ReorderDropLineTests.swift
//  VariorumTests
//
//  **VX-1351 and VX-1352 — a reorder drag lights a line only where its drop
//  will land** (her rule: every drag shows a line where it will drop, and
//  nothing lights where the drop would change nothing; P-1170-4 seats the two
//  boards' violations in the VX-1170 run).
//
//  THE TRACED MECHANISM (`notes/plans/vx-1170/unit-7-small-finds.md`): the
//  Lenses board and Compare draw their ring line above any row (cell) whose
//  drop is targeted, and in an end zone whenever it is targeted —
//  `dropDestination`'s `isTargeted` reports only a Bool, so the boards never
//  knew what was dragged. So the grip lit its own slot and the gap after it
//  (drops the reorder already refuses to make), and Compare lit the OTHER
//  note's column, where the drop refuses in words.
//
//  The pins ask the boards' own lit-line question — what each row and end zone
//  draws its line from (`TakesStructureController.reorderDropLights`,
//  `CompareViewModel.reorderDropLights`) — with the drag in flight recorded as
//  the grip's payload records it when a drag begins. The seam landed answering
//  "every targeted drop lights", the boards' old drawing, so RED ON OLD is the
//  behavioural revert of the two answers to that: the own-slot, adjacent-gap,
//  other-column and nothing-in-flight lines fail. The agreement pins hold the
//  line to the drop itself: over every target, a line lights exactly where
//  the drop moves the block. Model-level, no window: what a real drag's hover
//  looks like is the acceptance walk's row.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withDropWorld<T>(
    seed: UInt64,
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

// MARK: - VX-1351 — the Lenses grip

@MainActor
@Suite("VX-1351 — the Lenses grip lights a line only where its drop moves the block", .serialized)
struct LensesReorderDropLineTests {
    /// A four-block note on a Lenses board model, its projection adopted.
    private func lensesBoard(
        _ session: AppSession, _ db: AppDatabase
    ) async throws -> (model: TakesViewModel, blocks: [String]) {
        let (postID, blocks) = try await session.runner.run { ops in
            let post = try ops.createPost(title: "the reorder note")
            let ids = try (1...4).map { i in
                try ops.newBlock(in: post.id, text: "Block \(i).", at: .end).block.id
            }
            return (post.id, ids)
        }
        let suite = "ReorderDropLine-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let model = TakesViewModel(session: session, postID: postID, defaults: defaults)
        model.host = .lenses
        model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
        #expect(model.projection.slots.map(\.blockID) == blocks, "fixture: the four blocks in order")
        return (model, blocks)
    }

    /// RED ON OLD: the grip over its own row, the row right after it (the gap
    /// adjacent to its own slot) and — for the last block — the end zone lit.
    @Test func aGripHeldOverItsOwnSlotOrTheGapAfterItLightsNoLine() async throws {
        try await withDropWorld(seed: 1351) { session, db in
            let (model, b) = try await lensesBoard(session, db)
            let board = model.structure
            defer { model.teardown() }

            board.beginReorderDrag(b[1])
            #expect(!board.reorderDropLights(before: b[1]), "its own row: a drop before itself moves nothing")
            #expect(!board.reorderDropLights(before: b[2]),
                    "the gap after it: a drop before its own successor moves nothing")
            // …while a slot where the drop moves the block still lights.
            #expect(board.reorderDropLights(before: b[0]), "above the first block: the drop moves it there")
            #expect(board.reorderDropLights(before: b[3]), "before the fourth: the drop moves it there")
            #expect(board.reorderDropLights(before: nil), "the end zone: the drop moves it last")

            board.beginReorderDrag(b[3])
            #expect(!board.reorderDropLights(before: nil), "the last block over the end zone: it is last already")
            #expect(!board.reorderDropLights(before: b[3]), "the last block over its own row")
            #expect(board.reorderDropLights(before: b[2]), "the last block before the third: it moves")
        }
    }

    /// RED ON OLD: with no drag of this board in flight — a foreign text drag,
    /// or a grip whose drag already ended — the old board lit any row.
    @Test func nothingLightsWithoutADragOfThisBoardInFlight() async throws {
        try await withDropWorld(seed: 1352) { session, db in
            let (model, b) = try await lensesBoard(session, db)
            let board = model.structure
            defer { model.teardown() }

            #expect(board.reorderInFlight == nil, "fixture: no drag has begun")
            #expect(!board.reorderDropLights(before: b[2]), "no drag of this board: nothing lights")
            #expect(!board.reorderDropLights(before: nil), "…not the end zone either")
            board.beginReorderDrag(b[0])
            #expect(board.reorderDropLights(before: b[2]), "premise: the drag lights where it moves the block")
            board.reorderDragEnded()
            #expect(!board.reorderDropLights(before: b[2]), "the drag ended: nothing lights")
        }
    }

    /// The line and the drop answer ONE question: over every target, the line
    /// lights exactly where the drop changes the order (red on old wherever
    /// the drop moves nothing).
    @Test func theLineLightsExactlyWhereTheDropMovesTheBlock() async throws {
        try await withDropWorld(seed: 1353) { session, db in
            let (model, b) = try await lensesBoard(session, db)
            let board = model.structure
            let undoStack = session.undoStack
            defer { model.teardown() }
            let postID = model.postID

            var disagreements: [String] = []
            for dragged in b {
                for target in b.map(Optional.some) + [nil] {
                    let order = model.projection.slots.map(\.blockID)
                    board.beginReorderDrag(dragged)
                    let lit = board.reorderDropLights(before: target)
                    board.reorderDragEnded()
                    await model.reorderBlock(dragged, before: target)
                    model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
                    let moved = model.projection.slots.map(\.blockID) != order
                    if lit != moved {
                        disagreements.append(
                            "\(dragged) before \(target ?? "the end"): lit \(lit), moved \(moved)")
                    }
                    if moved {
                        _ = try await session.runner.run { ops in try undoStack.undo(with: ops) }
                        model.adopt(try await db.read { try Queries.takesProjection($0, post: postID) })
                    }
                    #expect(model.projection.slots.map(\.blockID) == b, "each case starts from the same order")
                }
            }
            #expect(disagreements.isEmpty,
                    "the line lights exactly where the drop moves the block: \(disagreements)")
        }
    }
}

// MARK: - VX-1352 — Compare's grip

@MainActor
@Suite("VX-1352 — Compare lights a line only where the drop lands", .serialized)
struct CompareReorderDropLineTests {
    /// A three-block note beside its version twin on a Compare board model.
    private func compareBoard(
        _ session: AppSession, _ db: AppDatabase
    ) async throws -> (model: CompareViewModel, anchor: String, twin: String) {
        let (anchor, twin) = try await session.runner.run { ops in
            let post = try ops.createPost(title: "the piece")
            for i in 1...3 {
                _ = try ops.newBlock(in: post.id, text: "Block \(i) of the piece.", at: .end)
            }
            return (post.id, try ops.duplicateAsVersion(post.id).post.id)
        }
        let model = CompareViewModel(session: session, anchorPostID: anchor)
        model.peerSlots = [.init(postID: twin)]
        try await adopt(model, db, anchor: anchor, twin: twin)
        return (model, anchor, twin)
    }

    private func adopt(
        _ model: CompareViewModel, _ db: AppDatabase, anchor: String, twin: String
    ) async throws {
        model.adopt(try await db.read { db in
            try CompareViewModel.read(db, anchor: anchor, peers: [twin])
        })
    }

    private func order(_ db: AppDatabase, _ postID: String) async throws -> [String] {
        try await db.read { try Queries.renderPost($0, containerID: postID).map(\.blockID) }
    }

    /// RED ON OLD: a grip from the note's column held over the OTHER note's
    /// column — its cells and its end zone — lit a line where the drop refuses.
    /// The refusal's words are unchanged (guard, green on both sides).
    @Test func aGripHeldOverTheOtherNotesColumnLightsNoLineAndItsDropStillRefusesInWords() async throws {
        try await withDropWorld(seed: 1354) { session, db in
            let (model, anchor, twin) = try await compareBoard(session, db)
            defer { model.teardown() }
            let a = try await order(db, anchor)
            let t = try await order(db, twin)
            #expect(a.count == 3 && t.count == 3, "fixture: two three-block columns")

            model.beginReorderDrag(postID: anchor, blockID: a[0])
            for target in t {
                #expect(!model.reorderDropLights(inPost: twin, before: target),
                        "the other note's cell \(target): the drop there refuses, so no line")
            }
            #expect(!model.reorderDropLights(inPost: twin, before: nil),
                    "the other note's end zone: no line")
            // …while its own column lights where the drop moves the block.
            #expect(model.reorderDropLights(inPost: anchor, before: a[2]), "its own column, before the third")
            #expect(model.reorderDropLights(inPost: anchor, before: nil), "its own column's end zone")
            // The same rule in its own column: its own slot and the gap after it.
            #expect(!model.reorderDropLights(inPost: anchor, before: a[0]), "its own cell: no line")
            #expect(!model.reorderDropLights(inPost: anchor, before: a[1]), "before its own successor: no line")
            model.reorderDragEnded()

            // The drop's refusal, as worded.
            await model.moveBlock(a[0], inPost: twin, before: t[0])
            #expect(model.statusMessage
                    == "Order drags stay within one note here — each column reorders its own note.",
                    "the cross-column drop refuses in its own words")
            #expect(try await order(db, anchor) == a, "nothing moved in the note's column")
            #expect(try await order(db, twin) == t, "nothing moved in the twin's column")
        }
    }

    /// RED ON OLD: nothing in flight, nothing lights, in either column.
    @Test func nothingLightsWithoutADragOfThisBoardInFlight() async throws {
        try await withDropWorld(seed: 1355) { session, db in
            let (model, anchor, twin) = try await compareBoard(session, db)
            defer { model.teardown() }
            let a = try await order(db, anchor)
            let t = try await order(db, twin)
            #expect(model.reorderInFlight == nil, "fixture: no drag has begun")
            #expect(!model.reorderDropLights(inPost: anchor, before: a[2]))
            #expect(!model.reorderDropLights(inPost: twin, before: t[0]))
            model.beginReorderDrag(postID: twin, blockID: t[2])
            #expect(model.reorderDropLights(inPost: twin, before: t[0]),
                    "premise: the twin's own drag lights where it moves the block")
            model.reorderDragEnded()
            #expect(!model.reorderDropLights(inPost: twin, before: t[0]), "the drag ended: nothing lights")
        }
    }

    /// The line and the drop answer ONE question, in the drag's own column:
    /// over every target the line lights exactly where the drop changes the
    /// order (red on old wherever the drop moves nothing).
    @Test func theLineLightsExactlyWhereTheDropMovesTheBlock() async throws {
        try await withDropWorld(seed: 1356) { session, db in
            let (model, anchor, twin) = try await compareBoard(session, db)
            let undoStack = session.undoStack
            defer { model.teardown() }
            let a = try await order(db, anchor)

            var disagreements: [String] = []
            for dragged in a {
                for target in a.map(Optional.some) + [nil] {
                    let before = try await order(db, anchor)
                    model.beginReorderDrag(postID: anchor, blockID: dragged)
                    let lit = model.reorderDropLights(inPost: anchor, before: target)
                    model.reorderDragEnded()
                    await model.moveBlock(dragged, inPost: anchor, before: target)
                    let moved = try await order(db, anchor) != before
                    if lit != moved {
                        disagreements.append(
                            "\(dragged) before \(target ?? "the end"): lit \(lit), moved \(moved)")
                    }
                    if moved {
                        _ = try await session.runner.run { ops in try undoStack.undo(with: ops) }
                    }
                    try await adopt(model, db, anchor: anchor, twin: twin)
                    #expect(try await order(db, anchor) == a, "each case starts from the same order")
                }
            }
            #expect(disagreements.isEmpty,
                    "the line lights exactly where the drop moves the block: \(disagreements)")
        }
    }
}
