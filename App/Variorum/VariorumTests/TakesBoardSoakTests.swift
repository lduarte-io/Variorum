//
//  TakesBoardSoakTests.swift
//  VariorumTests
//
//  Phase 13b, Stage 1a (P-7): the randomized BOARD SOAK — the ops-layer
//  soak pattern lifted to the view layer. Seeded action sequences run
//  over the REAL mounted TakesBoardView (type, focus-migrate, choose,
//  expand/collapse, branch, blank, blank-and-choose, adopt-as-lens,
//  style-switch, page-step, and a remount simulating a mode switch), and
//  the invariants are checked after EVERY action:
//
//  - ONE live ring: at most one editable pane exists (P3 / the authority's
//    structural invariant, verified on the rendered surface).
//  - EVERY read pane mirrors the authority's text for its variant — the
//    article cell follows the chosen take's buffer, fan cards follow
//    theirs; no pane ever renders staler than the live buffer (the
//    frozen-article class, soaked).
//  - Realized article/stack panes hold their text's measured height at
//    real width (the clipped-take class, soaked).
//  - An empty chosen take still renders its article pane (R103's kept
//    line).
//  - The AD-2 invariant: a bloomed block's rail/pager cards never exceed
//    the visible page capacity — every further take is behind an explicit
//    door, never silently clipped.
//
//  Non-vacuity is enforced per seed: the sequence opens with one of each
//  core action, and the counts are asserted at the end.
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
@Suite("The board soak (13b 1a, P-7)", .serialized)
struct TakesBoardSoakTests {
    // MARK: - Harness

    private func pump(_ seconds: TimeInterval = 0.03) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// One generous wall-clock bound for every wait here: a whole-target run
    /// stretches each turn, so a wait is bounded by the clock, and a bound
    /// that expires fails by name.
    nonisolated private static let eventBound: TimeInterval = 10

