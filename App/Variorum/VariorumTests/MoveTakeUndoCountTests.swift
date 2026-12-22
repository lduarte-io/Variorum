//
//  MoveTakeUndoCountTests.swift
//  VariorumTests
//
//  After ⌥⌘Z of Move Take into a Block Below, Write's "in note" total is the
//  note's true words at once, and the take panel's receipt for the move goes.
//  The sighting's shape: three blocks of 6 + 15 + 6 words, block 1 carrying two
//  more takes; the panel moves its third take into a block below (40), and the
//  structural undo takes it back (27). The sighting read 12 — short by the
//  middle block's whole count: a caret count taken inside the undo's full
//  rewrite against the tiling before it, which the ledger's text-keyed cache
//  kept (the class `WriteWordCountFlipTests` pins for a take flip; the guard
//  in `EditorViewModel.updateCaretContext` is what keeps it out).
//
//  ORACLE: the store's shown texts, counted by `TextMetrics.wordCount`.
//

import AppKit
import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Move Take's undo leaves Write's total and the panel true", .serialized, .leftWindowsLetGo)
struct MoveTakeUndoCountTests {
    static let note = [
        "The river was low that autumn.",
        "We walked the long bank at dusk and counted the herons standing in the shallows.",
        "Nobody spoke on the way home.",
    ]

    private func trueTotal(_ h: EditorHarness) throws -> Int {
        try h.storeSlots().reduce(0) { $0 + TextMetrics.wordCount($1.text ?? "") }
    }

    /// Async polling (TEXTKIT2_NOTES §3's harness fact — a nested run loop runs
    /// no main-queue hop; an `await` does). Bounded.
    private func pumpUntil(_ window: NSWindow?, _ condition: @MainActor () -> Bool) async {
        for _ in 0..<400 {
            if condition() { return }
            window?.displayIfNeeded()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    /// Write in a real window with the app's coordinator (the VX-739 pin's mount).
    private func mountWrite(
        _ h: EditorHarness
    ) throws -> (window: NSWindow, coordinator: EditorSurface.Coordinator) {
        let scrollView = try #require(h.textView.enclosingScrollView)
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 700, height: 600),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = scrollView
        let coordinator = EditorSurface.Coordinator(model: h.model)
        coordinator.install(scrollView: scrollView, textView: h.textView)
        window.orderFrontRegardless()
        window.layoutIfNeeded()
        window.display()
        return (window, coordinator)
    }

    /// Block 1 gets a second and a third take (13 words); the chosen take stays
    /// the first. Returns block 1's id and the third take.
    private func fanBlockOne(_ h: EditorHarness) throws -> (blockID: String, third: String) {
        let ops = h.session.operations
        let blockID = try h.storeSlots()[0].blockID
        let original = try #require(try h.storeSlots()[0].variantID)
        let second = try ops.branchVariant(blockID, from: original)
        try ops.autosave(second.id, text: "The river was low that autumn and the water ran cold.", charDelta: 0)
        let third = try ops.branchVariant(blockID, from: second.id)
        try ops.autosave(
            third.id, text: "The river was low that autumn and the water ran cold by morning.", charDelta: 0)
        try h.reload()
        return (blockID, third.id)
    }

    private func panel(_ h: EditorHarness, _ blockID: String, _ suite: String) throws -> TakesViewModel {
        let defaults = try #require(UserDefaults(suiteName: suite))
        let model = TakesViewModel(session: h.session, postID: h.postID, defaults: defaults)
        model.writePanelBlockID = blockID
        return model
    }

    /// Write's total after the move and after its undo, each against the
    /// oracle. RED on the tree without `updateCaretContext`'s
    /// `suppressEditProcessing` guard: 12 for 27.
    @Test(arguments: [false, true])
    func undoingMoveTakeLeavesWritesTotalTrue(mounted: Bool) async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            var mount: (window: NSWindow, coordinator: EditorSurface.Coordinator)?
            if mounted { mount = try mountWrite(h) }
            defer {
                if let mount {
                    mount.coordinator.uninstall()
                    mount.window.orderOut(nil)
                    mount.window.close()
                }
            }
            let window = mount?.window
            let (blockID, third) = try fanBlockOne(h)
            try #require(h.model.postWordCount == 27, "premise: 6 + 15 + 6")
            h.textView.setSelectedRange(NSRange(location: Self.note[0].utf16.count, length: 0))
            try #require(h.model.caretBlockWordCount == 6, "premise: the caret is in block 1")

            let suite = "u6-panel-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            @MainActor func deliver() throws {
                h.model.applyProjection(try h.storeSlots(), fromDelivery: true)
            }

            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            try #require(try h.storeSlots().count == 4, "premise: the move made the block below")
            try deliver()
            await pumpUntil(window) { h.model.index.entries.count == 4 }
            try #require(h.model.index.entries.count == 4, "premise: Write shows the moved block")
            #expect(h.model.postWordCount == (try trueTotal(h)), "6 + 13 + 15 + 6 after the move")

            #expect(try h.session.undoStack.undo(with: h.session.operations) == "Move Take into a Block")
            try #require(try h.storeSlots().count == 3, "premise: the undo took the block back")
            try deliver()
            await pumpUntil(window) { h.model.index.entries.count == 3 }
            try #require(h.model.index.entries.count == 3, "premise: Write shows the undo")
            #expect(h.model.postWordCount == 27,
                    "6 + 15 + 6 at once — the sighting's \"12w in note\" is this line red")
            #expect(h.model.postWordCount == (try trueTotal(h)))
        }
    }

    /// The Takes bar's total: recounted per projection with no live arm, so
    /// green on both sides by design (a guard, not a red).
    @Test func theTakesBarsNoteTotalIsTrueAfterTheUndo() async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            let (blockID, third) = try fanBlockOne(h)
            let suite = "u6-bar-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            let fresh = { try h.database.read { try Queries.takesProjection($0, post: h.postID) } }
            takes.adopt(try fresh())
            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            takes.adopt(try fresh())
            #expect(TakesBottomBar.wordCounts(for: takes).note == "40w note")
            _ = try h.session.undoStack.undo(with: h.session.operations)
            takes.adopt(try fresh())
            #expect(TakesBottomBar.wordCounts(for: takes).note == "27w note")
        }
    }

    /// The panel's receipt for the move stands while the moved block does and
    /// goes with the undo that takes it back. RED without the receipt's tie to
    /// the block it names: the receipt stays after the undo.
    @Test func thePanelsReceiptForTheMoveGoesWithItsUndo() async throws {
        try await withEditor(seedBlocks: Self.note) { h in
            let (blockID, third) = try fanBlockOne(h)
            let suite = "u6-receipt-\(UUID().uuidString)"
            defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
            let takes = try panel(h, blockID, suite)
            defer { takes.teardown() }
            let fresh = { try h.database.read { try Queries.takesProjection($0, post: h.postID) } }
            takes.adopt(try fresh())
            await takes.moveTakeIntoBlockBelow(blockID: blockID, variantID: third)
            takes.adopt(try fresh())
            try #require(takes.status?.isRefusal == false
                         && takes.status?.text == TakeStructureCopy.movedNote(takes.archivedRoad),
                         "premise: the move's receipt")
            takes.adopt(try fresh())
            #expect(takes.status != nil, "the receipt stands while the moved block does")
            _ = try h.session.undoStack.undo(with: h.session.operations)
            takes.adopt(try fresh())
            #expect(takes.status == nil, "the undo took the block back, so its receipt goes too")
        }
    }
}
