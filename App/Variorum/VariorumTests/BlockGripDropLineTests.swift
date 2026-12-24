//
//  BlockGripDropLineTests.swift
//  VariorumTests
//
//  **Write's block grip lights its bar only where the drop will move the block**
//  (VX-1391; the rule is `ReorderDropRule`, the boards' own).
//
//  THE TRACED MECHANISM: the decoration controller drew the bar at whichever
//  boundary between blocks was nearest the pointer (`BlockDecor.dropBoundary`)
//  and never compared it with the block being dragged. A boundary changes at a
//  block's middle, so from the middle of the block above to the middle of the
//  block below the bar stood on one of the block's own two edges, where a drop
//  moves nothing. The release there already wrote nothing: only the line was
//  false. On a sealed note no drop moves anything, and the bar stood everywhere.
//
//  HOW THEY DRIVE: Write's real text view in a window, the real model and the
//  real controller, seams on so that every grip shows. A grip is handed mouse
//  events directly (nothing is posted), so its own way from the window's space
//  to the text view's is in the drive. The rows, the grips and the points are
//  all in the text view's own space. In this dressing the bar is the only
//  `DecorRectView` the page can hold (no callout, no indicator, no selection),
//  which each test asks of the page at rest.
//

import AppKit
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

/// A four-block note in Write, its grips showing.
@MainActor
private final class GripWorld {
    let h: EditorHarness
    private let window: NSWindow
    private let controller: BlockDecorOverlayController
    private var state = BlockDecor.State()

    init(_ h: EditorHarness) throws {
        self.h = h
        window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 900, height: 600),
            styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = try #require(h.textView.enclosingScrollView)
        controller = BlockDecorOverlayController(model: h.model, textView: h.textView)
        h.model.decorSink = { [weak self] state in
            self?.state = state
            self?.controller.render(state)
        }
        window.orderFrontRegardless()
        pump()
        var appearance = EditorAppearance()
        appearance.seamsVisible = true
        h.model.appearance = appearance
        h.model.pushDecorationsToSink()
        pump()
        try #require(rows.count == 4, "the four blocks stand on the page: \(rows)")
        try #require(state.frames.map(\.entryIndex) == [0, 1, 2, 3])
        #expect(bars.isEmpty, "at rest the page holds no bar, and nothing a bar could be taken for")
    }

    func close() {
        controller.uninstall()
        window.orderOut(nil)
        window.close()
    }

    private func pump(_ seconds: TimeInterval = 0.05) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// The blocks as the page shows them, first to last.
    var rows: [CGRect] { state.frames.map(\.frame) }

    private var bars: [CGRect] {
        h.textView.subviews.compactMap { ($0 as? DecorRectView)?.frame }
    }

    /// A height at which a drop lands right before `boundary` (4: at the end).
    func height(of boundary: Int) -> CGFloat {
        switch boundary {
        case 0: rows[0].midY - 1
        case 1, 2, 3: (rows[boundary - 1].maxY + rows[boundary].minY) / 2
        default: rows[3].maxY + 10
        }
    }

    /// One grip's drag: down, held at each height in turn, released at the last.
    /// Answers the bar as it stood at each hold, nil for none.
    @discardableResult
    func drag(_ index: Int, through heights: [CGFloat]) throws -> [CGRect?] {
        let grips = h.textView.subviews.compactMap { $0 as? DragHandleView }
        let grip = try #require(
            grips.first { rows[index].minY <= $0.frame.midY && $0.frame.midY <= rows[index].maxY },
            "block \(index + 1) shows its grip: \(grips.map(\.frame)) beside \(rows)")
        let x = grip.frame.midX
        grip.mouseDown(with: try event(.leftMouseDown, at: CGPoint(x: x, y: grip.frame.midY)))
        var held: [CGRect?] = []
        for y in heights {
            grip.mouseDragged(with: try event(.leftMouseDragged, at: CGPoint(x: x, y: y)))
            #expect(bars.count <= 1, "one drag, one bar at most")
            held.append(bars.first)
        }
        let last = try #require(heights.last)
        grip.mouseUp(with: try event(.leftMouseUp, at: CGPoint(x: x, y: last)))
        #expect(bars.isEmpty, "the release takes the bar down")
        return held
    }

    /// The bar as it stood at one height, the block then brought home and let go.
    func bar(_ index: Int, heldAt y: CGFloat) throws -> CGRect? {
        try drag(index, through: [y, rows[index].midY]).first ?? nil
    }

    private func event(_ type: NSEvent.EventType, at point: CGPoint) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(
            with: type, location: h.textView.convert(point, to: nil), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
    }

    func order() throws -> [String] {
        try h.storeSlots().map(\.blockID)
    }

    /// The release's act runs in a task of its own: waits for `done`, or a moment.
    func wait(until done: () throws -> Bool, for limit: Duration) async throws {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: limit)
        while try !done(), clock.now < deadline {
            await Task.yield()
            try await Task.sleep(for: .milliseconds(5))
        }
    }
}

