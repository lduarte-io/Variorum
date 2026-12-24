//
//  WaitingEditorTests.swift
//  VariorumTests
//
//  Write's editor in a pane that is on screen and is not the live one
//  (`EditorPaneClaims`). It is shown and takes nothing: every road into its
//  text is tried here on the real text view — a key, the input client, a scrap
//  and words dropped on it, Find's replacements, ⌘S, a right-click's acts. What
//  she had not finished lands as it starts to wait, and what she left on the
//  page (the caret, the selection, the typing history) is there afterwards.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("An editor whose pane waits is shown and takes nothing", .serialized, .leftWindowsLetGo)
struct WaitingEditorTests {
    private static let seeds = ["Alpha beta.", "Gamma delta."]
    private static let page = "Alpha beta.\nGamma delta."

    // MARK: - Every road into the text

    @Test func noCharacterReachesItByAnyRoad() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let (window, teardown) = ReturnKeyTraceTests.host(try #require(h.textView.enclosingScrollView))
            defer { teardown() }
            window.makeFirstResponder(h.textView)
            caret(h, 5)
            h.model.claims.follow(live: false)
            #expect(!h.textView.isEditable)

            h.textView.keyDown(with: Self.key("x", window))
            h.textView.keyDown(with: ReturnKeyTraceTests.returnEvent(shift: false, windowNumber: window.windowNumber))
            h.textView.insertText("typed", replacementRange: h.textView.selectedRange())
            #expect(!OrdinaryInputEdit.apply("typed", over: NSRange(location: 0, length: 5), in: h.textView))
            #expect(!h.model.shouldChangeText(in: NSRange(location: 0, length: 0), replacement: "typed"))
            try await unchanged(h, "a key, Return, the input client, the one input door")
        }
    }

    @Test func findReplacesNothingInIt() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            h.model.claims.follow(live: false)
            _ = h.textView.shouldReplaceCharactersForFinder(
                [NSValue(range: NSRange(location: 0, length: 5))], with: ["Omega"])
            await h.model.findReplaceTask?.value
            try await unchanged(h, "the find bar's Replace")

            h.model.claims.follow(live: true)
            _ = h.textView.shouldReplaceCharactersForFinder(
                [NSValue(range: NSRange(location: 0, length: 5))], with: ["Omega"])
            await h.model.findReplaceTask?.value
            #expect(h.documentText == "Omega beta.\nGamma delta.", "the same act, in the live pane")
        }
    }

    /// AppKit's own four steps, for a scrap and for words: a waiting page
    /// refuses at the first, so the pointer never promises a drop.
    @Test func aDropIsRefusedWhereThePointerIs() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let pool = try h.session.operations.createPool(title: "Scraps")
            let scrap = try h.session.operations.newBlock(in: pool.id, text: "A scrap.", registeringUndo: false)
            h.textView.onPoolDrop = { [model = h.model] in
                model.poolDrop(blockID: $0, atOffset: $1, includeFan: $2)
            }
            let board = NSPasteboard(name: .init("io.lduarte.variorum.tests.waiting-drop"))
            h.model.claims.follow(live: false)
            for (what, fill) in [
                ("a scrap", { board.setData(Data(scrap.block.id.utf8), forType: EditorTextView.poolBlockType) }),
                ("words", { board.setString("dropped words", forType: .string) }),
            ] as [(String, () -> Bool)] {
                board.clearContents()
                #expect(fill())
                let drag = WaitingDrag(board)
                #expect(h.textView.draggingEntered(drag) == [], "\(what)")
                #expect(h.textView.draggingUpdated(drag) == [], "\(what)")
                #expect(!h.textView.prepareForDragOperation(drag), "\(what)")
                #expect(!h.textView.performDragOperation(drag), "\(what)")
            }
            #expect(!h.model.poolDrop(blockID: scrap.block.id, atOffset: 0, includeFan: false))
            try await unchanged(h, "a drop")
        }
    }

    /// AppKit offers a key equivalent to every view in the window, in the
    /// tree's order and not the keyboard's: with a second editor standing after
    /// it, the first would take the other's ⌘S.
    @Test func commandSPassesItByForTheLiveOne() async throws {
        try await withEditor(seedBlocks: Self.seeds) { waiting in
            let note = try waiting.session.operations.createPost(title: "Beside it")
            _ = try waiting.session.operations.newBlock(in: note.id, text: "Here.", registeringUndo: false)
            let live = try Self.editor(on: note.id, waiting.session)
            let first = try #require(waiting.textView.enclosingScrollView)
            let row = NSView(frame: NSRect(x: 0, y: 0, width: 800, height: 400))
            first.frame = NSRect(x: 0, y: 0, width: 400, height: 400)
            live.scroll.frame = NSRect(x: 400, y: 0, width: 400, height: 400)
            row.addSubview(first)
            row.addSubview(live.scroll)
            let (window, teardown) = ReturnKeyTraceTests.host(row)
            defer { teardown() }
            caret(waiting, 2)
            live.text.setSelectedRange(NSRange(location: 2, length: 0))
            live.model.updateCaretContext()
            window.makeFirstResponder(live.text)
            waiting.model.claims.follow(live: false)

            #expect(window.performKeyEquivalent(with: Self.key("s", window, .command)))
            #expect(live.model.savepointAsk != nil, "⌘S asks in the pane she is in")
            #expect(waiting.model.savepointAsk == nil, "and never in the one that waits")
        }
    }

    /// A page to read offers what a page to read offers: none of the note's
    /// structural acts stands in a waiting page's right-click.
    @Test func itsRightClickOffersNoActOnTheNote() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let (window, teardown) = ReturnKeyTraceTests.host(try #require(h.textView.enclosingScrollView))
            defer { teardown() }
            let click = try #require(NSEvent.mouseEvent(
                with: .rightMouseDown, location: NSPoint(x: 60, y: 380), modifierFlags: [], timestamp: 0,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            @MainActor func acts() -> Int {
                h.textView.menu(for: click)?.items
                    .filter { $0.action.map(NSStringFromSelector) == "fire:" }.count ?? 0
            }
            #expect(acts() > 0, "the live page's menu carries them")
            h.model.claims.follow(live: false)
            #expect(acts() == 0)
        }
    }

    // MARK: - What she left there

    @Test func theCaretTheSelectionAndTheTypingHistoryAreThereWhenItIsLiveAgain() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let (window, teardown) = ReturnKeyTraceTests.host(try #require(h.textView.enclosingScrollView))
            defer { teardown() }
            window.makeFirstResponder(h.textView)
            h.type("zebra ", at: 6)
            let selection = NSRange(location: 2, length: 7)
            h.textView.setSelectedRange(selection)
            for _ in 1...5 {
                h.model.claims.follow(live: false)
                #expect(h.textView.selectedRange() == selection)
                h.model.claims.follow(live: true)
            }
            #expect(h.textView.selectedRange() == selection)
            #expect(h.textView.isEditable)
            #expect(h.documentText == "Alpha zebra beta.\nGamma delta.")
            try #require(h.textView.undoManager?.canUndo == true, "⌘Z still has what she typed before she left")
            h.textView.undoManager?.undo()
            #expect(h.documentText == Self.page)
        }
    }

    /// Changed elsewhere while it waits, the page takes the change by the road
    /// it always has, and moves nobody's place: the same note may be live in the
    /// pane she is in.
    @Test func itTakesWhatIsWrittenElsewhereAndSpeaksForNobody() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            caret(h, 5)
            h.model.claims.follow(live: false)
            let first = try #require(try h.storeSlots().first)
            let place = FocusedBlock(
                postID: h.postID, blockID: first.blockID, variantID: first.variantID, utf16Offset: 9)
            h.session.commandRouter.noteFocusedBlock(
                place.blockID, variantID: place.variantID, postID: place.postID,
                utf16Offset: place.utf16Offset, remembersOtherNotes: true)
            try h.session.operations.autosave(
                try #require(first.variantID), text: "Alpha, rewritten elsewhere.", charDelta: 20)
            try h.reload()
            #expect(h.documentText == "Alpha, rewritten elsewhere.\nGamma delta.")
            #expect(h.session.commandRouter.placeThisRun(in: h.postID) == place)
            #expect(h.session.editorRouter.editing == nil)
        }
    }

    // MARK: - What she had not finished

    /// The buffer lands and the open tail becomes its block, as leaving does;
    /// the note is still shown, so no savepoint is written.
    @Test func herTypingLandsAsThePaneStartsToWait() async throws {
        try await withEditor(seedBlocks: ["Alpha beta."]) { h in
            h.type("!", at: 11)
            h.type("\n", at: 12)
            h.type("The last thing she typed")
            #expect(h.model.hasOpenTail, "the premise: a paragraph still being written")
            #expect(try h.storeSlots().map(\.text) == ["Alpha beta."], "the premise: nothing has landed")

            h.model.claims.follow(live: false)
            await settle(h) { (try? h.storeSlots().map(\.text)) == ["Alpha beta.!", "The last thing she typed"] }
            #expect(try h.storeSlots().map(\.text) == ["Alpha beta.!", "The last thing she typed"])
            // The store has the block BEFORE the page does: the mint commits off
            // the main actor and closes the tail when it is back on it. The mint's
            // own end is what says so, and a mint that left the tail open would
            // end too.
            await h.model.awaitMintSettle()
            #expect(!h.model.hasOpenTail, "and the page holds it as a block")
            #expect(h.documentText == "Alpha beta.!\nThe last thing she typed", "the page did not move")
            let savepoints = try await h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM commit_point") }
            #expect(savepoints == 0, "a change of pane is not a leaving")
        }
    }

    /// Return is an act that waits for its turn, and the keys behind it wait for
    /// the act. A pane that stops being live between them still lands all of it,
    /// in the order she typed it.
    @Test func anActStillLandingLandsWithTheKeysTypedBehindIt() async throws {
        try await withEditor(seedBlocks: ["Alpha", "Omega"]) { h in
            let (window, teardown) = ReturnKeyTraceTests.host(try #require(h.textView.enclosingScrollView))
            defer { teardown() }
            window.makeFirstResponder(h.textView)
            caret(h, 5)
            let database = h.database
            let hold = Task.detached { try database.write { _ in Thread.sleep(forTimeInterval: 0.4) } }
            try await Task.sleep(for: .milliseconds(30))  // the writer is taken: the act cannot land yet
            h.textView.keyDown(with: ReturnKeyTraceTests.returnEvent(shift: false, windowNumber: window.windowNumber))
            h.textView.keyDown(with: Self.key("x", window))
            #expect(h.textView.isDeferringKeystrokes, "the premise: the key waits for the act")

            h.model.claims.follow(live: false)
            try await hold.value
            await settle(h) { (try? h.storeSlots().map(\.text)) == ["Alpha", "x", "Omega"] && !h.textView.isEditable }
            #expect(try h.storeSlots().map(\.text) == ["Alpha", "x", "Omega"])
            #expect(!h.textView.isEditable, "and the page is shut once it has")
            #expect(h.model.desyncRecoveryCount == 0 && h.model.identityAuditFailures == 0)
        }
    }

    // MARK: - What the app has one of

    @Test func itsPlacesInTheAppGoWithTheVerdictAndComeBackWithIt() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let editors = h.session.editorRouter
            #expect(editors.active === h.model && editors.editing === h.model)
            h.model.claims.follow(live: false)
            #expect(editors.active == nil && editors.editing == nil)
            h.model.updateCaretContext()
            #expect(editors.editing == nil, "a caret moved by somebody else's write claims nothing")
            h.model.claims.follow(live: true)
            #expect(editors.active === h.model && editors.editing === h.model)
        }
    }

    /// The last to stop being live never blanks what the next has taken: which
    /// pane hears its verdict first is SwiftUI's.
    @Test func theOrderTheTwoPanesHearInDoesNotMatter() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let note = try h.session.operations.createPost(title: "Beside it")
            _ = try h.session.operations.newBlock(in: note.id, text: "Here.", registeringUndo: false)
            let other = try Self.editor(on: note.id, h.session, live: false)
            let editors = h.session.editorRouter
            for arrivingFirst in [true, false] {
                if arrivingFirst {
                    other.model.claims.follow(live: true)
                    h.model.claims.follow(live: false)
                } else {
                    h.model.claims.follow(live: false)
                    other.model.claims.follow(live: true)
                }
                #expect(editors.active === other.model && editors.editing === other.model)
                other.model.claims.follow(live: false)
                h.model.claims.follow(live: true)
                #expect(editors.active === h.model && editors.editing === h.model)
            }
        }
    }

    @Test func oneBornInAPaneThatWaitsClaimsNothing() async throws {
        try await withEditor(seedBlocks: Self.seeds) { h in
            let editors = h.session.editorRouter
            let note = try h.session.operations.createPost(title: "Beside it")
            _ = try h.session.operations.newBlock(in: note.id, text: "Here.", registeringUndo: false)
            let born = try Self.editor(on: note.id, h.session, live: false)
            #expect(editors.active === h.model, "the live editor's place is left alone")
            #expect(!born.text.isEditable)
            #expect(born.text.string == "Here.", "and its words are on the page")
            born.model.claims.follow(live: true)
            #expect(editors.active === born.model && born.text.isEditable)
        }
    }

    // MARK: - The rig

    private func caret(_ h: EditorHarness, _ offset: Int) {
        h.textView.setSelectedRange(NSRange(location: offset, length: 0))
        h.model.updateCaretContext()
    }

    private func unchanged(_ h: EditorHarness, _ road: String) async throws {
        await h.flush()
        #expect(h.documentText == Self.page, "\(road)")
        #expect(try h.storeSlots().map(\.text) == Self.seeds, "\(road)")
    }

    private func settle(_ h: EditorHarness, until done: @MainActor () -> Bool) async {
        for _ in 0..<3_000 where !done() {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(1))
        }
    }

    private static func key(
        _ character: String, _ window: NSWindow, _ modifiers: NSEvent.ModifierFlags = []
    ) -> NSEvent {
        NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: modifiers, timestamp: 0,
            windowNumber: window.windowNumber, context: nil, characters: character,
            charactersIgnoringModifiers: character, isARepeat: false, keyCode: character == "s" ? 1 : 7)!
    }

    /// A second editor over the harness's store, wired as the app wires one.
    private static func editor(
        on postID: String, _ session: AppSession, live: Bool = true
    ) throws -> (model: EditorViewModel, text: EditorTextView, scroll: NSScrollView, delegate: EditorSurfaceDelegate) {
        let model = EditorViewModel(session: session, postID: postID)
        model.tailIdleSleep = { _ in throw CancellationError() }
        model.longBlockLayout.sleep = { _ in throw CancellationError() }
        let (scroll, text) = EditorTextView.makeEditor()
        let delegate = EditorSurfaceDelegate(model: model)
        delegate.wire(to: text)
        model.claims.follow(live: live)
        model.attach(textView: text, scrollView: scroll)
        let (slots, header) = try session.database.read { db in
            (try Queries.renderPost(db, containerID: postID), try Queries.containerHeader(db, containerID: postID))
        }
        model.adoptHeader(header)
        model.applyProjection(slots)
        return (model, text, scroll, delegate)
    }
}

