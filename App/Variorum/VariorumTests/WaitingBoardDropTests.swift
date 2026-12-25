//
//  WaitingBoardDropTests.swift
//  VariorumTests
//
//  A board whose pane waits takes no drop. A block drag begins with a press in
//  the pane she is in, so what it is released on in the OTHER pane is released
//  on a board that waits — and two Compare boards side by side can both hold one
//  note as a column, so without the board's own answer the drop would move a
//  block of the note there. Every board's drop targets were read for the same
//  shape; the ones that need no answer say why here.
//

import AppKit
import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A board whose pane waits takes no drop", .serialized, .leftWindowsLetGo)
struct WaitingBoardDropTests {
    /// Two Compare boards, each on its own note with the other's as a column —
    /// what a split can hold. The drag is the first board's grip, on its peer
    /// column; the drop is on the second board, on that same note.
    @Test func aGripDroppedOnAWaitingCompareBoardMovesNothing() async throws {
        try await withStore { session, db in
            let notes = try ["the piece", "the other"].map { title -> String in
                let post = try session.operations.createPost(title: title)
                for i in 1...3 {
                    _ = try session.operations.newBlock(
                        in: post.id, text: "Block \(i) of \(title).", registeringUndo: false)
                }
                return post.id
            }
            @MainActor func board(on anchor: String, beside peer: String) async throws -> CompareViewModel {
                let model = CompareViewModel(session: session, anchorPostID: anchor)
                model.peerSlots = [.init(postID: peer)]
                model.adopt(try await db.read { try CompareViewModel.read($0, anchor: anchor, peers: [peer]) })
                return model
            }
            @MainActor func order(_ post: String) throws -> [String] {
                try db.read { try Queries.renderPost($0, containerID: post).map(\.blockID) }
            }
            let hers = try await board(on: notes[0], beside: notes[1])
            let waiting = try await board(on: notes[1], beside: notes[0])
            defer { hers.teardown(); waiting.teardown() }
            let before = try order(notes[1])
            hers.beginReorderDrag(postID: notes[1], blockID: before[0])
            let grip = [CompareBoardView.dragPayload(postID: notes[1], blockID: before[0])]

            waiting.followPane(live: false)
            for target in [before[2], nil] {
                #expect(!waiting.takesDrop(grip, inPost: notes[1], before: target),
                        "released on \(target == nil ? "the end zone" : "a cell"): refused")
            }
            #expect(!waiting.takesDrop(grip, inPost: notes[0], before: nil),
                    "released on another note's column: refused, and nothing is said about it")
            #expect(waiting.statusMessage == nil)
            try await rest()
            #expect(try order(notes[1]) == before, "a block moved on a board that waits")

            waiting.followPane(live: true)
            #expect(waiting.takesDrop(grip, inPost: notes[1], before: nil), "the same drop, on the board she is in")
            await settle { (try? order(notes[1])) == [before[1], before[2], before[0]] }
            #expect(try order(notes[1]) == [before[1], before[2], before[0]])
        }
    }

    /// The Lenses board needs no answer of its own: its grips carry their own
    /// word, no other board's is one of them, and a block of another note moves
    /// nothing — a split never shows one note twice.
    @Test func aLensesBoardMovesNoBlockThatIsNotItsNotes() async throws {
        #expect(LensesBoardView.parseDragPayload(CompareBoardView.dragPayload(postID: "p", blockID: "b")) == nil)
        #expect(LensesBoardView.parseDragPayload(LensesBoardView.dragPayload(blockID: "b")) == "b")
        for target in ["one", "two", nil] {
            #expect(!ReorderDropRule.moves("of another note", before: target, in: ["one", "two"]))
        }
    }

    /// The text of a board that waits: no pane of it is live, and AppKit takes
    /// no drag over a text view that is not editable — a scrap, or words.
    @Test func aPaneThatIsNotLiveTakesNoWords() throws {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 200), styleMask: [.titled],
            backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let pane = PaneTextView.makeTakeSurface()
        pane.frame = NSRect(x: 0, y: 0, width: 400, height: 200)
        window.contentView?.addSubview(pane)
        pane.string = "The words of a take."
        let board = NSPasteboard(name: .init("io.lduarte.variorum.tests.waiting-board-drop"))
        for (what, fill) in [
            ("a scrap", { board.setData(Data("b".utf8), forType: EditorTextView.poolBlockType) }),
            ("words", { board.setString("dropped words", forType: .string) }),
        ] as [(String, () -> Bool)] {
            board.clearContents()
            #expect(fill())
            let drag = DragOver(board, in: window)
            pane.isEditable = false
            #expect(pane.draggingEntered(drag) == [], "\(what)")
            #expect(!pane.prepareForDragOperation(drag), "\(what)")
            #expect(pane.string == "The words of a take.")
        }
    }

    // MARK: - The rig

    private func withStore(_ body: @MainActor (AppSession, AppDatabase) async throws -> Void) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1397))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// Long enough for a drop's own task to have landed, were there one.
    private func rest() async throws { try await Task.sleep(for: .milliseconds(300)) }

    private func settle(until done: @MainActor () -> Bool) async {
        for _ in 0..<2_000 where !done() {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(1))
        }
    }
}

/// A drag over a view, carrying `pasteboard`.
private final class DragOver: NSObject, NSDraggingInfo {
    private let pasteboard: NSPasteboard
    private let window: NSWindow
    init(_ pasteboard: NSPasteboard, in window: NSWindow) {
        self.pasteboard = pasteboard
        self.window = window
    }
    var draggingPasteboard: NSPasteboard { pasteboard }
    var draggingDestinationWindow: NSWindow? { window }
    var draggingSourceOperationMask: NSDragOperation { [.copy, .generic] }
    var draggingLocation: NSPoint { NSPoint(x: 40, y: 190) }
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