@MainActor
private func withGrips(_ body: @MainActor (GripWorld) async throws -> Void) async throws {
    try await withEditor(seedBlocks: ["One.", "Two.", "Three.", "Four."]) { h in
        let world = try GripWorld(h)
        defer { world.close() }
        try await body(world)
    }
}

@MainActor
@Suite("VX-1391 — Write's grip lights its bar only where the drop moves the block", .serialized, .leftWindowsLetGo)
struct BlockGripDropLineTests {
    /// RED ON OLD: a bar at every one of the own slot's places.
    @Test func theBarIsDarkOverTheBlocksOwnSlot() async throws {
        try await withGrips { world in
            let rows = world.rows
            let slot: [(String, CGFloat)] = [
                ("its own line", rows[1].midY),
                ("its upper edge", rows[1].minY + 1),
                ("its lower edge", rows[1].maxY - 1),
                ("just under the middle of the block above", rows[0].midY + 1),
                ("just over the middle of the block below", rows[2].midY - 1),
            ]
            for (place, y) in slot {
                #expect(try world.bar(1, heldAt: y) == nil, "block two held at \(place): a drop there moves nothing")
            }
            #expect(try world.bar(0, heldAt: rows[0].minY - 10) == nil, "the first block above itself")
            #expect(try world.bar(3, heldAt: rows[3].maxY + 40) == nil, "the last block below itself")

            // One slot further, either way, the bar stands.
            let above = try world.bar(1, heldAt: rows[0].midY - 1)
            #expect(above.map { $0.midY < rows[0].minY } == true, "above the first block: \(String(describing: above))")
            let below = try world.bar(1, heldAt: rows[2].midY + 1)
            #expect(below.map { rows[2].midY < $0.midY && $0.midY < rows[3].midY } == true,
                    "between the third and the fourth: \(String(describing: below))")
        }
    }

    /// RED ON OLD: brought home, the bar moved to the block's own edge.
    @Test func aLitBarGoesOutWhenTheBlockIsBroughtHome() async throws {
        try await withGrips { world in
            let rows = world.rows
            let held = try world.drag(1, through: [rows[2].midY + 1, rows[1].midY, rows[0].midY - 1, rows[1].midY])
            try #require(held.count == 4)
            #expect(held[0] != nil, "premise: lit below the third block")
            #expect(held[1] == nil, "home again: dark")
            #expect(held[2] != nil, "premise: lit above the first block")
            #expect(held[3] == nil, "home again: dark")
        }
    }

    /// The bar and the release answer ONE question, over every block and every
    /// boundary. RED ON OLD wherever the release moves nothing.
    @Test func theBarStandsExactlyWhereTheReleaseMovesTheBlock() async throws {
        try await withGrips { world in
            let stack = world.h.session.undoStack
            let order = try world.order()
            let rows = world.rows
            var disagreements: [String] = []
            for from in 0..<4 {
                for boundary in 0...4 {
                    var moved = order
                    moved.insert(moved.remove(at: from), at: boundary > from ? boundary - 1 : boundary)
                    let depth = stack.depth

                    let bar = try world.drag(from, through: [world.height(of: boundary)]).first ?? nil
                    try await world.wait(
                        until: { try moved != order && world.order() == moved },
                        for: moved == order ? .milliseconds(60) : .seconds(3))

                    let landed = try world.order()
                    #expect(landed == moved, "block \(from + 1) dropped at boundary \(boundary)")
                    #expect(stack.depth == depth + (landed == order ? 0 : 1), "one entry for a move, none for none")
                    if (bar != nil) != (landed != order) {
                        disagreements.append(
                            "block \(from + 1) at boundary \(boundary): bar \(bar != nil), moved \(landed != order)")
                    }
                    if let bar {
                        #expect(rows.filter { $0.midY < bar.midY }.count == boundary,
                                "the bar stands where the block lands: \(bar) for boundary \(boundary)")
                    }
                    if landed != order {
                        _ = try await world.h.session.runner.run { ops in try stack.undo(with: ops) }
                    }
                    try #require(try world.order() == order, "each case starts from the same order")
                }
            }
            #expect(disagreements.isEmpty, "the bar stands exactly where the drop moves the block: \(disagreements)")
        }
    }

    /// A guard, green on both sides: the release at the own slot was always right.
    @Test func aReleaseAtTheOwnSlotWritesNothing() async throws {
        try await withGrips { world in
            let stack = world.h.session.undoStack
            func placements() throws -> [String] {
                try world.h.database.read { db in
                    try String.fetchAll(db, sql: """
                        SELECT id || ' ' || position || ' ' || updated_at FROM container_block ORDER BY id
                        """)
                }
            }
            let before = try placements()
            let depth = stack.depth
            try #require(before.count == 4)
            for boundary in [1, 2] {
                try world.drag(1, through: [world.height(of: boundary)])
                try await world.wait(until: { false }, for: .milliseconds(60))
            }
            #expect(try placements() == before, "no place and no stamp rewritten")
            #expect(stack.depth == depth, "nothing for ⌥⌘Z to take back")
            #expect(world.h.model.statusMessage == nil, "and nothing said")
        }
    }

    /// RED ON OLD: a sealed note's page keeps its grips, and the bar offered a
    /// landing that the release then refused.
    @Test func aSealedNotesGripLightsNothingAndItsReleaseStillSaysWhy() async throws {
        try await withGrips { world in
            let h = world.h
            let order = try world.order()
            #expect(try world.bar(1, heldAt: world.height(of: 4)) != nil, "premise: unsealed, the end lights")

            try h.session.operations.lockPost(h.postID)
            try h.reload()
            try #require(h.model.header?.locked == true)
            for boundary in 0...4 {
                #expect(try world.bar(1, heldAt: world.height(of: boundary)) == nil,
                        "sealed: no drop lands at boundary \(boundary)")
            }
            #expect(h.model.statusMessage == nil, "a grip brought home says nothing")

            try world.drag(1, through: [world.height(of: 4)])
            try await world.wait(until: { h.model.statusMessage != nil }, for: .seconds(3))
            #expect(h.model.statusMessage == OpsRefusalCopy.message(for: OperationError.lockedPost(id: h.postID)),
                    "the release still refuses in the seal's own words")
            #expect(try world.order() == order, "and nothing moved")

            try h.session.operations.unlockPost(h.postID)
            try h.reload()
            #expect(try world.bar(1, heldAt: world.height(of: 4)) != nil, "unsealed, the end lights again")
        }
    }
}