/// A drag over the page's first line, carrying `pasteboard`.
private final class WaitingDrag: NSObject, NSDraggingInfo {
    private let pasteboard: NSPasteboard
    init(_ pasteboard: NSPasteboard) { self.pasteboard = pasteboard }
    var draggingPasteboard: NSPasteboard { pasteboard }
    var draggingDestinationWindow: NSWindow? { nil }
    var draggingSourceOperationMask: NSDragOperation { [.copy, .generic] }
    var draggingLocation: NSPoint { NSPoint(x: 12, y: 12) }
    var draggedImageLocation: NSPoint { .zero }
    var draggedImage: NSImage? { nil }
    var draggingSource: Any? { nil }
    var draggingSequenceNumber: Int { 1 }
    var numberOfValidItemsForDrop: Int { get { 1 } set {} }
    var draggingFormation: NSDraggingFormation { get { .default } set {} }
    var animatesToDestination: Bool { get { false } set {} }
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }
    func slideDraggedImage(to screenPoint: NSPoint) {}
    func resetSpringLoading() {}
    func enumerateDraggingItems(
        options: NSDraggingItemEnumerationOptions, for view: NSView?, classes classArray: [AnyClass],
        searchOptions: [NSPasteboard.ReadingOptionKey: Any],
        using block: @escaping (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void
    ) {}
}
