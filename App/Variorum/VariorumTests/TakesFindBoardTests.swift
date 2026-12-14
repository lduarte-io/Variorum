//
//  TakesFindBoardTests.swift
//  VariorumTests
//
//  18l-c UNIT U7 — SEARCH IN TAKES on a REAL mounted board (the
//  `TakesArticleWatchTests` harness: a real window, a real hosting view, the
//  article's real `NSScrollView`). What these hold:
//
//  - **LEDGER ROW 7, TRACED** (her report: *"even though your cursor is
//    placed, tapping keys won't make you edit (i.e. the take that you are
//    navigated to isn't active…)"*): the entry ring can land on a take whose
//    row the lazy column has not built — the authority says LIVE, and AppKit
//    has no text view to hold the keyboard;
//  - **the design brief's decision 6, its answer**: a find step makes the
//    match's take LIVE with the match SELECTED and REVEALED through the one
//    landing authority — and the keyboard follows the Write bar's convention
//    (⌘G from the board: the take takes it; ⏎ in the field: the field keeps
//    it; Esc: it goes back to the take, her place kept) — so she can TYPE;
//  - R-18l-10: an off-scope match is COUNTED on its block, and stepping onto
//    it EXPANDS that block's fan and selects the match in its card;
//  - decision 7: a read pane wears its matches (the attributed-string paint);
//  - P1: a settle recounts only the takes whose text moved.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import Observation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("18l-c U7 — search in Takes, on a mounted board", .serialized, .leftWindowsLetGo)
struct TakesFindBoardTests {

    // MARK: - Harness (`TakesArticleWatchTests`' pattern)

    private func pump(_ seconds: TimeInterval = 0.05) {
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
            pump(0.02)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    /// One generous wall-clock bound for every event these pins wait on: a
    /// whole-target run stretches each turn, so an event is waited for by
    /// the clock, and one that never comes fails by name.
    nonisolated private static let eventBound: TimeInterval = 10

    /// A wait for an EVENT: `settle`'s turn (forced layout and display, a
    /// 20-ms pump, a yield, a 20-ms sleep) until `predicate` holds, under one
    /// wall-clock bound — never a count of turns, which work paced by the
    /// wall clock (the article landing's corrections) can outrun in a slow
    /// host. Returns whether it held; the caller fails by name when it did not.
    private func settle(
        _ window: NSWindow, _ hosting: NSView,
        within seconds: TimeInterval, until predicate: () -> Bool
    ) async -> Bool {
        let bound = Date().addingTimeInterval(seconds)
        repeat {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump(0.02)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return true }
        } while Date() < bound
        return false
    }

    private func panes(in view: NSView) -> [PaneTextView] {
        var found: [PaneTextView] = []
        if let pane = view as? PaneTextView { found.append(pane) }
        for sub in view.subviews { found.append(contentsOf: panes(in: sub)) }
        return found
    }

    private func pane(_ variantID: String, role: String = "article", in view: NSView) -> PaneTextView? {
        panes(in: view).first { $0.identifier?.rawValue == "pane:\(role)|\(variantID)" }
    }

    /// Any pane showing this take, whatever its role (a fan card is "mini" or
    /// "card" by style).
    private func anyPane(_ variantID: String, in view: NSView) -> [PaneTextView] {
        panes(in: view).filter { $0.identifier?.rawValue.hasSuffix("|\(variantID)") == true }
    }

    private func articleScrollView(in root: NSView) -> NSScrollView? {
        guard let pane = panes(in: root)
            .first(where: { $0.identifier?.rawValue.hasPrefix("pane:article|") == true })
        else { return nil }
        var outermost: NSScrollView?
        var current: NSView? = pane.superview
        while let node = current, node != root {
            if let scroll = node as? NSScrollView { outermost = scroll }
            current = node.superview
        }
        return outermost
    }

    private func isOnScreen(_ pane: PaneTextView, _ article: NSScrollView) -> Bool {
        let frame = pane.convert(pane.bounds, to: article.contentView)
        let visible = article.contentView.bounds
        return frame.minY >= visible.minY - 2 && frame.maxY <= visible.maxY + 2
    }

    /// The find bar's text field — the one field on the board — by its prompt.
    private func findField(in view: NSView) -> NSTextField? {
        if let field = view as? NSTextField, field.isEditable,
           field.placeholderString == TakesFindCopy.fieldPrompt
            || field.placeholderAttributedString?.string == TakesFindCopy.fieldPrompt {
            return field
        }
        for sub in view.subviews {
            if let field = findField(in: sub) { return field }
        }
        return nil
    }

    /// Who holds the keyboard, in the words a failure needs: a pane by its
    /// block's number and its liveness at that moment, the find field's
    /// editor, the window, nothing.
    enum KeyboardHolder: Equatable, CustomStringConvertible {
        case livePane(block: Int)
        case readPane(block: Int)
        case findField
        case window
        case nothing
        case other(String)

        var description: String {
            switch self {
            case .livePane(let block): "block \(block)'s LIVE pane"
            case .readPane(let block): "block \(block)'s READ pane"
            case .findField: "the find field's editor"
            case .window: "the window"
            case .nothing: "nothing"
            case .other(let type): "a \(type)"
            }
        }

        var isLivePane: Bool { if case .livePane = self { true } else { false } }
        var isReadPane: Bool { if case .readPane = self { true } else { false } }
    }

    func keyboardHolder(
        _ responder: NSResponder?, in window: NSWindow, hosting: NSView,
        blocks: [(block: String, variant: String)]
    ) -> KeyboardHolder {
        guard let responder else { return .nothing }
        if responder === window { return .window }
        if let pane = responder as? PaneTextView {
            let variant = pane.identifier?.rawValue.split(separator: "|").last.map(String.init)
            let block = (blocks.firstIndex { $0.variant == variant } ?? -1) + 1
            return pane.isEditable ? .livePane(block: block) : .readPane(block: block)
        }
        if let text = responder as? NSTextView, text.isFieldEditor,
           let owner = text.delegate as? NSView, owner.isDescendant(of: hosting) {
            return .findField
        }
        return .other(String(describing: type(of: responder)))
    }

    /// Every keyboard move in a window from the moment it starts, each
    /// described when it happened (a pane's liveness then, not later).
    @MainActor
    private final class ResponderTrail {
        private(set) var moves: [KeyboardHolder] = []
        private var observation: NSKeyValueObservation?

        init(_ window: NSWindow, describe: @escaping @MainActor @Sendable (NSResponder?) -> KeyboardHolder) {
            observation = window.observe(\.firstResponder, options: [.new]) { [weak self] observed, _ in
                MainActor.assumeIsolated {
                    self?.moves.append(describe(observed.firstResponder))
                }
            }
        }

        func stop() {
            observation?.invalidate()
            observation = nil
        }
    }

    /// When each of a board's landing corrections was DECIDED, on the wall
    /// clock the landing itself runs on: the observation fires inside the
    /// watch's decision (the count's write), before the board spends it.
    @MainActor
    private final class CorrectionClock {
        private(set) var decided: [CFAbsoluteTime] = []
        private var stopped = false

        func watch(_ model: TakesViewModel) {
            guard !stopped else { return }
            withObservationTracking {
                _ = model.articleLandingCorrections
            } onChange: { [weak self, weak model] in
                let now = CFAbsoluteTimeGetCurrent()
                MainActor.assumeIsolated {
                    guard let self, let model, !self.stopped else { return }
                    self.decided.append(now)
                    // Tracking fires once; re-armed after this write lands
                    // (corrections are spaced by the landing's hold).
                    Task { @MainActor [weak self, weak model] in
                        guard let self, let model else { return }
                        self.watch(model)
                    }
                }
            }
        }

        func stop() { stopped = true }
    }

    /// Whether the entry landing's DEBUG story shows the column re-estimating
    /// (`content=`) after the landing's second correction (`HOP 2`).
    private func reEstimatedAfterSecondCorrection(_ model: TakesViewModel) -> Bool {
        let lines = model.board.article.landingStory.lines
        guard let land = lines.lastIndex(where: { $0.hasSuffix(" LAND") }),
              let hop2 = lines[land...].firstIndex(where: { $0.hasPrefix("HOP 2 ") })
        else { return false }
        return lines[(hop2 + 1)...].contains { $0.hasPrefix("content=") }
    }

    private struct Fixture: @unchecked Sendable {
        let postID: String
        let blocks: [(block: String, variant: String)]
        let defaults: UserDefaults
    }

    nonisolated private static func proseText(_ i: Int) -> String {
        "Paragraph \(i). Honest prose on the measured line, long enough to wrap "
            + "once at the article's measure so the rows have real height."
    }

