//
//  BookMintLandingTests.swift
//  VariorumTests
//
//  VX-1039 (the VX-1036 run, batch 1) — A NEW NOTE MADE INSIDE A BOOK ENDS ON
//  THE PAGE, LIVE, WITH THE CARET IN IT. Her report: "when making a new note
//  within a book, it's made at the bottom of a long list sometimes and then you
//  can't actually see the new note ready to be edited." The design record's
//  §3a traced two roads to it (by reading):
//
//  - the navigator foot's doors never asked the page to go to the note at all
//    (`reveal: false` — pinned by `BookMintDoorsLandSourceTests`);
//  - the doors that DID ask (the page foot, ⌥⌘N) could lose the ask: the act
//    requested the reveal in the turn the mint returned, while the book's
//    entries — fed by an observation that needs the write's re-fetch AND the
//    card-preview prime read before it publishes — still held the book as it
//    was. `landOutlineReveal` found the note missing from a non-empty list,
//    consumed the reveal as foreign and returned; when the entries arrived
//    nothing was parked (row 73's parking covers only an EMPTY book).
//    SUSPECTED at the trace — `theMintsLandingSurvivesEntriesArrivingAfterTheAct`
//    is its CONFIRM.
//
//  The hosted harness never fires a view's `.task` (the book's observation), so
//  the entries change only when a test delivers them — which lets the pin hand
//  them over in the ORDER the app's observation delivers them: after the act's
//  own turn. The book is ordered by creation, so the note is shown LAST under
//  every placement rule this run builds (N-2's "under a stamp order the place
//  is the order's") — the pin isolates the landing from the placement.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// A book of `posts` notes with realistic (three-line) card previews, so its
/// end sits far below the fold. Live uuids: the book's DEBUG geometry oracle
/// keys on anchor ids, and suites run in parallel (`NewNoteInBookTests`' reason).
@MainActor
func withMintLandingBook<T>(
    posts: Int, chapters: Int = 0,
    _ body: @MainActor (AppSession, AppDatabase, _ readingID: String, _ postIDs: [String], _ sectionIDs: [String]) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1039))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let reading = try session.operations.createReading(name: "the allotment year", kind: .book)
        var postIDs: [String] = []
        for p in 0..<posts {
            let post = try session.operations.createPost(title: "note \(p)")
            _ = try session.operations.newBlock(
                in: post.id,
                text: "Prose of note \(p). Two afternoons and it still comes back; fork it out whole, "
                    + "because every broken root is another plant by June, and the bed by the gate "
                    + "fills first after rain.")
            try session.operations.addPostToReading(post.id, to: reading.id)
            postIDs.append(post.id)
        }
        var sectionIDs: [String] = []
        if chapters > 0 {
            let per = max(1, posts / chapters)
            for c in 0..<chapters {
                let section = try session.operations.createSection(in: reading.id, name: "chapter \(c)")
                sectionIDs.append(section.id)
                for i in (c * per)..<min(c * per + per, posts) {
                    try session.operations.assignPostToSection(postIDs[i], in: reading.id, section: section.id)
                }
            }
        }
        return try await body(session, db, reading.id, postIDs, sectionIDs)
    }
}

