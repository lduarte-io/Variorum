//
//  UndoDoorFlushFirstTests.swift
//  VariorumTests
//
//  The ⌥⌘Z and ⇧⌥⌘Z doors land her pending typing BEFORE they read the
//  stack (A-982-1). The undo entry's inverse — or its redo's re-apply —
//  rewrites a take from the pre-images it captured, and the A12 warning asks
//  its question of `working_text` ROWS. Inside the autosave debounce those
//  rows do not hold what she just typed, so a door that reads first:
//  - asks A12's question of words she has already changed, and answers NO
//    (the row still holds the act's own output), so the confirm her ruling
//    puts in front of exactly this case never appears;
//  - runs the inverse with no insurance savepoint (nothing on the row was
//    edited since the act);
//  - and then her pending autosave lands, built on the pre-undo text: the
//    guarded write finds the row changed and RESCUES — her words keep the
//    row (the undo is undone by her own keystrokes) and the undo's restored
//    words become a `'conflict'` take, a card minted by a deliberate act of
//    hers (R-683-2's premise).
//  With the flush first, the rows hold her words when the door reads them:
//  the confirm is asked, the standing insurance savepoint keeps her words,
//  the inverse's text is the take's text, and nothing is left to rescue.
//
//  ORACLE: every pin drives only the door (`ShellActions`) and the editor's
//  real typing path; "pending" is the harness's real 500 ms debounce, which
//  a door's two runner turns finish well inside. After the door has spoken,
//  `h.flush()` lands whatever is STILL pending, so the old door's late
//  rescue is in the store before the assertions read it.
//

import AppKit
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private final class Asked {
    var warning: UndoStack.PendingUndoWarning?
}

@MainActor
@Suite("A-982-1 — the undo and redo doors land her pending typing first", .serialized)
struct UndoDoorFlushFirstTests {
    private static let seed = "First sentence. Second one."