    private func withSession(
        blocks: Int,
        text: @escaping @MainActor (Int) -> String = { TakesFindBoardTests.proseText($0) },
        prepare: @MainActor (AppSession, [(block: String, variant: String)]) throws -> Void = { _, _ in },
        _ body: @MainActor (
            _ session: AppSession, _ fixture: Fixture, _ db: AppDatabase,
            _ mount: @MainActor (TakesViewModel) async -> (NSWindow, NSHostingView<TakesBoardView>)
        ) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        let suiteName = "TakesFindBoard-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 42))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let post = try session.operations.createPost(title: "find fixture")
            var made: [(block: String, variant: String)] = []
            for i in 1...blocks {
                let minted = try session.operations.newBlock(
                    in: post.id, text: text(i), registeringUndo: false)
                made.append((minted.block.id, minted.variant.id))
            }
            try prepare(session, made)
            let fixture = Fixture(postID: post.id, blocks: made, defaults: defaults)

            var windows: [NSWindow] = []
            defer {
                for window in windows {
                    window.orderOut(nil)
                    window.close()
                }
            }
            let mount: @MainActor (TakesViewModel) async -> (
                NSWindow, NSHostingView<TakesBoardView>
            ) = { model in
                let (window, hosting) = self.bareMount(model, session: session, postID: post.id)
                windows.append(window)
                await self.settle(window, hosting, until: {
                    self.panes(in: hosting).contains {
                        $0.identifier?.rawValue.hasPrefix("pane:article|") == true
                    }
                })
                await self.settle(window, hosting, until: { false }, maxTurns: 8)
                return (window, hosting)
            }
            try await body(session, fixture, db, mount)
        }
    }

    /// The board in its window with NO settle (the mount's first half). The
    /// caller closes the window.
    private func bareMount(
        _ model: TakesViewModel, session: AppSession, postID: String
    ) -> (NSWindow, NSHostingView<TakesBoardView>) {
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: TakesBoardView(session: session, postID: postID, model: model))
        hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return (window, hosting)
    }

    /// **Showing 1 of the mode round trip the Esc pins stage:** the entry
    /// reveals her block, her hand ends the landing and scrolls the page to
    /// the top, and the board leaves — so the next mount's remembered page
    /// (the TOP) does not hold her block, and its entry landing reveals it.
    /// Her HAND ends the landing first: in the app her wheel scroll is
    /// `isPositionedByUser` and ends it, while the harness's clip scroll is
    /// not seen as hers (the `TakesArticleScrollTests` pattern) — without it
    /// a still-watched landing corrects the page back before she leaves.
    private func showTheEntryThenLeaveAtTheTop(
        _ first: TakesViewModel, target: (block: String, variant: String),
        mount: @MainActor (TakesViewModel) async -> (NSWindow, NSHostingView<TakesBoardView>)
    ) async throws {
        let (window1, hosting1) = await mount(first)
        let article1 = try #require(articleScrollView(in: hosting1))
        let revealed = await settle(window1, hosting1, within: Self.eventBound) {
            self.pane(target.variant, in: hosting1).map { self.isOnScreen($0, article1) } ?? false
        }
        try #require(revealed, """
            showing 1: the entry landing never put her block's row on screen in \
            \(Int(Self.eventBound)) s
            """)
        first.clearArticleLanding()
        article1.contentView.scroll(to: .zero)
        article1.reflectScrolledClipView(article1.contentView)
        let atTheTop = await settle(window1, hosting1, within: Self.eventBound) {
            first.rememberedArticlePlace == TakesBoardLayout.ArticlePlace.top
        }
        try #require(atTheTop, """
            showing 1: the session never remembered the page at the TOP in \
            \(Int(Self.eventBound)) s (it holds \(String(describing: first.rememberedArticlePlace)))
            """)
        // Leaving: the board unmounts (its handlers go with it).
        window1.contentView = nil
        first.teardown()
        window1.orderOut(nil)
    }

    private func landingModel(
        session: AppSession, fixture: Fixture, db: AppDatabase
    ) async throws -> TakesViewModel {
        let model = TakesViewModel(
            session: session, postID: fixture.postID, defaults: fixture.defaults)
        model.landingEnabled = true
        model.adopt(try await db.read { try Queries.takesProjection($0, post: fixture.postID) })
        return model
    }

    /// The entry fact, the way the app sets it (the reveal pins' road).
    private func enterOn(
        _ block: (block: String, variant: String), _ router: CommandRouter, _ postID: String
    ) -> UUID {
        router.forgetCurrentBlock(for: postID)
        let token = router.registerDetail(postID: postID, mode: .write) { _ in }
        router.noteFocusedBlock(block.block, variantID: block.variant, postID: postID, utf16Offset: 0)
        return token
    }

    private func range(of needle: String, in text: String, occurrence: Int = 0) -> NSRange {
        TakesFindPlan.ranges(of: needle, in: text)[occurrence]
    }

    // MARK: - LEDGER ROW 7 — the trace, and the find's answer

    /// **LEDGER ROW 7 — road A, now CLOSED on the mode-switch door (18l-c U8,
    /// her R-18l-13) — then the find's answer.** Her sequence: in Takes on a
    /// block, scroll away, go to Write and come back.
    ///
    /// **RE-ARMED AS THE RULED CHANGE (U8 — the U8 RECORD names old → new).**
    /// OLD (the U7 trace, green on both sides then): her R-Q21 round trip
    /// restored the page she left and the entry landing STOOD DOWN, so block
    /// 40's row was never built — `pane(block 40) == nil` and no text view held
    /// the keyboard (*"tapping keys won't make you edit"*). NEW (R-18l-13: *"caret
    /// anchors the editing modes"*): the entry landing no longer stands down — it
    /// rides through the restore and REVEALS her block, so its pane is BUILT, on
    /// screen, LIVE, and it HOLDS THE KEYBOARD: tapping keys edits. RED on the
    /// pre-U8 tree (the stand-down): `pane == nil`.
    ///
    /// **The find's answer (U7's decision 6) rides unchanged:** she finds a word
    /// in that block — ⏎ in the field — and the match is SELECTED in the live
    /// take; the field keeps the keyboard (⏎ would step again); Esc closes the
    /// bar and hands the keyboard to the take, her place kept; and a keystroke
    /// then EDITS the take.
    @Test func ledgerRowSevenTracedAndAFindStepMakesTheTakeTypeable() async throws {
        try await withSession(blocks: 60, text: {
            $0 == 40
                ? "Paragraph 40 names Kilimanjaro once, long enough to wrap at the measure."
                : TakesFindBoardTests.proseText($0)
        }) { session, fixture, db, mount in
            let router = session.commandRouter
            let target = fixture.blocks[39]
            let token = enterOn(target, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }

            // Showing 1: the entry lands on block 40 and reveals it.
            let first = try await landingModel(session: session, fixture: fixture, db: db)
            let (window1, hosting1) = await mount(first)
            let article1 = try #require(articleScrollView(in: hosting1))
            let deadline1 = Date().addingTimeInterval(4)
            while !(pane(target.variant, in: hosting1).map { isOnScreen($0, article1) } ?? false),
                  Date() < deadline1 {
                await settle(window1, hosting1, until: { false }, maxTurns: 2)
            }
            let entered = try #require(pane(target.variant, in: hosting1),
                                       "non-vacuity: the entry built block 40's pane")
            #expect(entered.isEditable && window1.firstResponder === entered,
                    "non-vacuity: on arrival the ring's take holds the keyboard")

            // Her scroll away — to the top — then leaving the board. Her HAND
            // ends the entry landing first (in the app her wheel scroll is
            // `isPositionedByUser` and ends it; the harness's clip scroll is not
            // seen as hers — the `TakesArticleScrollTests` pattern; U8: without
            // it a still-watched landing corrects the page back before she leaves).
            first.clearArticleLanding()
            article1.contentView.scroll(to: .zero)
            article1.reflectScrolledClipView(article1.contentView)
            await settle(window1, hosting1, until: { false }, maxTurns: 12)
            // Leaving: the board unmounts (its handlers go with it).
            window1.contentView = nil
            first.teardown()
            window1.orderOut(nil)

            // Showing 2 — the round trip (nothing clicked between).
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            await settle(window, hosting, until: { false }, maxTurns: 16)
            let ring = try #require(model.focusedPane, "the entry ring landed")
            #expect(ring.blockID == target.block, "…on her block (the note's current block)")
            #expect(model.isPaneLive(ring), "the authority says its take is LIVE")
            // R-18l-13 (U8): the entry landing reveals her block — road A is gone.
            let article2 = try #require(articleScrollView(in: hosting))
            let revealedBy = Date().addingTimeInterval(4)
            while !(pane(target.variant, in: hosting).map { isOnScreen($0, article2) } ?? false),
                  Date() < revealedBy {
                await settle(window, hosting, until: { false }, maxTurns: 2)
            }
            let back = try #require(pane(target.variant, in: hosting),
                                    """
                                    R-18l-13: the entry landing revealed block 40, so its pane is BUILT \
                                    (road A — the pre-U8 stand-down — left it nil)
                                    """)
            #expect(isOnScreen(back, article2), "…on screen")
            await settle(window, hosting, until: { window.firstResponder === back }, maxTurns: 20)
            #expect(back.isEditable && window.firstResponder === back,
                    "…LIVE and holding the keyboard: tapping keys edits (her row-7 report, answered)")

            // The find's answer: find the word, ⏎ in the field.
            model.find.open()
            await settle(window, hosting, until: { model.find.fieldHoldsKeyboard }, maxTurns: 20)
            #expect(model.find.fieldHoldsKeyboard, "precondition: the bar's field took the keyboard")
            model.find.setQuery("kilimanjaro")
            #expect(model.find.countFace == "1 match")
            model.find.next()
            let article = try #require(articleScrollView(in: hosting))
            let deadline = Date().addingTimeInterval(4)
            while !(pane(target.variant, in: hosting).map { isOnScreen($0, article) } ?? false),
                  Date() < deadline {
                await settle(window, hosting, until: { false }, maxTurns: 2)
            }
            let landed = try #require(pane(target.variant, in: hosting),
                                      "the step's landing revealed block 40's row")
            let match = range(of: "kilimanjaro", in: landed.string)
            // U8: the take is ALREADY live and on screen (R-18l-13 revealed it),
            // so the loop above exits at once — the step reaches the pane by
            // its request on the next render (U7's already-live road), which
            // this waits for (bounded).
            await settle(window, hosting, until: { landed.selectedRange() == match }, maxTurns: 20)
            #expect(isOnScreen(landed, article), "the match's row is on screen")
            #expect(landed.isEditable, "its take is LIVE")
            #expect(landed.selectedRange() == match, "with the match SELECTED")
            #expect(window.firstResponder !== landed,
                    "stepped from the field, the field KEEPS the keyboard — ⏎ steps again")
            #expect(model.find.countFace == "1 of 1")

            // Esc: the bar closes, the keyboard goes to the take, her place kept.
            model.find.close()
            await settle(window, hosting, until: { window.firstResponder === landed }, maxTurns: 20)
            #expect(window.firstResponder === landed, "Esc hands the keyboard to the take")
            #expect(landed.selectedRange() == match, "her place kept")

            // …and tapping a key EDITS the take (the row-7 complaint, answered).
            landed.insertText("K2", replacementRange: landed.selectedRange())
            #expect(landed.string.contains("names K2 once"), "the keystroke replaced the match")
            #expect(model.liveBuffers[target.variant]?.contains("names K2 once") == true,
                    "…and reached the take's buffer (autosave's road)")
        }
    }

    /// **The Esc boundary's oracle, ruled road (a) of QUESTIONS #157 (7)** —
    /// after Esc with no built pane for the ring's take, the WINDOW keeps the
    /// keyboard (or nothing holds it), pinned plain: never a pane, never the
    /// find field's editor. The known issue is the RING's take receiving it —
    /// road (b), which this boundary does not do; the day Esc starts handing
    /// it the keyboard here the known issue stops being recorded and the pin
    /// says so loudly. Shared with any staging that must read the very lines
    /// the pin runs; the caller waits for Esc's render first.
    func expectTheWindowKeepsTheKeyboardAfterEsc(
        window: NSWindow, hosting: NSView, ringVariant: String,
        blocks: [(block: String, variant: String)],
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let holder = keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: blocks)
        #expect(holder == .window || holder == .nothing, """
            after Esc the window (or nothing) holds the keyboard — never a pane, never the find \
            field's editor; it is \(holder)
            """, sourceLocation: sourceLocation)
        let ringHoldsIt = (window.firstResponder as? PaneTextView)?
            .identifier?.rawValue.hasSuffix("|\(ringVariant)") == true
        withKnownIssue(
            "QUESTIONS #157 (7): Esc's hand-back has no built pane to reach — the window keeps the keyboard until a click or the ring's row scrolls back",
            sourceLocation: sourceLocation
        ) {
            #expect(ringHoldsIt, """
                the ring's take holds the keyboard after Esc — road (b) was flipped, or the column now \
                builds the ring's row: re-read the boundary (it is \(holder))
                """, sourceLocation: sourceLocation)
        }
    }

    /// **⌘F after the entry landing has ENDED: the field took the keyboard.**
    /// The bar's focus request can be carried out against a READ pane when the
    /// update that inserts the bar also re-lays out the column (measured after
    /// the landing's end: `notes/plans/vx-1260/unit-3-active-host.md`); the
    /// bar then asks once more. Without the field, the traced misroute — a
    /// READ pane holding the keyboard, no live pane and never the field's
    /// editor since ⌘F — fails plainly and ends the pin there (`false`); any
    /// other state fails by name as a third state. Shared with any staging
    /// that must read the very lines the pin runs.
    func expectTheFieldTookTheKeyboardOrTheTracedMisroute(
        fieldTook: Bool, holder: KeyboardHolder, movesSinceCommandF moves: [KeyboardHolder],
        sourceLocation: SourceLocation = #_sourceLocation
    ) -> Bool {
        guard !fieldTook else { return true }
        let facts = "the keyboard: \(holder); its moves since ⌘F: \(moves); NSApp.isActive=\(NSApp.isActive)"
        let misrouted = holder.isReadPane && !moves.contains { $0.isLivePane || $0 == .findField }
        #expect(misrouted, """
            precondition: the field took the keyboard within \(Int(Self.eventBound)) s, or the traced misroute \
            (a READ pane holding it, no live pane and never the field's editor since ⌘F) — a third state: \(facts)
            """, sourceLocation: sourceLocation)
        if misrouted {
            #expect(fieldTook, "the find field took the keyboard after ⌘F — \(facts)", sourceLocation: sourceLocation)
        }
        return false
    }

    /// **Esc when the ring's take has no built pane** — the ruled boundary
    /// (QUESTIONS #157 (7), road (a) as built): `close()` sends the hand-back
    /// to the live take, no realized pane consumes it, the bar unmounts and
    /// the WINDOW holds the keyboard until she clicks a take or the ring's row
    /// scrolls back in (that born-live pane then claims it). Esc never moves
    /// the page — decision 1's "her place kept" — pinned plain beside it.
    ///
    /// The state is staged through the N9 door: the mode round trip now
    /// BUILDS the ring's pane (asserted plain below), and the one natural
    /// road left into the state — her scrolling the ring's row out of the
    /// column while the bar holds the keyboard — is not drivable by this
    /// harness (measured: a programmatic clip scroll is undone by the bound
    /// `ScrollPosition`, and a synthesized wheel is not routed into SwiftUI's
    /// scroll view).
    ///
    /// ⌘F waits for the entry landing to END. Pressed inside it, ⌘F meets the
    /// landing's corrections on the wall clock — that race and ⌘F ending a
    /// pending landing are the next pin's, which forces them. The field must
    /// take the keyboard here; a READ pane holding it instead fails plainly
    /// (`expectTheFieldTookTheKeyboardOrTheTracedMisroute`).
    @Test func escWithNoBuiltPaneForTheRingIsANamedBoundary() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let target = fixture.blocks[39]
            let token = enterOn(target, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let first = try await landingModel(session: session, fixture: fixture, db: db)
            try await showTheEntryThenLeaveAtTheTop(first, target: target, mount: mount)

            // Showing 2 — the round trip: the entry landing reveals block 40,
            // and ends.
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            let landingEnded = await settle(window, hosting, within: Self.eventBound) {
                model.articleLanding == nil
            }
            try #require(landingEnded, """
                precondition: the entry landing ended before ⌘F — it was still pending after \
                \(Int(Self.eventBound)) s
                """)
            let ring = try #require(model.focusedPane, "precondition: the entry ring landed")
            #expect(ring.blockID == target.block && model.isPaneLive(ring),
                    "precondition: the authority says LIVE")
            #expect(pane(target.variant, in: hosting) != nil,
                    "R-18l-13: the mode round trip BUILDS the ring's pane — the entry road into this boundary is gone")

            // ⌘F — the field takes the keyboard (or, in an active app, the traced
            // misroute, which ends the pin here).
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            model.find.open()
            let fieldTook = await settle(window, hosting, within: Self.eventBound) {
                model.find.fieldHoldsKeyboard
            }
            let holderAfterOpen = keyboardHolder(
                window.firstResponder, in: window, hosting: hosting, blocks: fixture.blocks)
            guard expectTheFieldTookTheKeyboardOrTheTracedMisroute(
                fieldTook: fieldTook, holder: holderAfterOpen, movesSinceCommandF: trail.moves)
            else { return }

            // THE STATE, staged directly: the ring LIVE on a take whose row the
            // lazy column has not built (block 56, far below the page).
            let far = fixture.blocks[55]
            model.landAuthorityFocus(TakesViewModel.PaneKey(
                columnID: TakesViewModel.takesMainColumnID,
                blockID: far.block, variantID: far.variant))
            let leftBlock40 = await settle(window, hosting, within: Self.eventBound) {
                self.pane(target.variant, in: hosting).map { !$0.isEditable } ?? true
            }
            #expect(leftBlock40, """
                precondition: the ring's move reached the board — block 40's pane was still live after \
                \(Int(Self.eventBound)) s
                """)
            let farRing = try #require(model.focusedPane, "precondition: the ring moved")
            #expect(farRing.blockID == far.block && model.isPaneLive(farRing),
                    "precondition: the authority says block 56's take is LIVE")
            #expect(model.articleLanding == nil,
                    "precondition: the N9 door starts no landing — nothing paced by a clock can bring block 56's row in")
            #expect(pane(far.variant, in: hosting) == nil,
                    "precondition: the column never built block 56's row — no pane for the live take")

            // Esc — the hand-back has nowhere to land.
            model.find.close()
            let barClosed = await settle(window, hosting, within: Self.eventBound) {
                self.findField(in: hosting) == nil
            }
            #expect(barClosed, "Esc closed the bar — its field was still on the board after \(Int(Self.eventBound)) s")
            // The ruled half, pinned plain: her place kept — Esc armed no
            // landing (so nothing can move the page later) and did not move it.
            #expect(model.articleLanding == nil, "Esc starts no landing")
            #expect(pane(far.variant, in: hosting) == nil,
                    "Esc never moves the page (decision 1's 'her place kept')")
            expectTheWindowKeepsTheKeyboardAfterEsc(
                window: window, hosting: hosting, ringVariant: far.variant, blocks: fixture.blocks)
        }
    }

    /// How many times the forced race runs in one host: once, unless a run
    /// asks for more with `TEST_RUNNER_VARIORUM_TAKES_FIND_RACE_REPS=N` in
    /// front of `xcodebuild` (the host sees it without the prefix).
    nonisolated static let raceReps: [Int] = {
        let asked = ProcessInfo.processInfo.environment["VARIORUM_TAKES_FIND_RACE_REPS"]
            .flatMap { Int($0) } ?? 1
        return Array(1...max(1, asked))
    }()

    /// The forced test's reps run in this host, and those whose first request
    /// really misrouted — the count its log line prints.
    private static var forcedReps = 0
    private static var forcedRepsMisrouted = 0

    /// **⌘F right after the entry landing's second correction has re-laid out
    /// the column: the bar's field still gets the keyboard** — the race ⌘F
    /// pressed inside the pending landing can meet, hit on purpose (the trace:
    /// `notes/plans/vx-1233/inv-vx-701.md` §9; the name keeps the race it
    /// forces). In the update that inserts the bar, SwiftUI's focus bridge
    /// carries the bar's focus request out against a READ pane; the bar,
    /// finding its field without the keyboard, asks once more.
    ///
    /// The order is reached by construction, never by a delay: the showing-2
    /// board is mounted bare so this poll owns every turn; a correction is
    /// decided on the main queue, which runs only at this body's awaits, so a
    /// check after every await sees the second one as soon as it can exist;
    /// then the column's re-estimate after it (the landing story's
    /// `content=` after `HOP 2` — already run during that await, or forced
    /// here); then ⌘F, with no await between that check and the call. Every
    /// premise of the order is a plain expectation; a rep whose order did
    /// not hold is red, never a pass.
    ///
    /// Plain: ⌘F inside the pending landing ends it (the bar's viewport arm),
    /// the bar is on screen with its field attached, the state is the field
    /// holding the keyboard or the traced misroute and nothing else — a READ
    /// pane holding it, no pane claim on the way (a claim only ever takes it
    /// into a LIVE pane), the field never holding it — and then the field
    /// holds the keyboard, the model told.
    @Test(arguments: TakesFindBoardTests.raceReps)
    func commandFRightAfterTheLandingsSecondCorrectionMisroutesTheFieldsFocus(_ rep: Int) async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let target = fixture.blocks[39]
            let token = enterOn(target, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let first = try await landingModel(session: session, fixture: fixture, db: db)
            try await showTheEntryThenLeaveAtTheTop(first, target: target, mount: mount)

            // Showing 2 — the round trip: the entry landing reveals block 40.
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            try #require(model.articleLanding != nil, "premise: the entry landing is pending at the mount")
            let clock = CorrectionClock()
            clock.watch(model)
            let (window, hosting) = bareMount(model, session: session, postID: fixture.postID)
            defer {
                clock.stop()
                window.orderOut(nil)
                window.close()
            }

            // The second correction, decided. Each turn forces the board's
            // layout and pumps it as the harness's settle does; the checks run
            // after every one-millisecond await.
            let pollBound = Date().addingTimeInterval(Self.eventBound)
            var reached = false
            poll: while Date() < pollBound {
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                pump(0.02)
                let turnEnds = Date().addingTimeInterval(0.02)
                while Date() < turnEnds {
                    try? await Task.sleep(for: .milliseconds(1))
                    if model.articleLandingCorrections >= 2 {
                        reached = true
                        break poll
                    }
                    if model.articleLanding == nil { break poll }
                }
            }
            try #require(reached, """
                premise: the entry landing made a second correction — it \
                \(model.articleLanding == nil ? "ended" : "was still pending after \(Int(Self.eventBound)) s") \
                with \(model.articleLandingCorrections) (story: \
                \(model.board.article.landingStory.lines.suffix(8).joined(separator: " | ")))
                """)

            // Then the column's re-estimate after it: forced here when the
            // await that saw the correction did not already run it — first
            // synchronous passes (nothing paced by a clock or another queue
            // runs between them), then one-millisecond awaits for the run
            // loop's own pass.
            var forcedPasses = 0
            var awaitedMs = 0
            let reEstimateBound = Date().addingTimeInterval(1)
            while !reEstimatedAfterSecondCorrection(model) {
                if forcedPasses < 3 {
                    forcedPasses += 1
                    hosting.layoutSubtreeIfNeeded()
                    window.layoutIfNeeded()
                    window.displayIfNeeded()
                } else if Date() < reEstimateBound {
                    try? await Task.sleep(for: .milliseconds(1))
                    awaitedMs += 1
                } else {
                    break
                }
            }

            // The premises, read with no await before ⌘F.
            let story = model.board.article.landingStory.lines
            let corrections = model.articleLandingCorrections
            let pendingAtOpen = model.articleLanding != nil
            let reEstimated = reEstimatedAfterSecondCorrection(model)
            let p40 = pane(target.variant, in: hosting)
            let p40LiveAndHolding = p40.map { $0.isEditable && window.firstResponder === $0 } ?? false
            let blocks = fixture.blocks
            let describe: @MainActor @Sendable (NSResponder?) -> KeyboardHolder = { responder in
                self.keyboardHolder(responder, in: window, hosting: hosting, blocks: blocks)
            }
            let trail = ResponderTrail(window, describe: describe)
            defer { trail.stop() }
            let openedAt = CFAbsoluteTimeGetCurrent()
            model.find.open()
            let openEndedTheLanding = model.articleLanding == nil

            let msAfter = clock.decided.count >= 2
                ? "\(Int(((openedAt - clock.decided[1]) * 1000).rounded())) ms" : "? ms"
            let hop2 = story.last { $0.hasPrefix("HOP 2 ") } ?? "no HOP 2 line"
            let pass = forcedPasses == 0
                ? "ran before the poll saw the correction"
                : "after \(forcedPasses) forced pass(es) and \(awaitedMs) ms of awaits"
            let order = "rep \(rep): \(hop2); ⌘F \(msAfter) after it was decided; the re-estimate \(pass)"
            #expect(corrections == 2, "premise: two corrections counted at ⌘F (\(corrections)) — \(order)")
            #expect(pendingAtOpen, "premise: the landing is pending at ⌘F — \(order)")
            #expect(reEstimated, """
                premise: the column reported its re-estimate after the second correction — \(order) \
                (story: \(story.suffix(8).joined(separator: " | ")))
                """)
            #expect(p40LiveAndHolding, """
                premise: block 40's pane is live and holds the keyboard at ⌘F (it is \
                \(describe(window.firstResponder))) — \(order)
                """)
            #expect(openEndedTheLanding, "⌘F inside a pending landing ends it (the bar's viewport arm) — \(order)")

            // The bar's one focus request, carried out: wait for the update that
            // inserts the bar to resolve it — the field holding the keyboard
            // (and the model told), or a read pane holding it.
            @MainActor func fieldTookTheKeyboard() -> Bool {
                model.find.fieldHoldsKeyboard && describe(window.firstResponder) == .findField
            }
            let resolved = await settle(window, hosting, within: Self.eventBound) {
                guard self.findField(in: hosting)?.window === window else { return false }
                return describe(window.firstResponder).isReadPane || fieldTookTheKeyboard()
            }
            // Whether this rep's order really misrouted the request is the
            // host's, not the pin's (the misroute depends on the machine's
            // state), so the pin does not require it; it counts the reps that
            // did, in its own log line, so a run's log says whether the re-ask
            // was exercised at all.
            let misroutedThisRep = resolved && describe(window.firstResponder).isReadPane
            Self.forcedReps += 1
            if misroutedThisRep { Self.forcedRepsMisrouted += 1 }
            print("""
                VX1293-FORCED rep \(rep): the first request \
                \(misroutedThisRep ? "misrouted to \(describe(window.firstResponder))" : "did not misroute"); \
                misrouted in \(Self.forcedRepsMisrouted) of \(Self.forcedReps) reps run
                """)
            // A read pane holding it is the misroute, which the bar answers by
            // asking once more: wait for that ask's outcome under the same bound.
            if resolved, !fieldTookTheKeyboard() {
                _ = await settle(window, hosting, within: Self.eventBound) { fieldTookTheKeyboard() }
            }
            let holder = describe(window.firstResponder)
            let appKey = NSApp.keyWindow.map { $0 === window ? "this window" : "another window" } ?? "none"
            let facts = """
                \(order); the keyboard: \(holder); its moves since ⌘F: \(trail.moves); \
                fieldHoldsKeyboard=\(model.find.fieldHoldsKeyboard); NSApp.isActive=\(NSApp.isActive), \
                window key=\(window.isKeyWindow), the app's key window: \(appKey)
                """
            #expect(resolved, """
                the bar's focus request settled nowhere in \(Int(Self.eventBound)) s — neither the \
                field nor a read pane took the keyboard — \(facts)
                """)
            #expect(findField(in: hosting)?.window === window,
                    "the bar is on screen with its field attached — \(facts)")
            let held = fieldTookTheKeyboard()
            let misrouted = holder.isReadPane && !model.find.fieldHoldsKeyboard
                && !trail.moves.contains { $0.isLivePane || $0 == .findField }
            #expect(held || misrouted, """
                a third state: neither the field holding the keyboard nor the traced misroute (a READ \
                pane holding it, no pane claim on the way, the field never holding it) — \(facts)
                """)
            #expect(held, "the find field took the keyboard — \(facts)")
        }
    }

    // MARK: - The bar asks once more, and only while she has not clicked (A-1170-17)

    /// Showing 2 of the forced test's round trip, mounted bare and driven to
    /// its order — the second correction decided, the column's re-estimate
    /// after it — with the forced test's premises plain. The caller presses ⌘F
    /// with no await after this returns.
    private func reachTheForcedOrder(
        session: AppSession, fixture: Fixture, db: AppDatabase,
        mount: @MainActor (TakesViewModel) async -> (NSWindow, NSHostingView<TakesBoardView>)
    ) async throws -> (TakesViewModel, NSWindow, NSHostingView<TakesBoardView>) {
        let target = fixture.blocks[39]
        let first = try await landingModel(session: session, fixture: fixture, db: db)
        try await showTheEntryThenLeaveAtTheTop(first, target: target, mount: mount)
        let model = try await landingModel(session: session, fixture: fixture, db: db)
        try #require(model.articleLanding != nil, "premise: the entry landing is pending at the mount")
        let (window, hosting) = bareMount(model, session: session, postID: fixture.postID)
        let pollBound = Date().addingTimeInterval(Self.eventBound)
        var reached = false
        poll: while Date() < pollBound {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump(0.02)
            let turnEnds = Date().addingTimeInterval(0.02)
            while Date() < turnEnds {
                try? await Task.sleep(for: .milliseconds(1))
                if model.articleLandingCorrections >= 2 { reached = true; break poll }
                if model.articleLanding == nil { break poll }
            }
        }
        try #require(reached, "premise: the entry landing made a second correction")
        var forcedPasses = 0
        while !reEstimatedAfterSecondCorrection(model), forcedPasses < 3 {
            forcedPasses += 1
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
        }
        #expect(reEstimatedAfterSecondCorrection(model), "premise: the column re-estimated after the second correction")
        #expect(model.articleLanding != nil, "premise: the landing is pending at ⌘F")
        let p40 = pane(target.variant, in: hosting)
        #expect(p40.map { $0.isEditable && window.firstResponder === $0 } ?? false,
                "premise: block 40's pane is live and holds the keyboard at ⌘F")
        return (model, window, hosting)
    }

    /// The bar's whole check, in seconds — a pin staging her click waits past it.
    private static var barCheckSeconds: Double {
        let parts = TakesFindBar.askAgainBound.components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }

    /// The window's first responder is the find field's editor and the model
    /// was told.
    private func fieldHolds(_ model: TakesViewModel, _ window: NSWindow, _ hosting: NSView, _ blocks: [(block: String, variant: String)]) -> Bool {
        model.find.fieldHoldsKeyboard
            && keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: blocks) == .findField
    }

    /// Whether a mouse-down has reached the app since this was made — the same
    /// local-monitor road the bar's gate listens on.
    @MainActor
    private final class MouseDownsSince {
        private(set) var arrived = false
        private var monitor: Any?

        init() {
            monitor = NSEvent.addLocalMonitorForEvents(
                matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]
            ) { [weak self] event in
                MainActor.assumeIsolated { self?.arrived = true }
                return event
            }
        }

        func stop() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }
    }

    /// **After the landing has ENDED, ⌘F in the turn the window narrows: the
    /// field takes the keyboard.** Narrowing re-lays every row of the column
    /// in the very update that inserts the bar, and SwiftUI's focus bridge
    /// carries the bar's request out against a READ pane (or against
    /// nothing) — the after-the-end order of the misroute, reached by
    /// construction with no load and no landing.
    @Test func commandFInTheTurnTheWindowNarrowsGivesTheFieldTheKeyboard() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let target = fixture.blocks[39]
            let token = enterOn(target, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let first = try await landingModel(session: session, fixture: fixture, db: db)
            try await showTheEntryThenLeaveAtTheTop(first, target: target, mount: mount)
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            let ended = await settle(window, hosting, within: Self.eventBound) { model.articleLanding == nil }
            try #require(ended, "premise: the entry landing ended before ⌘F")
            for _ in 0..<4 { await settle(window, hosting, until: { false }, maxTurns: 1) }
            #expect(window.frame.width > 700, "premise: the window starts wider than the article's measure")
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: fixture.blocks) }
            defer { trail.stop() }
            window.setContentSize(NSSize(width: 640, height: 700))
            model.find.open()
            let took = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, fixture.blocks)
            }
            #expect(took, """
                ⌘F in the turn the window narrowed: the find field took the keyboard — it is \
                \(keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: fixture.blocks)); \
                its moves since ⌘F: \(trail.moves)
                """)
        }
    }

    /// **Her click after ⌘F keeps the keyboard where she clicked.** In the
    /// forced order the bar's request lands on a READ pane; before the bar's
    /// one more ask she clicks block 38's take — a real mouse-down and
    /// mouse-up through the app — and when the bar's check is over the
    /// keyboard is in that take, never taken back to the field. Where the
    /// click cannot land, the gate's half alone holds (the branch below says
    /// when).
    @Test func herClickAfterCommandFKeepsTheKeyboardWhereSheClicked() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[39], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let (model, window, hosting) = try await reachTheForcedOrder(
                session: session, fixture: fixture, db: db, mount: mount)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let clicked = fixture.blocks[37].variant
            let pane38 = try #require(pane(clicked, in: hosting), "premise: block 38's row is built")
            model.find.open()
            // The update that inserts the bar carries its request out; the
            // bar's check starts on the next turn.
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            await Task.yield()
            // Her click, before the bar's first look: a mouse-down and its
            // mouse-up queued to the app, which dispatches them at the next turn.
            let point = pane38.convert(NSPoint(x: 30, y: 10), to: nil)
            let stamp = ProcessInfo.processInfo.systemUptime
            let down = try #require(NSEvent.mouseEvent(
                with: .leftMouseDown, location: point, modifierFlags: [], timestamp: stamp,
                windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1))
            let up = try #require(NSEvent.mouseEvent(
                with: .leftMouseUp, location: point, modifierFlags: [], timestamp: stamp + 0.05,
                windowNumber: window.windowNumber, context: nil, eventNumber: 2, clickCount: 1, pressure: 0))
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: fixture.blocks) }
            defer { trail.stop() }
            let mouseDowns = MouseDownsSince()
            defer { mouseDowns.stop() }
            let hostActiveAtTheClick = NSApp.isActive
            NSApp.postEvent(down, atStart: false)
            NSApp.postEvent(up, atStart: false)
            // Past the bar's whole check, by the wall clock.
            let checkOver = Date().addingTimeInterval(Self.barCheckSeconds + 0.4)
            _ = await settle(window, hosting, within: Self.eventBound) { Date() > checkOver }
            let holder = keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: fixture.blocks)
            let atBlock38: (KeyboardHolder) -> Bool = { $0 == .livePane(block: 38) || $0 == .readPane(block: 38) }
            let clickLanded = trail.moves.contains(where: atBlock38) || atBlock38(holder)
            if clickLanded || hostActiveAtTheClick {
                #expect(holder == .livePane(block: 38) || holder == .readPane(block: 38), """
                    her click put the keyboard in block 38's take and it stayed there — it is \(holder)
                    """)
                #expect(!fieldHolds(model, window, hosting, fixture.blocks),
                        "the bar never took the keyboard back from her click — it is \(holder)")
            } else {
                // An inactive host does not route a posted click to its pane:
                // measured alone in the background host, the keyboard never
                // moves to block 38, while in the active host it always does.
                // With the click unlanded the holder proves nothing: the field
                // (the bar's first ask landed) and a read pane (the ask
                // misrouted and the gate held) are both legal outcomes, and the
                // first ask's own late delivery would read as a re-ask. The one
                // fact here is the gate's input: her mouse-down reached the
                // app (A-1170-19).
                #expect(mouseDowns.arrived, """
                    the bar's gate armed: her mouse-down reached the app — none was seen \
                    (an inactive host; the click did not land; the keyboard is \(holder))
                    """)
            }
        }
    }

    /// **A key she types before the bar's one more ask does not cancel it.**
    /// In the forced order the request lands on a READ pane; a character key
    /// then goes to that pane and nowhere (a read pane takes no text) — and
    /// the bar still asks once more, so the field takes the keyboard.
    @Test func aKeyTypedBeforeTheAskAgainDoesNotCancelIt() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[39], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let (model, window, hosting) = try await reachTheForcedOrder(
                session: session, fixture: fixture, db: db, mount: mount)
            defer {
                window.orderOut(nil)
                window.close()
            }
            model.find.open()
            // The update that inserts the bar carries its request out.
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            let before = keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: fixture.blocks)
            // Whether the request misrouted before the key is the host's state,
            // not the pin's premise; the log line records which it was.
            print("VX1293-KEY at the key the keyboard was \(before) (misrouted: \(before.isReadPane))")
            let key = try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: "k", charactersIgnoringModifiers: "k", isARepeat: false, keyCode: 40))
            NSApp.postEvent(key, atStart: false)
            let took = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, fixture.blocks)
            }
            #expect(took, """
                a key typed before the bar's one more ask did not cancel it: the field took the \
                keyboard — it is \(keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: fixture.blocks)) \
                (at the key: \(before))
                """)
        }
    }

    /// **A second ⌘F with the bar up asks again** — her click took the
    /// keyboard to a take once the bar's own check was over; ⌘F through the
    /// router brings it back to the field.
    @Test func aSecondCommandFWithTheBarUpAsksAgain() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let took = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, fixture.blocks)
            }
            #expect(took, "precondition: the first ⌘F gave the field the keyboard")
            let checkOver = Date().addingTimeInterval(Self.barCheckSeconds + 0.4)
            _ = await settle(window, hosting, within: Self.eventBound) { Date() > checkOver }
            let start = try #require(pane(fixture.blocks[0].variant, in: hosting))
            window.makeFirstResponder(start)
            let left = await settle(window, hosting, within: Self.eventBound) { !model.find.fieldHoldsKeyboard }
            #expect(left, "precondition: the keyboard is the board's")
            #expect(router.dispatch(.find(.show)), "the board handles the second ⌘F")
            let again = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, fixture.blocks)
            }
            #expect(again, "a second ⌘F with the bar up gave the field the keyboard again")
        }
    }

    // MARK: - The keys typed after ⌘F (the key hold — A-1170-31, P-1170-6)

    /// U.S.-layout key codes for the letters these pins type.
    nonisolated private static let letterCodes: [Character: UInt16] = [
        "a": 0, "b": 11, "e": 14, "h": 4, "l": 37, "m": 46, "n": 45, "o": 31, "p": 35, "r": 15,
        "s": 1, "t": 17, "x": 7]

    /// One key's down and up — ⏎ (36), Esc (53) — each with the flags it
    /// carried (⇧ can be let go before the key comes up).
    private func key(
        _ characters: String, code: UInt16, _ window: NSWindow,
        down: NSEvent.ModifierFlags = [], up: NSEvent.ModifierFlags = []
    ) throws -> [NSEvent] {
        try [(NSEvent.EventType.keyDown, down), (NSEvent.EventType.keyUp, up)].map { pair in
            try #require(NSEvent.keyEvent(
                with: pair.0, location: .zero, modifierFlags: pair.1,
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: characters, charactersIgnoringModifiers: characters,
                isARepeat: false, keyCode: code))
        }
    }

    /// The hold's bound, in seconds.
    private static var holdBoundSeconds: Double {
        let parts = TakesFindKeyHold.bound.components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }

    /// The main thread busy for `seconds`: no run loop, no update, no
    /// main-queue turn.
    private func stallTheMainThread(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    /// Block 1's take live and holding the keyboard on a mounted board, its
    /// caret at its start — the staging of the kept-key pins below (the chord
    /// and paste pins stage the same by hand).
    private func mountWithBlockOneLive(
        _ session: AppSession, _ fixture: Fixture, _ db: AppDatabase,
        _ mount: @MainActor (TakesViewModel) async -> (NSWindow, NSHostingView<TakesBoardView>)
    ) async throws -> (TakesViewModel, NSWindow, NSHostingView<TakesBoardView>, PaneTextView) {
        let first = fixture.blocks[0]
        let model = try await landingModel(session: session, fixture: fixture, db: db)
        let (window, hosting) = await mount(model)
        let live = await settle(window, hosting, within: Self.eventBound) {
            self.pane(first.variant, in: hosting).map { $0.isEditable && window.firstResponder === $0 } ?? false
        }
        try #require(live, "premise: block 1's take is live and holds the keyboard")
        let take = try #require(pane(first.variant, in: hosting))
        take.setSelectedRange(NSRange(location: 0, length: 0))
        return (model, window, hosting, take)
    }

    /// Each letter's key-down and key-up, as the window receives them.
    private func keyStrokes(_ text: String, _ window: NSWindow) throws -> [NSEvent] {
        var events: [NSEvent] = []
        for character in text {
            let code = try #require(Self.letterCodes[character], "a key code for \(character)")
            for type in [NSEvent.EventType.keyDown, .keyUp] {
                events.append(try #require(NSEvent.keyEvent(
                    with: type, location: .zero, modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                    context: nil, characters: String(character),
                    charactersIgnoringModifiers: String(character), isARepeat: false, keyCode: code)))
            }
        }
        return events
    }

    private func post(_ events: [NSEvent]) {
        for event in events { NSApp.postEvent(event, atStart: false) }
    }

    /// Dispatches every queued key event the way the app's own loop does —
    /// dequeued, then sent (a local monitor sees it inside the send) — with no
    /// layout between. Returns how many it dispatched.
    @discardableResult
    private func dispatchQueuedKeys() -> Int {
        var dispatched = 0
        while let event = NSApp.nextEvent(
            matching: [.keyDown, .keyUp], until: .distantPast, inMode: .default, dequeue: true
        ) {
            NSApp.sendEvent(event)
            dispatched += 1
        }
        return dispatched
    }

    /// Types `text` at her pace: one key, then about one keystroke's interval
    /// of the harness's turns, in which the app's own loop dispatches it.
    private func typeAtHerPace(_ text: String, _ window: NSWindow, _ hosting: NSView) async throws {
        for character in text {
            post(try keyStrokes(String(character), window))
            await settle(window, hosting, until: { false }, maxTurns: 2)
        }
    }

    /// What every pin of the hold says when it fails.
    private func holdFacts(_ model: TakesViewModel, _ window: NSWindow, _ hosting: NSView,
                           _ blocks: [(block: String, variant: String)], moves: [KeyboardHolder]) -> String {
        let hold = model.find.keyHold
        return """
            the query "\(model.find.query)"; the keyboard: \
            \(keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: blocks)); its moves \
            since ⌘F: \(moves); kept \(hold.keysKept), handed to the field \(hold.keysHandedToTheField), \
            landed in the query \(hold.keysLandedInTheQuery), holding \(hold.isHolding); \
            NSApp.isActive=\(NSApp.isActive)
            """
    }

    /// The walk's note (F-W-3's shape): forty paragraphs of 12 to 95 words.
    nonisolated private static func walkText(_ number: Int) -> String {
        let bank = ["the", "village", "of", "remember", "and", "light", "bridges", "a", "morning",
                    "river", "kept", "salt", "hills", "she", "windows", "bell", "once", "over",
                    "through", "shape"]
        let count = [70, 25, 70, 25, 12, 45, 12, 95][number % 8]
        let run = (0..<count).map { bank[(number * 7 + $0 * 3) % bank.count] }.joined(separator: " ")
        return String(format: "P%02d — ", number) + run + "."
    }

    /// A walk block's second take: 23 to 63 words.
    nonisolated private static func walkAlternate(_ number: Int) -> String {
        let bank = ["town", "bell", "over", "the", "dogs", "patrol", "weather", "up", "came", "long"]
        let count = [23, 43, 63][number % 3]
        let run = (0..<count).map { bank[(number * 5 + $0) % bank.count] }.joined(separator: " ")
        return String(format: "P%02d alt — ", number) + run + "."
    }

    /// **P-QUEUED — the queued face, F-W-3's walk by construction.** Write's
    /// caret on block 35 of the walk's note (margin grid, the even blocks from
    /// 13 on fanned and open); into Takes: the entry ring makes block 35's take
    /// LIVE and it holds the keyboard while the entry landing is pending. Then,
    /// in ONE synchronous block with no layout between, ⌘F is handled and her
    /// first letters, already queued behind it, are dispatched right after —
    /// the walk's +200 ms order, where ⌘F waited in the queue behind the
    /// board's first render. The rest of the word follows at her pace while
    /// the bar opens. Every letter reaches the find field in order, and not
    /// one reaches her take. Without the hold, the queued letters are written
    /// into her take (the walk's three reps) and the field gets only the rest.
    @Test func aWordTypedRightBehindCommandFDuringTheEntryLandingReachesTheFieldNeverTheTake() async throws {
        let fanned: (Int) -> Bool = { $0 >= 12 && $0 % 2 == 0 }
        try await withSession(
            blocks: 40, text: { TakesFindBoardTests.walkText($0) },
            prepare: { session, made in
                try session.operations.setFanStyle(.marginGrid)
                for (index, block) in made.enumerated() where fanned(index) {
                    let take = try session.operations.branchVariant(block.block, from: block.variant)
                    try session.operations.autosave(
                        take.id, text: TakesFindBoardTests.walkAlternate(index + 1), charDelta: 40)
                }
            }
        ) { session, fixture, db, _ in
            let router = session.commandRouter
            let target = fixture.blocks[34]
            let token = enterOn(target, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            session.editorRouter.takesExpandedBlocks[fixture.postID] = Set(
                fixture.blocks.indices.filter(fanned).map { fixture.blocks[$0].block })
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            #expect(model.expandedBlocks.contains(target.block),
                    "premise: the walk's fans are open, block 35's among them")
            let (window, hosting) = bareMount(model, session: session, postID: fixture.postID)
            defer {
                window.orderOut(nil)
                window.close()
            }

            // Block 35's take live and holding the keyboard while the landing
            // is pending — checked after every one-millisecond await, so ⌘F
            // comes as soon as it is so.
            @MainActor func herTakeHoldsTheKeyboardMidLanding() -> Bool {
                guard model.articleLanding != nil, let take = pane(target.variant, in: hosting) else { return false }
                return take.isEditable && window.firstResponder === take
            }
            let pollBound = Date().addingTimeInterval(Self.eventBound)
            var reached = false
            poll: while Date() < pollBound {
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                pump(0.02)
                let turnEnds = Date().addingTimeInterval(0.02)
                while Date() < turnEnds {
                    try? await Task.sleep(for: .milliseconds(1))
                    if herTakeHoldsTheKeyboardMidLanding() { reached = true; break poll }
                }
            }
            try #require(reached, """
                premise: block 35's take went live and held the keyboard while the entry landing was \
                pending — within \(Int(Self.eventBound)) s the landing \
                \(model.articleLanding == nil ? "ended first" : "was pending but her take never held the keyboard")
                """)
            let herTake = try #require(pane(target.variant, in: hosting))
            let takeBefore = herTake.string
            let bufferBefore = model.liveBuffers[target.variant]
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }

            // ONE synchronous block: ⌘F handled, her first letters dispatched
            // right behind it, no layout between.
            let word = "harbor"
            let head = try keyStrokes(String(word.prefix(3)), window)
            let handled = router.dispatch(.find(.show))
            post(head)
            let barAbsentAtTheDispatch = findField(in: hosting) == nil
            let dispatched = dispatchQueuedKeys()
            let commandFEndedTheLanding = model.articleLanding == nil

            // The rest of the word at her pace while the bar opens.
            try await typeAtHerPace(String(word.dropFirst(3)), window, hosting)
            _ = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, blocks) && model.find.query == word
                    && !model.find.keyHold.isHolding
            }
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
            #expect(handled, "premise: the board handled ⌘F")
            #expect(commandFEndedTheLanding, "⌘F ended the pending landing — \(facts)")
            #expect(barAbsentAtTheDispatch,
                    "non-vacuity: the bar was not on the board yet when her first letters were dispatched")
            #expect(dispatched == head.count,
                    "non-vacuity: every queued key event was dispatched right behind ⌘F (\(dispatched) of \(head.count))")
            #expect(herTake.string == takeBefore, """
                not a letter reached her take — it begins "\(herTake.string.prefix(24))" — \(facts)
                """)
            #expect(model.liveBuffers[target.variant] == bufferBefore, "her take's buffer is unchanged — \(facts)")
            let aKeyReachedTheField = !model.find.query.isEmpty
            if aKeyReachedTheField || NSApp.isActive {
                #expect(model.find.query == word, "every letter reached the find field, in order — \(facts)")
                #expect(fieldHolds(model, window, hosting, blocks), "the find field holds the keyboard — \(facts)")
            } else {
                // An inactive host where no key reached the field at all —
                // neither a handed-over one nor one typed after the hand-over —
                // so the field's text proves nothing here; the hold's own facts
                // do: it kept her first letters and handed every kept key over.
                let hold = model.find.keyHold
                #expect(hold.keysKept >= 3 && hold.keysHandedToTheField == hold.keysKept, """
                    the hold kept her first letters and handed them to the field (an inactive host; no key \
                    reached the field's text) — \(facts)
                    """)
            }
            #expect(!model.find.keyHold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **P-PROMPT — the focus gap after the misroute.** The forced order (the
    /// bar's request carried out against block 30's READ pane); her word
    /// starts right after the update that inserts the bar, before the bar asks
    /// again, and goes on at her pace. Every letter reaches the find field in
    /// order; blocks 30 and 40 are untouched. Without the hold, the letters
    /// typed in the gap go to the read pane and are lost. Whether this rep's
    /// first request misrouted is the host's state (the forced test's own
    /// log line says the same), printed.
    @Test func aWordTypedInTheFocusGapAfterTheMisrouteReachesTheField() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[39], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let (model, window, hosting) = try await reachTheForcedOrder(
                session: session, fixture: fixture, db: db, mount: mount)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let b30 = fixture.blocks[29], b40 = fixture.blocks[39]
            @MainActor func takes() -> [String?] {
                [pane(b30.variant, in: hosting)?.string, pane(b40.variant, in: hosting)?.string,
                 model.liveBuffers[b30.variant], model.liveBuffers[b40.variant]]
            }
            let before = takes()
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            let word = "lantern"
            model.find.open()
            // The update that inserts the bar carries its request out.
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            let atTheFirstKey = keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: blocks)
            print("VX1293-PROMPT at the first key the keyboard was \(atTheFirstKey) (misrouted: \(atTheFirstKey.isReadPane))")
            post(try keyStrokes(String(word.prefix(1)), window))
            dispatchQueuedKeys()
            try await typeAtHerPace(String(word.dropFirst()), window, hosting)
            _ = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, blocks) && model.find.query == word
                    && !model.find.keyHold.isHolding
            }
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; at the first key: \(atTheFirstKey)"
            #expect(takes() == before, "blocks 30 and 40 are untouched — \(facts)")
            let aKeyReachedTheField = !model.find.query.isEmpty
            if aKeyReachedTheField || NSApp.isActive {
                #expect(model.find.query == word, "every letter reached the find field, in order — \(facts)")
                #expect(fieldHolds(model, window, hosting, blocks), "the find field holds the keyboard — \(facts)")
            } else {
                let hold = model.find.keyHold
                #expect(hold.keysKept >= 1 && hold.keysHandedToTheField == hold.keysKept, """
                    the hold kept the letters typed in the gap and handed them to the field (an inactive host; \
                    no key reached the field's text) — \(facts)
                    """)
            }
            #expect(!model.find.keyHold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **Her click inside the hold ends it; the letters she typed before it
    /// land in the find query (P-1170-6, e1).** A remembered query; the
    /// forced order; ⌘F and her letters right behind it; the bar inserted and
    /// its check started; then her click into block 38's take — a real
    /// mouse-down and mouse-up through the app. Her letters replace the
    /// remembered query whichever way the hold ended (the field took them, or
    /// her click landed them there — the facts say which); no take changed;
    /// the keyboard stays where she clicked. Without the hold, her letters
    /// are typed into block 40's live take.
    @Test func herClickInsideTheHoldEndsItAndHerLettersLandInTheQuery() async throws {
        try await withSession(blocks: 60) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[39], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            session.editorRouter.takesFind = TakesFindMemory(query: "lantern")
            let (model, window, hosting) = try await reachTheForcedOrder(
                session: session, fixture: fixture, db: db, mount: mount)
            defer {
                window.orderOut(nil)
                window.close()
            }
            #expect(model.find.query == "lantern", "premise: the session remembers a query")
            let b38 = fixture.blocks[37], b40 = fixture.blocks[39]
            let pane38 = try #require(pane(b38.variant, in: hosting), "premise: block 38's row is built")
            @MainActor func takes() -> [String?] {
                [pane38.string, pane(b40.variant, in: hosting)?.string,
                 model.liveBuffers[b38.variant], model.liveBuffers[b40.variant]]
            }
            let before = takes()
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            // ⌘F and her letters right behind it.
            model.find.open()
            post(try keyStrokes("me", window))
            dispatchQueuedKeys()
            // The bar inserted; its check starts on the next turn.
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            await Task.yield()
            // Her click, queued to the app, dispatched at the next turn.
            let point = pane38.convert(NSPoint(x: 30, y: 10), to: nil)
            let stamp = ProcessInfo.processInfo.systemUptime
            let down = try #require(NSEvent.mouseEvent(
                with: .leftMouseDown, location: point, modifierFlags: [], timestamp: stamp,
                windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1))
            let up = try #require(NSEvent.mouseEvent(
                with: .leftMouseUp, location: point, modifierFlags: [], timestamp: stamp + 0.05,
                windowNumber: window.windowNumber, context: nil, eventNumber: 2, clickCount: 1, pressure: 0))
            let hostActiveAtTheClick = NSApp.isActive
            NSApp.postEvent(down, atStart: false)
            NSApp.postEvent(up, atStart: false)
            let checkOver = Date().addingTimeInterval(Self.barCheckSeconds + 0.4)
            _ = await settle(window, hosting, within: Self.eventBound) { Date() > checkOver }
            let holder = keyboardHolder(window.firstResponder, in: window, hosting: hosting, blocks: blocks)
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
            #expect(model.find.query == "me",
                    "her letters replaced the remembered query, whichever way the hold ended — \(facts)")
            #expect(takes() == before, "no take changed — \(facts)")
            #expect(!model.find.keyHold.isHolding, "the hold ended — \(facts)")
            let atBlock38: (KeyboardHolder) -> Bool = { $0 == .livePane(block: 38) || $0 == .readPane(block: 38) }
            let clickLanded = trail.moves.contains(where: atBlock38) || atBlock38(holder)
            if clickLanded || hostActiveAtTheClick {
                #expect(atBlock38(holder), "her click put the keyboard in block 38's take and it stayed there — \(facts)")
                #expect(!fieldHolds(model, window, hosting, blocks),
                        "the bar never took the keyboard back from her click — \(facts)")
            }
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **A ⌘ chord inside the hold passes through and acts.** Block 1's take
    /// live and holding the keyboard; ⌘F; then ⌘→ right behind it: the hold
    /// does not keep it, so ⌘→ moves the take's caret to its line's end as it
    /// always does, and the hold still holds (a chord neither ends it nor is
    /// kept); another ⌘F through its door acts as ⌘F does (the field asked
    /// for again) and is not kept either; a letter after them is kept and
    /// reaches the field. (Which chords pass — ⌘S, ⌘Z, ⌘F, every one but
    /// ⌘V — is the rule's table, `TakesFindKeyHoldTests`.)
    @Test func aCommandChordInsideTheHoldPassesThroughAndActs() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let first = fixture.blocks[0]
            let token = enterOn(first, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            let live = await settle(window, hosting, within: Self.eventBound) {
                self.pane(first.variant, in: hosting).map { $0.isEditable && window.firstResponder === $0 } ?? false
            }
            try #require(live, "premise: block 1's take is live and holds the keyboard")
            let take = try #require(pane(first.variant, in: hosting))
            take.setSelectedRange(NSRange(location: 0, length: 0))
            let textBefore = take.string
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtTheChord = model.find.keyHold.isHolding
            let chord = try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: [.command, .numericPad, .function],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, characters: "\u{F703}", charactersIgnoringModifiers: "\u{F703}",
                isARepeat: false, keyCode: 124))
            post([chord])
            dispatchQueuedKeys()
            let keptByTheChord = model.find.keyHold.keysKept
            let holdingAfterTheChord = model.find.keyHold.isHolding
            let caretAfterTheChord = take.selectedRange()
            let requestsBefore = model.find.fieldFocusRequests
            let anotherCommandFHandled = router.dispatch(.find(.show))
            let anotherCommandFAsked = model.find.fieldFocusRequests == requestsBefore + 1
            let holdingAfterAnotherCommandF = model.find.keyHold.isHolding
            let keptAfterAnotherCommandF = model.find.keyHold.keysKept
            post(try keyStrokes("x", window))
            dispatchQueuedKeys()
            _ = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, blocks) && model.find.query == "x"
                    && !model.find.keyHold.isHolding
            }
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; the caret after ⌘→: \(caretAfterTheChord)"
            #expect(holdingAtTheChord, "premise: ⌘F armed the hold — \(facts)")
            #expect(keptByTheChord == 0, "the chord was not kept — \(facts)")
            #expect(holdingAfterTheChord, "a chord does not end the hold — \(facts)")
            #expect(anotherCommandFHandled && anotherCommandFAsked,
                    "another ⌘F acted as ⌘F does: the field asked for again — \(facts)")
            #expect(holdingAfterAnotherCommandF && keptAfterAnotherCommandF == 0,
                    "another ⌘F neither ends the hold nor is kept — \(facts)")
            if caretAfterTheChord.location > 0 || NSApp.isActive {
                #expect(caretAfterTheChord.location > 0 && caretAfterTheChord.length == 0,
                        "⌘→ acted: the take's caret moved to its line's end — \(facts)")
            }
            #expect(take.string == textBefore, "the take's words are unchanged — \(facts)")
            if !model.find.query.isEmpty || NSApp.isActive {
                #expect(model.find.query == "x", "the letter after the chord was kept and reached the field — \(facts)")
            }
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **⌘V inside the hold pastes into the find, never into her take
    /// (A-1170-32).** Block 1's take live and holding the keyboard; a word on
    /// the pasteboard; ⌘F, then ⌘V right behind it — the queued face's order,
    /// where a passed-through ⌘V would paste into the take. The hold keeps it
    /// and hands it to the field, whose paste puts the word in the find's
    /// query; the take never changes. Without the hold, ⌘V pastes into her
    /// take. In an inactive host the menu's Paste has no key window to act
    /// in, so where no paste reached the field there the hold's own facts are
    /// asserted (it kept the ⌘V and handed it over). The general pasteboard is
    /// restored after, whole: every item with every type it carried, so an
    /// image or a file on it comes back as it was.
    @Test func aCommandVInsideTheHoldPastesIntoTheFindNeverTheTake() async throws {
        let word = "meadow"
        let pasteboard = NSPasteboard.general
        let saved: [NSPasteboardItem] = (pasteboard.pasteboardItems ?? []).map { item in
            let copy = NSPasteboardItem()
            for type in item.types {
                if let data = item.data(forType: type) { copy.setData(data, forType: type) }
            }
            return copy
        }
        pasteboard.clearContents()
        pasteboard.setString(word, forType: .string)
        defer {
            pasteboard.clearContents()
            if !saved.isEmpty { pasteboard.writeObjects(saved) }
        }
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let first = fixture.blocks[0]
            let token = enterOn(first, router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            let live = await settle(window, hosting, within: Self.eventBound) {
                self.pane(first.variant, in: hosting).map { $0.isEditable && window.firstResponder === $0 } ?? false
            }
            try #require(live, "premise: block 1's take is live and holds the keyboard")
            let take = try #require(pane(first.variant, in: hosting))
            let textBefore = take.string
            let bufferBefore = model.liveBuffers[first.variant]
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtThePaste = model.find.keyHold.isHolding
            let stamp = ProcessInfo.processInfo.systemUptime
            let paste = try [NSEvent.EventType.keyDown, .keyUp].map { kind in
                try #require(NSEvent.keyEvent(
                    with: kind, location: .zero, modifierFlags: .command, timestamp: stamp,
                    windowNumber: window.windowNumber, context: nil, characters: "v",
                    charactersIgnoringModifiers: "v", isARepeat: false, keyCode: 9))
            }
            post(paste)
            dispatchQueuedKeys()
            let takeRightAfter = take.string
            _ = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, blocks) && model.find.query == word
                    && !model.find.keyHold.isHolding
            }
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
            #expect(holdingAtThePaste, "premise: ⌘F armed the hold — \(facts)")
            #expect(takeRightAfter == textBefore && take.string == textBefore, """
                the paste never reached her take — it begins "\(take.string.prefix(24))" — \(facts)
                """)
            #expect(model.liveBuffers[first.variant] == bufferBefore, "her take's buffer is unchanged — \(facts)")
            if !model.find.query.isEmpty || NSApp.isActive {
                #expect(model.find.query == word, "the pasteboard's word reached the find — \(facts)")
            } else {
                let hold = model.find.keyHold
                #expect(hold.keysKept == 1 && hold.keysHandedToTheField == 1, """
                    the hold kept the ⌘V and handed it to the field (an inactive host; no paste reached the \
                    field) — \(facts)
                    """)
            }
            #expect(!model.find.keyHold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **Nothing listens for keys while find is not opening.** A mounted board
    /// with its bar closed has no key monitor; ⌘F arms one; it is gone once
    /// the field holds the keyboard; ⌘F with the field already holding arms
    /// nothing; closing the bar leaves nothing.
    @Test func theHoldListensOnlyWhileFindIsOpening() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "at rest, no key monitor")
            #endif
            #expect(!model.find.keyHold.isHolding)
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let armed = model.find.keyHold.isHolding
            let took = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, fixture.blocks) && !model.find.keyHold.isHolding
            }
            #expect(armed, "⌘F armed the hold")
            #expect(took, "the field took the keyboard and the hold ended")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor once the field holds the keyboard")
            #endif
            #expect(router.dispatch(.find(.show)), "the board handles the second ⌘F")
            #expect(!model.find.keyHold.isHolding, "⌘F with the field already holding the keyboard arms nothing")
            model.find.close()
            let closed = await settle(window, hosting, within: Self.eventBound) { self.findField(in: hosting) == nil }
            #expect(closed, "the bar closed")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor after the bar closes")
            #endif
        }
    }

    // MARK: - The kept keys, sent to the field: ⏎, ⇧⏎ and Esc act on what she typed

    /// **A kept ⏎ steps the words typed before it, never the remembered
    /// query.** The session remembers "lantern" (no match on this note);
    /// block 1's take live, its caret at its start; ⌘F, then "prose" and ⏎
    /// right behind it — all kept. When the field takes the keyboard the kept
    /// keys are sent to it in one burst, so the ⏎ reaches the bar's submit
    /// before any update of the bar has made the field's words the query.
    /// The ⏎ steps "prose": the query is "prose" and the step landed on its
    /// first match. A submit that steps the query as it stood steps
    /// "lantern" — nothing — and "prose" arrives after it, with no step.
    @Test func aKeptReturnStepsTheWordsTypedBeforeItNeverTheRememberedQuery() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            session.editorRouter.takesFind = TakesFindMemory(query: "lantern")
            let (model, window, hosting, take) = try await mountWithBlockOneLive(session, fixture, db, mount)
            let textBefore = take.string
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(model.find.query == "lantern", "premise: the session remembers a query")
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtTheKeys = model.find.keyHold.isHolding
            post(try keyStrokes("prose", window) + key("\r", code: 36, window))
            dispatchQueuedKeys()
            _ = await settle(window, hosting, within: Self.eventBound) {
                !model.find.keyHold.isHolding && model.find.query == "prose"
            }
            await settle(window, hosting, until: { false }, maxTurns: 4)
            let hold = model.find.keyHold
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; the current match \(String(describing: model.find.current)) of \(model.find.matches.count)"
            #expect(holdingAtTheKeys, "premise: ⌘F armed the hold — \(facts)")
            #expect(take.string == textBefore, "her take never saw a key — \(facts)")
            if model.find.query != "lantern" || NSApp.isActive {
                #expect(model.find.query == "prose", "every letter reached the find field — \(facts)")
                #expect(model.find.matches.count == blocks.count,
                        "premise: every block's take holds one \"prose\" — \(facts)")
                #expect(model.find.current == 0, """
                    the kept ⏎ stepped "prose" — onto its first match, from her caret at block 1's start — \(facts)
                    """)
            } else {
                // An inactive host where no key reached the field's text: the
                // field's words prove nothing here; the hold's facts do.
                #expect(hold.keysKept == 6 && hold.keysHandedToTheField == hold.keysKept, """
                    the hold kept the letters and the ⏎ and handed them to the field (an inactive host; no key \
                    reached the field's text) — \(facts)
                    """)
            }
            #expect(!hold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **A kept ⇧⏎ steps back.** The session remembers "prose" (one match in
    /// every block's take); block 1's take live, its caret at its start; ⌘F,
    /// then ⇧⏎ right behind it — kept — with ⇧ let go before ⏎ comes up, so
    /// the last event the app took from its queue carries no ⇧. When the field
    /// takes the keyboard the kept ⇧⏎ is sent to it: the step goes BACK from
    /// her caret, wrapping onto the note's last match. A key sent again is
    /// never `NSApp.currentEvent` (the probe
    /// `notes/plans/vx-1170/probes/currentevent-probe.swift.txt`), so a submit
    /// that reads ⇧ off the current event reads the last event taken from the
    /// queue — no ⇧ — and steps forward onto the first match.
    @Test func aKeptShiftReturnStepsBack() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            session.editorRouter.takesFind = TakesFindMemory(query: "prose")
            let (model, window, hosting, take) = try await mountWithBlockOneLive(session, fixture, db, mount)
            let textBefore = take.string
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(model.find.query == "prose", "premise: the session remembers a query")
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtTheKey = model.find.keyHold.isHolding
            post(try key("\r", code: 36, window, down: .shift, up: []))
            dispatchQueuedKeys()
            _ = await settle(window, hosting, within: Self.eventBound) {
                !model.find.keyHold.isHolding && model.find.current != nil
            }
            await settle(window, hosting, until: { false }, maxTurns: 4)
            let hold = model.find.keyHold
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; the current match \(String(describing: model.find.current)) of \(model.find.matches.count)"
            #expect(holdingAtTheKey, "premise: ⌘F armed the hold — \(facts)")
            #expect(take.string == textBefore, "her take never saw a key — \(facts)")
            #expect(model.find.matches.count == blocks.count, "premise: every block's take holds one \"prose\" — \(facts)")
            if model.find.current != nil || NSApp.isActive {
                #expect(model.find.current == model.find.matches.count - 1, """
                    the kept ⇧⏎ stepped back from her caret at block 1's start, onto the note's last match — \(facts)
                    """)
            } else {
                // An inactive host where the ⇧⏎ never reached the field: the
                // hold's facts are what this host can show.
                #expect(hold.keysKept == 1 && hold.keysHandedToTheField == 1, """
                    the hold kept the ⇧⏎ and handed it to the field (an inactive host; it never reached the \
                    field) — \(facts)
                    """)
            }
            #expect(!hold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **Letters kept behind a kept Esc land in the find query, never in the
    /// closing bar.** Block 1's take live; ⌘F, then "x", Esc, "m" and "e"
    /// right behind it — all kept. The field takes the keyboard and the kept
    /// keys are sent to it: "x" is typed and Esc closes the bar. From there the
    /// field no longer holds the keyboard, so "m" and "e" must not be sent into
    /// the closing bar's field, where they would go with it: they land in the
    /// find query by P-1170-6's default — typed as the field types on taking
    /// the keyboard, its words selected, so they replace the "x" it held at
    /// Esc. (Where keys typed after her own Esc belong — the query, or the take
    /// she went back to — is P-1170-6's open sub-edge; this pin holds the
    /// default.) Sent into the closing bar, the two letters are gone — or, if
    /// the bar's last update still carries its field's words, they arrive
    /// behind the "x": either way not "me".
    @Test func lettersKeptBehindAKeptEscLandInTheQueryNeverInTheClosingBar() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let (model, window, hosting, take) = try await mountWithBlockOneLive(session, fixture, db, mount)
            let textBefore = take.string
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(model.find.query.isEmpty, "premise: no remembered query")
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtTheKeys = model.find.keyHold.isHolding
            post(try keyStrokes("x", window) + key("\u{1B}", code: 53, window) + keyStrokes("me", window))
            dispatchQueuedKeys()
            _ = await settle(window, hosting, within: Self.eventBound) {
                !model.find.keyHold.isHolding && self.findField(in: hosting) == nil
            }
            // The closing bar's last updates, whatever they carry, run before
            // the query is read.
            await settle(window, hosting, until: { false }, maxTurns: 6)
            let hold = model.find.keyHold
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; the bar presented \(model.find.isPresented)"
            #expect(holdingAtTheKeys, "premise: ⌘F armed the hold — \(facts)")
            #expect(take.string == textBefore, "her take never saw a key — \(facts)")
            if !model.find.isPresented || NSApp.isActive {
                #expect(!model.find.isPresented, "the kept Esc closed the bar — \(facts)")
                #expect(hold.keysHandedToTheField == 2 && hold.keysLandedInTheQuery == 2, """
                    the field got "x" and Esc; the two letters after Esc went to the query, never to the \
                    closing bar's field — \(facts)
                    """)
                #expect(model.find.query.hasSuffix("me"),
                        "not a letter typed after Esc vanished: \"m\" and \"e\" are in the query — \(facts)")
                #expect(model.find.query == "me", """
                    they landed by P-1170-6's default, replacing the words the field held at Esc — \(facts)
                    """)
            } else {
                // An inactive host where Esc never reached the field: the hold's
                // facts are what this host can show.
                #expect(hold.keysKept == 4 && hold.keysHandedToTheField + hold.keysLandedInTheQuery == 4, """
                    the hold kept the four keys and gave every one to the field or the query (an inactive host; \
                    Esc never reached the field) — \(facts)
                    """)
            }
            #expect(!hold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    /// **A main thread stalled past the hold's bound before the field takes
    /// the keyboard loses no letter.** Block 1's take live; ⌘F and "ro" right
    /// behind it — kept; then the main thread stalls past the bound. When it
    /// runs again the bound's turn finds the bar up (⌘F presented it), no
    /// click, and the field's request not yet carried out — the field does
    /// not hold the keyboard and her take still does, as at ⌘F (the premise:
    /// what the hold reads at the bound) — so the hold holds on for the update
    /// that carries the request out, and the field's report hands "ro" over.
    /// Whether the bar is already on the board at the bound is the harness's
    /// run-loop order, recorded, not asserted. She types "se" once the field
    /// holds the keyboard: the query is "rose". Landing "ro" in the query at
    /// the bound instead puts it in the field before the field takes the
    /// keyboard; the field selects its words as it takes it, and her "se"
    /// replaces them: "se".
    @Test func aStallPastTheBoundBeforeTheFieldTakesTheKeyboardLosesNoLetter() async throws {
        try await withSession(blocks: 12) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let (model, window, hosting, take) = try await mountWithBlockOneLive(session, fixture, db, mount)
            let textBefore = take.string
            let blocks = fixture.blocks
            let trail = ResponderTrail(window) { self.keyboardHolder($0, in: window, hosting: hosting, blocks: blocks) }
            defer { trail.stop() }
            #expect(model.find.query.isEmpty, "premise: no remembered query")
            let armedAt = Date()
            #expect(router.dispatch(.find(.show)), "the board handles ⌘F")
            let holdingAtTheKeys = model.find.keyHold.isHolding
            post(try keyStrokes("ro", window))
            dispatchQueuedKeys()
            stallTheMainThread(Self.holdBoundSeconds + 0.3)
            let stalledPastTheBound = Date().timeIntervalSince(armedAt) > Self.holdBoundSeconds
            // The bound's turn, queued during the stall, runs within the first
            // yields; the harness's run loop may run the board's update before
            // it, so the bar may already be on the board (recorded below).
            var yields = 0
            while model.find.keyHold.boundsRanOut == 0, yields < 50 {
                await Task.yield()
                yields += 1
            }
            // What the hold reads at the bound: the field without the keyboard,
            // her take still holding it as at ⌘F.
            let boundRan = model.find.keyHold.boundsRanOut > 0
            let fieldWithoutTheKeyboardAtTheBound = !model.find.fieldHoldsKeyboard
            let herTakeStillHeldItAtTheBound = window.firstResponder === take
            let barOnTheBoardAtTheBound = findField(in: hosting) != nil
            let landedAtTheBound = model.find.keyHold.keysLandedInTheQuery
            _ = await settle(window, hosting, within: Self.eventBound) {
                self.fieldHolds(model, window, hosting, blocks) && !model.find.keyHold.isHolding
            }
            try await typeAtHerPace("se", window, hosting)
            _ = await settle(window, hosting, within: Self.eventBound) { model.find.query == "rose" }
            let hold = model.find.keyHold
            let facts = holdFacts(model, window, hosting, blocks, moves: trail.moves)
                + "; at the bound \(landedAtTheBound) landed in the query, the bar on the board \(barOnTheBoardAtTheBound); "
                + "bounds run out \(hold.boundsRanOut)"
            #expect(holdingAtTheKeys, "premise: ⌘F armed the hold — \(facts)")
            #expect(stalledPastTheBound, "premise: the stall outlasted the hold's bound")
            #expect(boundRan && fieldWithoutTheKeyboardAtTheBound && herTakeStillHeldItAtTheBound, """
                premise: at the bound (after \(yields) yields) the field did not hold the keyboard and her take \
                still did, as at ⌘F — the bound ran \(boundRan), the field without it \
                \(fieldWithoutTheKeyboardAtTheBound), her take holding it \(herTakeStillHeldItAtTheBound) — \(facts)
                """)
            #expect(take.string == textBefore, "her take never saw a key — \(facts)")
            if !model.find.query.isEmpty || NSApp.isActive {
                #expect(model.find.query == "rose", "every letter is in the query, in order — \(facts)")
            } else {
                // An inactive host where no key reached the field's text: the
                // hold's facts — it held on past the bound and handed "ro" to
                // the field — are what this host can show.
                #expect(landedAtTheBound == 0 && hold.keysHandedToTheField == 2, """
                    the hold held on past the bound and handed "ro" to the field (an inactive host; no key \
                    reached the field's text) — \(facts)
                    """)
            }
            #expect(!hold.isHolding, "the hold ended — \(facts)")
            #if DEBUG
            #expect(TakesFindKeyHold.monitorsInstalled == 0, "no key monitor outlives the hold")
            #endif
        }
    }

    // MARK: - ⌘G from the board: the take takes the keyboard

    /// ⌘G through the ROUTER (the menu's own road — `dispatch(.find(.next))`)
    /// with the keyboard in the board: each step reveals its row, makes the
    /// take live with the match selected, and hands it the keyboard; the next
    /// match in the SAME live take is reached by the pane's request (no
    /// liveness transition to ride); the take it left keeps its match PAINTED
    /// on the read tier; and a keystroke replaces the selected match.
    @Test func commandGFromTheBoardLandsEachMatchLiveSelectedAndTypeable() async throws {
        try await withSession(blocks: 60, text: {
            switch $0 {
            case 44: return "Paragraph 44 mentions Zanzibar in passing, long enough to wrap."
            case 45: return "Paragraph 45 sails to Zanzibar and home from Zanzibar again, wrapping."
            default: return TakesFindBoardTests.proseText($0)
            }
        }) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            let article = try #require(articleScrollView(in: hosting))

            model.find.open()
            await settle(window, hosting, until: { model.find.fieldHoldsKeyboard }, maxTurns: 20)
            model.find.setQuery("ZANZIBAR")  // case-insensitive, the Write bar's rule
            #expect(model.find.countFace == "3 matches")
            // The keyboard in the BOARD: her click back into the take she is in
            // (after the bar has appeared and its field took the keyboard).
            let start = try #require(pane(fixture.blocks[0].variant, in: hosting))
            window.makeFirstResponder(start)
            await settle(window, hosting, until: { !model.find.fieldHoldsKeyboard }, maxTurns: 20)
            #expect(!model.find.fieldHoldsKeyboard, "precondition: the keyboard is the board's")

            // ⌘G — block 44.
            #expect(router.dispatch(.find(.next)), "the board handles ⌘G")
            let b44 = fixture.blocks[43].variant
            await settle(window, hosting, until: {
                self.pane(b44, in: hosting).map { $0.isEditable && self.isOnScreen($0, article) } ?? false
            }, maxTurns: 60)
            let p44 = try #require(pane(b44, in: hosting), "block 44's row was revealed")
            #expect(p44.isEditable && isOnScreen(p44, article))
            #expect(p44.selectedRange() == range(of: "zanzibar", in: p44.string))
            #expect(window.firstResponder === p44, "⌘G from the board: the take takes the keyboard")
            #expect(model.find.countFace == "1 of 3")

            // ⌘G — block 45's first match; block 44 goes read and wears its paint.
            router.dispatch(.find(.next))
            let b45 = fixture.blocks[44].variant
            await settle(window, hosting, until: {
                self.pane(b45, in: hosting).map { $0.isEditable } ?? false
            }, maxTurns: 60)
            let p45 = try #require(pane(b45, in: hosting))
            #expect(p45.selectedRange() == range(of: "zanzibar", in: p45.string, occurrence: 0))
            #expect(window.firstResponder === p45)
            await settle(window, hosting, until: { p44.findPaint != nil }, maxTurns: 20)
            #expect(!p44.isEditable, "the ring left block 44")
            #expect(p44.findPaint?.matches == [range(of: "zanzibar", in: p44.string)],
                    "decision 7: a read pane wears its match — the attributed-string paint")
            #expect(p45.findPaint == nil, "…and the LIVE take wears none (the selection is its mark)")

            // ⌘G — the SECOND match in the same live take: the pane's request.
            router.dispatch(.find(.next))
            let second = range(of: "zanzibar", in: p45.string, occurrence: 1)
            await settle(window, hosting, until: { p45.selectedRange() == second }, maxTurns: 30)
            #expect(p45.selectedRange() == second, "the next match in the live take, selected")
            #expect(model.find.countFace == "3 of 3")

            // ⇧⌘G steps back; ⌘G past the end wraps and says so.
            router.dispatch(.find(.previous))
            let firstIn45 = range(of: "zanzibar", in: p45.string, occurrence: 0)
            await settle(window, hosting, until: { p45.selectedRange() == firstIn45 }, maxTurns: 30)
            #expect(p45.selectedRange() == firstIn45, "⇧⌘G steps back")
            router.dispatch(.find(.next))
            await settle(window, hosting, until: { p45.selectedRange() == second }, maxTurns: 30)
            router.dispatch(.find(.next))
            await settle(window, hosting, until: { model.find.current == 0 }, maxTurns: 30)
            #expect(model.find.countFace == "1 of 3 · wrapped", "past the end: the first, said")

            // Typing replaces the selected match.
            router.dispatch(.find(.next))
            await settle(window, hosting, until: { p45.selectedRange() == firstIn45 }, maxTurns: 40)
            p45.insertText("Mombasa", replacementRange: p45.selectedRange())
            #expect(p45.string.contains("sails to Mombasa and home"), "she can type at once")
        }
    }

    // MARK: - R-18l-10 — the off-scope count, then the fan on arrival

    /// With "only chosen takes" ON (the default — her ruling) a word that lives
    /// only in a take the article is not showing is NOT found. Turned OFF, the
    /// block wears the count, nothing expands yet; a step EXPANDS the block's
    /// fan and lands in the take's card with the match selected.
    @Test func anOffScopeMatchIsCountedThenStepOpensItsFanAndSelectsIt() async throws {
        var other: (block: String, variant: String)?
        try await withSession(blocks: 12, prepare: { session, made in
            let block = made[2]
            let take = try session.operations.branchVariant(block.block, from: block.variant)
            try session.operations.autosave(
                take.id, text: "Paragraph 3, the other take: a quetzal on the sill.", charDelta: 40)
            other = (block.block, take.id)
        }) { session, fixture, db, mount in
            let router = session.commandRouter
            let token = enterOn(fixture.blocks[0], router, fixture.postID)
            defer {
                router.unregisterDetail(token)
                router.forgetCurrentBlock(for: fixture.postID)
            }
            let fanned = try #require(other)
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let (window, hosting) = await mount(model)
            TakesFindFaces.reset()

            model.find.open()
            await settle(window, hosting, until: { TakesFindFaces.bar != nil }, maxTurns: 20)
            #expect(model.find.chosenOnly, "her ruling: only chosen takes, ON by default")
            #expect(TakesFindFaces.bar?.chosenOnly == true)
            model.find.setQuery("quetzal")
            #expect(model.find.countFace == "No matches", "the chosen take does not hold it")
            #expect(model.find.offScopeCount(forBlock: fanned.block) == nil)

            model.find.toggleScope()
            await settle(window, hosting, until: {
                TakesFindFaces.markers[fanned.block] != nil
            }, maxTurns: 30)
            #expect(model.find.countFace == "1 match")
            #expect(model.find.offScopeCount(forBlock: fanned.block) == 1)
            #expect(TakesFindFaces.markers[fanned.block] == "1 in another take",
                    "the block SAYS a take it is not showing holds a match")
            // …in the MARGIN, never over the prose (her R-Q2: nothing is drawn
            // over a take's pane). Found by the walk: the first build drew it
            // across the block's first lines. Horizontal only — SwiftUI's
            // `.global` and AppKit's window space share their x.
            let shownPane = try #require(pane(fixture.blocks[2].variant, in: hosting),
                                         "the fanned block's article pane")
            let proseRight = shownPane.convert(shownPane.bounds, to: nil).maxX
            let marker = try #require(TakesFindFaces.markerFrames[fanned.block], "the marker drew")
            #expect(marker.minX >= proseRight,
                    "the marker starts right of the take's pane (\(marker.minX) vs \(proseRight))")
            #expect(!model.expandedBlocks.contains(fanned.block),
                    "nothing expands before she steps there")

            model.find.next()
            await settle(window, hosting, until: {
                self.anyPane(fanned.variant, in: hosting).contains { $0.isEditable }
            }, maxTurns: 60)
            #expect(model.expandedBlocks.contains(fanned.block), "the step opened the block's fan")
            let card = try #require(anyPane(fanned.variant, in: hosting).first { $0.isEditable },
                                    "the take's card is the live pane")
            #expect(card.selectedRange() == range(of: "quetzal", in: card.string),
                    "…with the match selected")
            #expect(model.focusedPane?.columnID == TakesViewModel.takesFanColumnID)

            // The scope's session slot: a new board of the session opens with it.
            #expect(session.editorRouter.takesFind.chosenOnly == false)
            model.find.toggleScope()
            #expect(session.editorRouter.takesFind.chosenOnly == true)
        }
    }

    // MARK: - R1-N1 — a reopen clears the last session's request

    /// **R1-N1 (the U7 ladder's round 1):** the step/Esc request is the
    /// hand-back's vehicle, so it cannot be cleared at `close()` (the render
    /// the close causes delivers it) and LINGERS for its one take — inert
    /// once its token is consumed — until the next REOPEN clears it. Before
    /// the fix the request survived the reopen forever (`face(forVariant:)`
    /// stayed non-nil for that take with the bar closed): RED on the old
    /// code at the reopen assertion, verified by behavioural revert.
    @Test func aReopenClearsTheLastSessionsRequest() async throws {
        try await withSession(blocks: 6) { session, fixture, db, _ in
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            let tokens = VoiceTokens.fallback(for: .light)
            model.find.open()
            model.find.setQuery("prose")
            model.find.next()  // the step issues a request to the landed take
            let landed = try #require(model.find.currentMatch?.variantID)
            #expect(model.find.face(forVariant: landed, tokens: tokens)?.request != nil,
                    "non-vacuity: the step's request is outstanding")
            model.find.close()  // Esc — the hand-back request rides to the live take
            #expect(model.find.face(forVariant: landed, tokens: tokens)?.request != nil,
                    "the hand-back's vehicle survives the close, by design")
            model.find.open()
            let reopened = try #require(model.find.face(forVariant: landed, tokens: tokens),
                                        "the bar is open — the take wears a face")
            #expect(reopened.request == nil, "a reopen starts with no request outstanding")
        }
    }

    // MARK: - R1-N3 — a recount drops a stale "· wrapped"

    /// **R1-N3 (the U7 ladder's round 1):** "· wrapped" describes the LAST
    /// STEP; a recount that changes the list (a settle that moved a take's
    /// text) or moves the current match drops it, so the count face never
    /// keeps a stale wrap. RED on the old code (the flag survived every
    /// recount — "1 of 4 · wrapped"), verified by behavioural revert.
    @Test func aRecountThatChangesTheListDropsTheStaleWrappedWord() async throws {
        try await withSession(blocks: 3) { session, fixture, db, _ in
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            model.find.open()
            model.find.setQuery("prose")
            #expect(model.find.countFace == "3 matches")
            for _ in 0..<3 { model.find.next() }  // 1 of 3 → 2 of 3 → 3 of 3
            model.find.next()                     // past the end: wraps
            #expect(model.find.countFace == "1 of 3 · wrapped", "non-vacuity: the wrap said")

            // A settle moves one take's text: the list changes, the wrap is stale.
            try session.operations.autosave(
                fixture.blocks[1].variant,
                text: "Paragraph 2, rewritten prose and more prose.", charDelta: 20)
            model.adopt(try await db.read { try Queries.takesProjection($0, post: fixture.postID) })
            model.find.projectionChanged()
            #expect(model.find.countFace == "1 of 4",
                    "the recount re-anchored and DROPPED the stale '· wrapped'")
        }
    }

    // MARK: - P1 — a settle recounts only what moved

    @Test func aSettleRescansOnlyTheTakesWhoseTextMoved() async throws {
        try await withSession(blocks: 30) { session, fixture, db, _ in
            let model = try await landingModel(session: session, fixture: fixture, db: db)
            model.find.open()
            model.find.setQuery("prose")
            let firstCount = model.find.takesRescanned
            #expect(firstCount == 30, "the first count scans every shown take once")
            #expect(model.find.countFace == "30 matches")

            try session.operations.autosave(
                fixture.blocks[7].variant, text: "Paragraph 8, rewritten prose and more prose.",
                charDelta: 20)
            model.adopt(try await db.read { try Queries.takesProjection($0, post: fixture.postID) })
            model.find.projectionChanged()
            #expect(model.find.takesRescanned == firstCount + 1,
                    "a settle rescans the ONE take that moved, never the note")
            #expect(model.find.countFace == "31 matches")
        }
    }
}