    /// One turn: the draw (forced layout and display), then its awaits — a
    /// run-loop pump, a yield, a short sleep. The awaits are where the board's
    /// update after a model change runs, and where work paced by a clock or
    /// another queue (an adoption behind the autosave debounce) lands on the
    /// main actor.
    private func turn(_ window: NSWindow, _ hosting: NSView) async {
        hosting.layoutSubtreeIfNeeded()
        window.layoutIfNeeded()
        window.displayIfNeeded()
        pump()
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(15))
    }

    /// What a soak's check reads off its model and compares the board
    /// against: the projection the board draws, and the authority whose text
    /// the read panes mirror.
    private struct ModelReading<Projection: Equatable>: Equatable {
        let projection: Projection
        let authority: PaneTextAuthority
    }

    private func reading(_ model: TakesViewModel) -> ModelReading<Queries.TakesProjection> {
        ModelReading(projection: model.projection, authority: model.authority)
    }

    /// **The settle before every check: at least `minTurns` turns, ending only
    /// on a QUIET turn** — one across which `reading` did not move from before
    /// the turn's draw to after its awaits (A-1260-6). An adoption that lands
    /// inside a turn's awaits, after that turn's draw, leaves the board drawn
    /// from the value before it; it earns another turn, so the draw the check
    /// reads followed it. The settle never waits for the autosave to be clean:
    /// a door pressed while typing is pending is part of what the soaks press.
    /// A reading still moving at the bound fails by name, apart from the
    /// invariants. `endOfTurn` runs at the end of each turn's awaits, before
    /// the reading is compared — the latest moment an adoption can land in a
    /// turn; a pin puts one there.
    private func settle<Reading: Equatable>(
        _ window: NSWindow, _ hosting: NSView, tag: String,
        minTurns: Int = 3,
        endOfTurn: ((Int) -> Void)? = nil,
        sourceLocation: SourceLocation = #_sourceLocation,
        reading: () -> Reading
    ) async {
        let bound = Date().addingTimeInterval(Self.eventBound)
        var turns = 0
        while true {
            let before = reading()
            await turn(window, hosting)
            endOfTurn?(turns)
            let quiet = reading() == before
            turns += 1
            guard turns >= minTurns else { continue }
            if quiet { return }
            if Date() >= bound {
                Issue.record("""
                    [\(tag)] the projection was still moving after \
                    \(Int(Self.eventBound)) s (\(turns) turns)
                    """, sourceLocation: sourceLocation)
                return
            }
        }
    }

    /// A wait for an EVENT: turns until `predicate` holds, under a wall-clock
    /// bound — never a count of turns. Returns whether it held; the caller
    /// fails by name when it did not.
    private func settle(
        _ window: NSWindow, _ hosting: NSView,
        within seconds: TimeInterval, until predicate: () -> Bool
    ) async -> Bool {
        let bound = Date().addingTimeInterval(seconds)
        while !predicate() {
            guard Date() < bound else { return false }
            await turn(window, hosting)
        }
        return true
    }

    private func panes(in view: NSView) -> [PaneTextView] {
        var found: [PaneTextView] = []
        if let pane = view as? PaneTextView { found.append(pane) }
        for sub in view.subviews { found.append(contentsOf: panes(in: sub)) }
        return found
    }

    private struct PaneIdentity {
        let role: String
        let variantID: String
        let view: PaneTextView
    }

    private func identifiedPanes(in view: NSView) -> [PaneIdentity] {
        panes(in: view).compactMap { pane in
            guard let raw = pane.identifier?.rawValue, raw.hasPrefix("pane:") else { return nil }
            let parts = raw.dropFirst("pane:".count).split(
                separator: "|", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2, parts[1] != "-" else { return nil }
            return PaneIdentity(role: String(parts[0]), variantID: String(parts[1]), view: pane)
        }
    }

    /// The store's CURRENT text for a variant, as the board itself sees it
    /// (the projection — both sides of the mirror check read one source).
    private func storeText(_ variantID: String, _ model: TakesViewModel) -> String? {
        for (_, fan) in model.projection.fans {
            if let take = fan.first(where: { $0.id == variantID }) {
                return take.workingText
            }
        }
        return model.projection.slots.first { $0.variantID == variantID }?.text
    }

    private func blockID(of variantID: String, _ model: TakesViewModel) -> String? {
        for (blockID, fan) in model.projection.fans
        where fan.contains(where: { $0.id == variantID }) {
            return blockID
        }
        return model.projection.slots.first { $0.variantID == variantID }?.blockID
    }

    // MARK: - The invariants (checked after EVERY action)

    private func checkInvariants(
        _ hosting: NSView, _ model: TakesViewModel, tag: String
    ) {
        let identified = identifiedPanes(in: hosting)

        // 1 — ONE live ring.
        let livePanes = panes(in: hosting).filter(\.isEditable)
        let liveCount = livePanes.count
        if liveCount > 1 {
            for pane in livePanes {
                print("LIVE-PANE [\(tag)]:", pane.identifier?.rawValue ?? "?",
                      pane.frame, "window:", pane.window != nil)
            }
        }
        #expect(liveCount <= 1, "[\(tag)] one live ring — found \(liveCount)")

        // 2 + 3 — read panes mirror the authority; realized free-height
        // panes hold their measured height.
        for pane in identified where !pane.view.isEditable {
            guard let store = storeText(pane.variantID, model) else { continue }
            let expected = model.authority.text(variantID: pane.variantID, storeText: store)
            #expect(pane.view.string == expected,
                    "[\(tag)] \(pane.role) pane mirrors the authority for \(pane.variantID.suffix(4))")
        }
        // 13c 1F (A47): the height invariant is BOTH-SIDED and covers the
        // LIVE pane too. The old form (`bounds + 3 >= measured`, read panes
        // only) was structurally blind to her defect class — a frame
        // TALLER than its text (the ~450pt dead void at the end of a take
        // card, which wore the live ring) passed it by construction.
        for pane in identified where pane.role == "article" || pane.role == "card" {
            let measured = PaneMeasurement.height(of: pane.view)
            #expect(abs(pane.view.bounds.height - measured) <= 3,
                    "[\(tag)] \(pane.role) height \(pane.view.bounds.height) hugs measured \(measured) from both sides")
        }

        // 4 — every REALIZED slot renders its article pane (R103: an empty
        // chosen take KEEPS the line). Scoped to realized rows — blooms
        // can push later rows past the viewport and the LazyVStack
        // derealizes them (P3's virtualization, not a bug); a row is
        // realized when ANY of its panes exist. A slot-split BLOOM
        // deliberately replaces the article cell with the in-flow split
        // (the style's whole point) — skipped.
        let realizedBlocks = Set(identified.compactMap { blockID(of: $0.variantID, model) })
        for slot in model.projection.slots where realizedBlocks.contains(slot.blockID) {
            guard let variantID = slot.variantID else { continue }
            if model.projection.fanStyle == .slotSplit, slot.hasFan, model.isBloomed(slot) {
                continue
            }
            #expect(identified.contains { $0.role == "article" && $0.variantID == variantID },
                    "[\(tag)] slot \(slot.blockID.suffix(4)) renders its article pane")
        }

        // 5 — every realized strip draws exactly its fan.
        expectStripsDrawTheirFans(identified, model, tag: tag)
    }

    /// Invariant 5 — the AD-2 class under the S4-24 HYBRID (13b 4D — JUSTIFIED
    /// EDIT, her ruling): the strip carries EVERY take now (free scroll + the
    /// ◀ ▶ pager + the counter, one brain), so the invariant flips from "≤ the
    /// discrete page capacity" to "exactly the fan — nothing missing (the
    /// unreachable-take class), nothing duplicated". A realized bloom renders
    /// its whole strip. The count is what the board last DREW; the fan is what
    /// the model holds now — the two read one projection, so they part only
    /// when an adoption has not been drawn yet.
    private func expectStripsDrawTheirFans(
        _ identified: [PaneIdentity], _ model: TakesViewModel, tag: String
    ) {
        var miniPerBlock: [String: Int] = [:]
        for pane in identified where pane.role == "mini" {
            guard let block = blockID(of: pane.variantID, model) else { continue }
            miniPerBlock[block, default: 0] += 1
        }
        for (block, count) in miniPerBlock {
            let fanCount = model.projection.fans[block]?.count ?? 0
            #expect(count == fanCount,
                    "[\(tag)] block \(block.suffix(4)) strips \(count) cards for a fan of \(fanCount)")
        }
    }

    /// The mini cards the board draws for one block.
    private func minis(_ hosting: NSView, _ model: TakesViewModel, block: String) -> Int {
        identifiedPanes(in: hosting).filter {
            $0.role == "mini" && blockID(of: $0.variantID, model) == block
        }.count
    }

    // MARK: - The soak

    @Test(arguments: [7, 21] as [UInt64])
    func randomizedBoardSoakHoldsEveryInvariant(seed: UInt64) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        // Pin the density/beneath settings the capacity invariant assumes.
        let defaults = UserDefaults.standard
        let saved = ["takesGridRows", "takesGridCols", "takesBeneathCount"].map {
            ($0, defaults.object(forKey: $0))
        }
        defaults.set(2, forKey: "takesGridRows")
        defaults.set(1, forKey: "takesGridCols")
        defaults.set(2, forKey: "takesBeneathCount")
        defer {
            for (key, value) in saved {
                if let value { defaults.set(value, forKey: key) }
                else { defaults.removeObject(forKey: key) }
            }
        }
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            // Long texts so the R24 strip rule never halves the capacity
            // the AD-2 invariant assumes.
            let base = String(repeating: "soaked prose that outgrows the strip rule. ", count: 6)
            let (postID, blocks): (String, [String]) = try {
                let post = try session.operations.createPost(title: "soak post")
                let m1 = try session.operations.newBlock(in: post.id, text: base + "One.")
                let m2 = try session.operations.newBlock(in: post.id, text: base + "Two.")
                let m3 = try session.operations.newBlock(in: post.id, text: base + "Three.")
                for source in [m1, m1, m2] {
                    let take = try session.operations.branchVariant(
                        source.block.id, from: source.variant.id)
                    try session.operations.autosave(
                        take.id, text: base + "take on \(source.block.id.suffix(4)).",
                        charDelta: 6)
                }
                return (post.id, [m1.block.id, m2.block.id, m3.block.id])
            }()

            var model = TakesViewModel(session: session, postID: postID)
            var observing = Task { await model.start() }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 1200, height: 900),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                observing.cancel()
                model.teardown()
                window.orderOut(nil)
                window.close()
            }
            var hosting = NSHostingView(
                rootView: TakesBoardView(session: session, postID: postID, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            let mounted = await settle(window, hosting, within: Self.eventBound) {
                !model.projection.slots.isEmpty
            }
            try #require(mounted, """
                the board mounted — its first projection had not arrived after \
                \(Int(Self.eventBound)) s
                """)

            var generator = SeededGenerator(seed: seed &+ 99)
            var counts: [String: Int] = [:]
            var step = 0

            @MainActor func randomVariant() -> (blockID: String, variantID: String)? {
                let blockID = blocks.randomElement(using: &generator)!
                if let fan = model.projection.fans[blockID], !fan.isEmpty,
                   let take = fan.randomElement(using: &generator) {
                    return (blockID, take.id)
                }
                guard let slot = model.projection.slots.first(where: { $0.blockID == blockID }),
                      let variantID = slot.variantID else { return nil }
                return (blockID, variantID)
            }

            @MainActor func perform(_ action: String) async {
                counts[action, default: 0] += 1
                switch action {
                case "focus":
                    guard let target = randomVariant() else { return }
                    model.focus(TakesViewModel.PaneKey(
                        columnID: TakesBoardView.fanColumnID,
                        blockID: target.blockID, variantID: target.variantID))
                case "type":
                    guard let pane = model.focusedPane else { return }
                    model.paneEdited(
                        variantID: pane.variantID,
                        newText: base + "typed at step \(step) seed \(seed).")
                case "choose":
                    guard let target = randomVariant() else { return }
                    await model.choose(blockID: target.blockID, variantID: target.variantID)
                case "expand":
                    model.toggleExpanded(blocks.randomElement(using: &generator)!)
                case "expandAll":
                    model.expandAllFans()
                case "closeAll":
                    model.closeAllFans()
                case "branch":
                    guard let target = randomVariant() else { return }
                    _ = await model.branchTake(
                        blockID: target.blockID, from: target.variantID)
                case "blank":
                    _ = await model.newBlankTake(
                        blockID: blocks.randomElement(using: &generator)!)
                case "blankChoose":
                    await model.newBlankTakeAsChosen(
                        blockID: blocks.randomElement(using: &generator)!)
                case "style":
                    let styles: [FanStyle] = [.stack, .carousel, .marginGrid, .slotSplit]
                    await model.setFanStyle(styles.randomElement(using: &generator)!)
                case "adopt":
                    await model.saveCurrentChoicesAsLens(name: "soak lens \(step)")
                    if let lens = model.projection.lenses.last {
                        await model.adoptLens(lens.id)
                    }
                case "page":
                    guard let block = blocks.randomElement(using: &generator) else { return }
                    model.stepPage(
                        "rail-\(block)", by: Bool.random(using: &generator) ? 1 : -1,
                        limit: 3)
                default:
                    Issue.record("unknown soak action \(action)")
                }
            }

            // Non-vacuity by construction: one of each core action first…
            let core = ["focus", "type", "choose", "expand", "branch", "style",
                        "blank", "blankChoose", "adopt", "page"]
            let pool = core + ["expandAll", "closeAll", "focus", "type", "type",
                               "choose", "expand", "page"]
            var script = core
            for _ in 0..<14 {
                script.append(pool.randomElement(using: &generator)!)
            }
            // …with ONE remount (the mode-switch simulation) at a random
            // midpoint: the leaving surface tears down (its flush lands
            // through the shared coordinator), a fresh model + board mount.
            let remountAt = Int.random(in: 8..<script.count, using: &generator)

            for (i, action) in script.enumerated() {
                step = i
                let tag = "seed \(seed) step \(i) \(action)"
                if i == remountAt {
                    // The mode-switch simulation: PostDetailView gives every
                    // mode an `.id(...)`, so a switch DESTROYS the surface +
                    // model and mounts fresh ones — a fresh hosting view
                    // reproduces that identity break (reusing the old one
                    // would silently keep the old @State model, which is a
                    // SwiftUI-identity artifact, not the app's shape).
                    counts["remount", default: 0] += 1
                    observing.cancel()
                    model.teardown()
                    model = TakesViewModel(session: session, postID: postID)
                    observing = Task { [model] in await model.start() }
                    hosting = NSHostingView(
                        rootView: TakesBoardView(session: session, postID: postID, model: model))
                    hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
                    window.contentView = hosting
                    let remounted = await settle(window, hosting, within: Self.eventBound) {
                        !model.projection.slots.isEmpty
                    }
                    try #require(remounted, """
                        [\(tag)] the remounted board's first projection had not arrived \
                        after \(Int(Self.eventBound)) s
                        """)
                }
                await perform(action)
                await settle(window, hosting, tag: tag) { reading(model) }
                // No await between the settle's quiet turn and the check: an
                // adoption landing there would be read before it is drawn.
                checkInvariants(hosting, model, tag: tag)
            }

            // Everything typed landed in the store by quiescence.
            await model.autosave.flushNow()
            for (action, minimum) in [("focus", 1), ("type", 1), ("choose", 1),
                                      ("expand", 1), ("branch", 1), ("style", 1),
                                      ("remount", 1)] {
                #expect((counts[action] ?? 0) >= minimum,
                        "non-vacuity: \(action) ran (seed \(seed))")
            }
        }
    }

    // MARK: - A mint behind pending typing (seed 21's steps 12 and 13, alone)

    /// The autosave debounce's sleep, held until the test opens it: the
    /// coordinator's own scheduled flush still runs, at the moment the test
    /// chooses, never at one a delay decides.
    @MainActor private final class DebounceGate {
        private var isOpen = false
        private var waiting: [CheckedContinuation<Void, Never>] = []

        func open() {
            isOpen = true
            let resuming = waiting
            waiting.removeAll()
            for continuation in resuming { continuation.resume() }
        }

        private func wait() async {
            guard !isOpen else { return }
            await withCheckedContinuation { waiting.append($0) }
        }

        nonisolated var sleep: @Sendable (Duration) async throws -> Void {
            { [self] _ in await self.wait() }
        }
    }

    /// What the two deferral pins stage, mounted.
    private struct DeferredMint {
        let db: AppDatabase
        let postID: String
        let m1: String
        let typed: (variantID: String, text: String)
        let model: TakesViewModel
        let window: NSWindow
        let hosting: NSView
    }

    /// m1 holds four takes, its fan open in the margin grid and drawn; m3's
    /// first take holds the ring and has typing pending in the autosave; then a
    /// blank take is minted on m1 with no flush — the order seed 21 reaches at
    /// steps 12 and 13. The post's autosave coordinator is minted first with
    /// `debounceSleep`, so each pin decides when the debounce's own flush may
    /// run. Each premise fails by name.
    private func withADeferredMint(
        debounceSleep: @escaping @Sendable (Duration) async throws -> Void,
        _ body: (DeferredMint) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        let defaults = UserDefaults.standard
        let saved = ["takesGridRows", "takesGridCols", "takesBeneathCount"].map {
            ($0, defaults.object(forKey: $0))
        }
        defaults.set(2, forKey: "takesGridRows")
        defaults.set(1, forKey: "takesGridCols")
        defaults.set(2, forKey: "takesBeneathCount")
        defer {
            for (key, value) in saved {
                if let value { defaults.set(value, forKey: key) }
                else { defaults.removeObject(forKey: key) }
            }
        }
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 21))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            // The soak's long texts, so the margin grid draws every take.
            let base = String(repeating: "soaked prose that outgrows the strip rule. ", count: 6)
            let (postID, m1, m3): (String, String, String) = try {
                let post = try session.operations.createPost(title: "deferral post")
                let m1 = try session.operations.newBlock(in: post.id, text: base + "One.")
                _ = try session.operations.newBlock(in: post.id, text: base + "Two.")
                let m3 = try session.operations.newBlock(in: post.id, text: base + "Three.")
                for source in [m1, m1, m1, m3] {
                    let take = try session.operations.branchVariant(
                        source.block.id, from: source.variant.id)
                    try session.operations.autosave(
                        take.id, text: base + "take on \(source.block.id.suffix(4)).",
                        charDelta: 6)
                }
                return (post.id, m1.block.id, m3.block.id)
            }()
            _ = session.autosave(forPost: postID, sleep: debounceSleep)

            let model = TakesViewModel(session: session, postID: postID)
            let observing = Task { await model.start() }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 1200, height: 900),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                observing.cancel()
                model.teardown()
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(
                rootView: TakesBoardView(session: session, postID: postID, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            let mounted = await settle(window, hosting, within: Self.eventBound) {
                !model.projection.slots.isEmpty
            }
            try #require(mounted, """
                premise: the board mounted — its first projection had not arrived after \
                \(Int(Self.eventBound)) s
                """)

            // The style reaches the model through the observation: wait for it.
            await model.setFanStyle(.marginGrid)
            let gridded = await settle(window, hosting, within: Self.eventBound) {
                model.projection.fanStyle == .marginGrid
            }
            try #require(gridded, """
                premise: the margin grid took — the style was still \
                \(model.projection.fanStyle) after \(Int(Self.eventBound)) s
                """)
            model.toggleExpanded(m1)
            let drawnOpen = await settle(window, hosting, within: Self.eventBound) {
                minis(hosting, model, block: m1) == 4
            }
            try #require(drawnOpen, """
                premise: m1's open fan draws its four takes in the margin grid — it drew \
                \(minis(hosting, model, block: m1)) after \(Int(Self.eventBound)) s
                """)

            let ringTake = try #require(model.projection.fans[m3]?.first?.id,
                                        "premise: m3 has a fan to put the ring in")
            model.focus(TakesViewModel.PaneKey(
                columnID: TakesBoardView.fanColumnID, blockID: m3, variantID: ringTake))
            await settle(window, hosting, tag: "staging: the ring on m3") { reading(model) }
            try #require(model.focusedPane?.variantID == ringTake,
                         "premise: the ring is on m3's first take")
            let typedText = base + "typed while a door is pressed."
            model.paneEdited(variantID: ringTake, newText: typedText)
            try #require(model.autosave.isDirty, "premise: the typing is pending (the autosave is dirty)")

            let minted = await model.newBlankTake(blockID: m1)
            try #require(minted != nil, "premise: a blank take was minted on m1")

            try await body(DeferredMint(
                db: db, postID: postID, m1: m1, typed: (ringTake, typedText),
                model: model, window: window, hosting: hosting))
            await model.autosave.flushNow()
        }
    }

    /// The store's projection, read synchronously — an await here would let
    /// the deferred pipeline run first.
    private func storedProjection(_ stage: DeferredMint) throws -> Queries.TakesProjection {
        try stage.db.read { try Queries.takesProjection($0, post: stage.postID) }
    }

    private func storedText(_ stage: DeferredMint, of variantID: String) throws -> String? {
        try stage.db.read { db in
            try String.fetchOne(
                db, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [variantID])
        }
    }

    /// **An adoption that lands at the end of a settle turn's awaits, after
    /// that turn's draw, is drawn before the check** (A-1260-6). Seed 21's
    /// red, built by construction: the mint behind pending typing is DEFERRED
    /// (the debounce never flushes on its own here, so nothing adopts it), and
    /// the stored projection is adopted at the end of the third turn — where
    /// a settle of three fixed turns returned straight into the check, which
    /// read "strips 4 cards for a fan of 5". The settle has to see the reading
    /// move and draw again.
    @Test func anAdoptionAtTheEndOfASettleTurnIsDrawnBeforeTheCheck() async throws {
        try await withADeferredMint(debounceSleep: { _ in throw CancellationError() }) { stage in
            let model = stage.model
            let m1 = stage.m1
            await settle(stage.window, stage.hosting, tag: "the deferral") { reading(model) }
            let stored = try storedProjection(stage)
            let storedCount = stored.fans[m1]?.count ?? 0
            // The delivery, handed over while the typing is pending: deferred.
            model.deliver(stored)
            let held = model.projection.fans[m1]?.count ?? 0
            let drawn = minis(stage.hosting, model, block: m1)
            try #require(model.autosave.isDirty, "premise: the typing is still pending")
            try #require(storedCount == 5 && held == storedCount - 1, """
                premise: the delivery is deferred — the model holds \(held) takes for m1, \
                one short of the store's \(storedCount)
                """)
            try #require(drawn == held, """
                premise: the board draws the model's \(held) — it draws \(drawn)
                """)

            var heldAtTheMoment: Int?
            await settle(stage.window, stage.hosting, tag: "a forced adoption", endOfTurn: { turn in
                guard turn == 2 else { return }
                heldAtTheMoment = model.projection.fans[m1]?.count
                model.adopt(stored)
            }) { reading(model) }
            // No await between the settle's quiet turn and the checks.
            let drawnAfter = minis(stage.hosting, model, block: m1)
            #expect(heldAtTheMoment == storedCount - 1, """
                premise: nothing adopted the mint before the forced moment (the model \
                held \(String(describing: heldAtTheMoment)))
                """)
            #expect(drawnAfter == storedCount, """
                the board draws the stored fan of \(storedCount) — it drew \(drawnAfter)
                """)
            expectStripsDrawTheirFans(
                identifiedPanes(in: stage.hosting), model,
                tag: "an adoption at the end of the third turn")
        }
    }

    /// **A blank take minted while typing is pending is adopted when the typing
    /// lands, and drawn.** The deferral's own road, left to run: while the
    /// autosave is dirty the delivery waits and the board and the model agree
    /// at the old count; the debounce's own flush settles the coordinator, the
    /// model re-reads the store and adopts the mint, and the settle after it
    /// draws it. The debounce is held shut until the deferral has been read, so
    /// the order never rests on how long the staging took.
    @Test func aMintBehindPendingTypingIsAdoptedWhenTheTypingLandsAndDrawn() async throws {
        let gate = DebounceGate()
        defer { gate.open() }
        try await withADeferredMint(debounceSleep: gate.sleep) { stage in
            let model = stage.model
            let m1 = stage.m1
            await settle(stage.window, stage.hosting, tag: "the deferral") { reading(model) }
            let storedCount = try storedProjection(stage).fans[m1]?.count ?? 0
            let held = model.projection.fans[m1]?.count ?? 0
            let drawn = minis(stage.hosting, model, block: m1)
            #expect(model.autosave.isDirty, "the typing is still pending")
            #expect(storedCount == 5 && held == storedCount - 1, """
                while the typing is pending the mint waits — the model holds \(held) \
                takes for m1, the store \(storedCount)
                """)
            #expect(drawn == held, "the board draws the model's \(held) — it draws \(drawn)")

            gate.open()
            let adopted = await settle(stage.window, stage.hosting, within: Self.eventBound) {
                model.projection.fans[m1]?.count == storedCount
            }
            try #require(adopted, """
                the debounce's flush brought the mint in — after \(Int(Self.eventBound)) s \
                the model held \(model.projection.fans[m1]?.count ?? 0) takes for m1 of the \
                store's \(storedCount) (the autosave dirty: \(model.autosave.isDirty))
                """)
            let landed = try storedText(stage, of: stage.typed.variantID)
            #expect(!model.autosave.isDirty && landed == stage.typed.text,
                    "the typing landed with the flush")

            await settle(stage.window, stage.hosting, tag: "the adoption") { reading(model) }
            // No await between the settle's quiet turn and the checks.
            let drawnAfter = minis(stage.hosting, model, block: m1)
            #expect(drawnAfter == storedCount, """
                the board draws the adopted fan of \(storedCount) — it drew \(drawnAfter)
                """)
            expectStripsDrawTheirFans(
                identifiedPanes(in: stage.hosting), model, tag: "the adoption at the flush")
        }
    }

    // MARK: - The COMPARE board soak (13b 4C — the cross-post authority)

    /// The compare-board variant (the Stage 4 brief's named addition):
    /// seeded actions across TWO posts' columns — focus, type, choose,
    /// bloom, per-post reorder, the follow/lineage toggles, and a remount —
    /// with the invariants checked after EVERY action:
    /// - at most ONE live pane across BOTH posts (the 4C authority
    ///   contract, verified on the rendered surface);
    /// - every read pane mirrors ITS OWN post's authority text (the
    ///   buffer overlay never leaks across posts, never goes stale);
    /// - a reorder in one column NEVER reorders the other post (S4-2d);
    /// - realized compare panes hold their measured height.
    @Test(arguments: [5, 17] as [UInt64])
    func randomizedCompareBoardSoakHoldsEveryInvariant(seed: UInt64) async throws {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let base = "compared prose that runs long enough to wrap and measure. "
            let (anchorID, twinID): (String, String) = try {
                let anchor = try session.operations.createPost(title: "soak anchor")
                let m1 = try session.operations.newBlock(in: anchor.id, text: base + "One.")
                _ = try session.operations.newBlock(in: anchor.id, text: base + "Two.")
                _ = try session.operations.newBlock(in: anchor.id, text: base + "Three.")
                let extra = try session.operations.branchVariant(m1.block.id, from: m1.variant.id)
                try session.operations.autosave(
                    extra.id, text: base + "another take on one.", charDelta: 6)
                let twin = try session.operations.duplicateAsVersion(anchor.id)
                return (anchor.id, twin.post.id)
            }()

            var model = CompareViewModel(session: session, anchorPostID: anchorID)
            model.peerSlots = [.init(postID: twinID)]
            var observing = Task { [model] in await model.start() }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 1200, height: 900),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                observing.cancel()
                model.teardown()
                window.orderOut(nil)
                window.close()
            }
            var hosting = NSHostingView(
                rootView: CompareBoardView(session: session, postID: anchorID, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            let mounted = await settle(window, hosting, within: Self.eventBound) {
                !model.projection.anchor.slots.isEmpty && model.projection.peers[twinID] != nil
            }
            try #require(mounted, """
                the board mounted with both posts — they had not both arrived after \
                \(Int(Self.eventBound)) s
                """)

            @MainActor func storedOrders() async throws -> (anchor: [String], twin: [String]) {
                try await db.read { db in
                    (try Queries.renderPost(db, containerID: anchorID).map(\.blockID),
                     try Queries.renderPost(db, containerID: twinID).map(\.blockID))
                }
            }

            @MainActor func compareStoreText(_ variantID: String) -> String? {
                for face in [model.projection.anchor] + Array(model.projection.peers.values) {
                    for (_, fan) in face.fans {
                        if let take = fan.first(where: { $0.id == variantID }) {
                            return take.workingText
                        }
                    }
                    if let slot = face.slots.first(where: { $0.variantID == variantID }) {
                        return slot.text
                    }
                }
                return nil
            }

            @MainActor func checkCompareInvariants(tag: String) {
                let identified = identifiedPanes(in: hosting)
                // 1 — ONE live ring across BOTH posts.
                let liveCount = panes(in: hosting).filter(\.isEditable).count
                #expect(liveCount <= 1, "[\(tag)] one live ring across posts — found \(liveCount)")
                // 2 + 4 — read panes mirror the authority for their own
                // post's variant; realized compare panes hold measured height.
                for pane in identified where !pane.view.isEditable {
                    guard let store = compareStoreText(pane.variantID) else { continue }
                    let expected = model.authority.text(
                        variantID: pane.variantID, storeText: store)
                    #expect(pane.view.string == expected,
                            "[\(tag)] \(pane.role) pane mirrors its post's authority text")
                    if pane.role == "compare" {
                        let measured = PaneMeasurement.height(of: pane.view)
                        #expect(pane.view.bounds.height + 3 >= measured,
                                "[\(tag)] compare pane height holds measured \(measured)")
                    }
                }
            }

            var generator = SeededGenerator(seed: seed &+ 7)
            var counts: [String: Int] = [:]
            var step = 0

            @MainActor func paneKey(post: String, index: Int) -> PaneTextAuthority.PaneKey? {
                guard let face = model.face(for: post), !face.slots.isEmpty else { return nil }
                let slot = face.slots[min(index, face.slots.count - 1)]
                guard let variantID = slot.variantID else { return nil }
                return PaneTextAuthority.PaneKey(
                    columnID: "compare-\(post)", blockID: slot.blockID,
                    variantID: variantID, context: post)
            }

            @MainActor func perform(_ action: String) async throws {
                counts[action, default: 0] += 1
                switch action {
                case "focusAnchor":
                    if let key = paneKey(post: anchorID, index: Int.random(in: 0..<3, using: &generator)) {
                        model.focus(key)
                    }
                case "focusTwin":
                    if let key = paneKey(post: twinID, index: Int.random(in: 0..<3, using: &generator)) {
                        model.focus(key)
                    }
                case "type":
                    guard let pane = model.authority.livePane, !pane.context.isEmpty else { return }
                    model.paneEdited(
                        postID: pane.context, variantID: pane.variantID,
                        newText: base + "typed step \(step) seed \(seed).")
                case "choose":
                    // Choose the anchor's second take where the fan exists.
                    if let (blockID, fan) = model.projection.anchor.fans.first(where: { $1.count > 1 }),
                       let take = fan.randomElement(using: &generator) {
                        await model.choose(blockID: blockID, variantID: take.id)
                    }
                case "bloom":
                    if let slot = model.projection.anchor.slots.first(where: \.hasFan) {
                        model.toggleExpanded(slot.blockID)
                    }
                case "toggleFollow":
                    model.followAnchorOrder.toggle()
                case "toggleLineage":
                    model.lineageColorsOn.toggle()
                case "reorderAnchor", "reorderTwin":
                    let post = action == "reorderAnchor" ? anchorID : twinID
                    let other = action == "reorderAnchor" ? twinID : anchorID
                    let before = try await storedOrders()
                    let otherBefore = post == anchorID ? before.twin : before.anchor
                    guard let face = model.face(for: post), face.slots.count > 1 else { return }
                    let blockID = face.slots[0].blockID
                    await model.moveBlock(blockID, inPost: post, before: nil)
                    let after = try await storedOrders()
                    let otherAfter = post == anchorID ? after.twin : after.anchor
                    #expect(otherAfter == otherBefore,
                            "[seed \(seed) step \(step)] reorder in \(action) never touches \(other.suffix(4))")
                case "remount":
                    break  // handled in the script loop
                default:
                    Issue.record("unknown compare soak action \(action)")
                }
            }

            let core = ["focusAnchor", "type", "focusTwin", "type", "choose",
                        "bloom", "reorderAnchor", "reorderTwin", "toggleFollow",
                        "toggleLineage"]
            let pool = core + ["focusAnchor", "focusTwin", "type", "type"]
            var script = core
            for _ in 0..<10 {
                script.append(pool.randomElement(using: &generator)!)
            }
            let remountAt = Int.random(in: 8..<script.count, using: &generator)

            for (i, action) in script.enumerated() {
                step = i
                let tag = "seed \(seed) step \(i) \(action)"
                if i == remountAt {
                    counts["remount", default: 0] += 1
                    observing.cancel()
                    model.teardown()
                    model = CompareViewModel(session: session, anchorPostID: anchorID)
                    model.peerSlots = [.init(postID: twinID)]
                    observing = Task { [model] in await model.start() }
                    hosting = NSHostingView(
                        rootView: CompareBoardView(
                            session: session, postID: anchorID, model: model))
                    hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
                    window.contentView = hosting
                    let remounted = await settle(window, hosting, within: Self.eventBound) {
                        !model.projection.anchor.slots.isEmpty
                            && model.projection.peers[twinID] != nil
                    }
                    try #require(remounted, """
                        [\(tag)] the remounted board's two posts had not both arrived \
                        after \(Int(Self.eventBound)) s
                        """)
                }
                try await perform(action)
                await settle(window, hosting, tag: tag) {
                    ModelReading(projection: model.projection, authority: model.authority)
                }
                // No await between the settle's quiet turn and the check: an
                // adoption landing there would be read before it is drawn.
                checkCompareInvariants(tag: tag)
            }

            // Quiescence: both posts' pipelines drain.
            await session.autosave(forPost: anchorID).flushNow()
            await session.autosave(forPost: twinID).flushNow()
            for (action, minimum) in [("focusAnchor", 1), ("focusTwin", 1), ("type", 1),
                                      ("reorderAnchor", 1), ("reorderTwin", 1),
                                      ("toggleFollow", 1), ("remount", 1)] {
                #expect((counts[action] ?? 0) >= minimum,
                        "non-vacuity: \(action) ran (seed \(seed))")
            }
        }
    }

    // MARK: - The CANVAS board soak (13b 4E — editable cards + culling)

    /// The canvas variant (the 4E batch's recorded addition, the compare
    /// soak's shape): seeded actions over the REAL mounted CanvasView —
    /// focus, type, ‹ › steps, card drags, an order-mode round, a fit-all
    /// round, and a remount — with the invariants checked after EVERY
    /// action:
    /// - at most ONE live pane (the authority's structural invariant on
    ///   the rendered surface; order mode and the overview hold it at 0);
    /// - every read pane mirrors the authority's text for its variant
    ///   (the buffer overlay never goes stale on a card);
    /// - realization stays BOUNDED (realizedCards < the 100-card corpus —
    ///   the 4E P1 clause, soaked under every action);
    /// - canvas_layout rows exist ONLY for dragged cards (arrangement
    ///   writes at drag end, nothing else writes positions);
    /// - an applied order round lands the clicked sequence as the stored
    ///   prefix.
    @Test(arguments: [11, 23] as [UInt64])
    func randomizedCanvasBoardSoakHoldsEveryInvariant(seed: UInt64) async throws {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let base = "canvas prose that runs long enough to wrap and scroll a card. "
            let postID: String = try {
                let post = try session.operations.createPost(title: "soak canvas")
                for i in 0..<100 {
                    let mint = try session.operations.newBlock(
                        in: post.id, text: base + "Card \(i).")
                    if i == 0 {
                        let extra = try session.operations.branchVariant(
                            mint.block.id, from: mint.variant.id)
                        try session.operations.autosave(
                            extra.id, text: base + "another take on card zero.", charDelta: 6)
                    }
                }
                return post.id
            }()
            NoteMemoryDefaults.store.removeObject(forKey: "canvasViewMemory.\(postID)")
            NoteMemoryDefaults.store.removeObject(forKey: "canvasSizeMemory.\(postID)")
            defer {
                NoteMemoryDefaults.store.removeObject(forKey: "canvasViewMemory.\(postID)")
                NoteMemoryDefaults.store.removeObject(forKey: "canvasSizeMemory.\(postID)")
            }

            var model = CanvasViewModel(session: session, containerID: postID)
            var observing = Task { [model] in await model.start() }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 900, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                observing.cancel()
                model.teardown()
                window.orderOut(nil)
                window.close()
            }
            var hosting = NSHostingView(rootView: CanvasView(
                session: session, containerID: postID, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 900, height: 700)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            let mounted = await settle(window, hosting, within: Self.eventBound) {
                model.projection.cards.count >= 100
            }
            try #require(mounted, """
                the canvas mounted — it held \(model.projection.cards.count) of 100 cards \
                after \(Int(Self.eventBound)) s
                """)
            #expect(model.projection.cards.count == 100, "the canvas mounted")

            var draggedBlocks: Set<String> = []

            @MainActor func canvasStoreText(_ variantID: String) -> String? {
                for (_, fan) in model.projection.fans {
                    if let take = fan.first(where: { $0.id == variantID }) {
                        return take.workingText
                    }
                }
                return model.projection.cards
                    .first { $0.block.variantID == variantID }?.block.text
            }

            @MainActor func checkCanvasInvariants(tag: String) async throws {
                // 1 — at most ONE live pane on the rendered surface.
                let liveCount = panes(in: hosting).filter(\.isEditable).count
                #expect(liveCount <= 1, "[\(tag)] one live ring — found \(liveCount)")
                // 2 — read panes mirror the authority for their variant.
                for pane in identifiedPanes(in: hosting)
                where pane.role == "canvas" && !pane.view.isEditable {
                    guard let store = canvasStoreText(pane.variantID) else { continue }
                    let expected = model.authority.text(
                        variantID: pane.variantID, storeText: store)
                    #expect(pane.view.string == expected,
                            "[\(tag)] canvas pane mirrors the authority")
                }
                // 3 — realization stays bounded (the 4E P1 clause).
                #expect(model.realizedCards.count < 100,
                        "[\(tag)] realized \(model.realizedCards.count) of 100 — bounded")
                // 4 — positions exist ONLY for dragged cards.
                let rows = try await db.read { db in
                    try Row.fetchAll(db, sql: """
                        SELECT block_id FROM canvas_layout WHERE deleted_at IS NULL
                        """).map { $0["block_id"] as String }
                }
                #expect(Set(rows) == draggedBlocks,
                        "[\(tag)] layout rows == the dragged set (nothing else writes positions)")
            }

            var generator = SeededGenerator(seed: seed &+ 3)
            var counts: [String: Int] = [:]
            var step = 0

            @MainActor func randomRealizedCard() -> Queries.PoolItem? {
                let cards = model.realizedCards
                guard !cards.isEmpty else { return nil }
                return cards[Int.random(in: 0..<cards.count, using: &generator)]
            }

            @MainActor func perform(_ action: String) async throws {
                counts[action, default: 0] += 1
                switch action {
                case "focus":
                    guard !model.orderMode, !model.overviewActive,
                          let item = randomRealizedCard(),
                          let resolved = model.resolvedCard(item: item) else { return }
                    model.focus(
                        blockID: item.block.blockID, variantID: resolved.variantID)
                case "type":
                    guard let pane = model.authority.livePane else { return }
                    model.paneEdited(
                        blockID: pane.blockID, variantID: pane.variantID,
                        newText: base + "typed step \(step) seed \(seed).")
                case "switch":
                    guard let (blockID, _) = model.projection.fans.first else { return }
                    model.switchTake(blockID: blockID, delta: step % 2 == 0 ? 1 : -1)
                case "drag":
                    guard !model.overviewActive, let item = randomRealizedCard() else { return }
                    let blockID = item.block.blockID
                    await model.dragEnded(
                        blockID: blockID,
                        translation: CGSize(
                            width: Double(Int.random(in: -80...200, using: &generator)),
                            height: Double(Int.random(in: -60...220, using: &generator))))
                    draggedBlocks.insert(blockID)
                case "orderRound":
                    guard !model.overviewActive else { return }
                    let before = try await db.read { db in
                        try Queries.renderPost(db, containerID: postID).map(\.blockID)
                    }
                    model.enterOrderMode()
                    guard model.orderMode else { return }
                    let picks = Array(before.shuffled(using: &generator).prefix(3))
                    for blockID in picks { model.toggleOrderClick(blockID: blockID) }
                    if step % 2 == 0 {
                        await model.applyOrder()
                        let after = try await db.read { db in
                            try Queries.renderPost(db, containerID: postID).map(\.blockID)
                        }
                        #expect(Array(after.prefix(picks.count)) == picks,
                                "[seed \(seed) step \(step)] the clicked sequence leads the post")
                    } else {
                        model.cancelOrderMode()
                        let after = try await db.read { db in
                            try Queries.renderPost(db, containerID: postID).map(\.blockID)
                        }
                        #expect(after == before,
                                "[seed \(seed) step \(step)] cancel is inert")
                    }
                case "fitAllRound":
                    _ = model.fitAll(viewport: CGSize(width: 900, height: 650))
                    if model.overviewActive {
                        if step % 2 == 0, let item = randomRealizedCard() {
                            _ = model.overviewClicked(blockID: item.block.blockID)
                        } else {
                            model.exitOverview()
                        }
                    }
                    #expect(model.authority.livePane == nil || !model.overviewActive,
                            "[seed \(seed) step \(step)] the overview is read-only (α)")
                case "remount":
                    break  // handled in the script loop
                default:
                    Issue.record("unknown canvas soak action \(action)")
                }
            }

            let core = ["focus", "type", "switch", "drag", "orderRound", "fitAllRound"]
            let pool = core + ["focus", "type", "drag"]
            var script = core
            for _ in 0..<8 {
                script.append(pool.randomElement(using: &generator)!)
            }
            let remountAt = Int.random(in: 6..<script.count, using: &generator)

            for (i, action) in script.enumerated() {
                step = i
                let tag = "seed \(seed) step \(i) \(action)"
                if i == remountAt {
                    counts["remount", default: 0] += 1
                    observing.cancel()
                    model.teardown()
                    model = CanvasViewModel(session: session, containerID: postID)
                    observing = Task { [model] in await model.start() }
                    hosting = NSHostingView(rootView: CanvasView(
                        session: session, containerID: postID, model: model))
                    hosting.frame = NSRect(x: 0, y: 0, width: 900, height: 700)
                    window.contentView = hosting
                    let remounted = await settle(window, hosting, within: Self.eventBound) {
                        model.projection.cards.count >= 100
                    }
                    try #require(remounted, """
                        [\(tag)] the remounted canvas held \(model.projection.cards.count) \
                        of 100 cards after \(Int(Self.eventBound)) s
                        """)
                }
                try await perform(action)
                await settle(window, hosting, tag: tag) {
                    ModelReading(projection: model.projection, authority: model.authority)
                }
                // No await between the settle's quiet turn and the check (its
                // board reads run before its first await): an adoption landing
                // there would be read before it is drawn.
                try await checkCanvasInvariants(tag: tag)
            }

            // Quiescence: the pipeline drains.
            await session.autosave(forPost: postID).flushNow()
            for (action, minimum) in [("focus", 1), ("type", 1), ("switch", 1),
                                      ("drag", 1), ("orderRound", 1),
                                      ("fitAllRound", 1), ("remount", 1)] {
                #expect((counts[action] ?? 0) >= minimum,
                        "non-vacuity: \(action) ran (seed \(seed))")
            }
        }
    }
}
