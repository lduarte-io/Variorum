import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE WIRE DIVIDE's ARRANGEMENTS (`notes/plans/vx-1166-execution-plan.md` §3b,
// `divide_block` grown; SEAM 2b): `divideBlock(_:arranging:measuredFan:…)` over
// her divide sheet's presets — keep the other takes on the bottom block
// (`KeepOnTopDivide.compose(keepBelow:)` over `divideW`), copy them to both
// (`divideDuplicating`) — and the per-take form (`divideW` itself). The exact
// rows each leaves, the counts it answers, ONE client-named undo entry whose
// undo and redo land on the same rows, the plain divide on a block with one
// take (P-1166-5), and the measured guard refusing a composition gone stale
// inside the act's own transaction. Today's keep-on-top road is
// `MCPEditActsTests`'. Features: no red-on-old owed (the arrangements did not
// exist on the wire).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-159 — the wire divide's arrangements: exact rows, one client-named undo, the measured guard")
struct MCPDivideFormsActsTests {
    private let client = "claude-code"
    private var label: String { Operations.MCPWriteAct.divide.undoLabel(client: client) }

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func order(_ db: AppDatabase, _ noteID: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(db, sql: """
                SELECT block_id FROM container_block
                WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [noteID])
        }
    }

    private func page(_ db: AppDatabase, _ noteID: String) throws -> [String?] {
        try db.read { try Queries.renderPost($0, containerID: noteID).map(\.text) }
    }

    /// A block's live takes in fan order: text, label, locked.
    private func fan(_ db: AppDatabase, _ blockID: String) throws -> [(text: String, label: String?, locked: Bool)] {
        try db.read { db in
            try Row.fetchAll(db, sql: """
                SELECT working_text, label, locked FROM variant
                WHERE block_id = ? AND deleted_at IS NULL AND status = 'active' ORDER BY fan_position, id
                """, arguments: [blockID]).map { ($0["working_text"], $0["label"], $0["locked"]) }
        }
    }

    private func fanRead(_ ops: Operations, _ db: AppDatabase, _ blockID: String) throws -> [Variant] {
        try db.read { try Queries.liveActiveFan($0, blockID: blockID) }
    }

    private func shownText(_ db: AppDatabase, _ blockID: String) throws -> String? {
        try db.read { try Queries.shownTake($0, blockID: blockID)?.workingText }
    }

    /// The edge `from` derived_from `to`, origin divide, live.
    private func divideEdge(_ db: AppDatabase, from: String, to: String) throws -> Bool {
        try db.fetchInt("""
            SELECT COUNT(*) FROM edge WHERE source_block_id = ? AND target_block_id = ?
              AND type = 'derived_from' AND origin_op = 'divide' AND deleted_at IS NULL
            """, [from, to]) == 1
    }

    /// A note with one fanned block: V1 "One. Two." (shown), V2 "Second take."
    /// (labelled "bolder", LOCKED), V3 empty, V4 "Old." (archived); a comment.
    private struct World {
        let note: Container
        let block: String
        let v1: Variant
        let v2: String
        let v3: String
        let v4: String
    }

    private func world(_ ops: Operations) throws -> World {
        let note = try ops.createPost(title: "ch 1")
        let seeded = try ops.seedBlock(in: note.id, text: "One. Two.")
        let v2 = try ops.newBlankVariant(seeded.block.id)
        try ops.autosave(v2.id, text: "Second take.", charDelta: 0)
        try ops.setTakeLabel(v2.id, label: "bolder")
        try ops.lockVariant(v2.id)
        let v3 = try ops.newBlankVariant(seeded.block.id)
        let v4 = try ops.newBlankVariant(seeded.block.id)
        try ops.autosave(v4.id, text: "Old.", charDelta: 0)
        try ops.archiveVariant(v4.id)
        _ = try ops.addBlockComment(to: seeded.block.id, text: "keep an eye on this")
        return World(note: note, block: seeded.block.id, v1: seeded.variant, v2: v2.id, v3: v3.id, v4: v4.id)
    }

    private func divide(
        _ ops: Operations, _ db: AppDatabase, _ w: World, _ arrangement: Operations.MCPDivideArrangement,
        guardedBy guardian: Operations.WriteGuard? = nil
    ) throws -> Operations.MCPDivideResult {
        try ops.divideBlock(
            w.block, arranging: arrangement, measuredFan: try fanRead(ops, db, w.block),
            shownTakeID: w.v1.id, expectedText: "One. Two.", undoLabel: label, guardedBy: guardian)
    }

    /// Undo puts the original back in its place; redo lands the same two
    /// blocks again (exact rows, never a re-run).
    private func undoAndRedo(
        _ stack: UndoStack, _ ops: Operations, _ db: AppDatabase, _ w: World, _ result: Operations.MCPDivideResult
    ) throws {
        #expect(stack.depth == 1 && stack.topLabel == "claude-code's divide")
        #expect(try stack.undo(with: ops) == "claude-code's divide")
        #expect(try order(db, w.note.id) == [w.block])
        #expect(try page(db, w.note.id) == ["One. Two."])
        #expect(try stack.redo(with: ops) == "claude-code's divide")
        #expect(try order(db, w.note.id) == [result.firstBlockID, result.secondBlockID])
    }

    // MARK: - The presets

    /// `takes: "bottom"` — the shown take splits; every other take with text
    /// rides whole onto the SECOND block, keeping its label (a parked copy is
    /// born unlocked); the empty take stays with the original; the archived
    /// one never moves; the original is released whole to lineage.
    @Test func keepBelowSendsTheOtherTakesToTheSecondBlock() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let result = try divide(ops, db, w, .shown(cut: "One. ".utf16.count, others: .below))
            #expect(result.keptBelow == 1 && result.stayedBehind == 1)
            #expect(result.keptOnTop == 0 && result.copiedToBoth == 0 && result.cut == 0)
            #expect(try order(db, w.note.id) == [result.firstBlockID, result.secondBlockID])
            #expect(try page(db, w.note.id) == ["One.", "Two."])
            #expect(try fan(db, result.firstBlockID).map(\.text) == ["One."])
            let second = try fan(db, result.secondBlockID)
            #expect(second.map(\.text) == ["Two.", "Second take."])
            #expect(second[1].label == "bolder" && !second[1].locked)
            #expect(try db.deletedAt("block", w.block) == nil, "the original stays, released to lineage")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM variant WHERE block_id = ? AND deleted_at IS NULL", [w.block]) == 4)
            for successor in [result.firstBlockID, result.secondBlockID] {
                #expect(try divideEdge(db, from: successor, to: w.block))
            }
            try undoAndRedo(stack, ops, db, w, result)
        }
    }

    /// `takes: "both"` — the shown take's halves lead each block; every other
    /// ACTIVE take (the empty one included) is copied whole onto both, labels
    /// riding, never born locked; the archived take stays with the original.
    @Test func copyToBothDuplicatesTheOtherTakesOntoBothBlocks() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let result = try divide(ops, db, w, .shown(cut: "One. ".utf16.count, others: .copiedToBoth))
            #expect(result.copiedToBoth == 2 && result.stayedBehind == 0 && result.keptBelow == 0)
            #expect(try page(db, w.note.id) == ["One.", "Two."])
            let first = try fan(db, result.firstBlockID), second = try fan(db, result.secondBlockID)
            #expect(first.map(\.text) == ["One.", "Second take.", ""])
            #expect(second.map(\.text) == ["Two.", "Second take.", ""])
            #expect([first[1], second[1]].allSatisfy { $0.label == "bolder" && !$0.locked })
            #expect(!(first + second).map(\.text).contains("Old."), "an archived take stays with the original")
            for successor in [result.firstBlockID, result.secondBlockID] {
                #expect(try divideEdge(db, from: successor, to: w.block))
                #expect(try db.fetchInt(
                    "SELECT COUNT(*) FROM block_comment WHERE block_id = ? AND deleted_at IS NULL", [successor]) == 1)
            }
            try undoAndRedo(stack, ops, db, w, result)
        }
    }

    // MARK: - The per-take form

    /// Each named take where its entry says — cut, whole to the first block,
    /// whole to the second; a take not named stays with the original; each
    /// block shows the shown take's half.
    @Test func thePerTakeFormPlacesEachNamedTakeAndLeavesTheRestBehind() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let v5 = try ops.newBlankVariant(w.block)
            try ops.autosave(v5.id, text: "Fifth, unnamed.", charDelta: 0)
            try ops.autosave(w.v3, text: "Third take.", charDelta: 0)
            let result = try ops.divideBlock(
                w.block, arranging: .perTake([
                    w.v1.id: .at("One. ".utf16.count), w.v2: .wholeOnFirst, w.v3: .wholeOnSecond,
                ]), measuredFan: try fanRead(ops, db, w.block), shownTakeID: w.v1.id, expectedText: "One. Two.",
                undoLabel: label)
            #expect(result.cut == 1 && result.wholeOnFirst == 1 && result.wholeOnSecond == 1)
            #expect(result.stayedBehind == 1 && result.keptOnTop == 0 && result.keptBelow == 0)
            #expect(try fan(db, result.firstBlockID).map(\.text) == ["One.", "Second take."])
            #expect(try fan(db, result.secondBlockID).map(\.text) == ["Two.", "Third take."])
            #expect(try fan(db, result.firstBlockID)[1].label == "bolder")
            #expect(try page(db, w.note.id) == ["One.", "Two."])
            #expect(try shownText(db, result.firstBlockID) == "One." && (try shownText(db, result.secondBlockID)) == "Two.")
            try undoAndRedo(stack, ops, db, w, result)
        }
    }

    /// The shown take not named: it stays with the original, and each new
    /// block shows its first contributing take in fan order.
    @Test func whenTheShownTakeIsNotNamedEachBlockShowsItsFirstTake() throws {
        try withUndo { ops, _, db in
            let w = try world(Operations())
            try ops.autosave(w.v3, text: "Third take.", charDelta: 0)
            let result = try ops.divideBlock(
                w.block, arranging: .perTake([w.v2: .at("Second ".utf16.count), w.v3: .wholeOnSecond]),
                measuredFan: try fanRead(ops, db, w.block), shownTakeID: w.v1.id, expectedText: "One. Two.",
                undoLabel: label)
            #expect(result.cut == 1 && result.wholeOnSecond == 1 && result.stayedBehind == 1)
            #expect(try shownText(db, result.firstBlockID) == "Second")
            #expect(try shownText(db, result.secondBlockID) == "take.")
            #expect(try fan(db, result.secondBlockID).map(\.text) == ["take.", "Third take."])
        }
    }

    // MARK: - A block with one take: the plain divide (P-1166-5)

    /// Every arrangement on a block with one take is the plain divide: the
    /// block keeps its id as the first half; the per-take form counts its one
    /// cut; a locked take refuses as the plain divide does.
    @Test func everyArrangementOnABlockWithOneTakeIsThePlainDivide() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            for arrangement: (String) -> Operations.MCPDivideArrangement in [
                { _ in .shown(cut: "First. ".utf16.count, others: .below) },
                { _ in .shown(cut: "First. ".utf16.count, others: .copiedToBoth) },
                { take in .perTake([take: .at("First. ".utf16.count)]) },
            ] {
                let lone = try ops.seedBlock(in: note.id, text: "First. Second.")
                let result = try ops.divideBlock(
                    lone.block.id, arranging: arrangement(lone.variant.id),
                    measuredFan: try fanRead(ops, db, lone.block.id), shownTakeID: lone.variant.id,
                    expectedText: "First. Second.", undoLabel: label)
                #expect(result.firstBlockID == lone.block.id, "the block keeps its id as the first half")
                #expect(try fan(db, lone.block.id).map(\.text) == ["First."])
                #expect(try fan(db, result.secondBlockID).map(\.text) == ["Second."])
                let isPerTake = if case .perTake = arrangement(lone.variant.id) { true } else { false }
                #expect(result.cut == (isPerTake ? 1 : 0))
                #expect(result.keptBelow == 0 && result.copiedToBoth == 0 && result.stayedBehind == 0)
                #expect(stack.topLabel == "claude-code's divide")
            }
            let locked = try ops.seedBlock(in: note.id, text: "First. Second.")
            try ops.lockVariant(locked.variant.id)
            let depth = stack.depth
            #expect(throws: OperationError.lockedVariant(id: locked.variant.id)) {
                try ops.divideBlock(
                    locked.block.id, arranging: .perTake([locked.variant.id: .at(7)]),
                    measuredFan: try fanRead(ops, db, locked.block.id), shownTakeID: locked.variant.id,
                    expectedText: "First. Second.", undoLabel: label)
            }
            #expect(stack.depth == depth, "a refused act registers nothing")
        }
    }

    // MARK: - The measured guard, and the caller's guard first

    /// A take's text moving inside the act's own transaction (a sync apply,
    /// played by the guardian) refuses every arrangement as
    /// `bufferChangedSinceGesture` and rolls the whole act back; the caller's
    /// guard refusing rolls everything back too. No entry either way.
    @Test func aStaleCompositionOrARefusingGuardRollsTheWholeActBack() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            try ops.autosave(w.v3, text: "Third take.", charDelta: 0)
            let grows: Operations.WriteGuard = { db in
                try db.execute(
                    sql: "UPDATE variant SET working_text = ? WHERE id = ?",
                    arguments: ["Second take, grown since the read.", w.v2])
            }
            let arrangements: [Operations.MCPDivideArrangement] = [
                .shown(cut: "One. ".utf16.count, others: .below),
                .shown(cut: "One. ".utf16.count, others: .copiedToBoth),
                .perTake([w.v1.id: .at("One. ".utf16.count), w.v2: .wholeOnFirst, w.v3: .wholeOnSecond]),
            ]
            for arrangement in arrangements {
                #expect(throws: OperationError.bufferChangedSinceGesture(variantID: w.v1.id)) {
                    try divide(ops, db, w, arrangement, guardedBy: grows)
                }
                #expect(throws: GuardRefused()) {
                    try divide(ops, db, w, arrangement, guardedBy: { _ in throw GuardRefused() })
                }
                #expect(try order(db, w.note.id) == [w.block], "nothing divided")
                #expect(try db.fetchString("SELECT working_text FROM variant WHERE id = ?", [w.v2]) == "Second take.",
                        "the guardian's write rolled back with the act")
            }
            // A fan measured before a take arrived: the composition is stale.
            let measured = try fanRead(ops, db, w.block)
            _ = try ops.newBlankVariant(w.block)
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: w.v1.id)) {
                try ops.divideBlock(
                    w.block, arranging: .perTake([w.v1.id: .at(5), w.v2: .wholeOnFirst]), measuredFan: measured,
                    shownTakeID: w.v1.id, expectedText: "One. Two.", undoLabel: label)
            }
            #expect(try order(db, w.note.id) == [w.block] && stack.depth == 0)
        }
    }
}
