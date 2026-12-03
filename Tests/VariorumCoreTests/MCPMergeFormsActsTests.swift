import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE WIRE MERGE's ARRANGEMENTS (`notes/plans/vx-1166-execution-plan.md` §3b,
// `merge_blocks` grown; BATCH 4 — RECORD): `mergeBlocks(_:_:arranging:measured:…)`
// over her merge sheet's second preset — only the two shown takes joined (the
// plain `merge`, her door's own composition) — and the hand pairing
// (`mergeCeremony`): the exact rows each leaves, the counts it answers, ONE
// client-named undo entry whose undo and redo land on the same rows, every
// form on a pair with no fan, and the measured guard refusing a composition
// gone stale inside the act's own transaction. Today's carry-all road is
// `MCPEditActsTests`'. Features: no red-on-old owed (the arrangements did not
// exist on the wire).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-159 — the wire merge's arrangements: exact rows, one client-named undo, the measured guard")
struct MCPMergeFormsActsTests {
    private let client = "claude-code"
    private var label: String { Operations.MCPWriteAct.merge.undoLabel(client: client) }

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

    /// A block's live active takes in fan order: text, label, locked, parent.
    private func fan(
        _ db: AppDatabase, _ blockID: String
    ) throws -> [(text: String, label: String?, locked: Bool, parent: String?)] {
        try db.read { db in
            try Row.fetchAll(db, sql: """
                SELECT working_text, label, locked, parent_variant_id FROM variant
                WHERE block_id = ? AND deleted_at IS NULL AND status = 'active' ORDER BY fan_position, id
                """, arguments: [blockID]).map { ($0["working_text"], $0["label"], $0["locked"], $0["parent_variant_id"]) }
        }
    }

    private func shownText(_ db: AppDatabase, _ blockID: String) throws -> String? {
        try db.read { try Queries.shownTake($0, blockID: blockID)?.workingText }
    }

    /// The edge `from` derived_from `to`, origin merge, live.
    private func mergeEdge(_ db: AppDatabase, from: String, to: String) throws -> Bool {
        try db.fetchInt("""
            SELECT COUNT(*) FROM edge WHERE source_block_id = ? AND target_block_id = ?
              AND type = 'derived_from' AND origin_op = 'merge' AND deleted_at IS NULL
            """, [from, to]) == 1
    }

