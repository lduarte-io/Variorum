//
//  StructuralFlightPerNoteTests.swift
//  VariorumTests
//
//  One structural act lands at a time on a NOTE, whichever of its surfaces
//  began it (`StructuralFlight`). Write and a board on the same note, over one
//  store and one session: an act begun from either refuses a second from the
//  other, freezes the other's panes, and what the other held back for the
//  flight is let go when it lands.
//

import AppKit
import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("One structural act lands at a time on a note, whichever surface began it")
struct StructuralFlightPerNoteTests {
    private static let stillLanding = "Another structural change is still landing."

    /// A board on the note the editor harness holds, its projection in hand.
    private func board(on h: EditorHarness) throws -> TakesViewModel {
        let model = TakesViewModel(session: h.session, postID: h.postID)
        model.adopt(try h.database.read { try Queries.takesProjection($0, post: h.postID) })
        return model
    }

    private func focusFirstBlock(_ board: TakesViewModel, caret: Int) throws -> TakesViewModel.PaneKey {
        let slot = try #require(board.projection.slots.first)
        let key = TakesViewModel.PaneKey(
            columnID: TakesViewModel.takesMainColumnID, blockID: slot.blockID,
            variantID: try #require(slot.variantID))
        board.focus(key)
        board.notePaneSelection(variantID: key.variantID, range: NSRange(location: caret, length: 0))
        return key
    }

    @Test func aBoardsActRefusesOneFromWriteOnTheSameNote() async throws {
        try await withEditor(seedBlocks: ["First sentence. Second one."]) { h in
            let board = try board(on: h)
            board.structuralInFlight = true

            h.textView.setSelectedRange(NSRange(location: 16, length: 0))
            h.model.updateCaretContext()
            await h.model.invokeGesture(.divideAtCursor)

            #expect(h.model.statusMessage == Self.stillLanding)
            #expect(try h.storeSlots().count == 1, "nothing landed behind the board's act")

            board.structuralInFlight = false
            await h.model.invokeGesture(.divideAtCursor)
            #expect(try h.storeSlots().count == 2, "and the same act lands once the board's has")
        }
    }

    @Test func writesActRefusesOneFromABoardAndFreezesItsPanes() async throws {
        try await withEditor(seedBlocks: ["First sentence. Second one.", "Anchor."]) { h in
            let board = try board(on: h)
            let key = try focusFirstBlock(board, caret: 6)
            #expect(board.isPaneLive(key), "live at rest")

            // Write's divide, suspended inside its flight: it cannot advance
            // while this body holds the main actor.
            h.textView.setSelectedRange(NSRange(location: 16, length: 0))
            h.model.updateCaretContext()
            let act = Task { await h.model.invokeGesture(.divideAtCursor) }
            for _ in 0..<200 where !h.model.structuralInFlight { await Task.yield() }
            try #require(h.model.structuralInFlight, "staging must reach the flight")

            #expect(!board.isPaneLive(key),
                    "a key typed here now would save the block's old words over the divide")
            #expect(!board.beginStructuralFlight())
            #expect(board.statusMessage == Self.stillLanding)

            await act.value
            #expect(board.isPaneLive(key), "live again once it has landed")
            #expect(try h.storeSlots().count == 3, "one divide, Write's")
        }
    }

    /// A door looks at the latch, then flushes and reads before it acts; the
    /// act itself takes the latch, so one begun meanwhile elsewhere is never
    /// overlapped, and never ended by the act it refused.
    @Test func anActThatFindsTheLatchTakenAtItsStartLeavesItAlone() async throws {
        try await withEditor(seedBlocks: ["First sentence. Second one."]) { h in
            let writing = try board(on: h)
            let ceremony = try board(on: h)
            let slot = try #require(ceremony.projection.slots.first)
            let variantID = try #require(slot.variantID)
            writing.structuralInFlight = true

            let landed = await ceremony.runDivideDuplicating(
                blockID: slot.blockID, displayedVariantID: variantID, cut: 16)

            #expect(!landed)
            #expect(ceremony.statusMessage == Self.stillLanding)
            #expect(try h.storeSlots().count == 1)
            #expect(h.model.structuralInFlight, "the act still landing keeps its latch")
        }
    }

    /// During another surface's act Write holds back what it would hold back
    /// during its own — a delivery, a seal's editability — and has no flight
    /// end of its own to let them go at.
    @Test func whatWriteHeldBackForABoardsActIsLetGoWhenItLands() async throws {
        try await withEditor(seedBlocks: ["Alpha.", "Beta."]) { h in
            let board = try board(on: h)
            let beta = try #require(try h.storeSlots().last?.variantID)
            board.structuralInFlight = true

            try h.session.operations.autosave(beta, text: "Beta, changed elsewhere.", charDelta: 19)
            try h.session.operations.lockPost(h.postID)
            let (slots, header) = try await h.database.read { [postID = h.postID] db in
                (try Queries.renderPost(db, containerID: postID),
                 try Queries.containerHeader(db, containerID: postID))
            }
            h.model.adoptHeader(header)
            h.model.applyProjection(slots, fromDelivery: true)
            #expect(h.model.hasDeferredProjection, "held while the board's act is landing")
            #expect(h.documentText == "Alpha.\nBeta.")

            board.structuralInFlight = false
            #expect(!h.textView.isEditable, "the seal that arrived meanwhile holds")
            for _ in 0..<2_000 where h.documentText != "Alpha.\nBeta, changed elsewhere." {
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(1))
            }
            #expect(h.documentText == "Alpha.\nBeta, changed elsewhere.")
            #expect(!h.model.hasDeferredProjection)
        }
    }

    @Test func anActOnOneNoteNeverHoldsAnother() async throws {
        try await withEditor(seedBlocks: ["First sentence. Second one."]) { h in
            let other = try h.session.operations.createPost(title: "Another note")
            _ = try h.session.operations.newBlock(in: other.id, text: "Elsewhere.", registeringUndo: false)
            let elsewhere = TakesViewModel(session: h.session, postID: other.id)
            elsewhere.structuralInFlight = true

            h.textView.setSelectedRange(NSRange(location: 16, length: 0))
            h.model.updateCaretContext()
            await h.model.invokeGesture(.divideAtCursor)
            #expect(try h.storeSlots().count == 2)
            #expect(elsewhere.structuralInFlight)
        }
    }
}