@MainActor
@Suite("VX-1039 — a note made inside a book ends on the page, live, the caret in it", .serialized, .leftWindowsLetGo)
struct BookMintLandingTests {
    static let windowWidth: CGFloat = 1100
    static let windowHeight: CGFloat = 760

    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, until predicate: () -> Bool, maxTurns: Int = 120
    ) async {
        for _ in 0..<maxTurns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if predicate() { return }
        }
    }

    private func entries(_ db: AppDatabase, _ readingID: String) async throws -> [Queries.ReadingEntry] {
        try await db.read { try Queries.assembleReading($0, readingID: readingID) }
    }

    private func snapshot(_ db: AppDatabase, _ readingID: String) async throws -> BookStructureModel.Snapshot {
        try await db.read { db in
            .init(
                reading: try Queries.reading(db, id: readingID),
                sections: try Queries.readingSections(db, readingID: readingID),
                deletedSections: [],
                assignments: try Queries.sectionAssignments(db, readingID: readingID))
        }
    }

    private func anchorTop(_ postID: String) -> CGFloat? {
        BookOutlineGeometry.anchorTops[BookOutlineRows.Row.noteAnchor(postID)]
    }

    /// The note's row stands on the page (its header within the window).
    private func onThePage(_ postID: String) -> Bool {
        guard let top = anchorTop(postID) else { return false }
        return top >= -BookView.landingTolerance && top < Self.windowHeight - 60
    }

    /// The live editor under the caret is this note's, and it holds the keyboard.
    private func liveWithTheCaret(_ postID: String, session: AppSession, window: NSWindow) -> Bool {
        guard let editing = session.editorRouter.editing, editing.postID == postID,
              let textView = editing.textView
        else { return false }
        return window.firstResponder === textView
    }

    /// The caret claim's state, for a failure's text: which editor the router
    /// calls the one under the caret and where its text view is, what holds
    /// the keyboard, and how many editors the window holds — enough to tell
    /// a claim that never ran from one made by an editor the router no longer
    /// names.
    private func caretState(session: AppSession, window: NSWindow) -> String {
        let editing = session.editorRouter.editing
        let textView = editing?.textView
        let place = textView.map { view -> String in
            if view.window === window { return "in this window" }
            return view.window == nil ? "in NO window" : "in another window"
        } ?? "absent"
        let responder = window.firstResponder
        let holder: String
        if let responder, responder === textView {
            holder = "the editing editor's text view"
        } else if responder === window {
            holder = "the window"
        } else if let other = responder as? EditorTextView {
            holder = "ANOTHER editor's text view (\(other.window === window ? "in this window" : "elsewhere"))"
        } else {
            holder = responder.map { String(describing: type(of: $0)) } ?? "nothing"
        }
        @MainActor func editors(in view: NSView?) -> Int {
            guard let view else { return 0 }
            return (view is EditorTextView ? 1 : 0) + view.subviews.reduce(0) { $0 + editors(in: $1) }
        }
        return "editing: \(editing?.postID ?? "nothing"), its text view \(place); active: "
            + "\(session.editorRouter.active?.postID ?? "nothing"); the keyboard: \(holder); "
            + "editors in the window: \(editors(in: window.contentView)); window key=\(window.isKeyWindow), "
            + "app active=\(NSApp.isActive)"
    }

    /// **PIN B — THE CONFIRM (red on the pre-batch tree).** ⌥⌘N in a long book
    /// (the act that asked for its reveal even before this batch): the act runs
    /// and its turn passes with the book's entries as they were (the app's
    /// order — the observation publishes after the write's re-fetch and the
    /// card prime read); THEN the entries arrive holding the new note. The note
    /// must end on the page, live, with the caret in it.
    ///
    /// RED ON OLD: `landOutlineReveal` met the reveal while the note was not
    /// among the (non-empty) entries, consumed it as foreign, and the entries'
    /// arrival found nothing parked — the note stayed at the end of the book,
    /// far below the page, its row never near enough to mount its editor.
    @Test func theMintsLandingSurvivesEntriesArrivingAfterTheAct() async throws {
        try await withMintLandingBook(posts: 40) { session, db, readingID, postIDs, _ in
            // Ordered by creation: the new note is shown last whatever its
            // stored position (the pin is about the landing, not the place).
            try session.operations.setReadingSort(readingID, field: .createdAt, direction: .asc)
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await entries(db, readingID))
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await snapshot(db, readingID))
            BookOutlineGeometry.forgetAnchorTops()

            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: Self.windowWidth, height: Self.windowHeight),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let theme = ThemeStore(session: session)
            @MainActor func view(_ token: UUID?) -> some View {
                BookView(
                    session: session, readingID: readingID, model: model, structure: structure,
                    mintRequest: token, onMintRequestConsumed: {})
                    .environment(theme)
            }
            let hosting = NSHostingView(rootView: AnyView(view(nil)))
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            await settle(window, hosting, until: { anchorTop(postIDs[0]) != nil })
            // The premise: the book's end is far below the page.
            #expect((anchorTop(postIDs[39]) ?? 0) > Self.windowHeight,
                    "the last card starts below the fold: \(anchorTop(postIDs[39]) ?? -1)")

            // ⌥⌘N — the act runs; its turn (and a few more) pass on the old entries.
            hosting.rootView = AnyView(view(UUID()))
            await settle(window, hosting, until: { model.focusedPostID != nil })
            let minted = try #require(model.focusedPostID, "the act minted and focused a note")
            #expect(!postIDs.contains(minted))
            await settle(window, hosting, until: { false }, maxTurns: 8)

            // The entries arrive, holding the new note.
            await model.adopt(try await entries(db, readingID))
            await settle(window, hosting, until: {
                onThePage(minted) && liveWithTheCaret(minted, session: session, window: window)
            }, maxTurns: 180)

            #expect(onThePage(minted),
                    "the new note's row is on the page — not left at the book's end: top \(anchorTop(minted) ?? -1)")
            #expect(liveWithTheCaret(minted, session: session, window: window),
                    "the new note is live and holds the caret (editing: \(session.editorRouter.editing?.postID ?? "nothing"))")
        }
    }

    /// **N-1 + N-2, end to end, with the book's REAL observations running**
    /// (the app's own timing, not a hand-ordered delivery). A chaptered book,
    /// a note live mid-book: the general door (⌥⌘N — the very act and the very
    /// door the navigator foot and the page foot run) makes the note right
    /// AFTER the note she is on, in its chapter, and it ends on the page, live,
    /// with the caret in it. A feature test (the placement is new), not a pin.
    @Test func theGeneralDoorMakesTheNoteAfterTheNoteSheIsOnAndItArrivesLive() async throws {
        try await withMintLandingBook(posts: 30, chapters: 3) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await entries(db, readingID))
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await snapshot(db, readingID))
            // The hosted harness never fires a view's `.task`: run the two
            // observations the view would.
            let observing = Task { await model.start() }
            let structuring = Task { await structure.start() }
            defer {
                observing.cancel()
                structuring.cancel()
            }
            BookOutlineGeometry.forgetAnchorTops()

            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: Self.windowWidth, height: Self.windowHeight),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let theme = ThemeStore(session: session)
            @MainActor func view(_ token: UUID?) -> some View {
                BookView(
                    session: session, readingID: readingID, model: model, structure: structure,
                    mintRequest: token, onMintRequestConsumed: {})
                    .environment(theme)
            }
            let hosting = NSHostingView(rootView: AnyView(view(nil)))
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            await settle(window, hosting, until: { anchorTop(postIDs[0]) != nil })

            // She is in the middle chapter's fifth note.
            let on = postIDs[14]
            model.focus(on)
            model.requestReveal(on)
            await settle(window, hosting, until: { liveWithTheCaret(on, session: session, window: window) })
            #expect(liveWithTheCaret(on, session: session, window: window), "the premise: she is in the note")

            hosting.rootView = AnyView(view(UUID()))
            await settle(window, hosting, until: {
                guard let minted = model.focusedPostID, minted != on else { return false }
                return onThePage(minted) && liveWithTheCaret(minted, session: session, window: window)
            }, maxTurns: 240)
            let minted = try #require(model.focusedPostID)
            #expect(minted != on && !postIDs.contains(minted), "a new note was made")
            let chapter = try await entries(db, readingID).filter { $0.sectionID == sectionIDs[1] }.map(\.postID)
            #expect(chapter == Array(postIDs[10...14]) + [minted] + Array(postIDs[15...19]),
                    "born right after the note she was on, in its chapter")
            #expect(onThePage(minted), "on the page: top \(anchorTop(minted) ?? -1)")
            #expect(liveWithTheCaret(minted, session: session, window: window),
                    "live, with the caret in it (editing: \(session.editorRouter.editing?.postID ?? "nothing"))")
        }
    }

    /// **The VX-1036 ladder, round 1 — R1-3 (MINOR; RED ON OLD): ⌥⌘N pressed
    /// in the INDEX.** N-1's letter is "every mint door ends with the new note
    /// on the page, live, the caret in it". In the Index the arrival's reveal
    /// SELECTED the new note and made nothing live: the Index makes a note live
    /// only through a block landing (`pendingLanding` → the pane's
    /// `takePendingLiveBlock`), and a note born in a book has NO block yet
    /// (`newPostInReading` mints the note alone — the Outline's editor holds an
    /// empty note as its open tail; the Index's pane has no block to go live
    /// on, and its rows draw a blank line). So the Index joins Read and List
    /// (`BookReadMint.turnsToOutline`): the press turns the book to the Outline
    /// and the note arrives there, live, the caret in it — the one mint act's
    /// arrival, unchanged.
    ///
    /// RED ON OLD: the book stayed in the Index; the note was selected there,
    /// never live (no editor held it, no caret anywhere in it).
    @Test func aMintPressedInTheIndexTurnsToTheOutlineAndArrivesLive() async throws {
        try await withMintLandingBook(posts: 12) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await entries(db, readingID))
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await snapshot(db, readingID))
            // She is in the Index (the seed ran at the adopt; this sticks).
            structure.mode = .index
            // The hosted harness never fires a view's `.task`: run the two
            // observations the view would.
            let observing = Task { await model.start() }
            let structuring = Task { await structure.start() }
            defer {
                observing.cancel()
                structuring.cancel()
            }
            BookOutlineGeometry.forgetAnchorTops()

            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: Self.windowWidth, height: Self.windowHeight),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let theme = ThemeStore(session: session)
            @MainActor func view(_ token: UUID?) -> some View {
                BookView(
                    session: session, readingID: readingID, model: model, structure: structure,
                    mintRequest: token, onMintRequestConsumed: {})
                    .environment(theme)
            }
            let hosting = NSHostingView(rootView: AnyView(view(nil)))
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            // The Index has seeded its selection (the book's first note).
            await settle(window, hosting, until: { model.indexSelectedPostID != nil })
            #expect(structure.mode == .index, "the premise: the book stands in the Index")

            // ⌥⌘N. The arrival rides the book's observation and the Outline's
            // landing (its one-second hold on the wall clock), so the wait is
            // for the arrival itself, under one wall-clock bound.
            hosting.rootView = AnyView(view(UUID()))
            let pressed = Date()
            _ = await HostedEventWait.until(window, hosting) {
                guard let minted = model.focusedPostID, !postIDs.contains(minted) else { return false }
                return structure.mode == .outline
                    && onThePage(minted) && liveWithTheCaret(minted, session: session, window: window)
            }
            let waited = "\(HostedEventWait.ms(since: pressed)) ms after the press"
            let minted = try #require(model.focusedPostID, "the act minted and focused a note")
            #expect(!postIDs.contains(minted), "a new note was made")
            #expect(structure.mode == .outline,
                    "the press turned the book to the Outline (the Index has no block to make live)")
            #expect(onThePage(minted), "on the page: top \(anchorTop(minted) ?? -1)")
            #expect(liveWithTheCaret(minted, session: session, window: window), Comment(rawValue:
                "live, with the caret in it — \(waited): \(caretState(session: session, window: window))"))
        }
    }
}