    private func comments(_ db: AppDatabase, _ blockID: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(db, sql: """
                SELECT text FROM block_comment WHERE block_id = ? AND deleted_at IS NULL ORDER BY created_at, id
                """, arguments: [blockID])
        }
    }

    private func measure(_ db: AppDatabase, _ first: String, _ second: String) throws -> Operations.MCPMergeMeasure {
        try db.read { db in
            Operations.MCPMergeMeasure(
                firstFan: try Queries.liveActiveFan(db, blockID: first),
                secondFan: try Queries.liveActiveFan(db, blockID: second),
                firstShownID: try Queries.shownTake(db, blockID: first)?.id,
                secondShownID: try Queries.shownTake(db, blockID: second)?.id)
        }
    }

    /// A note: block A — A1 "One." (shown), A2 "One, another way." (labelled
    /// "bolder", LOCKED), A3 empty; block B — B1 "Two.", B2 "Two, again."
    /// (shown), B3 "Two, archived." (archived); block C "After."; a comment on
    /// A and on B.
    private struct World {
        let note: Container
        let a: String, a1: String, a2: String, a3: String
        let b: String, b1: String, b2: String, b3: String
        let c: String
    }

    private func world(_ ops: Operations) throws -> World {
        let note = try ops.createPost(title: "ch 1")
        let a = try ops.seedBlock(in: note.id, text: "One.")
        let a2 = try ops.newBlankVariant(a.block.id)
        try ops.autosave(a2.id, text: "One, another way.", charDelta: 0)
        try ops.setTakeLabel(a2.id, label: "bolder")
        try ops.lockVariant(a2.id)
        let a3 = try ops.newBlankVariant(a.block.id)
        let b = try ops.seedBlock(in: note.id, text: "Two.")
        let b2 = try ops.newBlankVariant(b.block.id)
        try ops.autosave(b2.id, text: "Two, again.", charDelta: 0)
        try ops.chooseVariant(b.block.id, variantID: b2.id)
        let b3 = try ops.newBlankVariant(b.block.id)
        try ops.autosave(b3.id, text: "Two, archived.", charDelta: 0)
        try ops.archiveVariant(b3.id)
        let c = try ops.seedBlock(in: note.id, text: "After.")
        _ = try ops.addBlockComment(to: a.block.id, text: "on the first")
        _ = try ops.addBlockComment(to: b.block.id, text: "on the second")
        return World(
            note: note, a: a.block.id, a1: a.variant.id, a2: a2.id, a3: a3.id,
            b: b.block.id, b1: b.variant.id, b2: b2.id, b3: b3.id, c: c.block.id)
    }

    private func merge(
        _ ops: Operations, _ db: AppDatabase, _ w: World, _ arrangement: Operations.MCPMergeArrangement,
        guardedBy guardian: Operations.WriteGuard? = nil
    ) throws -> Operations.MCPMergeResult {
        try ops.mergeBlocks(
            w.a, w.b, arranging: arrangement, measured: try measure(db, w.a, w.b), undoLabel: label,
            guardedBy: guardian)
    }

    /// The sources released whole to lineage: live, unplaced, stamped with
    /// their last home, every take as it was; the merged block linked to both
    /// and carrying both comments.
    private func releasedWhole(
        _ db: AppDatabase, _ w: World, merged: String, secondTexts: [String] = ["Two.", "Two, again."]
    ) throws {
        for source in [w.a, w.b] {
            #expect(try db.deletedAt("block", source) == nil, "a source stays, released to lineage")
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM container_block WHERE block_id = ? AND deleted_at IS NULL", [source]) == 0)
            #expect(try db.fetchString("SELECT last_container_id FROM block WHERE id = ?", [source]) == w.note.id)
            #expect(try mergeEdge(db, from: merged, to: source))
        }
        #expect(try fan(db, w.a).map(\.text) == ["One.", "One, another way.", ""])
        #expect(try fan(db, w.a)[1].locked, "the original keeps its lock")
        #expect(try fan(db, w.b).map(\.text) == secondTexts)
        #expect(try comments(db, merged) == ["on the first", "on the second"])
    }

    /// Undo puts both sources back in their place; redo lands the same merged
    /// block again (exact rows, never a re-run).
    private func undoAndRedo(
        _ stack: UndoStack, _ ops: Operations, _ db: AppDatabase, _ w: World, merged: String,
        texts: [String]
    ) throws {
        #expect(stack.depth == 1 && stack.topLabel == "claude-code's merge")
        #expect(try stack.undo(with: ops) == "claude-code's merge")
        #expect(try order(db, w.note.id) == [w.a, w.b, w.c])
        #expect(try page(db, w.note.id) == ["One.", "Two, again.", "After."])
        #expect(try stack.redo(with: ops) == "claude-code's merge")
        #expect(try order(db, w.note.id) == [merged, w.c])
        #expect(try fan(db, merged).map(\.text) == texts)
    }

    // MARK: - The preset: only the two shown

    /// `takes: "shown"` — the plain merge, her door's own: the two SHOWN takes
    /// (the second block's is not its first) joined by a newline into the
    /// merged block's one take; every other take stays with the released
    /// sources; the archived take was never in the count.
    @Test func onlyTheShownJoinsTheTwoShownTakesAndLeavesTheRestBehind() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let result = try merge(ops, db, w, .shownOnly)
            #expect(result.paired == 1 && result.carried == 0 && result.stayedBehind == 3)
            #expect(try order(db, w.note.id) == [result.blockID, w.c])
            #expect(try page(db, w.note.id) == ["One.\nTwo, again.", "After."])
            let merged = try fan(db, result.blockID)
            #expect(merged.count == 1 && merged[0].text == "One.\nTwo, again.")
            #expect(merged[0].label == nil && !merged[0].locked && merged[0].parent == nil)
            try releasedWhole(db, w, merged: result.blockID)
            try undoAndRedo(stack, ops, db, w, merged: result.blockID, texts: ["One.\nTwo, again."])
        }
    }

    // MARK: - The hand pairing

    /// Each pairing mints one take with its own join, in the pairings' order;
    /// each carry rides whole in the operation's order (the first block's
    /// takes, then the second's), its label riding, its copy born unlocked; an
    /// empty take pairs and its join still stands. The shown takes were not
    /// paired together, so the first pairing is the take the block shows.
    @Test func thePairingsJoinEachAsAskedAndTheCarriesRideWhole() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let b4 = try Operations().newBlankVariant(w.b)
            try Operations().autosave(b4.id, text: "Two, unnamed.", charDelta: 0)
            let result = try merge(ops, db, w, .byHand(
                pairings: [
                    .init(firstVariantID: w.a1, secondVariantID: w.b1, join: .space),
                    .init(firstVariantID: w.a3, secondVariantID: w.b2, join: .newline),
                ],
                carries: [b4.id, w.a2]))
            #expect(result.paired == 2 && result.carried == 2 && result.stayedBehind == 0)
            let merged = try fan(db, result.blockID)
            let texts = ["One. Two.", "\nTwo, again.", "One, another way.", "Two, unnamed."]
            #expect(merged.map(\.text) == texts)
            #expect(merged.map(\.label) == [nil, nil, "bolder", nil])
            #expect(merged.allSatisfy { !$0.locked }, "every minted take is born unlocked")
            #expect(try shownText(db, result.blockID) == "One. Two.")
            #expect(try page(db, w.note.id) == ["One. Two.", "After."])
            try releasedWhole(db, w, merged: result.blockID, secondTexts: ["Two.", "Two, again.", "Two, unnamed."])
            try undoAndRedo(stack, ops, db, w, merged: result.blockID, texts: texts)
        }
    }

    /// The merged block shows the pairing of the two SHOWN takes when it is
    /// given (here second); with no pairing at all, the first carried take in
    /// the operation's order. A take not named stays with its source.
    @Test func theMergedBlockShowsTheShownPairingElseTheFirstPairingElseTheFirstCarry() throws {
        try withUndo { ops, _, db in
            let w = try world(Operations())
            let paired = try merge(ops, db, w, .byHand(
                pairings: [
                    .init(firstVariantID: w.a2, secondVariantID: w.b1, join: .nothing),
                    .init(firstVariantID: w.a1, secondVariantID: w.b2, join: .newline),
                ],
                carries: []))
            #expect(paired.paired == 2 && paired.carried == 0 && paired.stayedBehind == 1)
            #expect(try fan(db, paired.blockID).map(\.text) == ["One, another way.Two.", "One.\nTwo, again."])
            #expect(try shownText(db, paired.blockID) == "One.\nTwo, again.")

            let v = try world(Operations())
            let carried = try ops.mergeBlocks(
                v.a, v.b, arranging: .byHand(pairings: [], carries: [v.b1, v.a2]),
                measured: try measure(db, v.a, v.b), undoLabel: label)
            #expect(carried.paired == 0 && carried.carried == 2 && carried.stayedBehind == 3)
            #expect(try fan(db, carried.blockID).map(\.text) == ["One, another way.", "Two."])
            #expect(try shownText(db, carried.blockID) == "One, another way.")
        }
    }

    // MARK: - A pair with no fan

    /// Where neither block has a fan, every-take and only-the-shown are the
    /// plain merge, and a hand pairing of the two takes by a newline mints the
    /// same rows; another join, or a carry alone, is the arrangement asked —
    /// the act, never a refusal (P-1166-5's spirit).
    @Test func everyFormOnAPairWithNoFan() throws {
        try withUndo { ops, stack, db in
            let note = try ops.createPost(title: "ch 1")
            let x = try ops.seedBlock(in: note.id, text: "Alpha.")
            let y = try ops.seedBlock(in: note.id, text: "Beta.")
            let pairing = Operations.MergePairing(firstVariantID: x.variant.id, secondVariantID: y.variant.id, join: .newline)
            let cases: [(Operations.MCPMergeArrangement, [String], [Int])] = [
                (.everyTake, ["Alpha.\nBeta."], [1, 0, 0]),
                (.shownOnly, ["Alpha.\nBeta."], [1, 0, 0]),
                (.byHand(pairings: [pairing], carries: []), ["Alpha.\nBeta."], [1, 0, 0]),
                (.byHand(pairings: [.init(firstVariantID: x.variant.id, secondVariantID: y.variant.id, join: .space)],
                         carries: []), ["Alpha. Beta."], [1, 0, 0]),
                (.byHand(pairings: [], carries: [y.variant.id]), ["Beta."], [0, 1, 1]),
            ]
            for (arrangement, texts, counts) in cases {
                let result = try ops.mergeBlocks(
                    x.block.id, y.block.id, arranging: arrangement, measured: try measure(db, x.block.id, y.block.id),
                    undoLabel: label)
                #expect([result.paired, result.carried, result.stayedBehind] == counts, "\(arrangement)")
                let merged = try fan(db, result.blockID)
                #expect(merged.map(\.text) == texts, "\(arrangement)")
                #expect(merged.allSatisfy { $0.label == nil && !$0.locked && $0.parent == nil }, "\(arrangement)")
                #expect(try mergeEdge(db, from: result.blockID, to: x.block.id), "\(arrangement)")
                #expect(try mergeEdge(db, from: result.blockID, to: y.block.id), "\(arrangement)")
                #expect(try shownText(db, result.blockID) == texts[0], "\(arrangement)")
                #expect(stack.depth == 1 && stack.topLabel == "claude-code's merge", "\(arrangement)")
                #expect(try stack.undo(with: ops) == "claude-code's merge")
                #expect(try order(db, note.id) == [x.block.id, y.block.id], "\(arrangement)")
            }
        }
    }

    // MARK: - The measured guard, and the caller's guard first

    /// A take arriving on a side, or the second block showing another take,
    /// inside the act's own transaction (a sync apply, played by the
    /// guardian) refuses each new arrangement as `bufferChangedSinceGesture`
    /// and rolls the whole act back; so does a measure taken before a take
    /// arrived; the caller's guard refusing rolls everything back too; the
    /// operation's own refusals ride. No entry from any of them.
    @Test func aStaleMeasureOrARefusingGuardRollsTheWholeActBack() throws {
        try withUndo { ops, stack, db in
            let w = try world(Operations())
            let arrives: Operations.WriteGuard = { db in
                try db.execute(
                    sql: """
                        INSERT INTO variant (id, block_id, working_text, status, locked, fan_position,
                                             created_at, updated_at)
                        VALUES ('sync-arrived-take', ?, 'Two, from the phone.', 'active', 0, 'zz',
                                '2026-07-01T00:00:00.000Z', '2026-07-01T00:00:00.000Z')
                        """,
                    arguments: [w.b])
            }
            let rechosen: Operations.WriteGuard = { db in
                try db.execute(
                    sql: "UPDATE container_block SET chosen_variant_id = ? WHERE block_id = ? AND deleted_at IS NULL",
                    arguments: [w.b1, w.b])
            }
            let arrangements: [Operations.MCPMergeArrangement] = [
                .shownOnly,
                .byHand(pairings: [.init(firstVariantID: w.a1, secondVariantID: w.b2, join: .newline)], carries: [w.a2]),
            ]
            for arrangement in arrangements {
                for guardian in [arrives, rechosen] {
                    #expect(throws: OperationError.bufferChangedSinceGesture(variantID: w.a1)) {
                        try merge(ops, db, w, arrangement, guardedBy: guardian)
                    }
                }
                #expect(throws: GuardRefused()) {
                    try merge(ops, db, w, arrangement, guardedBy: { _ in throw GuardRefused() })
                }
                #expect(try order(db, w.note.id) == [w.a, w.b, w.c], "nothing merged")
                #expect(try db.fetchInt("SELECT COUNT(*) FROM variant WHERE id = 'sync-arrived-take'") == 0,
                        "the guardian's write rolled back with the act")
                #expect(try shownText(db, w.b) == "Two, again.")
            }
            // A measure taken before a take arrived: the composition is stale.
            let stale = try measure(db, w.a, w.b)
            _ = try Operations().newBlankVariant(w.b)
            #expect(throws: OperationError.bufferChangedSinceGesture(variantID: w.a1)) {
                try ops.mergeBlocks(
                    w.a, w.b, arranging: .byHand(pairings: [], carries: [w.a2]), measured: stale, undoLabel: label)
            }
            // The operation's own: not adjacent; a sealed note.
            #expect(throws: OperationError.blocksNotAdjacent(first: w.a, second: w.c)) {
                try ops.mergeBlocks(
                    w.a, w.c, arranging: .byHand(pairings: [], carries: [w.a2]), measured: try measure(db, w.a, w.c),
                    undoLabel: label)
            }
            try Operations().lockPost(w.note.id)
            #expect(throws: OperationError.lockedPost(id: w.note.id)) {
                try ops.mergeBlocks(
                    w.a, w.b, arranging: .shownOnly, measured: try measure(db, w.a, w.b), undoLabel: label)
            }
            #expect(try order(db, w.note.id) == [w.a, w.b, w.c] && stack.depth == 0)
        }
    }
}
