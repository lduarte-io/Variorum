//
//  CanvasUnplaceDragTests.swift
//  VariorumTests
//
//  **A placed Canvas card on its way back to the bank is seen, and the bank
//  lights where the drop will unplace it** (VX-1359).
//
//  THE TRACED MECHANISM: a placed card is drawn moved by its drag INSIDE the
//  board's scroll view, and the bank is that scroll view's sibling right under
//  its edge, so the card was cut away exactly as the pointer entered the bank.
//  And what a release means was asked only in the gesture's end, so nothing
//  could light while the card was held.
//
//  HOW THEY DRIVE: the real gesture, through `CanvasDragRig`, held over a point,
//  and two pictures of the canvas compared (`DropPicture`): what is asked is
//  what is drawn. The bank reports its frame in the canvas's own named space,
//  and the picture is the hosting view's; the canvas fills that view, which
//  `withBoard` requires before anything is read. `held` requires the card in
//  hand before it hands a picture over: a press that took hold of nothing is
//  the rig's miss, and must never read as a card nobody can see.
//
//  WHAT A FAILURE PRINTS: a failed expectation prints the values its call was
//  made with, and a picture is ten million numbers (a minute, and 200 MB of
//  log). So no picture, and no board, stands in a call an expectation makes:
//  the answer is taken first and expected by its name, and what changed is
//  asked for as the box it covers.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@Suite("VX-1359 — a card leaving the board is seen, and the bank lights where it lands", .serialized, .leftWindowsLetGo)
@MainActor
struct CanvasUnplaceDragTests {
    /// A canvas with one card placed and one waiting, the bank open.
    @MainActor
    private struct Board {
        let rig: CanvasDragRig
        let placed: String
        /// The bank, and a point in it clear of its own words and chips.
        let strip: CGRect
        let overTheBank: CGPoint
        /// A point of the board clear of where the placed card rests.
        let overTheBoard = CGPoint(x: 700, y: 260)
        /// Where the two cards are taken hold of, in the window.
        let placedGrip: CGPoint
        let bankedGrip: CGPoint
        /// The canvas at rest.
        let rest: DropPicture

        /// The band right above the pointer that only a chip's top edge reaches: a
        /// chip stands 26 pt above the pointer, a card held by its header 17 (its
        /// shadow, which is no mark at 3 to 1, reaches a little further).
        func aboveTheCard(at point: CGPoint) -> CGRect {
            CGRect(x: point.x - 75, y: point.y - 27, width: 150, height: 8)
        }

        /// What changed within 3 pt of the bank's edge, and nothing further in.
        func edge(of picture: DropPicture, contrast: Double) -> [CGPoint] {
            let inside = strip.insetBy(dx: 3, dy: 3)
            return picture.changes(since: rest, in: strip, contrast: contrast).filter { !inside.contains($0) }
        }

        /// A chip hangs at `point`: its top edge spans the band above the card.
        func chipStands(at point: CGPoint, in picture: DropPicture) -> Bool {
            let line = picture.changes(since: rest, in: aboveTheCard(at: point), contrast: 3)
            return (line.box?.width ?? 0) > 120
        }
    }