    /// Bounded async poll (the family's settle — never a sync RunLoop pump).
    private func settle(_ predicate: () -> Bool) async {
        for _ in 0..<2000 where !predicate() {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(1))
        }
    }

    private func spoke(_ h: EditorHarness, _ words: String) -> Bool {
        h.session.status.spoken?.text.contains(words) == true
    }

    /// Divides the seed at its sentence end; returns (first block, its take,
    /// second block). Nothing pending afterwards.
    private func divide(_ h: EditorHarness) async throws -> (block: String, take: String, second: String) {
        h.textView.setSelectedRange(NSRange(location: 16, length: 0))
        h.model.updateCaretContext()
        await h.model.invokeGesture(.divideAtCursor)
        await h.flush()
        #expect(h.session.undoStack.topLabel == "Divide")
        let slots = try h.storeSlots()
        try #require(slots.count == 2)
        let take = try #require(slots[0].variantID)
        #expect(slots[0].text == "First sentence.")
        return (slots[0].blockID, take, slots[1].blockID)
    }

    private func row(_ h: EditorHarness, _ take: String) throws -> String? {
        try h.database.read { try Variant.fetchOne($0, key: take)?.workingText }
    }

    /// The block's live takes, fan order — a rescue's `'conflict'` card shows
    /// up here as a second take.
    private func liveTakes(_ h: EditorHarness, block: String) throws -> [Variant] {
        try h.database.read { db in
            try Variant
                .filter(Column("block_id") == block && Column("deleted_at") == nil)
                .order(Column("fan_position"), Column("id"))
                .fetchAll(db)
        }
    }

    private func lastQuietSavepoint(_ h: EditorHarness, _ take: String) throws -> String? {
        try h.database.read { db in
            try CommitPoint
                .filter(Column("variant_id") == take && Column("kind") == CommitKind.auto.rawValue)
                .order(Column("created_at").desc, Column("id").desc)
                .fetchOne(db)?.text
        }
    }

    /// **(i) RED ON OLD — ⌥⌘Z pressed with her typing pending on the take the
    /// inverse rewrites.** The old door read the stack first: no warning (the
    /// row still held the divide's output), no insurance, the inverse restored
    /// the pre-divide words — and then her pending autosave rescued: her
    /// typing back on the row, the undo's words a `'conflict'` card. Now her
    /// typing lands first; she is asked (approved here), the undo keeps her
    /// words in the take's quiet savepoint, and the row holds the undo's text.
    @Test func anUndoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard() async throws {
        try await withEditor(seedBlocks: [Self.seed]) { h in
            let actions = ShellActions(session: h.session, shell: ShellRouter())
            let first = try await divide(h)
            h.type(" rewritten", at: 15)
            #expect(h.model.autosave.isDirty, "fixture: her typing sits in the debounce")

            actions.structuralUndo(confirm: { _ in true })
            await settle { spoke(h, "Undid") }
            await h.flush()

            #expect(try row(h, first.take) == Self.seed,
                    "RED ON OLD: her late autosave put her typing back over the undo")
            #expect(try lastQuietSavepoint(h, first.take) == "First sentence. rewritten",
                    "RED ON OLD: the undo set her words aside with no savepoint")
            #expect(try liveTakes(h, block: first.block).map(\.id) == [first.take],
                    "RED ON OLD: the undo's own words became a 'conflict' card")
            #expect(try h.storeSlots().compactMap(\.text) == [Self.seed])
        }
    }

    /// **(ii) RED ON OLD — the same race ASKS A12's confirm, and a declined
    /// confirm leaves her typed words on the row, saved.** The old door never
    /// asked (its warning read the row before her words landed), so her
    /// "Undo cancelled" was never on offer and the undo ran.
    @Test func theSameRaceAsksTheConfirmAndACancelKeepsHerWordsSaved() async throws {
        try await withEditor(seedBlocks: [Self.seed]) { h in
            let actions = ShellActions(session: h.session, shell: ShellRouter())
            let first = try await divide(h)
            h.type(" rewritten", at: 15)
            #expect(h.model.autosave.isDirty, "fixture: her typing sits in the debounce")

            let asked = Asked()
            actions.structuralUndo(confirm: { warning in
                asked.warning = warning
                return false        // she cancels
            })
            await settle { spoke(h, "cancelled") || spoke(h, "Undid") }

            #expect(asked.warning == UndoStack.PendingUndoWarning(label: "Divide", bufferCount: 1),
                    "RED ON OLD: the door never asked — her edit was still in the debounce")
            #expect(spoke(h, "cancelled"))
            #expect(!h.model.autosave.isDirty, "her words landed before the question — nothing pending")
            #expect(try row(h, first.take) == "First sentence. rewritten", "her words, on the row")
            #expect(try h.storeSlots().compactMap(\.text) == ["First sentence. rewritten", "Second one."],
                    "the cancel changed nothing")
            #expect(h.session.undoStack.depth == 1)
            #expect(h.session.undoStack.redoDepth == 0)
            await h.flush()
            #expect(try liveTakes(h, block: first.block).map(\.id) == [first.take], "no card")
        }
    }

    /// **(iii) RED ON OLD — ⇧⌥⌘Z, the redo twin.** After an undo, she types in
    /// the restored take and redoes inside the debounce. The old door re-applied
    /// the divide over the row as it stood (no insurance — the row held the
    /// undo's own words), then her pending autosave rescued: her whole typed
    /// paragraph back on the first block — beside a revived second block that
    /// repeats its tail — and the divide's first half a `'conflict'` card. Now
    /// her typing lands first and the re-apply's standing insurance keeps it.
    @Test func aRedoUnderPendingTypingKeepsHerWordsInTheSavepointAndMintsNoCard() async throws {
        try await withEditor(seedBlocks: [Self.seed]) { h in
            let actions = ShellActions(session: h.session, shell: ShellRouter())
            let first = try await divide(h)
            actions.structuralUndo(confirm: { _ in true })
            await settle {
                h.session.undoStack.redoDepth == 1 && spoke(h, "Undid")
            }
            try #require(try h.storeSlots().compactMap(\.text) == [Self.seed])
            try h.reload()

            h.type(" Indeed.", at: 15)
            #expect(h.model.autosave.isDirty, "fixture: her typing sits in the debounce")
            let typed = "First sentence. Indeed. Second one."

            actions.structuralRedo()
            await settle { spoke(h, "Redid") }
            await h.flush()

            #expect(try row(h, first.take) == "First sentence.",
                    "RED ON OLD: her late autosave put her typing back over the redo")
            #expect(try lastQuietSavepoint(h, first.take) == typed,
                    "RED ON OLD: the redo set her words aside with no savepoint")
            #expect(try liveTakes(h, block: first.block).map(\.id) == [first.take],
                    "RED ON OLD: the redo's own words became a 'conflict' card")
            #expect(try h.storeSlots().compactMap(\.text) == ["First sentence.", "Second one."])
            #expect(try h.storeSlots().map(\.blockID) == [first.block, first.second])
        }
    }
}
