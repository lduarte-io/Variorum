//
//  WriteTakesPanelRoutedTests.swift
//  VariorumTests
//
//  VX-154 (the VX-282 run, U3) — the third pin of the class VX-135 opened and
//  VX-150 widened: while Write's take panel is up, EVERY routed command about
//  a block or a take acts on the PANEL's block, never on Write's caret block
//  beneath the sheet.
//
//  THE MECHANISM (traced in `notes/plans/fixes/vx-282-editor-notes-fixes.md`
//  § U3): the menu bar and ⌘K dispatch through `CommandRouter`'s LIFO handler
//  stack. The panel is the top while it is mounted, but its handler claimed
//  only `.takes(…)`, so ⌘S, comments, callout, copy-all-takes, the take↔block
//  pair, history, origin, delete/archive/insert block and the structural verbs
//  all fell through to Write's `EditorView.handleRouted`, whose arms address
//  Write's CARET — another block entirely when the panel came from a ⑂ badge —
//  and ⌘⇧T swapped the sheet to the caret block's panel.
//
//  The pins drive the real panel over a fanned block that is NOT Write's caret
//  block, with a stand-in for Write's handler registered beneath it that
//  consumes EVERY routed command, exactly as the real one does (the strongest
//  shape for this class — the VX-143 ladder's word). Each asserts against the
//  STORE where the act writes, and against the stand-in's log where it routes.
//  The panel's own model is passed in so a pin can read the request state its
//  acts set (the commit field, the comments and history presentations).
//
//  RED ON OLD where marked (the pins were committed ahead of the fix; the
//  pre-fix product is that commit's). GUARD = green on both sides by design.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Write's take panel — every routed command acts on the panel's block (VX-154)", .serialized)
struct WriteTakesPanelRoutedCommandTests {
    // MARK: - The harness

    private struct Fixture {
        let session: AppSession
        let db: AppDatabase
        let postID: String
        /// Write's caret block in the app — a one-take block the panel is NOT
        /// showing.
        let caretBlockID: String
        let caretVariantID: String
        /// The fanned block the panel shows (opened from its ⑂ badge).
        let panelBlockID: String
        /// The panel block's takes in fan order (asserted against the store);
        /// the first is chosen.
        let takeIDs: [String]
        /// The panel's own model (the pin's road in).
        let model: TakesViewModel
        /// What Write's stand-in consumed beneath the sheet.
        let writeSaw: LockIsolated<[RoutedCommand]>
        /// How many times the panel asked its host to close it.
        let closes: LockIsolated<Int>
        /// What the note's full pane beneath took (`detailBeneath` only): the
        /// history requests the router handed the mounted detail.
        let detailSaw: LockIsolated<[BlockHistoryRequest]>
    }

    private struct TakeRow: Equatable {
        let id: String
        let text: String
        let status: String
    }

