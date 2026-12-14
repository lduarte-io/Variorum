//
//  TakesScrollBloomCollapseTests.swift
//  VariorumTests
//
//  VX-786 (Suspected; the probe IS the pin) — a fan bloomed ONLY by
//  follow-the-scroll (R25: fanned and on screen, never in the open set) that
//  collapses to its one take. The open-fan rule (`TakesOpenFanRule.collapsed`)
//  reads the open set, so its collapse door — and the page forgetting that door
//  carries (`forgetPages`, VX-638's fix) — never reaches such a block.
//
//  What the board shows for it, traced: the WASH and the bloom are
//  `isBloomed`, which needs `slot.hasFan`, so a collapsed block stops washing
//  by itself (VX-770's R-B3-3 — the guard half below). Its strip unmounts with
//  the bloom; but its PAGE (`pageOffsets`, both keys) stays in the table, so
//  when the fan regrows (an undo, a new take, another device) the re-born
//  strip — built at its leading edge — wears a caption read from the old page
//  ("2–3 of 3" over cards 1–2: VX-638's symptom, by the road its fix left).
//
//  No mount: the conductor's own road (`adopt` → the collapse sweep), the
//  layout's page table read directly. RED on the pre-fix tree only on the page
//  lines; the wash line is green on both (recorded as the probe's other half).
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-786 — a fan bloomed only by the scroll forgets its page when it collapses", .serialized, .leftWindowsLetGo)
struct TakesScrollBloomCollapseTests {
    @Test func aScrollBloomedFanThatCollapsesForgetsItsPageAndRegrowsAtItsFirst() async throws {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 786))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let post = try session.operations.createPost(title: "a fan the scroll opened")
            var fanned: (block: String, spares: [String])?
            for i in 0..<3 {
                let minted = try session.operations.newBlock(in: post.id, text: "Block \(i + 1).")
                if i == 1 {
                    var spares: [String] = []
                    for n in 0..<2 {
                        let take = try session.operations.branchVariant(minted.block.id, from: minted.variant.id)
                        try session.operations.autosave(take.id, text: "Block 2, way \(n + 2).", charDelta: 4)
                        spares.append(take.id)
                    }
                    fanned = (minted.block.id, spares)
                }
            }
            let (b, spares) = try #require(fanned)
            let postID = post.id
            let projection = { try await db.read { [postID] in try Queries.takesProjection($0, post: postID) } }
            let model = TakesViewModel(session: session, postID: post.id)
            defer { model.teardown() }
            model.landingEnabled = true
            model.adopt(try await projection())
            let slot = { model.projection.slots.first { $0.blockID == b } }
            let rail = TakesBoardLayout.railPageKey(b)

            // Follow-the-scroll ON, her row on screen: the fan blooms by the
            // scroll alone, and she pages its strip and its rail.
            model.followTheScroll = true
            model.rowAppeared(b)
            #expect(slot().map(model.isBloomed) == true, "premise: the scroll blooms the fan")
            #expect(!model.expandedBlocks.contains(b), "premise: never in the open set")
            model.board.stepPage(b, by: 1, limit: 1)
            model.board.setPage(rail, to: 1, limit: 1)
            #expect(model.board.pageOffsets[b] == 1 && model.board.pageOffsets[rail] == 1,
                    "premise: the strip and the rail are paged")

            // The fan collapses to its one take (any road — here two deletes).
            for spare in spares { try session.operations.deleteVariant(spare) }
            model.adopt(try await projection())
            #expect(slot()?.hasFan == false, "fixture: the fan collapsed to one take")
            #expect(slot().map(model.isBloomed) == false,
                    "the wash and the bloom go with the fan (green on both trees: `isBloomed` needs a fan)")
            #expect(model.board.pageOffsets[b] == nil && model.board.pageOffsets[rail] == nil,
                    """
                    a collapsed fan's pages go with it, as a closed fan's do \
                    (red on the pre-fix tree: \(String(describing: model.board.pageOffsets[b])) / \
                    \(String(describing: model.board.pageOffsets[rail])))
                    """)

            // The fan regrows: both deletes undone, her row still on screen.
            _ = try session.undoStack.undo(with: session.operations)
            _ = try session.undoStack.undo(with: session.operations)
            model.adopt(try await projection())
            #expect(slot()?.liveVariantCount == 3 && slot().map(model.isBloomed) == true,
                    "fixture: the fan is back, bloomed by the scroll")
            #expect(model.board.pageOffset(b, limit: 1) == 0 && model.board.pageOffset(rail, limit: 1) == 0,
                    """
                    the re-born strip starts at its first page — its caption over its first cards \
                    (red on the pre-fix tree: the old page's caption, VX-638's symptom)
                    """)
        }
    }
}

nonisolated private func pagedSlot(
    _ id: String, live: Int, gap: Bool = false
) -> Queries.RenderedBlock {
    Queries.RenderedBlock(
        blockID: id, placementID: "p-\(id)", position: "a\(id)",
        variantID: gap ? nil : "v-\(id)", text: gap ? nil : "words",
        activeVariantCount: gap ? 0 : live, liveVariantCount: gap ? 0 : live,
        commentCount: 0, variantLocked: false)
}

@MainActor
@Suite("VX-786 — which kept pages belong to a fan that is gone (TakesOpenFanRule, pure)", .leftWindowsLetGo)
struct TakesStalePagesRuleTests {
    @Test func onlyAPagedBlockHoldingOneTakeLosesItsPage() {
        let slots = [
            pagedSlot("collapsed", live: 1), pagedSlot("fanned", live: 3),
            pagedSlot("unpaged", live: 1), pagedSlot("gap", live: 0, gap: true),
        ]
        let paged: Set<String> = ["collapsed", "fanned", "gap", "left-the-note"]
        #expect(TakesOpenFanRule.stalePages(paged: paged, in: slots) == ["collapsed"],
                "a fan still fanned keeps its page; a gap and a block that left are no evidence")
        #expect(TakesOpenFanRule.stalePages(paged: [], in: slots).isEmpty, "nothing paged, nothing to forget")
    }

    @Test func theLayoutForgetsBothKeysOfAStalePageOnScreenOrOff() {
        let layout = TakesBoardLayout()
        layout.followTheScroll = true
        layout.rowAppeared("a")
        layout.setPage("a", to: 1, limit: 1)
        layout.setPage(TakesBoardLayout.railPageKey("b"), to: 1, limit: 1)
        layout.setPage("c", to: 1, limit: 1)
        #expect(layout.pagedBlockIDs == ["a", "b", "c"], "either key names its block")
        layout.forgetStalePages(["a", "b"])
        #expect(layout.pageOffsets["a"] == nil && layout.pageOffsets[TakesBoardLayout.railPageKey("b")] == nil,
                "both keys go, the on-screen row's included")
        #expect(layout.pageOffsets["c"] == 1, "a page not named stays")
    }
}