    private func withBoard(
        dark: Bool = false, _ body: @MainActor (Board) async throws -> Void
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1359))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let (poolID, placed) = try await session.runner.run { ops -> (String, String) in
                let pool = try ops.createPool(title: "board")
                let placed = try ops.newBlock(in: pool.id, text: "placed card", at: .end).block
                _ = try ops.newBlock(in: pool.id, text: "waiting card", at: .end)
                _ = try ops.setCanvasPosition(container: pool.id, block: placed.id, x: 40, y: 40)
                return (pool.id, placed.id)
            }
            NoteMemoryDefaults.store.set(true, forKey: "canvasBankOpen.\(poolID)")
            defer { NoteMemoryDefaults.store.removeObject(forKey: "canvasBankOpen.\(poolID)") }
            let rig = await CanvasDragRig.mount(session: session, containerID: poolID, cards: 2)
            defer { rig.close() }
            rig.window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
            await rig.settle()

            let strip = rig.model.bankRect
            let whole = rig.hosting.bounds
            try #require(rig.model.bankOpen && rig.model.bankCards.count == 1, "one card waits in the open bank")
            try #require(
                abs(strip.maxY - whole.height) < 1 && abs(strip.width - whole.width) < 1 && strip.minX == 0,
                "the bank stands at the foot of the picture's own space: \(strip) in \(whole)")
            try #require(strip.width > 800 && strip.height > 60, "room to hold a card over the bank: \(strip)")
            let card = rig.cardOrigin(blockID: placed)
            let header = rig.windowPoint(boardX: card.x + 120, boardY: card.y + 17)
            let board = Board(
                rig: rig, placed: placed, strip: strip,
                overTheBank: CGPoint(x: strip.minX + 700, y: strip.midY),
                placedGrip: try #require(header, "the placed card's header is where the board shows it"),
                bankedGrip: rig.windowPointFromSurface(CGPoint(x: strip.minX + 81, y: strip.minY + 52)),
                rest: try DropPicture(rig.hosting))
            try await body(board)
        }
    }

    /// One drag held at `point` (the canvas's own space), then at `next` if there
    /// is one, as drawn at each; let go at `point`.
    ///
    /// `inHand` says the drag has taken hold; the pictures are given only if it
    /// did.
    private func held(
        _ board: Board, from grip: CGPoint, at point: CGPoint, then next: CGPoint? = nil,
        inHand: (DropPicture) -> Bool
    ) async throws -> [DropPicture] {
        let rig = board.rig
        let end = rig.windowPointFromSurface(point)
        func picture() -> DropPicture? {
            rig.pump(0.1)
            return try? DropPicture(rig.hosting)
        }
        var seen: [DropPicture?] = []
        var taken = false
        await rig.drag(
            from: grip, dx: end.x - grip.x, dy: grip.y - end.y, steps: 4,
            started: { picture().map(inHand) ?? false },
            midDrag: {
                let here = picture()
                taken = here.map(inHand) ?? false
                seen.append(here)
                guard let next else { return }
                rig.send(.leftMouseDragged, rig.windowPointFromSurface(next))
                seen.append(picture())
                // Back where it is let go, as a hand gets there.
                rig.send(.leftMouseDragged, end)
                rig.pump(0.1)
            })
        let drawn = seen.compactMap { $0 }
        let holds = next == nil ? 1 : 2
        try #require(drawn.count == holds, "the canvas was drawn at each hold")
        try #require(taken, "the drag took hold of the card: pressed at \(grip) of the window, \(rig.window.frame.size)")
        return drawn
    }

    /// The placed card is in hand: its drag has moved it, and it has not been
    /// let go (a release over the bank puts the move back to none).
    private func placedCardInHand(_ board: Board) -> Bool {
        (board.rig.model.dragOffsets[board.placed] ?? .zero) != .zero
    }

    /// RED ON OLD: over the bank there was neither a card nor a light.
    @Test(arguments: [false, true])
    func aPlacedCardOverTheOpenBankIsSeenAndTheBankLights(dark: Bool) async throws {
        try await withBoard(dark: dark) { board in
            let point = board.overTheBank
            #expect(board.rig.model.dropTarget(atSurface: point) == .bank, "premise: a release here unplaces")
            let picture = try #require(try await held(board, from: board.placedGrip, at: point) { _ in
                placedCardInHand(board)
            }.first)

            let hangs = board.chipStands(at: point, in: picture)
            #expect(hangs, "the card hangs at the pointer")
            let words = CGRect(x: point.x - 70, y: point.y - 22, width: 140, height: 20)
            let worded = picture.changes(since: board.rest, in: words, contrast: 3).box
            #expect(worded != nil, "wearing its words")

            let light = board.edge(of: picture, contrast: 3).box
            #expect(light.map {
                $0.minX < board.strip.minX + 3 && $0.maxX > board.strip.maxX - 3
                    && $0.minY < board.strip.minY + 3 && $0.maxY > board.strip.maxY - 3
            } == true, "the light runs round the whole bank: \(String(describing: light)) of \(board.strip)")

            await board.rig.poll(until: { board.rig.model.bankCards.count == 2 })
            #expect(board.rig.model.bankCards.count == 2, "the release did what the light said")
        }
    }

    /// A guard, green on both sides: over the board the card is its own image,
    /// and the bank says nothing.
    @Test func overTheBoardTheCardIsItsOwnImageAndTheBankIsDark() async throws {
        try await withBoard { board in
            let point = board.overTheBoard
            let target = board.rig.model.dropTarget(atSurface: point)
            #expect(target != .bank && target != .nowhere, "premise: this is the board")
            let picture = try #require(try await held(board, from: board.placedGrip, at: point) { _ in
                placedCardInHand(board)
            }.first)
            let card = CGRect(x: point.x - 110, y: point.y - 10, width: 220, height: 100)
            let moved = picture.changes(since: board.rest, in: card, contrast: 1.01).box
            #expect(moved != nil, "premise: the card itself is at the pointer")
            let second = board.chipStands(at: point, in: picture)
            #expect(!second, "no second image beside it")
            let light = board.edge(of: picture, contrast: 1.01).box
            #expect(light == nil, "the bank is dark")
        }
    }

    /// A guard, green on both sides: a card held over the bank it waits in is
    /// already there, so the release does nothing and nothing lights.
    @Test func aWaitingCardHeldOverItsOwnBankLightsNothing() async throws {
        try await withBoard { board in
            let point = board.overTheBank
            let picture = try #require(try await held(board, from: board.bankedGrip, at: point) {
                board.chipStands(at: point, in: $0)
            }.first)
            let hangs = board.chipStands(at: point, in: picture)
            #expect(hangs, "premise: the chip is in the air")
            let light = board.edge(of: picture, contrast: 1.01).box
            #expect(light == nil, "the bank is dark")
            #expect(board.rig.model.bankCards.count == 1, "and the release changed nothing")
        }
    }

    /// The light and the image end with what they say: when the card is carried
    /// back over the board, and at the release. RED ON OLD at its premise: the old
    /// canvas drew neither.
    @Test func theLightAndTheImageGoWhenTheCardLeavesTheBankAndAtTheRelease() async throws {
        try await withBoard { board in
            let (bank, back) = (board.overTheBank, board.overTheBoard)
            let drawn = try await held(board, from: board.placedGrip, at: bank, then: back) { _ in
                placedCardInHand(board)
            }
            try #require(drawn.count == 2)
            let lit = board.edge(of: drawn[0], contrast: 3).box
            #expect(lit != nil, "premise: over the bank it is lit")
            let hangs = board.chipStands(at: bank, in: drawn[0])
            #expect(hangs, "premise: and the card is seen")
            let stillLit = board.edge(of: drawn[1], contrast: 1.01).box
            #expect(stillLit == nil, "back over the board: dark")
            let stillHangs = drawn[1].changes(since: board.rest, in: board.aboveTheCard(at: bank), contrast: 1.01).box
            #expect(stillHangs == nil, "back over the board: no chip left over the bank")

            await board.rig.poll(until: { board.rig.model.bankCards.count == 2 })
            try #require(board.rig.model.bankCards.count == 2, "let go over the bank, the card is in it")
            await board.rig.settle()
            let after = try DropPicture(board.rig.hosting)
            let left = board.edge(of: after, contrast: 1.01).box
            #expect(left == nil, "the light is out")
            let hanging = after.changes(since: board.rest, in: board.aboveTheCard(at: bank), contrast: 1.01).box
            #expect(hanging == nil, "nothing hangs where it was let go")
        }
    }
}