    private func pump(_ seconds: TimeInterval = 0.03) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView,
        until predicate: () -> Bool, maxTurns: Int = 40
    ) async {
        for _ in 0..<maxTurns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    private func panelPanes(in view: NSView) -> [PaneTextView] {
        var found: [PaneTextView] = []
        if let pane = view as? PaneTextView,
           pane.identifier?.rawValue.hasPrefix("pane:panel|") == true {
            found.append(pane)
        }
        for sub in view.subviews { found.append(contentsOf: panelPanes(in: sub)) }
        return found
    }

    private func livePanes(in view: NSView) -> [String] {
        panelPanes(in: view).filter(\.isEditable).compactMap {
            $0.identifier?.rawValue.replacingOccurrences(of: "pane:panel|", with: "")
        }
    }

    /// The take whose pane is live in the panel — the ring (nil unless exactly
    /// one pane is live).
    private func ringTake(in view: NSView) -> String? {
        let live = livePanes(in: view)
        return live.count == 1 ? live[0] : nil
    }

    private func takes(_ db: AppDatabase, blockID: String) async throws -> [TakeRow] {
        try await db.read { db in
            try Row.fetchAll(
                db,
                sql: """
                    SELECT id, working_text, status FROM variant
                    WHERE block_id = ? AND deleted_at IS NULL
                    ORDER BY fan_position, id
                    """,
                arguments: [blockID]
            ).map { TakeRow(id: $0["id"], text: $0["working_text"], status: $0["status"]) }
        }
    }

    /// The note's placed blocks, in order, with the text each renders.
    private func page(_ db: AppDatabase, postID: String) async throws
        -> [(blockID: String, text: String)]
    {
        try await db.read { db in
            try Queries.renderPost(db, containerID: postID).map { ($0.blockID, $0.text ?? "") }
        }
    }

    private func blockColumn(
        _ db: AppDatabase, _ column: String, blockID: String
    ) async throws -> String? {
        try await db.read { db in
            try String.fetchOne(
                db, sql: "SELECT \(column) FROM block WHERE id = ?", arguments: [blockID])
        }
    }

    private func commits(_ db: AppDatabase) async throws -> [(variantID: String, message: String?)] {
        try await db.read { db in
            try Row.fetchAll(
                db, sql: "SELECT variant_id, message FROM commit_point ORDER BY created_at, id"
            ).map { ($0["variant_id"], $0["message"]) }
        }
    }

    /// Polls the store (the acts run through the async runner) while the
    /// window keeps settling, until `predicate` holds or the budget runs out.
    private func waitForStore(
        _ window: NSWindow, _ hosting: NSView,
        until predicate: () async throws -> Bool
    ) async throws {
        for _ in 0..<60 {
            if try await predicate() { return }
            await settle(window, hosting, until: { false }, maxTurns: 1)
        }
    }

    /// Mounts the real panel over the fanned block with Write's stand-in
    /// beneath it, runs `body`, and tears both down. `mergedPanelBlock` makes
    /// the panel's block a MERGE result, so it has released originals behind
    /// it (the origin door's positive case).
    /// `detailBeneath` registers the note's post detail with the router the
    /// way Write's host does in the app (`PostDetailView`), its history seam
    /// recording what reaches the full pane beneath the sheet; off, no detail
    /// is mounted — the book Index's shape.
    /// `activeWindow` wires the router's active window the way the shell does
    /// (`WindowRegistry.activeWindowID`), read live, so a pin can make another
    /// window the active one after the panel attached in its own; nil leaves
    /// the router's default (no window wiring — one window).
    private func withPanel(
        seed: UInt64, mergedPanelBlock: Bool = false, detailBeneath: Bool = false,
        exportTo: URL? = nil, activeWindow: LockIsolated<UUID?>? = nil,
        _ body: (Fixture, NSWindow, NSHostingView<WriteTakesPanel>) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            // Write's full-document editor is mounted beneath the sheet in the
            // app — the registry's context says so (the router's own wire).
            session.commandRouter.writeEditorAttached = { true }
            if let activeWindow {
                session.commandRouter.activeWindowID = { activeWindow.value }
            }
            let ops = session.operations
            let post = try ops.createPost(title: "the routed commands post")
            let caret = try ops.newBlock(in: post.id, text: "the caret block — Write's caret is here")
            let panelBlockID: String
            let shownID: String
            if mergedPanelBlock {
                let left = try ops.newBlock(in: post.id, text: "the left half")
                let right = try ops.newBlock(in: post.id, text: "the right half")
                let merged = try ops.merge(left.block.id, right.block.id)
                panelBlockID = merged.block.id
                shownID = merged.variant.id
            } else {
                let fanned = try ops.newBlock(in: post.id, text: "the shown take")
                panelBlockID = fanned.block.id
                shownID = fanned.variant.id
            }
            let second = try ops.branchVariant(panelBlockID, from: shownID)
            try ops.autosave(second.id, text: "the second take", charDelta: 4)
            // A branch lands right AFTER its source in the fan, so the third
            // branches from the second to keep the fan in this order.
            let third = try ops.branchVariant(panelBlockID, from: second.id)
            try ops.autosave(third.id, text: "the third take", charDelta: 4)

            // Write's handler, standing beneath the sheet exactly as
            // `EditorView` registers it: it consumes EVERY routed command (in
            // the app its arms act on the caret block; `.pageFan` and a find
            // with no bar are the only ones the real one declines).
            let writeSaw = LockIsolated<[RoutedCommand]>([])
            let writeToken = session.commandRouter.registerHandler { command in
                writeSaw.withValue { $0.append(command) }
                return true
            }
            defer { session.commandRouter.unregisterHandler(writeToken) }

            let detailSaw = LockIsolated<[BlockHistoryRequest]>([])
            let detailToken: UUID? = detailBeneath
                ? session.commandRouter.registerDetail(
                    postID: post.id, mode: .write, applyMode: { _ in },
                    showBlockHistory: { request in detailSaw.withValue { $0.append(request) } })
                : nil
            defer { detailToken.map { session.commandRouter.unregisterDetail($0) } }

            let model = TakesViewModel(session: session, postID: post.id)
            let closes = LockIsolated(0)
            let fixture = Fixture(
                session: session, db: db, postID: post.id,
                caretBlockID: caret.block.id, caretVariantID: caret.variant.id,
                panelBlockID: panelBlockID, takeIDs: [shownID, second.id, third.id],
                model: model, writeSaw: writeSaw, closes: closes, detailSaw: detailSaw)

            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 800, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.attachedSheet.map { window.endSheet($0) }
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(
                rootView: WriteTakesPanel(
                    session: session, postID: post.id, blockID: panelBlockID,
                    onClose: { closes.withValue { $0 += 1 } }, model: model,
                    exportDestination: exportTo.map { url in { _ in url } }))
            hosting.frame = NSRect(x: 0, y: 0, width: 800, height: 700)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            await settle(window, hosting, until: { panelPanes(in: hosting).count >= 3 })
            #expect(panelPanes(in: hosting).count == 3, "the panel shows the fanned block's three takes")
            #expect(try await takes(db, blockID: panelBlockID).map(\.id) == fixture.takeIDs,
                    "the fixture's fan order is the store's")

            try await body(fixture, window, hosting)
        }
    }

    /// The ring goes into `variantID`'s pane by the real click road.
    private func clickInto(
        _ variantID: String, _ window: NSWindow, _ hosting: NSView
    ) async throws {
        let pane = try #require(panelPanes(in: hosting).first {
            $0.identifier?.rawValue == "pane:panel|\(variantID)"
        })
        pane.onPlainClick?(0)
        await settle(window, hosting, until: { pane.isEditable })
        #expect(pane.isEditable, "the clicked take is the live one — the ring is in it")
    }

    /// The menu item's (and the ⌘K row's) exact act: `router.dispatch`.
    private func press(_ command: RoutedCommand, _ fixture: Fixture) {
        fixture.session.commandRouter.dispatch(command)
    }

    // MARK: - ⌘S (row 1)

    /// RED ON OLD: ⌘S fell through to Write — the stand-in saw it, and the
    /// panel never asked.
    @Test func commitAsksForTheTakeTheRingIsInAndFilesIt() async throws {
        try await withPanel(seed: 1540) { fixture, window, hosting in
            try await clickInto(fixture.takeIDs[1], window, hosting)

            press(.commit, fixture)
            await settle(window, hosting, until: { fixture.model.savepointAsk != nil }, maxTurns: 12)
            #expect(fixture.writeSaw.value.isEmpty,
                    "⌘S is the panel's — Write's caret door never saw it (saw \(fixture.writeSaw.value))")
            let ask = try #require(fixture.model.savepointAsk,
                                   "the panel asked for a name — the commit door's field")
            #expect(ask.targetID == fixture.takeIDs[1], "the ask names the take the ring is in")

            // The field's ⏎ (the popover's onFile is exactly this call).
            await fixture.model.fileSavepoint(named: "vx154")
            var rows: [(variantID: String, message: String?)] = []
            try await waitForStore(window, hosting) {
                rows = try await commits(fixture.db)
                return !rows.isEmpty
            }
            #expect(rows.map(\.variantID) == [fixture.takeIDs[1]],
                    "ONE commit, on the ring's take (\(rows.map(\.variantID)))")
            #expect(rows.first?.message == "vx154", "named as she typed it")
            #expect(!rows.contains { $0.variantID == fixture.caretVariantID },
                    "Write's caret take committed nothing")
        }
    }

    /// RED ON OLD. With no take clicked into, ⌘S commits what the block SHOWS
    /// (PROVISIONAL P-U3-1 — P-VX150-1's rule): the ring moves onto it, so the
    /// take being committed is the one that wears the ring.
    @Test func commitWithNoRingAsksForWhatTheBlockShows() async throws {
        try await withPanel(seed: 1541) { fixture, window, hosting in
            #expect(ringTake(in: hosting) == nil, "nothing clicked into yet")

            press(.commit, fixture)
            await settle(window, hosting, until: {
                fixture.model.savepointAsk != nil && ringTake(in: hosting) != nil
            }, maxTurns: 12)
            #expect(fixture.writeSaw.value.isEmpty,
                    "⌘S is the panel's (saw \(fixture.writeSaw.value))")
            #expect(fixture.model.savepointAsk?.targetID == fixture.takeIDs[0],
                    "the ask names the take the block shows")
            #expect(ringTake(in: hosting) == fixture.takeIDs[0],
                    "the ring moved onto it — the take being committed wears the ring")
        }
    }

    // MARK: - Comments · callout · copy all takes (rows 2–4)

    /// RED ON OLD: the stand-in consumed ⌘⇧' and no sheet came up.
    @Test func commentsOpenOnThePanelsBlockInThePanel() async throws {
        try await withPanel(seed: 1542) { fixture, window, hosting in
            press(.comments, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            #expect(fixture.writeSaw.value.isEmpty,
                    "⌘⇧' is the panel's (saw \(fixture.writeSaw.value))")
            #expect(fixture.model.commentsRequest?.blockID == fixture.panelBlockID,
                    "the comments are the PANEL's block's")
            #expect(window.attachedSheet != nil,
                    "…and the panel presented them (P-2: the door acts where it was pressed)")
        }
    }

    /// RED ON OLD: the frame landed nowhere (the stand-in consumed it).
    @Test func theCalloutFramesThePanelsBlock() async throws {
        try await withPanel(seed: 1543) { fixture, window, hosting in
            press(.callout(.toggle), fixture)
            var framed: String?
            try await waitForStore(window, hosting) {
                framed = try await blockColumn(fixture.db, "presentation", blockID: fixture.panelBlockID)
                return framed != nil
            }
            #expect(framed?.contains(BlockPresentation.calloutKind) == true,
                    "⌥⌘C framed the panel's block (\(framed ?? "nil"))")
            #expect(try await blockColumn(fixture.db, "presentation", blockID: fixture.caretBlockID) == nil,
                    "Write's caret block stays plain")
            #expect(fixture.writeSaw.value.isEmpty, "the callout is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD: the clipboard never received the panel's fan.
    @Test func copyAllTakesCopiesThePanelsFan() async throws {
        let board = NSPasteboard.general
        let saved = board.string(forType: .string)
        defer {
            board.clearContents()
            if let saved { board.setString(saved, forType: .string) }
        }
        board.clearContents()
        board.setString("vx154 sentinel", forType: .string)
        try await withPanel(seed: 1544) { fixture, window, hosting in
            press(.copyAllTakes, fixture)
            var copied = ""
            try await waitForStore(window, hosting) {
                copied = board.string(forType: .string) ?? ""
                return copied != "vx154 sentinel"
            }
            #expect(copied.contains("the second take") && copied.contains("the third take"),
                    "⌘⇧C copied the panel's block's whole fan (\(copied))")
            #expect(!copied.contains("the caret block"), "…never the caret block's")
            #expect(fixture.writeSaw.value.isEmpty, "the copy is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - The take↔block pair (rows 5–6)

    /// RED ON OLD: nothing moved. After the act the ring does NOT land on the
    /// minted block (`parkFocus` hands it a pane the panel never renders) —
    /// the panel's ring never leaves its block.
    @Test func aTakeIntoABlockBelowMovesTheRingsTakeAndTheRingStaysHome() async throws {
        try await withPanel(seed: 1545) { fixture, window, hosting in
            try await clickInto(fixture.takeIDs[1], window, hosting)

            press(.takeToBlockBelow, fixture)
            var blocks: [(blockID: String, text: String)] = []
            try await waitForStore(window, hosting) {
                blocks = try await page(fixture.db, postID: fixture.postID)
                return blocks.count == 3
            }
            #expect(blocks.map(\.text) == [
                "the caret block — Write's caret is here", "the shown take", "the second take",
            ], "the ring's take is now the block right below the PANEL's block (\(blocks.map(\.text)))")
            let rows = try await takes(fixture.db, blockID: fixture.panelBlockID)
            #expect(rows.first { $0.id == fixture.takeIDs[1] }?.status == "archived",
                    "its original is archived on the panel's block (AR-1)")
            #expect(try await takes(fixture.db, blockID: fixture.caretBlockID).count == 1,
                    "Write's caret block is untouched")
            await settle(window, hosting, until: { false }, maxTurns: 10)
            #expect(fixture.model.focusedPane == nil,
                    "the ring did not follow onto the minted block, a pane the panel never renders (\(String(describing: fixture.model.focusedPane)))")
            #expect(fixture.writeSaw.value.isEmpty, "⌥⌘⏎ is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD (the stand-in consumed it). With no take clicked into, ⌥⌘⏎
    /// refuses as the Takes board does (PROVISIONAL P-U3-3 — ⌘⇧A's precedent:
    /// an act that takes a take OUT of the fan needs the ring).
    @Test func aTakeIntoABlockBelowWithNoRingRefusesAndMovesNothing() async throws {
        try await withPanel(seed: 1546) { fixture, window, hosting in
            press(.takeToBlockBelow, fixture)
            await settle(window, hosting, until: { fixture.model.status != nil }, maxTurns: 12)
            #expect(fixture.model.status?.isRefusal == true,
                    "the panel refused, in the panel (\(fixture.model.status?.text ?? "nil"))")
            let blockCount = try await page(fixture.db, postID: fixture.postID).count
            let fan = try await takes(fixture.db, blockID: fixture.panelBlockID)
            #expect(blockCount == 2, "no block was minted")
            #expect(fan.allSatisfy { $0.status == "active" }, "no take left the fan")
            #expect(fixture.writeSaw.value.isEmpty, "never handed to Write (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD.
    @Test func allTakesIntoBlocksActsOnThePanelsBlock() async throws {
        try await withPanel(seed: 1547) { fixture, window, hosting in
            press(.takesToBlocks, fixture)
            var blocks: [(blockID: String, text: String)] = []
            try await waitForStore(window, hosting) {
                blocks = try await page(fixture.db, postID: fixture.postID)
                return blocks.count == 4
            }
            #expect(blocks.map(\.text) == [
                "the caret block — Write's caret is here", "the shown take",
                "the second take", "the third take",
            ], "the panel's block's other takes became the blocks below it (\(blocks.map(\.text)))")
            #expect(try await takes(fixture.db, blockID: fixture.caretBlockID).count == 1,
                    "Write's caret block is untouched")
            #expect(fixture.writeSaw.value.isEmpty, "⌥⇧⌘⏎ is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - History · origin (rows 7–8)

    /// RED ON OLD. No post detail is mounted here (the book Index's shape);
    /// the panel presents History & Lineage as its own sheet — with a detail
    /// beneath too (`historyOpensOverThePanelNotInTheNotesPaneBeneath`).
    @Test func blockHistoryOpensForThePanelsBlock() async throws {
        try await withPanel(seed: 1548) { fixture, window, hosting in
            press(.showBlockHistory, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "History is the PANEL's block's")
            #expect(window.attachedSheet != nil, "…presented by the panel where no inspector exists")
            #expect(fixture.writeSaw.value.isEmpty, "History is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD. The panel's block is a merge; its released originals open
    /// in its History pane, as the origin door does everywhere.
    @Test func originOpensThePanelsBlocksOriginals() async throws {
        try await withPanel(seed: 1549, mergedPanelBlock: true) { fixture, window, hosting in
            press(.showOriginBlock, fixture)
            // VX-827 U3b — A JUSTIFIED PIN EDIT (G2's ruling): the origin door
            // opens the panel's block's surface on its LINEAGE face, the
            // original selected, through the history doors' own slot.
            await settle(window, hosting, until: { fixture.model.blockHistoryRequest != nil }, maxTurns: 20)
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "the origin door opened the PANEL's block's History & Lineage")
            if case .lineage(let original?)? = fixture.model.blockHistoryRequest?.opening {
                #expect(original != fixture.panelBlockID, "…on the Lineage face, an original selected")
            } else {
                Issue.record("the origin door opens the Lineage face with the original selected")
            }
            #expect(fixture.writeSaw.value.isEmpty, "the origin door is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - History & Lineage over the panel (R-982-4)

    /// RED ON OLD. Write's host mounts the note's post detail beneath the
    /// sheet, so the router's history road ACCEPTS — and the old panel asked
    /// it first: History & Lineage opened in the note's full pane BENEATH the
    /// panel, where nothing showed while the panel was up. Over the panel the
    /// surface opens as the panel's own sheet, for the panel's block, on the
    /// take the ring is in; back returns to the panel with the ring where it
    /// was and the keyboard back in its pane.
    @Test func historyOpensOverThePanelNotInTheNotesPaneBeneath() async throws {
        try await withPanel(seed: 1571, detailBeneath: true) { fixture, window, hosting in
            let second = fixture.takeIDs[1]
            try await clickInto(second, window, hosting)
            let ringPane = try #require(panelPanes(in: hosting).first {
                $0.identifier?.rawValue == "pane:panel|\(second)"
            })
            #expect(window.firstResponder === ringPane, "fixture: the ring's pane holds the keyboard")

            press(.showBlockHistory, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            #expect(fixture.detailSaw.value.isEmpty,
                    "RED ON OLD: History went to the note's full pane beneath the sheet (saw \(fixture.detailSaw.value.map(\.blockID)))")
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "RED ON OLD: the panel's block's History is what opens")
            #expect(fixture.model.blockHistoryRequest?.focusedVariantID == second,
                    "RED ON OLD: on the take the ring is in")
            #expect(window.attachedSheet != nil, "RED ON OLD: the surface is a sheet over the panel")
            #expect(fixture.writeSaw.value.isEmpty, "History is the panel's (saw \(fixture.writeSaw.value))")

            // Back — the surface's own road (`onBack` clears the request).
            fixture.model.blockHistoryRequest = nil
            await settle(window, hosting, until: { window.attachedSheet == nil }, maxTurns: 20)
            #expect(window.attachedSheet == nil, "back took the surface away")
            #expect(ringTake(in: hosting) == second, "the ring is where it was")
            #expect(fixture.model.focusedPane?.variantID == second, "…in the panel's model too")
            #expect(window.firstResponder === ringPane, "the keyboard is back in the ring's pane")
        }
    }

    /// RED ON OLD. The origin door asked the router first too: the Lineage
    /// face opened in the note's full pane beneath the sheet. Over the panel
    /// it opens as the panel's sheet, the original selected.
    @Test func theOriginDoorOpensOverThePanelNotInTheNotesPaneBeneath() async throws {
        try await withPanel(seed: 1572, mergedPanelBlock: true, detailBeneath: true) { fixture, window, hosting in
            press(.showOriginBlock, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            #expect(fixture.detailSaw.value.isEmpty,
                    "RED ON OLD: the Lineage face went to the note's full pane beneath the sheet")
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "RED ON OLD: the panel's block's History & Lineage is what opens")
            if case .lineage(let original?)? = fixture.model.blockHistoryRequest?.opening {
                #expect(original != fixture.panelBlockID, "…on the Lineage face, an original selected")
            } else {
                Issue.record("RED ON OLD: the origin door opens the Lineage face over the panel")
            }
            #expect(window.attachedSheet != nil, "RED ON OLD: the surface is a sheet over the panel")
            #expect(fixture.writeSaw.value.isEmpty, "the origin door is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - The panel's own history door (R-982-6)

    /// The panel's source as CODE lines — line comments dropped, so a comment
    /// that names a door never stands in for the door (a source pin matches
    /// code).
    private static func panelCode() throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
        let source = try String(
            contentsOf: root.appending(path: "Variorum/Core/Views/WriteTakesPanel.swift"),
            encoding: .utf8)
        return source.split(separator: "\n", omittingEmptySubsequences: false)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n")
    }

    /// RED ON OLD: the panel drew no history door of its own — the only
    /// "history" word in sight was Write's bottom bar BENEATH the panel's
    /// window-modal sheet, which no click reaches. The panel's header row
    /// carries the word itself (R-982-6), before "Open Takes mode", in the
    /// voice's chrome (the bars' own door
    /// style, the word from its one home), drawn only while the panel shows a
    /// live block — the gone face draws no door that could not act (P-2) —
    /// and declared as the act's `.surface` door (P-1). ORACLE for the press:
    /// a SwiftUI button cannot be pressed in-process (no accessibility nodes
    /// without an assistive client), so the pin reads the header's code for
    /// the door and its action, then runs that action — the bars' pins' shape
    /// — on a panel opened from ANOTHER block's badge with the note's full
    /// pane registered beneath: the surface opens over the panel, for the
    /// panel's block, on the take the ring is in, and nothing beneath sees it.
    @Test func theHeadersHistoryDoorOpensHistoryOverThePanelForThePanelsBlock() async throws {
        let code = try Self.panelCode()
        let body = try #require(code.range(of: "var body: some View {"), "the panel's body")
        let scroll = try #require(
            code.range(of: "ScrollView {", range: body.upperBound..<code.endIndex), "the cards' scroll")
        let header = code[body.upperBound..<scroll.lowerBound]
        let door = header.range(of: "Button(tokens.chromeLabel(BlockHistoryPath.doorLabel))")
        #expect(door != nil, "RED ON OLD: the header draws the history word from its one home")
        if let door {
            let afterDoor = header[door.upperBound...]
            #expect(afterDoor.prefix(200).contains("model.requestBlockHistory(blockID: blockID)"),
                    "the door's act is the panel's block's history road")
            #expect(afterDoor.prefix(400).contains(".buttonStyle(VoicedButtonStyle(tokens: tokens))"),
                    "…in the voice's chrome, the bars' own door style")
            let openTakes = header.range(of: "Button(\"Open Takes mode\")")
            #expect(openTakes.map { door.upperBound <= $0.lowerBound } == true,
                    "…before \"Open Takes mode\"")
            // Drawn only with a live block: the door sits inside the header's
            // `if slot != nil {` (the braces opened there are still open at it).
            if let gate = header.range(of: "if slot != nil {", options: .backwards,
                                       range: header.startIndex..<door.lowerBound) {
                var depth = 1
                for character in header[gate.upperBound..<door.lowerBound] {
                    if character == "{" { depth += 1 }
                    if character == "}" { depth -= 1 }
                }
                #expect(depth > 0, "the door is drawn only while the panel shows a live block")
            } else {
                Issue.record("the door is drawn only while the panel shows a live block (no slot gate)")
            }
        }
        #expect(WriteTakesPanel.surfaceCapabilities.contains(.showBlockHistory),
                "RED ON OLD: the panel declares the door it renders (P-1)")
        #expect(CapabilityRegistry.capability(.showBlockHistory).doors.contains(.surface),
                "RED ON OLD: …as the act's inline `.surface` door")

        try await withPanel(seed: 1575, detailBeneath: true) { fixture, window, hosting in
            let second = fixture.takeIDs[1]
            try await clickInto(second, window, hosting)
            fixture.model.requestBlockHistory(blockID: fixture.panelBlockID)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "the panel's block's History & Lineage opens")
            #expect(fixture.model.blockHistoryRequest?.focusedVariantID == second,
                    "…on the take the ring is in")
            #expect(window.attachedSheet != nil, "…as a sheet over the panel")
            #expect(fixture.detailSaw.value.isEmpty,
                    "the note's full pane beneath saw nothing (saw \(fixture.detailSaw.value.map(\.blockID)))")
            #expect(fixture.writeSaw.value.isEmpty, "nothing reached Write (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - ⌘K over the panel (R-982-3; A-982-8 · A-982-9 · A-982-10)
    //
    // THE MECHANISM: ⌘K's palette is the WINDOW's (`RootView` composes it),
    // presented as a sheet on the window. With the take panel up, Write's
    // window already holds the panel's sheet, so the palette queued behind it
    // and appeared only once the panel closed (VX-154's walk, O-6). Now the
    // window's ONE decision (`PaletteAdoption.adopt`) offers the composed
    // palette to the panel attached in that window, which presents it over
    // itself; a row picked there is held until the palette's sheet has gone
    // (the panel's `onDismiss`), then runs. These pins drive the decision with
    // the window's own function, a real `PaletteModel` and the real
    // `CommandPaletteView`; RED ON OLD where marked (the decision never
    // offered: the palette was the window's own sheet).

    /// The palette as the window composes it for the panel: a real model
    /// listing `rows`, offered through the window's one decision. Returns the
    /// decision, the model, and the pick deferral the composed view holds.
    /// `rootPaletteOpen` is the window's own flag (`RootView.paletteOpen`) —
    /// a pin that asks twice carries it across, as the window does.
    private func offerPalette(
        _ fixture: Fixture, rows: [(title: String, action: @MainActor () -> Void)],
        rootPaletteOpen: Bool = false
    ) async -> (presentation: PalettePresentation, model: PaletteModel, deferPick: PalettePickDeferral?) {
        let palette = PaletteModel(session: fixture.session)
        palette.commands = rows
        await palette.refresh()
        var held: PalettePickDeferral?
        let presentation = PaletteAdoption.adopt(
            router: fixture.session.commandRouter, window: nil, rootPaletteOpen: rootPaletteOpen
        ) { deferPick in
            held = deferPick
            return AnyView(CommandPaletteView(model: palette, onOpen: { _, _ in }, deferPick: deferPick))
        }
        return (presentation, palette, held)
    }

    /// A row picked as the palette's own doors pick it (⏎ and a click share
    /// `CommandPaletteView.pick`), through the deferral the composed view holds.
    private func pickRow(
        _ verb: String, _ offer: (presentation: PalettePresentation, model: PaletteModel,
                                 deferPick: PalettePickDeferral?)
    ) throws {
        let item = try #require(offer.model.items.first { $0.title == verb }, "the palette lists \(verb)")
        CommandPaletteView.pick(
            item, model: offer.model, onOpen: { _, _ in }, onLand: nil, onSearchLibrary: nil,
            deferPick: offer.deferPick)
    }

    /// ⎋ on the palette's sheet: `cancelOperation:` from the sheet's first
    /// responder — the palette's field editor once its field holds the sheet's
    /// keyboard — which is what the key's binding sends. ORACLE: the pins read
    /// what follows the dismissal, never how the sheet took the command.
    private func escape(_ sheet: NSWindow, _ window: NSWindow, _ hosting: NSView) async {
        for _ in 0..<20 where !(sheet.firstResponder is NSTextView) {
            await settle(window, hosting, until: { false }, maxTurns: 1)
        }
        let cancel = #selector(NSResponder.cancelOperation(_:))
        if let editor = sheet.firstResponder as? NSTextView {
            editor.doCommand(by: cancel)
        } else {
            _ = sheet.firstResponder?.tryToPerform(cancel, with: nil)
        }
    }

    /// ONE palette, the window's: the panel's code names neither the palette's
    /// model nor its view — what it is handed is a rendered view and an opaque
    /// closure — and its attachment records how to present one. RED ON OLD by
    /// the last line only (the rest guards the ownership rule).
    @Test func thePanelPresentsTheWindowsPaletteAndNeverHoldsIt() throws {
        let code = try Self.panelCode()
        #expect(!code.contains("PaletteModel"), "the panel never names the palette's model")
        #expect(!code.contains("CommandPaletteView("), "…nor builds the palette's view")
        let handed = PaletteOverPanel(view: AnyView(EmptyView()), afterDismiss: {})
        #expect(Mirror(reflecting: handed).children.compactMap(\.label) == ["id", "view", "afterDismiss"],
                "what a panel is handed: an id, a rendered view and an opaque closure")
        #expect(code.contains("attachWriteTakesPanel(presentPalette:"),
                "RED ON OLD: the panel's attachment records how to present a palette over it")
    }

    /// Exactly one presenter, decided once at the request from the router's
    /// state (A-982-8): no panel → the window's own sheet, as before; a panel
    /// attached in THIS window → over the panel, its presenter called once;
    /// ⌘K while a palette is up → nothing; another window's ⌘K never reaches
    /// this panel (A-982-9); a declining panel leaves the window's own road
    /// (A-982-10); a panel leaving under its palette takes the fact with it.
    @Test func onePresenterDecidedOnceAtTheRequestFromTheRoutersState() {
        let router = CommandRouter()
        let here = UUID()
        let elsewhere = UUID()
        router.activeWindowID = { here }
        func adopt(_ window: UUID, rootOpen: Bool = false) -> PalettePresentation {
            PaletteAdoption.adopt(router: router, window: window, rootPaletteOpen: rootOpen) { _ in
                AnyView(EmptyView())
            }
        }
        func handed() -> PaletteOverPanel { PaletteOverPanel(view: AnyView(EmptyView()), afterDismiss: {}) }

        #expect(!router.presentPaletteOverWriteTakesPanel(handed(), inWindow: here), "no panel: nothing answers")
        #expect(adopt(here) == .root, "no panel: the window opens its own sheet, as before")
        #expect(adopt(here, rootOpen: true) == .alreadyUp, "⌘K with the window's palette up does nothing")

        var taken = 0
        let panel = router.attachWriteTakesPanel(presentPalette: { _ in
            taken += 1
            return true
        })
        #expect(adopt(here) == .overPanel, "RED ON OLD: the panel attached in this window presents it")
        #expect(taken == 1, "RED ON OLD: its presenter was called once (\(taken))")
        #expect(router.paletteOverWriteTakesPanel(inWindow: here), "RED ON OLD: the router knows a palette is up over the panel")
        #expect(adopt(here) == .alreadyUp, "RED ON OLD: ⌘K while it is up does nothing")
        router.writeTakesPanelPaletteDismissed(panel)
        #expect(!router.paletteOverWriteTakesPanel(inWindow: here), "its dismissal clears the fact")

        #expect(adopt(elsewhere) == .root, "another window's ⌘K opens that window's own sheet")
        #expect(taken == 1, "RED ON OLD: …and never asks this panel (\(taken))")

        let busy = router.attachWriteTakesPanel(presentPalette: { _ in false })
        #expect(adopt(here) == .root, "a panel that declines leaves the window's own sheet")
        #expect(!router.paletteOverWriteTakesPanel(inWindow: here), "…and no palette is up over a panel")
        router.detachWriteTakesPanel(busy)

        #expect(router.presentPaletteOverWriteTakesPanel(handed(), inWindow: here), "the panel takes it again")
        #expect(taken == 2, "RED ON OLD: its second presentation (\(taken))")
        router.detachWriteTakesPanel(panel)
        #expect(!router.paletteOverWriteTakesPanel(inWindow: here), "a panel leaving under its palette takes the fact with it")
        #expect(!router.presentPaletteOverWriteTakesPanel(handed(), inWindow: here), "…and nothing answers")
        #expect(adopt(here) == .root, "the window's own sheet again")
    }

    /// RED ON OLD. "A palette is up over a take panel" was one app-wide fact,
    /// read as if it were the asking window's: with a palette up over a panel
    /// in one window (the book Index's panel outlives its window losing key),
    /// ⌘K in another window did nothing and that window's sidebar field drove
    /// nothing. ORACLE: router-level — a palette over a panel is up in THAT
    /// panel's window only; the window's ⌘K and its field read the same answer
    /// (`PaletteAdoption.paletteIsUp`); two windows' palettes over their own
    /// panels stand and go independently.
    @Test func aPaletteOverAPanelIsUpOnlyInItsOwnWindow() {
        let router = CommandRouter()
        let here = UUID()
        let elsewhere = UUID()
        let active = LockIsolated<UUID?>(here)
        router.activeWindowID = { active.value }
        func adopt(_ window: UUID) -> PalettePresentation {
            PaletteAdoption.adopt(router: router, window: window, rootPaletteOpen: false) { _ in
                AnyView(EmptyView())
            }
        }
        func isUp(_ window: UUID) -> Bool {
            PaletteAdoption.paletteIsUp(router: router, window: window, rootPaletteOpen: false)
        }

        let panel = router.attachWriteTakesPanel(presentPalette: { _ in true })
        #expect(adopt(here) == .overPanel, "fixture: the palette is up over the panel in its own window")
        #expect(isUp(here), "…so that window's ⌘K and its field see it up")
        #expect(adopt(here) == .alreadyUp, "⌘K again in that window does nothing")
        #expect(!isUp(elsewhere), "RED ON OLD: in another window no palette is up")
        #expect(adopt(elsewhere) == .root, "RED ON OLD: another window's ⌘K opens that window's own sheet")

        active.setValue(elsewhere)
        let other = router.attachWriteTakesPanel(presentPalette: { _ in true })
        #expect(adopt(elsewhere) == .overPanel,
                "RED ON OLD: the other window's own panel takes that window's palette")
        #expect(adopt(here) == .alreadyUp, "the first window's palette still stands there")
        router.writeTakesPanelPaletteDismissed(panel)
        #expect(!isUp(here), "the first window's palette has gone")
        #expect(isUp(elsewhere), "RED ON OLD: the other window's palette still stands")
        router.writeTakesPanelPaletteDismissed(other)
        #expect(!isUp(elsewhere), "…until its own dismissal")
        router.detachWriteTakesPanel(panel)
        router.detachWriteTakesPanel(other)
    }

    /// The rows are the window's rows, and a routed act picked over the panel
    /// is the PANEL's, run only once the palette has gone: Divide… (grey under
    /// the panel) speaks the panel's line; Delete Block deletes the panel's
    /// block, never Write's caret block. RED ON OLD: the decision never
    /// offered, so no palette came up over the panel.
    @Test func aRowPickedOverThePanelActsOnThePanelsBlockOnceThePaletteHasGone() async throws {
        try await withPanel(seed: 1576) { fixture, window, hosting in
            let rows = ShellActions(session: fixture.session, shell: ShellRouter()).paletteEntries()

            let divide = await offerPalette(fixture, rows: rows)
            try #require(divide.presentation == .overPanel,
                         "RED ON OLD: the palette opens over the panel (\(divide.presentation))")
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let first = try #require(window.attachedSheet, "the palette is a sheet over the panel")
            let greyLine = WriteTakesPanel.actsInTheNoteNote
            try pickRow(CapabilityRegistry.capability(.divide).verb, divide)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.model.status?.text != greyLine, "nothing acts while the palette is up")
            await escape(first, window, hosting)
            await settle(window, hosting, until: {
                window.attachedSheet == nil && fixture.model.status?.text == greyLine
            }, maxTurns: 40)
            #expect(window.attachedSheet == nil, "the palette has gone")
            #expect(fixture.model.status?.text == WriteTakesPanel.actsInTheNoteNote,
                    "Divide… speaks the panel's grey line (\(fixture.model.status?.text ?? "nil"))")
            #expect(!fixture.session.commandRouter.paletteOverWriteTakesPanel(inWindow: nil), "the dismissal cleared the fact")

            let delete = await offerPalette(fixture, rows: rows)
            try #require(delete.presentation == .overPanel, "a second ⌘K opens over the panel again")
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let second = try #require(window.attachedSheet)
            try pickRow(CapabilityRegistry.capability(.deleteBlock).verb, delete)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(try await blockColumn(fixture.db, "deleted_at", blockID: fixture.panelBlockID) == nil,
                    "nothing is deleted while the palette is up")
            await escape(second, window, hosting)
            var deletedAt: String?
            try await waitForStore(window, hosting) {
                deletedAt = try await blockColumn(fixture.db, "deleted_at", blockID: fixture.panelBlockID)
                return deletedAt != nil
            }
            #expect(deletedAt != nil, "Delete Block deleted the PANEL's block once the palette had gone")
            #expect(try await blockColumn(fixture.db, "deleted_at", blockID: fixture.caretBlockID) == nil,
                    "Write's caret block stands")
            #expect(fixture.writeSaw.value.isEmpty, "nothing reached Write (saw \(fixture.writeSaw.value))")
        }
    }

    /// THE SEQUENCING POINT: an act that presents a surface of the panel's own
    /// (History & Lineage) is asked for only once the palette's sheet has gone
    /// — never while a sheet is still up, where it would collide — and it
    /// opens over the panel, for the panel's block, on the ring's take. RED ON
    /// OLD: no palette over the panel at all.
    @Test func blockHistoryPickedOverThePanelOpensOverThePanelOnceThePaletteHasGone() async throws {
        try await withPanel(seed: 1577, detailBeneath: true) { fixture, window, hosting in
            let second = fixture.takeIDs[1]
            try await clickInto(second, window, hosting)
            let offer = await offerPalette(
                fixture, rows: ShellActions(session: fixture.session, shell: ShellRouter()).paletteEntries())
            try #require(offer.presentation == .overPanel,
                         "RED ON OLD: the palette opens over the panel (\(offer.presentation))")
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let palette = try #require(window.attachedSheet)
            try pickRow(CapabilityRegistry.capability(.showBlockHistory).verb, offer)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.model.blockHistoryRequest == nil, "nothing is asked for while the palette is up")
            #expect(window.attachedSheet === palette, "…and the palette is what stands over the panel")

            await escape(palette, window, hosting)
            await settle(window, hosting, until: {
                fixture.model.blockHistoryRequest != nil && window.attachedSheet != nil
                    && window.attachedSheet !== palette
            }, maxTurns: 40)
            #expect(fixture.model.blockHistoryRequest?.blockID == fixture.panelBlockID,
                    "History & Lineage is the panel's block's")
            #expect(fixture.model.blockHistoryRequest?.focusedVariantID == second, "…on the ring's take")
            #expect(window.attachedSheet != nil && window.attachedSheet !== palette,
                    "…a sheet over the panel, presented after the palette had gone")
            #expect(fixture.detailSaw.value.isEmpty, "the note's full pane beneath saw nothing")
            #expect(fixture.writeSaw.value.isEmpty, "nothing reached Write (saw \(fixture.writeSaw.value))")
        }
    }

    /// An act that leaves takes the panel away with Write — only once the
    /// palette has gone — and leaves nothing behind: no sheet, the panel's
    /// handler off the stack, the grey fact and the palette fact cleared, no
    /// presenter answering. The leaving row's body stands in for a navigation
    /// (the panel's host goes on the next turn, as Write's does). RED ON OLD:
    /// no palette over the panel at all.
    @Test func aLeavingRowTakesThePanelAwayOnlyOnceThePaletteHasGone() async throws {
        try await withPanel(seed: 1578) { fixture, window, hosting in
            let router = fixture.session.commandRouter
            let leave = "Go elsewhere (the walk's Go to Library)"
            let goElsewhere: @MainActor () -> Void = { @MainActor [weak window] in
                Task { @MainActor in window?.contentView = NSView() }
            }
            let offer = await offerPalette(fixture, rows: [(leave, goElsewhere)])
            try #require(offer.presentation == .overPanel,
                         "RED ON OLD: the palette opens over the panel (\(offer.presentation))")
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let palette = try #require(window.attachedSheet)
            try pickRow(leave, offer)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(router.writeTakesPanelAttached, "the panel stands while the palette is up")

            await escape(palette, window, hosting)
            await settle(window, hosting, until: { !router.writeTakesPanelAttached }, maxTurns: 40)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(!router.writeTakesPanelAttached, "the panel left with its host")
            #expect(window.attachedSheet == nil, "no sheet is left behind")
            #expect(router.handlerCount == 1, "only Write's stand-in is on the stack (\(router.handlerCount))")
            #expect(!router.paletteOverWriteTakesPanel(inWindow: nil), "the palette fact is cleared")
            let next = PaletteAdoption.adopt(router: router, window: nil, rootPaletteOpen: false) { _ in
                AnyView(EmptyView())
            }
            #expect(next == .root, "no presenter answers: the next ⌘K is the window's own sheet")
        }
    }

    /// Closing the palette returns the keyboard to the panel: the ring's pane
    /// is the panel window's first responder after ⎋, and a key typed then
    /// lands in that take. RED ON OLD: no palette over the panel at all.
    @Test func escapeLeavesTheKeyboardInTheRingsPane() async throws {
        try await withPanel(seed: 1579) { fixture, window, hosting in
            let second = fixture.takeIDs[1]
            try await clickInto(second, window, hosting)
            let ringPane = try #require(panelPanes(in: hosting).first {
                $0.identifier?.rawValue == "pane:panel|\(second)"
            })
            #expect(window.firstResponder === ringPane, "fixture: the ring's pane holds the keyboard")

            let offer = await offerPalette(fixture, rows: [])
            try #require(offer.presentation == .overPanel,
                         "RED ON OLD: the palette opens over the panel (\(offer.presentation))")
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let palette = try #require(window.attachedSheet)
            #expect(window.firstResponder === ringPane,
                    "a sheet over the panel leaves the panel's own first responder as it was")

            await escape(palette, window, hosting)
            await settle(window, hosting, until: { window.attachedSheet == nil }, maxTurns: 40)
            #expect(window.attachedSheet == nil, "⎋ took the palette away")
            #expect(window.firstResponder === ringPane, "the keyboard is back in the ring's pane")
            let typed = try #require(window.firstResponder as? NSTextView, "a text view holds the keyboard")
            typed.insertText("q", replacementRange: typed.selectedRange())
            await fixture.session.autosave(forPost: fixture.postID).flushNow()
            let stored = try await takes(fixture.db, blockID: fixture.panelBlockID)
                .first { $0.id == second }?.text ?? ""
            #expect(stored.contains("q"), "the key landed in the ring's take (stored \(stored.debugDescription))")
        }
    }

    /// RED ON OLD (P-982-4). ⌘K pressed while the panel presents
    /// a sheet of its own (History & Lineage here): the panel HOLDS the one
    /// palette offered and presents it over itself once that sheet has gone;
    /// the window opens nothing. On old the panel declined, so the window
    /// opened its own sheet — which waited behind the panel — and from then
    /// every ⌘K over the bare panel found the window's palette up and did
    /// nothing. ORACLE: the window's own flag (`RootView.paletteOpen`) is
    /// carried across both halves exactly as the window sets it — true once
    /// the decision answers `.root`.
    @Test func aPanelPresentingItsOwnSheetHoldsThePaletteUntilThatSheetHasGone() async throws {
        try await withPanel(seed: 1580) { fixture, window, hosting in
            let router = fixture.session.commandRouter
            var rootOpen = false
            @MainActor func commandK() async -> PalettePresentation {
                let offered = await offerPalette(fixture, rows: [], rootPaletteOpen: rootOpen)
                if offered.presentation == .root { rootOpen = true }
                return offered.presentation
            }
            press(.showBlockHistory, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let history = try #require(window.attachedSheet, "fixture: History & Lineage is over the panel")

            let held = await commandK()
            #expect(held == .overPanel,
                    "RED ON OLD: the panel holds the palette and the window opens nothing (\(held))")
            #expect(router.paletteOverWriteTakesPanel(inWindow: nil), "RED ON OLD: one palette is held over the panel")
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(window.attachedSheet === history, "History stays up; the palette waits for it")
            let again = await commandK()
            #expect(again == .alreadyUp, "⌘K again while it waits does nothing (\(again))")

            fixture.model.blockHistoryRequest = nil
            await settle(window, hosting, until: {
                window.attachedSheet != nil && window.attachedSheet !== history
            }, maxTurns: 40)
            let palette = window.attachedSheet
            #expect(palette != nil && palette !== history,
                    "RED ON OLD: once History has gone, the held palette is over the panel")
            if let palette, palette !== history {
                await escape(palette, window, hosting)
                await settle(window, hosting, until: { window.attachedSheet == nil }, maxTurns: 40)
            }
            #expect(window.attachedSheet == nil, "nothing is left over the panel")
            #expect(!router.paletteOverWriteTakesPanel(inWindow: nil), "the palette's dismissal cleared the fact")

            let next = await commandK()
            #expect(next == .overPanel, "RED ON OLD: a later ⌘K over the bare panel opens over it (\(next))")
            if next == .overPanel {
                await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
                if let shown = window.attachedSheet { await escape(shown, window, hosting) }
                await settle(window, hosting, until: { window.attachedSheet == nil }, maxTurns: 20)
            }
        }
    }

    /// P-982-4's other half: a palette held while the panel presents its own
    /// sheet is DROPPED if the panel closes first — its host goes (a
    /// navigation takes Write) with History still over it. ORACLE: the held
    /// palette's fact goes with the panel (⌘K is never left dead), no palette
    /// appears as it leaves, and the next ⌘K is the window's own. RED ON OLD
    /// by its first two lines (the panel declined; nothing was held).
    @Test func aHeldPaletteIsDroppedWhenThePanelClosesFirst() async throws {
        try await withPanel(seed: 1585) { fixture, window, hosting in
            let router = fixture.session.commandRouter
            press(.showBlockHistory, fixture)
            await settle(window, hosting, until: { window.attachedSheet != nil }, maxTurns: 20)
            let history = try #require(window.attachedSheet, "fixture: History & Lineage is over the panel")
            let held = await offerPalette(fixture, rows: [])
            #expect(held.presentation == .overPanel,
                    "RED ON OLD: the panel holds the palette (\(held.presentation))")
            #expect(router.paletteOverWriteTakesPanel(inWindow: nil), "RED ON OLD: one palette is held over the panel")

            window.contentView = NSView()
            await settle(window, hosting, until: { !router.writeTakesPanelAttached }, maxTurns: 40)
            await settle(window, hosting, until: { false }, maxTurns: 6)
            #expect(!router.writeTakesPanelAttached, "fixture: the panel left with its host")
            #expect(!router.paletteOverWriteTakesPanel(inWindow: nil), "the held palette went with the panel")
            #expect(window.attachedSheet == nil || window.attachedSheet === history,
                    "no palette appeared as the panel left")
            let next = PaletteAdoption.adopt(router: router, window: nil, rootPaletteOpen: false) { _ in
                AnyView(EmptyView())
            }
            #expect(next == .root, "no presenter answers: the next ⌘K is the window's own sheet")
        }
    }

    // MARK: - File ▸ Export Block (A-982-2)

    /// RED ON OLD. File ▸ Export Block as Markdown… (`ShellActions.exportCaretBlock`,
    /// the menu item's exact act) read the block under Write's caret straight
    /// off the editor router, beside the routed road, so the panel never saw
    /// it: in the app it exported Write's CARET block from under the sheet;
    /// here, with no Write editor model mounted, the old door finds no caret
    /// and refuses — either way, not the panel's block. ORACLE: the file holds
    /// the panel's block's export (its shown take) and nothing of the caret
    /// block, and Write's stand-in saw nothing.
    @Test func exportBlockExportsThePanelsBlock() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vx320-\(UUID().uuidString).md")
        defer { try? FileManager.default.removeItem(at: url) }
        try await withPanel(seed: 1573, exportTo: url) { fixture, window, hosting in
            ShellActions(session: fixture.session, shell: ShellRouter()).exportCaretBlock()
            for _ in 0..<60 where !FileManager.default.fileExists(atPath: url.path) {
                await settle(window, hosting, until: { false }, maxTurns: 1)
            }
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            #expect(text.contains("the shown take"), "RED ON OLD: the export is the panel's block's (read \(text.debugDescription))")
            #expect(!text.contains("the caret block"), "nothing of Write's caret block")
            #expect(fixture.session.status.current?.kind != .refusal,
                    "RED ON OLD: the door refused (\(fixture.session.status.current?.text ?? ""))")
            #expect(fixture.writeSaw.value.isEmpty, "the export is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - Export Block lands her typing first (VX-1181)

    /// RED ON OLD. Export Block read the block's stored rows with no flush, so
    /// words she had just typed — still in the note's autosave debounce — were
    /// missing from the file. Export Note lands the note's typing first
    /// (`NoteExport.export`); the block's export now does the same.
    /// ORACLE: she types into the panel's shown take (the take the export
    /// renders) through its live pane, and within the real 500 ms debounce the
    /// menu's exact act exports the panel's block — the file holds her words.
    /// RACES the debounce on the old door: a loaded host that lets the
    /// debounce land her words before the export reads can fake a green.
    @Test func exportBlockLandsHerTypingInThePanelsTakeFirst() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vx1181-panel-\(UUID().uuidString).md")
        defer { try? FileManager.default.removeItem(at: url) }
        try await withPanel(seed: 1581, exportTo: url) { fixture, window, hosting in
            let shown = fixture.takeIDs[0]
            try await clickInto(shown, window, hosting)
            let pane = try #require(panelPanes(in: hosting).first {
                $0.identifier?.rawValue == "pane:panel|\(shown)"
            })
            pane.setSelectedRange(NSRange(location: (pane.string as NSString).length, length: 0))
            pane.insertText(", and her last words", replacementRange: pane.selectedRange())
            #expect(fixture.session.hasPendingAutosave, "fixture: her typing sits in the debounce")

            ShellActions(session: fixture.session, shell: ShellRouter()).exportCaretBlock()
            for _ in 0..<60 where !FileManager.default.fileExists(atPath: url.path) {
                await settle(window, hosting, until: { false }, maxTurns: 1)
            }
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            #expect(text.contains("the shown take, and her last words"),
                    "RED ON OLD: the file holds what she typed (read \(text.debugDescription))")
            #expect(fixture.session.status.current?.kind != .refusal,
                    "the export spoke no refusal (\(fixture.session.status.current?.text ?? ""))")
            await fixture.session.flushExistingAutosave(forPost: fixture.postID)
        }
    }

    /// RED ON OLD. Write's own road (File ▸ Export Block with no panel up)
    /// runs the same one body, `ShellActions.exportBlock`, for the block under
    /// the caret. ORACLE: her typing on that block recorded in the note's ONE
    /// coordinator, as Write's keystroke leaves it, still in the debounce; the
    /// body exports the caret's block — the file holds her words. Races the
    /// debounce on the old door, as above.
    @Test func exportBlockForWritesCaretBlockLandsHerTypingFirst() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vx1181-caret-\(UUID().uuidString).md")
        defer { try? FileManager.default.removeItem(at: url) }
        try await withPanel(seed: 1582) { fixture, window, hosting in
            let base = "the caret block — Write's caret is here"
            let typed = base + ", and what she typed after it"
            let coordinator = fixture.session.autosave(forPost: fixture.postID)
            defer { fixture.session.releaseAutosave(forPost: fixture.postID) }
            coordinator.record(
                variantID: fixture.caretVariantID, text: typed, charDelta: 30, basedOn: base)
            #expect(coordinator.isDirty, "fixture: her typing sits in the debounce")

            await ShellActions.exportBlock(
                session: fixture.session, postID: fixture.postID,
                blockID: fixture.caretBlockID, destination: { _ in url })
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            #expect(text.contains(typed),
                    "RED ON OLD: the file holds what she typed (read \(text.debugDescription))")
            await coordinator.flushNow()
        }
    }

    // MARK: - ⌃⌘↑ / ⌃⌘↓ under the panel (P-982-1)

    /// RED ON OLD. The block-jump pair's rule read only "a Write editor is
    /// attached", so with the panel up both menu items stayed live. The panel
    /// fact greys them — registry data, the nine verbs' wrap; with the panel
    /// down every answer is unchanged.
    @Test func theBlockJumpsAreGreyOnlyWhileThePanelIsUp() {
        var write = CapabilityContext()
        write.writeEditorAttached = true
        var panelUp = write
        panelUp.writeTakesPanelAttached = true
        for id in [CapabilityID.previousBlock, .nextBlock] {
            #expect(CapabilityRegistry.isEnabled(id, in: write), "\(id) is live in Write")
            #expect(!CapabilityRegistry.isEnabled(id, in: CapabilityContext()),
                    "\(id) is grey with no Write editor, as before")
            #expect(!CapabilityRegistry.isEnabled(id, in: panelUp),
                    "RED ON OLD: \(id) is grey while the panel is up")
        }
    }

    /// RED ON OLD. With the panel up the menu's own read greys both items, and
    /// a block jump that reaches the router anyway — the menu's act
    /// (`ShellActions.jumpToAdjacentBlock`) from a stale item, any road past
    /// the grey — is the panel's: consumed with the grey verbs' line in the
    /// panel, never handed to Write beneath the sheet. ORACLE: the old act
    /// called the caret editor directly, so no line spoke (and in the app
    /// Write's caret moved beneath the sheet; the harness mounts no Write
    /// editor model, so the caret itself is the walk's row).
    @Test func aBlockJumpPastTheGreyIsThePanelsAndSpeaksItsLine() async throws {
        try await withPanel(seed: 1574) { fixture, window, hosting in
            for id in [CapabilityID.previousBlock, .nextBlock] {
                #expect(!fixture.session.commandRouter.isEnabled(id),
                        "RED ON OLD: \(id)'s menu item is grey while the panel is up")
            }
            let actions = ShellActions(session: fixture.session, shell: ShellRouter())
            actions.jumpToAdjacentBlock(1)
            actions.jumpToAdjacentBlock(-1)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.model.status?.text == WriteTakesPanel.actsInTheNoteNote,
                    "RED ON OLD: the panel says the grey verbs' line (\(fixture.model.status?.text ?? "nil"))")
            #expect(fixture.model.status?.isRefusal == true, "RED ON OLD: …as a refusal")
            #expect(fixture.writeSaw.value.isEmpty, "nothing reached Write (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - A panel left up in a window she is not in (A-982-11)
    //
    // The book Index's take panel survives its window losing key (the book is
    // mounted in read-cheap panes too, and nothing closes the Index's sheet),
    // so its routed handler stays on the app-wide stack and its attachment
    // stays on the router. The pins attach the panel while its own window is
    // the active one (the badge's click made it key), then make ANOTHER window
    // the active one, as her click into that window does.

    /// RED ON OLD. File ▸ Export Block pressed in another window walked past
    /// that window's own surface (Write answers false by design) to the
    /// lingering panel, which exported ITS block — another note's block, not
    /// the one she was in. ORACLE: in another window the panel lets the
    /// command pass — the handler beneath it receives it (in the app the door
    /// then takes that window's caret road) — and no file is written from the
    /// panel's block; back in its own window the panel exports its block as
    /// before.
    @Test func exportBlockInAnotherWindowIsNotThePanels() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vx982-m1-\(UUID().uuidString).md")
        defer { try? FileManager.default.removeItem(at: url) }
        let panelWindow = UUID()
        let active = LockIsolated<UUID?>(panelWindow)
        try await withPanel(seed: 1583, exportTo: url, activeWindow: active) { fixture, window, hosting in
            let actions = ShellActions(session: fixture.session, shell: ShellRouter())
            active.setValue(UUID())
            actions.exportCaretBlock()
            for _ in 0..<40 where !FileManager.default.fileExists(atPath: url.path) {
                await settle(window, hosting, until: { false }, maxTurns: 1)
            }
            let leaked = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            #expect(!FileManager.default.fileExists(atPath: url.path),
                    "RED ON OLD: the panel in another window exported its own block (read \(leaked.debugDescription))")
            #expect(fixture.writeSaw.value == [.exportBlock],
                    "RED ON OLD: the panel let it pass to the surface beneath (saw \(fixture.writeSaw.value))")

            let passed = fixture.writeSaw.value.count
            active.setValue(panelWindow)
            actions.exportCaretBlock()
            for _ in 0..<60 where !FileManager.default.fileExists(atPath: url.path) {
                await settle(window, hosting, until: { false }, maxTurns: 1)
            }
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            #expect(text.contains("the shown take"),
                    "in its own window the panel exports its block (read \(text.debugDescription))")
            #expect(fixture.writeSaw.value.count == passed,
                    "…and nothing passes beneath it there (saw \(fixture.writeSaw.value))")
        }
    }

    /// ⌃⌘↑ / ⌃⌘↓ in another window. ORACLE: while the panel is up both items
    /// are grey in EVERY window — the panel's grey is app-wide, since which
    /// window she is in is not always known while a sheet holds the keyboard
    /// (A-982-13) — and a jump that reaches the router anyway in another
    /// window passes the panel to the surface beneath it. RED ON OLD by its
    /// last two lines (the lingering panel consumed the jump with its line);
    /// its grey lines in the other window are red on a window-scoped grey.
    @Test func aBlockJumpInAnotherWindowIsNotThePanels() async throws {
        let panelWindow = UUID()
        let active = LockIsolated<UUID?>(panelWindow)
        try await withPanel(seed: 1584, activeWindow: active) { fixture, window, hosting in
            let router = fixture.session.commandRouter
            for id in [CapabilityID.previousBlock, .nextBlock] {
                #expect(!router.isEnabled(id), "fixture: \(id) is grey in the panel's own window")
            }
            active.setValue(UUID())
            for id in [CapabilityID.previousBlock, .nextBlock] {
                #expect(!router.isEnabled(id), "\(id) is grey in another window too")
            }
            ShellActions(session: fixture.session, shell: ShellRouter()).jumpToAdjacentBlock(1)
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.model.status?.text != WriteTakesPanel.actsInTheNoteNote,
                    "RED ON OLD: the panel in another window took the jump with its line")
            #expect(fixture.writeSaw.value == [.adjacentBlock(1)],
                    "RED ON OLD: the jump passed the panel to the surface beneath (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD (A-982-12). Outside its own window the panel answered every
    /// routed command but Export Block and the block jumps: with the grey now
    /// the active window's, a verb pressed in a window whose surface claims no
    /// routed command (the inline editors) walked down to the lingering panel
    /// and heard its line about a panel she cannot see — and its block arms
    /// acted on ANOTHER note's block. ORACLE: with another window active,
    /// every command dispatched passes the panel to the surface beneath it,
    /// the panel speaks no line, opens nothing and deletes nothing; back in
    /// its own window it answers again.
    @Test func outsideItsWindowThePanelAnswersNoRoutedCommand() async throws {
        let panelWindow = UUID()
        let active = LockIsolated<UUID?>(panelWindow)
        try await withPanel(seed: 1586, activeWindow: active) { fixture, window, hosting in
            let router = fixture.session.commandRouter
            active.setValue(UUID())
            let commands: [RoutedCommand] = [
                .structural(.divide), .insertBlockBelow, .showBlockHistory, .deleteBlock,
            ]
            for command in commands { router.dispatch(command) }
            await settle(window, hosting, until: { false }, maxTurns: 6)
            #expect(fixture.writeSaw.value == commands,
                    "RED ON OLD: every command passed the panel to the surface beneath (saw \(fixture.writeSaw.value))")
            #expect(fixture.model.status?.text == nil,
                    "RED ON OLD: the panel spoke no line (\(fixture.model.status?.text ?? "nil"))")
            #expect(fixture.model.blockHistoryRequest == nil, "RED ON OLD: the panel opened nothing")
            var deletedAt: String?
            try await waitForStore(window, hosting) {
                deletedAt = try await blockColumn(fixture.db, "deleted_at", blockID: fixture.panelBlockID)
                return deletedAt != nil
            }
            #expect(deletedAt == nil, "RED ON OLD: the panel's block — another note's, from there — stands")

            let passed = fixture.writeSaw.value.count
            active.setValue(panelWindow)
            router.dispatch(.structural(.divide))
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.model.status?.text == WriteTakesPanel.actsInTheNoteNote,
                    "in its own window the panel answers again (\(fixture.model.status?.text ?? "nil"))")
            #expect(fixture.writeSaw.value.count == passed,
                    "…and nothing passes beneath it there (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD. The panel fact was "a panel is attached in the ACTIVE
    /// window", and the registry learns the active window only from a root
    /// window's own becoming key — a sheet holding the keyboard can leave it
    /// naming another window, where the wrapped verbs then went live and a
    /// structural verb fell to that window's Write. The fact is app-wide
    /// (A-982-13). ORACLE: router-level — a panel attached while its own
    /// window was active, then ANOTHER window the active one: the fact holds
    /// and the eleven wrapped verbs are grey there exactly as in the panel's
    /// own window; live again once the panel detaches.
    @Test func aTakePanelInAnyWindowGreysTheWrappedVerbsEverywhere() {
        let router = CommandRouter()
        router.writeEditorAttached = { true }
        let panelWindow = UUID()
        let active = LockIsolated<UUID?>(panelWindow)
        router.activeWindowID = { active.value }
        let wrapped: [CapabilityID] = [
            .divide, .divideWithCeremony, .extract, .makeBlock, .merge, .mergeWithCeremony,
            .deleteInEveryTake, .insertBlockBelow, .addBlockAtEnd, .previousBlock, .nextBlock,
        ]
        for id in wrapped {
            #expect(router.isEnabled(id), "fixture: \(id) is live with no panel")
        }
        let panel = router.attachWriteTakesPanel()
        for id in wrapped {
            #expect(!router.isEnabled(id), "fixture: \(id) is grey in the panel's own window")
        }
        active.setValue(UUID())
        #expect(router.currentContext().writeTakesPanelAttached,
                "RED ON OLD: another window is the active one, and the fact still holds")
        for id in wrapped {
            #expect(!router.isEnabled(id), "RED ON OLD: \(id) is grey in that window too")
        }
        router.detachWriteTakesPanel(panel)
        #expect(!router.currentContext().writeTakesPanelAttached, "detached: no panel anywhere")
        for id in wrapped {
            #expect(router.isEnabled(id), "\(id) is live once the panel has gone")
        }
    }

    // MARK: - Delete · archive the block (rows 9–10)

    /// RED ON OLD. The panel's block goes, the panel shows its own gone face,
    /// and the ring — parked on the survivor by the board's arm — does NOT
    /// land on a block the panel never renders.
    @Test func deleteBlockDeletesThePanelsBlockAndTheRingNeverLeavesIt() async throws {
        try await withPanel(seed: 1550) { fixture, window, hosting in
            try await clickInto(fixture.takeIDs[1], window, hosting)

            press(.deleteBlock, fixture)
            var deletedAt: String?
            try await waitForStore(window, hosting) {
                deletedAt = try await blockColumn(fixture.db, "deleted_at", blockID: fixture.panelBlockID)
                return deletedAt != nil
            }
            #expect(deletedAt != nil, "the PANEL's block was deleted")
            #expect(try await blockColumn(fixture.db, "deleted_at", blockID: fixture.caretBlockID) == nil,
                    "Write's caret block stands")
            await settle(window, hosting, until: { panelPanes(in: hosting).isEmpty })
            #expect(panelPanes(in: hosting).isEmpty, "the panel shows its gone face")
            await settle(window, hosting, until: { false }, maxTurns: 10)
            #expect(fixture.model.focusedPane == nil,
                    "the ring did not land on the survivor (\(String(describing: fixture.model.focusedPane)))")
            #expect(fixture.writeSaw.value.isEmpty, "Delete Block is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    /// RED ON OLD.
    @Test func archiveBlockArchivesThePanelsBlock() async throws {
        try await withPanel(seed: 1551) { fixture, window, hosting in
            press(.archiveBlock, fixture)
            var archivedAt: String?
            try await waitForStore(window, hosting) {
                archivedAt = try await blockColumn(fixture.db, "archived_at", blockID: fixture.panelBlockID)
                return archivedAt != nil
            }
            #expect(archivedAt != nil, "the PANEL's block was archived")
            #expect(try await blockColumn(fixture.db, "archived_at", blockID: fixture.caretBlockID) == nil,
                    "Write's caret block stays")
            #expect(fixture.writeSaw.value.isEmpty, "Archive Block is the panel's (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - The verbs that act where she writes (rows 11–14)

    /// RED ON OLD: every door was live and every command fell to Write. While
    /// the panel is up these are GREY by the registry's data (P-1/P-2), and a
    /// dispatch that reaches the panel anyway is consumed with the panel's
    /// line — never handed to Write's caret.
    @Test func theWriteVerbsAreGreyWhileThePanelIsUpAndNeverReachTheCaret() async throws {
        try await withPanel(seed: 1552) { fixture, window, hosting in
            let grey: [(CapabilityID, RoutedCommand)] = [
                (.divide, .structural(.divide)),
                (.divideWithCeremony, .structural(.divideWithCeremony)),
                (.extract, .structural(.extract)),
                (.makeBlock, .structural(.makeBlock)),
                (.merge, .structural(.merge)),
                (.mergeWithCeremony, .structural(.mergeWithCeremony)),
                (.deleteInEveryTake, .deleteInEveryTake),
                (.insertBlockBelow, .insertBlockBelow),
                (.addBlockAtEnd, .addBlockAtEnd),
            ]
            for (id, _) in grey {
                #expect(!fixture.session.commandRouter.isEnabled(id),
                        "\(id) is grey while the panel is up")
            }
            for (_, command) in grey {
                press(command, fixture)
            }
            await settle(window, hosting, until: { false }, maxTurns: 8)
            #expect(fixture.writeSaw.value.isEmpty,
                    "none reached Write's caret (saw \(fixture.writeSaw.value))")
            #expect(fixture.model.status?.isRefusal == true,
                    "the panel said so, in the panel (\(fixture.model.status?.text ?? "nil"))")
            let blockCount = try await page(fixture.db, postID: fixture.postID).count
            #expect(blockCount == 2, "no block was cut, joined or added")
        }
    }

    // MARK: - ⌘⇧T (row 15)

    /// RED ON OLD: ⌘⇧T reached Write, whose arm swaps the sheet to the CARET
    /// block's panel. Now it closes the panel — the toggle's close half
    /// (PROVISIONAL P-U3-4).
    @Test func showTakesClosesThePanel() async throws {
        try await withPanel(seed: 1553) { fixture, window, hosting in
            press(.takes(.toggleFan), fixture)
            #expect(fixture.closes.value == 1, "⌘⇧T asked the host to close the panel")
            #expect(fixture.writeSaw.value.isEmpty,
                    "Write's caret door never saw ⌘⇧T — no swap to the caret block (saw \(fixture.writeSaw.value))")
        }
    }

    // MARK: - The rider: the archive receipt names the panel's own list

    /// RED ON OLD: the receipt named the Takes board's "archived · n"
    /// disclosure, which the panel does not have — its list is headed
    /// "archived takes".
    @Test func theArchiveReceiptNamesThePanelsOwnList() async throws {
        try await withPanel(seed: 1554) { fixture, window, hosting in
            try await clickInto(fixture.takeIDs[1], window, hosting)
            press(.takes(.archive), fixture)
            await settle(window, hosting, until: { fixture.model.status != nil }, maxTurns: 30)
            let receipt = fixture.model.status?.text ?? ""
            #expect(fixture.model.status?.isRefusal == false, "a receipt (\(receipt))")
            #expect(receipt.contains("archived takes"),
                    "it names the list the panel shows (\(receipt))")
            #expect(!receipt.contains("archived \u{B7} n"),
                    "…not the board's disclosure the panel does not have")
        }
    }

    // MARK: - What still belongs to Write (GUARDS — green on both sides by design)

    /// The NOTE-scoped commands reach Write: the note is the same note either
    /// way (VX-150's ruling for ⌘⇧L, kept and widened to the note family).
    @Test func theNoteCommandsStillReachWrite() async throws {
        try await withPanel(seed: 1555) { fixture, window, hosting in
            let note: [RoutedCommand] = [
                .toggleSeal, .saveNoteVersion, .showNoteVersions, .showNoteTray,
                .takes(.saveLens), .takes(.closeAll), .find(.show),
            ]
            for command in note { press(command, fixture) }
            #expect(fixture.writeSaw.value == note,
                    "the note's commands are Write's (saw \(fixture.writeSaw.value))")
        }
    }

    /// The lifecycle: when the panel closes, every command it answered is
    /// Write's again, and the grey lifts.
    @Test func whenThePanelClosesEveryCommandIsWritesAgain() async throws {
        try await withPanel(seed: 1556) { fixture, window, hosting in
            window.contentView = NSView()
            await settle(window, hosting, until: { false }, maxTurns: 4)
            #expect(fixture.session.commandRouter.isEnabled(.divide),
                    "with the panel gone, Divide is live again")
            #expect(fixture.session.commandRouter.isEnabled(.insertBlockBelow),
                    "…and New Block Below")
            let claimed: [RoutedCommand] = [
                .commit, .comments, .callout(.toggle), .copyAllTakes, .takeToBlockBelow,
                .takesToBlocks, .showBlockHistory, .showOriginBlock, .deleteBlock, .archiveBlock,
                .structural(.divide), .insertBlockBelow, .takes(.toggleFan),
            ]
            for command in claimed { press(command, fixture) }
            #expect(fixture.writeSaw.value == claimed,
                    "after the panel closes the commands are Write's again (saw \(fixture.writeSaw.value))")
        }
    }
}
