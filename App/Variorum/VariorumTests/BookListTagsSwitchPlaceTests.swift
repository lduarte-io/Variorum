//
//  BookListTagsSwitchPlaceTests.swift
//  VariorumTests
//
//  **VX-1111 (Suspected) — THE CONFIRM.** The ticket: a book's List, scrolled
//  so a row sits past the top edge, shifts its rows when the tags switch moves
//  — rows above the edge gain or lose their pills and nothing re-lands the row
//  she was reading (the List has no place-keeping of its own; the Outline's,
//  VX-1102, is `OutlinePlaceKeeping` + `BookPageKeepHome`).
//
//  **What the trace found (the batch record, VX-1085 §8 batch 1):** the
//  mechanism is real in code, but no DOOR reaches it. The switch has three
//  callers: the List's own face — `BookListView.controls`, the FIRST item of
//  the List's own scrolled column, above the first heading and every row —
//  the tagging act (⌘⇧I, the View menu, ⌘K), which in List turns the book to
//  the Outline before it moves the switch, and the Outline's title block. So
//  whenever the List's face can be clicked, no note row stands above the
//  page's top edge, and the switch's own row keeps its height on a move (only
//  the chip's words change).
//
//  **So this pin asks the claim where a door can reach it** — at the List's
//  top, and scrolled as far as the switch can still be clicked (its row
//  straddling the top edge) — in both voices, both directions, through the
//  face's own road (`BookCardTagsModel.setPosition`, the pills' read adopted
//  by hand as the Outline's pins do). Two claims: (1) THE REACHABILITY FACT —
//  with the switch on screen, every realized note row stands at or below the
//  top edge, and the switch's row stands above the first note row in the
//  List's own scroll; (2) THE PLACE — a move leaves the page's scroll offset
//  where it was and the first note row where it stood.
//
//  **HOW IT IS JUDGED (the hallucination guard):** committed ALONE, before
//  any fix — and none is built. GREEN on today's tree (the trace's
//  prediction) makes VX-1111 RECORD-ONLY: no reachable state moves the page.
//  RED means the trace missed a road, the finding is real, and the fix is
//  the brief's shape (the List's own keep home on `BookPageKeepHome`, the
//  decision `OutlinePlaceKeeping.decide`) — a follow-up, not this commit.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

private let listWindowWidth: CGFloat = 1100
private let listWindowHeight: CGFloat = 700

/// A chaptered book of thirty notes, each wearing two tags, with the voice set
/// in the store and a theme observing it.
@MainActor
private func withTaggedListBook(
    voice: ThemeVoice,
    _ body: @MainActor (
        AppSession, AppDatabase, ThemeStore, _ readingID: String, _ postIDs: [String]
    ) async throws -> Void
) async throws {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    try await withDependencies {
        $0.database = db
        // The LIVE generator (the masthead suite's reason): parallel suites
        // mounting books must never share a probe key.
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1111))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let reading = try ops.createReading(name: "the allotment year", kind: .book)
        let week = try ops.createTag(name: "week")
        let plumber = try ops.createTag(name: "plumber")
        var postIDs: [String] = []
        for p in 0..<30 {
            let post = try ops.createPost(title: "note \(p) on the allotment")
            _ = try ops.newBlock(in: post.id, text: "Prose of note \(p), dug by hand after the rain.")
            try ops.applyTag(week.id, toPost: post.id)
            try ops.applyTag(plumber.id, toPost: post.id)
            try ops.addPostToReading(post.id, to: reading.id)
            postIDs.append(post.id)
        }
        for c in 0..<3 {
            let section = try ops.createSection(in: reading.id, name: "chapter \(c)")
            for i in (c * 10)..<(c * 10 + 10) {
                try ops.assignPostToSection(postIDs[i], in: reading.id, section: section.id)
            }
        }
        try ops.setThemeVoice(voice)
        let theme = ThemeStore(session: session)
        let observing = Task { await theme.start() }
        defer { observing.cancel() }
        try await body(session, db, theme, reading.id, postIDs)
    }
}