/// The rule's two spellings, by place and by id, over every order of up to five.
@Suite("ReorderDropRule — one rule, two spellings", .leftWindowsLetGo)
struct ReorderDropRuleTests {
    @Test func bothSpellingsSayWhetherTheOrderChanges() {
        for count in 1...5 {
            let ids = (0..<count).map { "b\($0)" }
            for from in 0..<count {
                for boundary in 0...count {
                    var after = ids
                    after.insert(after.remove(at: from), at: boundary > from ? boundary - 1 : boundary)
                    let changes = after != ids
                    #expect(ReorderDropRule.moves(from: from, toBoundary: boundary, of: count) == changes,
                            "\(from) to \(boundary) of \(count), by place")
                    let target = boundary == count ? nil : ids[boundary]
                    #expect(ReorderDropRule.moves(ids[from], before: target, in: ids) == changes,
                            "\(from) to \(boundary) of \(count), by id")
                }
            }
        }
    }

    @Test func whatIsNotInTheOrderMovesNothing() {
        let ids = ["a", "b", "c"]
        #expect(!ReorderDropRule.moves("x", before: "a", in: ids))
        #expect(!ReorderDropRule.moves("x", before: nil, in: ids))
        #expect(!ReorderDropRule.moves("a", before: "x", in: ids))
        #expect(!ReorderDropRule.moves("a", before: nil, in: []))
        #expect(!ReorderDropRule.moves(from: -1, toBoundary: 2, of: 3))
        #expect(!ReorderDropRule.moves(from: 3, toBoundary: 0, of: 3))
        #expect(!ReorderDropRule.moves(from: 0, toBoundary: 4, of: 3))
        #expect(!ReorderDropRule.moves(from: 2, toBoundary: -1, of: 3))
        #expect(!ReorderDropRule.moves(from: 0, toBoundary: 0, of: 0))
    }
}