@MainActor
@Suite("VX-1111 — the List's tags switch, where a door can reach it", .serialized, .leftWindowsLetGo)
struct BookListTagsSwitchPlaceTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, until predicate: () -> Bool = { false }, maxTurns: Int = 60
    ) async {
        for _ in 0..<maxTurns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(15))
            if predicate() { return }
        }
    }

    /// The List's scroll view: the WIDEST scroll view on screen (the
    /// navigator's column is the other, narrow one).
    private func listScroll(in view: NSView) -> NSScrollView? {
        var found: [NSScrollView] = []
        func walk(_ v: NSView) {
            if let scroll = v as? NSScrollView { found.append(scroll) }
            for sub in v.subviews { walk(sub) }
        }
        walk(view)
        return found.max { $0.frame.width < $1.frame.width }
    }

    /// Where the page stands in its scroll (0 at its top), read off the clip
    /// view the List's SwiftUI scroll is drawn in.
    private func offset(_ scroll: NSScrollView) -> CGFloat {
        let clip = scroll.contentView
        return clip.isFlipped ? clip.bounds.origin.y
            : (scroll.documentView?.frame.height ?? 0) - clip.bounds.maxY
    }

    /// The switch's road (the List face's choice), with the pills' read
    /// adopted by hand — the Outline pins' own two lines.
    private func move(
        _ tags: BookCardTagsModel, to position: BookTagsShown, db: AppDatabase, postIDs: [String]
    ) async throws {
        tags.setPosition(position)
        let snapshot = try await db.read { [postIDs] in
            try BookCardTagsModel.fetch($0, postIDs: postIDs, wingID: "", ruleTagIDs: [])
        }
        tags.adopt(snapshot)
    }

    /// **THE CONFIRM — expected GREEN on today's tree (record-only).** At the
    /// List's top and with the switch's row half off the top edge (as far as
    /// the switch can still be clicked), a move to all tags and back leaves
    /// the page where it was: its offset within 1 pt, the first note row
    /// within 2 pt (the Outline policy's tolerance) — and the reachability
    /// fact holds: no note row stands above the edge while the switch is on
    /// screen.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func theListsSwitchMovesNoPageFromWhereItCanBeClicked(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withTaggedListBook(voice: voice) { session, db, theme, readingID, postIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await db.read { [readingID] db in
                .init(
                    reading: try Queries.reading(db, id: readingID),
                    sections: try Queries.readingSections(db, readingID: readingID),
                    deletedSections: [],
                    assignments: try Queries.sectionAssignments(db, readingID: readingID))
            })
            structure.mode = .list
            let suite = "BookListTagsSwitchPlaceTests.\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let tags = BookCardTagsModel(readingID: readingID, defaults: defaults)
            try #require(tags.position == .hidden, "the default: hidden")

            BookListProbe.reset()
            BookListProbe.forgetGeometry()
            // The geometry probes ride only a List a pin measures (B1-S2):
            // this book's, registered before the mount, removed after.
            BookListProbe.measuredBooks.insert(readingID)
            defer { BookListProbe.measuredBooks.remove(readingID) }
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: listWindowWidth, height: listWindowHeight),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: .aqua)
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: readingID, model: model,
                    structure: structure, cardTags: tags)
                    .environment(theme))
            hosting.frame = NSRect(x: 0, y: 0, width: listWindowWidth, height: listWindowHeight)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
                BookListProbe.forgetGeometry()
            }
            await settle(window, hosting, until: {
                theme.settings.voice == voice
                    && BookListProbe.controlsFrames[readingID] != nil
                    && BookListProbe.rowTops[postIDs[0]] != nil
            })
            try #require(theme.settings.voice == voice, "the premise: the voice is \(voice)")
            let controls0 = try #require(BookListProbe.controlsFrames[readingID], "the switch's row drew")
            let first = try #require(BookListProbe.rowTops[postIDs[0]], "the first note row drew")
            let scroll = try #require(listScroll(in: hosting), "the List's scroll view")

            // THE REACHABILITY FACT, at rest: the switch's row is the first
            // thing in the List's own scroll, above every note row.
            #expect(controls0.maxY <= first + 0.5,
                    "\(voice): the switch's row (\(controls0)) stands above the first note row (\(first))")

            // Two places a door reaches: the top, and the switch's row half
            // off the top edge — as far as it can still be clicked.
            let scrolledBy = max(0, controls0.height - 12)
            for (place, by) in [("at the top", CGFloat(0)), ("the switch half off the top", scrolledBy)] {
                if by > 0 {
                    let clip = scroll.contentView
                    clip.scroll(to: NSPoint(x: 0, y: clip.bounds.origin.y + (clip.isFlipped ? by : -by)))
                    scroll.reflectScrolledClipView(clip)
                    await settle(window, hosting, until: {
                        (BookListProbe.controlsFrames[readingID]?.minY ?? 0) < -4
                    })
                }
                let controls = try #require(BookListProbe.controlsFrames[readingID])
                try #require(controls.maxY >= 8,
                             "\(voice) \(place): the premise — the switch is still on screen (\(controls))")
                if by > 0 {
                    try #require(controls.minY < -4,
                                 "\(voice) \(place): the premise — the switch's row straddles the top edge (\(controls))")
                }
                // THE REACHABILITY FACT: with the switch on screen, no note
                // row stands above the edge. (RED here would mean the trace
                // missed how a row gets above the edge while the switch is in
                // reach.)
                let realized = postIDs.compactMap { id in BookListProbe.rowTops[id].map { (id, $0) } }
                #expect(!realized.isEmpty, "non-vacuity: the List's rows reported")
                let above = realized.filter { $0.1 < -0.5 }
                #expect(above.isEmpty,
                        "\(voice) \(place): with the switch on screen, no note row stands above the top edge — not \(above.map { Int($0.1) })")

                let offset0 = offset(scroll)
                let first0 = try #require(BookListProbe.rowTops[postIDs[0]])
                let lower = postIDs[8]
                let lower0 = BookListProbe.rowTops[lower]
                for position in [BookTagsShown.allTags, .hidden] {
                    try await move(tags, to: position, db: db, postIDs: postIDs)
                    await settle(window, hosting, maxTurns: 12)
                    // The held read's own delivery, if the host runs it, and
                    // the rows' layout — then look.
                    let until = Date().addingTimeInterval(0.6)
                    await settle(window, hosting, until: { Date() >= until }, maxTurns: 200)
                    let offsetNow = offset(scroll)
                    let firstNow = BookListProbe.rowTops[postIDs[0]]
                    print("VX-1111 LIST (\(voice), \(place), \(position)):",
                          "offset \(offset0) → \(offsetNow)",
                          "first row \(first0) → \(String(describing: firstNow))",
                          "row 9 \(String(describing: lower0)) → \(String(describing: BookListProbe.rowTops[lower]))")
                    #expect(abs(offsetNow - offset0) <= 1,
                            "\(voice) \(place) \(position): the page stands where it stood (\(offset0) → \(offsetNow))")
                    #expect(abs((firstNow ?? .infinity) - first0) <= 2,
                            "\(voice) \(place) \(position): the first note row stands where it stood (\(first0) → \(String(describing: firstNow)))")
                }
            }
        }
        #endif
    }
}
