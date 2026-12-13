//
//  BookOutlineLandingTests.swift
//  VariorumTests
//
//  The Act 10 correction round, batch B (the book) — the Outline's LANDING,
//  pinned where the user sees it. Ledger rows 44 (the hang + focus at the
//  last block), 9/12 (the scroll class), 47/7/23 (a navigator note-row
//  click that never revealed an off-screen note), 14 (chapters navigate).
//
//  What the oracle is: `BookOutlineGeometry.anchorTops` — where every
//  realized Outline anchor sits in the scroll's visible space, fed by the
//  SAME geometry reports the landing converges on. So "landed" here means
//  the chapter heading is at the top of the page, not that a scroll was
//  requested. A watchdog on a foreign thread ends the run if the main
//  thread stops yielding (the walk's livelock shape).
//
//  Red-on-old evidence lives in the batch record (plan file): the landing
//  pins go red under a behavioral revert of the mechanism (animated
//  scrollTo, no convergence hops, the anchor id inside the row), and the
//  caret pin goes red when the bare focus seeds no caret.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// A book with long stories (Sherlock-shaped: ~215 blocks, ~9.7k words
/// each) among short notes, so an expanded row is really tall. `chapters`
/// files the notes three to a chapter; `longAt` places the stories (row
/// 53's scenario needs several — three expanded and two collapsed).
@MainActor
private func withLandingBook<T>(
    posts: Int, longAt: Set<Int>, chapters: Bool,
    _ body: @MainActor (
        AppSession, AppDatabase, _ readingID: String,
        _ postIDs: [String], _ sectionIDs: [String]
    ) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 44))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let reading = try session.operations.createReading(name: "the landing", kind: .book)
        var postIDs: [String] = []
        for p in 0..<posts {
            let post = try session.operations.createPost(title: "note \(p)")
            if longAt.contains(p) {
                for b in 0..<215 {
                    _ = try session.operations.newBlock(
                        in: post.id,
                        text: "Paragraph \(b) of the long story. We were seated at breakfast one "
                            + "morning, my wife and I, when the maid brought in a telegram. It was "
                            + "from Sherlock Holmes and ran in this way: have you a couple of days "
                            + "to spare, and will you come with me to the west of England?")
                }
            } else {
                // 13u2 UNIT A: a REALISTIC card preview. This read
                // "Prose of note \(p), short enough to card." — ONE line, which
                // no note in the shipped sample library or her own corpus
                // looks like, and the card's preview is capped at forty words.
                // The fixture's one-line cards made this suite blind to the
                // geometry the real book has (~three lines per card) and, once
                // UNIT A made a card's height honest from its first frame,
                // made it measure a card:heading ratio no book produces.
                _ = try session.operations.newBlock(
                    in: post.id,
                    text: "Prose of note \(p). It was a cold morning of the early spring, and we "
                        + "sat after breakfast on either side of a cheery fire in the old room at "
                        + "Baker Street, with a thick fog rolling down between the lines of "
                        + "dun-coloured houses opposite.")
            }
            try session.operations.addPostToReading(post.id, to: reading.id)
            postIDs.append(post.id)
        }
        var sectionIDs: [String] = []
        if chapters {
            for c in 0..<(posts / 3) {
                let section = try session.operations.createSection(
                    in: reading.id, name: "chapter \(c)")
                sectionIDs.append(section.id)
                for i in (c * 3)..<min(c * 3 + 3, posts) {
                    try session.operations.assignPostToSection(
                        postIDs[i], in: reading.id, section: section.id)
                }
            }
        }
        return try await body(session, db, reading.id, postIDs, sectionIDs)
    }
}

/// **The editor SHE IS WRITING IN — not "the first text view in the tree"
/// (13u2 UNIT A2).** These tests ask whether the focused story's editor has
/// its text and its height; the tree order is not part of that claim, and
/// relying on it made the suite depend on a race.
///
/// What was measured, so the change is not a test bent to pass: under this
/// harness — which drives SwiftUI by pumping the run loop by hand — the
/// Outline's editor representable can realize TWICE for the same post (two
/// `InlineEditorSurface.makeNSView` calls ~7 ms apart, two `EditorViewModel`s;
/// only the first receives a projection, exactly as `KnownIssuesAndTechDebt`'s
/// shadow-editor row describes). **In the REAL APP it does not:** the same
/// gesture on the dev-store Debug build against the Sherlock book logged
/// exactly ONE mount, on the pre-fix tree and on this one alike (the walk's
/// probe, recorded in the plan's UNIT A2 RECORD). So the shadow here is the
/// harness's, and "the first `EditorTextView`" is the wrong question: the
/// right one is which editor holds the note's text.
///
/// *(18k C2, 2026-09-25: the harness double itself is GONE since `f8610cb9`
/// (13u2b UNIT 1) — bisected, 2 of 2 each side; the shadow-editor row is
/// closed. The helper stays: asking for the editor that holds the note's text
/// is still the right question, whatever the mount count.)*
@MainActor
private func writingEditor(in view: NSView) -> EditorTextView? {
    var found: [EditorTextView] = []
    func walk(_ v: NSView) {
        if let editor = v as? EditorTextView { found.append(editor) }
        for sub in v.subviews { walk(sub) }
    }
    walk(view)
    // The one with text; ties (and the all-empty case) keep tree order, so a
    // single-editor tree behaves exactly as before.
    return found.max(by: { $0.string.count < $1.string.count })
}

/// The harness window the book is mounted in — named rather than repeated so
/// a premise about being BELOW THE FOLD is measured against the fold itself
/// (13u2b UNIT 1).
private let landingWindowWidth: CGFloat = 1200
private let landingWindowHeight: CGFloat = 760

/// The livelock guard: a foreign thread that ends the run when the main
/// thread stops yielding. `beat()` is called from every settle turn.
private final class MainThreadWatchdog: @unchecked Sendable {
    private let heartbeat = LockIsolated(Date())
    private let stopped = LockIsolated(false)
    let budget: TimeInterval

    init(budget: TimeInterval = 5) {
        self.budget = budget
        let thread = Thread { [heartbeat, stopped, budget] in
            while !stopped.value {
                Thread.sleep(forTimeInterval: 0.25)
                if Date().timeIntervalSince(heartbeat.value) > budget {
                    print("BookOutlineLandingTests: the main thread stopped yielding for "
                        + "\(budget)s — the walk's livelock; ending the run.")
                    exit(70)
                }
            }
        }
        thread.name = "book-outline-watchdog"
        thread.start()
    }

    func beat() { heartbeat.setValue(Date()) }
    func stop() { stopped.setValue(true) }
}

/// The row list (pure): one row per heading and note, in the grouping
/// brain's order, each carrying its landing anchor — the column's identity
/// for that row.
@Suite("Outline's flat rows (Act 10 correction round, batch B)", .leftWindowsLetGo)
struct BookOutlineRowsTests {
    private func entry(_ id: String, path: String? = nil) -> Queries.ReadingEntry {
        Queries.ReadingEntry(postID: id, title: nil, entryDate: nil, sectionPath: path)
    }
    private func section(_ id: String) -> ReadingSection {
        ReadingSection(
            id: id, readingId: "book", name: id, position: id,
            createdAt: Date(timeIntervalSince1970: 0), updatedAt: Date(timeIntervalSince1970: 0))
    }

    @Test func chapteredRowsAreHeadingThenNotesWithUnfiledTrailing() {
        let rows = BookOutlineRows.rows(grouped: [
            (section("s1"), [entry("a"), entry("b")]),
            (section("s2"), []),
            (nil, [entry("c")]),
        ])
        #expect(rows.map(\.id) == ["chapter-s1", "page-a", "page-b", "chapter-s2", "unfiled", "page-c"])
    }

    /// Ladder R1-13: a short SENTENCE is a preview, not a stub — the
    /// numeral rule stays exact.
    @Test func aShortSentenceIsAPreviewAndALoneNumeralIsAStub() {
        for stub in ["I.", "II", "IV.", "1.", "12", "Part 2", "Chapter 3", "# Part One"] {
            #expect(BookOutlineRows.isLoneHeadingOrNumeral(stub), "\(stub) is a stub")
        }
        for sentence in ["Dear reader.", "Chapter one.", "He ran home.", "Why?", "Go!"] {
            #expect(!BookOutlineRows.isLoneHeadingOrNumeral(sentence), "\(sentence) is a sentence")
        }
        let story = "It was a widespread field, the kind a preview reads across."
        #expect(BookOutlineRows.cardPreview(blocks: ["Dear reader.", story]).hasPrefix("Dear reader."))
        #expect(BookOutlineRows.cardPreview(blocks: ["I.", story]).hasPrefix("It was"))
    }

    /// Ladder R2-11: a WORD spelled only in Roman-numeral letters is a
    /// sentence, not a numeral — `Mild.` previews; a real numeral is
    /// uppercase and short. RED ON OLD: `Mild.` / `Dim.` / `Civic.` were
    /// skipped from the card as stubs.
    @Test func aWordSpelledInRomanLettersIsASentenceAndARealNumeralStaysAStub() {
        for word in ["Mild.", "Dim.", "Civic.", "Mimic.", "iv.", "MMMMMM."] {
            #expect(!BookOutlineRows.isLoneHeadingOrNumeral(word), "\(word) is a sentence")
        }
        for stub in ["XLII.", "MCMX", "IV.", "II", "LIV."] {
            #expect(BookOutlineRows.isLoneHeadingOrNumeral(stub), "\(stub) is a numeral stub")
        }
        let story = "It was a widespread field, the kind a preview reads across."
        #expect(BookOutlineRows.cardPreview(blocks: ["Mild.", story]).hasPrefix("Mild."))
        #expect(BookOutlineRows.cardPreview(blocks: ["XLII.", story]).hasPrefix("It was"))
    }

    @Test func flatRowsHeadAtEveryTagPathChange() {
        let rows = BookOutlineRows.rows(flat: [
            entry("a", path: "life"), entry("b", path: "life"), entry("c"), entry("d", path: "life"),
        ])
        #expect(rows.map(\.id) == ["path-0-life", "page-a", "page-b", "page-c", "path-1-life", "page-d"],
                "a heading where the path differs from the previous entry's — and distinct ids when a path recurs")
    }

    /// **RED ON OLD** (a tag-path heading's id was its first note's index, so
    /// every insert above it moved it — a new view of the heading, its far
    /// placeholder drawn until its first report: the flash's mechanism on a
    /// gathering grouped by a tag, A-1232-10): a heading's id is the n-th
    /// heading of its path, so a note inserted above it — joining the top
    /// group, or of another path with a heading of its own — leaves every
    /// existing heading's id as it was.
    @Test func aTagPathHeadingsIdHoldsUnderAnInsertAboveIt() {
        func headings(_ rows: [BookOutlineRows.Row]) -> [String] {
            rows.compactMap { if case .tagHeading = $0 { return $0.id } else { return nil } }
        }
        let before = BookOutlineRows.rows(flat: [
            entry("a", path: "life"), entry("b", path: "life"), entry("c", path: "work"), entry("d", path: "work"),
        ])
        let joiningTheTopGroup = BookOutlineRows.rows(flat: [
            entry("x", path: "life"), entry("a", path: "life"), entry("b", path: "life"),
            entry("c", path: "work"), entry("d", path: "work"),
        ])
        let aPathlessNoteAtTheTop = BookOutlineRows.rows(flat: [
            entry("x"), entry("a", path: "life"), entry("b", path: "life"),
            entry("c", path: "work"), entry("d", path: "work"),
        ])
        let anotherPathAtTheTop = BookOutlineRows.rows(flat: [
            entry("x", path: "home"), entry("a", path: "life"), entry("b", path: "life"),
            entry("c", path: "work"), entry("d", path: "work"),
        ])
        #expect(headings(before) == ["path-0-life", "path-0-work"])
        #expect(headings(joiningTheTopGroup) == headings(before), "a note joining the top group moves no heading's id")
        #expect(headings(aPathlessNoteAtTheTop) == headings(before), "a pathless note at the top moves no heading's id")
        #expect(headings(anotherPathAtTheTop) == ["path-0-home"] + headings(before),
                "a note of another path gets its own heading; the others keep their ids")
    }
}

@MainActor
@Suite("Outline's landing (Act 10 correction round, batch B)", .serialized, .leftWindowsLetGo)
struct BookOutlineLandingTests {
    private func pump(_ seconds: TimeInterval = 0.05) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, watchdog: MainThreadWatchdog,
        until predicate: () -> Bool, maxTurns: Int = 60
    ) async {
        for _ in 0..<maxTurns {
            watchdog.beat()
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump(0.02)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            watchdog.beat()
            if predicate() { return }
        }
    }

    private func loadedStructure(
        session: AppSession, db: AppDatabase, readingID: String
    ) async throws -> BookStructureModel {
        let structure = BookStructureModel(session: session, readingID: readingID)
        structure.adopt(.init(
            reading: try await db.read { [readingID] in try Queries.reading($0, id: readingID) },
            sections: try await db.read { [readingID] in
                try Queries.readingSections($0, readingID: readingID)
            },
            deletedSections: [],
            assignments: try await db.read { [readingID] in
                try Queries.sectionAssignments($0, readingID: readingID)
            }))
        return structure
    }

    private func mounted(
        session: AppSession, readingID: String,
        model: BookViewModel, structure: BookStructureModel
    ) -> (NSWindow, NSHostingView<BookView>) {
        let window = NSWindow(
            contentRect: NSRect(
                x: 60, y: 60, width: landingWindowWidth, height: landingWindowHeight),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: BookView(
                session: session, readingID: readingID, model: model, structure: structure))
        hosting.frame = NSRect(
            x: 0, y: 0, width: landingWindowWidth, height: landingWindowHeight)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return (window, hosting)
    }

    private func anchorTop(_ id: String) -> CGFloat? {
        BookOutlineGeometry.anchorTops[id]
    }

    /// Diagnostics: the outline scroll view's offset + document height.
    private func scrollFacts(_ view: NSView) -> String {
        var facts: [String] = []
        func walk(_ v: NSView) {
            if let scroll = v as? NSScrollView, scroll.documentView?.frame.height ?? 0 > 2000 {
                facts.append("scroll offset=\(scroll.documentVisibleRect.origin.y) doc=\(scroll.documentView?.frame.height ?? 0) visible=\(scroll.documentVisibleRect.height)")
            }
            for s in v.subviews { walk(s) }
        }
        walk(view)
        return facts.joined(separator: " | ")
    }

    /// Row 44 / rows 9 + 12: with the 215-block story EXPANDED AND LIVE, a
    /// chapter reveal for the LAST chapter lands that chapter's heading at
    /// the top of the page — within the run loop's budget (the watchdog),
    /// and AT the heading (the oracle), never mid-story.
    @Test func aChapterRevealLandsAtTheChapterWithAStoryExpandedAndLive() async throws {
        try await withLandingBook(posts: 18, longAt: [4], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let longPostID = postIDs[4]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            #expect(structure.chaptersActive)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            // The walk's state: the story focused (expanded + THE live
            // editor), its projection filled, its row really tall.
            model.focus(longPostID)
            await settle(window, hosting, watchdog: watchdog, until: {
                (writingEditor(in: hosting)?.frame.height ?? 0) > 3000
            })
            let editorHeight = writingEditor(in: hosting)?.frame.height ?? 0
            #expect(editorHeight > 3000, "the story's editor is tall: \(editorHeight)")

            // The navigator's chapter click for the chapter AFTER the story
            // (a viewport of content still follows it, so "at the top" is
            // reachable — the last chapter never can be).
            let target = BookOutlineRows.Row.chapterAnchor(sectionIDs[2])
            model.requestChapterReveal(sectionIDs[2])
            await settle(window, hosting, watchdog: watchdog, until: {
                if let top = anchorTop(target) { return abs(top) <= BookView.landingTolerance }
                return false
            })
            let top = try #require(anchorTop(target), "the chapter heading realized")
            print("LANDING TRACE (chapter):", BookOutlineGeometry.trace, scrollFacts(hosting))
            #expect(abs(top) <= 4,
                    "the chapter heading sits at the top of the page, not \(top) pt away")
            #expect(model.pendingChapterReveal == nil, "the landing was consumed")
        }
    }

    /// Rows 47 / 7 / 23: with every card COLLAPSED, revealing a note whose
    /// card is off-screen (the last of eight) lands its card at the top.
    /// The old anchor lived INSIDE the unrealized row, so the page never
    /// moved ("intermittent" — it worked only for cards already realized).
    @Test func anOffScreenCollapsedNoteIsRevealedAtTheTop() async throws {
        try await withLandingBook(posts: 40, longAt: [], chapters: false) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            // The premise: the first card is on screen and the 26th is far
            // BELOW THE FOLD, so the reveal really does have to travel.
            //
            // **13u2b UNIT 1 — this line was restated, and it is this unit's
            // only test edit** (architect ruling AR-2). It used to read
            // `anchorTop(last) == nil` — "the target card starts unrealized" —
            // which expressed off-screen-ness as ABSENCE FROM THE GEOMETRY
            // ORACLE. That was an artifact of the lazy column: a `LazyVStack`
            // never built a far row, so the row reported nothing. Every row
            // exists now (a placeholder at a known height — that is the fix),
            // so the premise is stated positively instead, which is what it
            // always meant and is strictly stronger: the old form also passed
            // when a row was missing for some unrelated reason, while this one
            // says the target really is below the fold (measured: 2,922 pt).
            // The test's CLAIM — the revealed card lands at the top — is
            // untouched below and green.
            let last = BookOutlineRows.Row.noteAnchor(postIDs[25])
            #expect((anchorTop(last) ?? 0) > landingWindowHeight,
                    "the target card starts far below the fold, off-screen")

            model.requestReveal(postIDs[25])
            await settle(window, hosting, watchdog: watchdog, until: {
                if let top = anchorTop(last) { return abs(top) <= BookView.landingTolerance }
                return false
            })
            let top = try #require(anchorTop(last), "the revealed card realized")
            print("LANDING TRACE (note):", BookOutlineGeometry.trace, scrollFacts(hosting))
            #expect(abs(top) <= 4, "the revealed card sits at the top of the page, not \(top) pt away")
            #expect(model.pendingReveal == nil, "the landing was consumed")
            #expect(!model.isExpanded(postIDs[25]), "reveal is scroll-to, never an auto-expand")
        }
    }

    /// Row 44's second symptom: a bare focus (the navigator's note-row
    /// click) lands the caret at the FIRST block, not the 215th.
    @Test func aBareFocusLandsAtTheFirstBlock() async throws {
        try await withLandingBook(posts: 6, longAt: [2], chapters: true) { session, db, readingID, postIDs, _ in
            let longPostID = postIDs[2]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            model.focus(longPostID)
            #expect(model.caretSeed == 0, "a bare focus seeds the first block")
            await settle(window, hosting, watchdog: watchdog, until: {
                (writingEditor(in: hosting)?.string.count ?? 0) > 5000
            })
            // One more beat so the seed is applied after the first render.
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 3)
            let editor = try #require(writingEditor(in: hosting))
            #expect(editor.string.count > 5000, "the projection filled")
            #expect(editor.selectedRange().location == 0,
                    "the caret is at the first block, not at \(editor.selectedRange().location)")
        }
    }

    /// Row 53 (the orchestrator's walk of batch B — MAJOR): with THREE
    /// stories expanded, opening a COLLAPSED story far below, then one far
    /// above, lands each at ITS OWN top — and the landing HOLDS. The old
    /// convergence stopped at the first "at the top" report (or at a fixed
    /// four hops); the expanded rows around the viewport then finished
    /// loading (24/40 pt → ~20,000 pt each) and pushed the page into the
    /// wrong story. "Landed" here is read twice: when the anchor first
    /// settles, and again a second later.
    @Test func openingACollapsedStoryLandsAtItsTopWithThreeStoriesExpanded() async throws {
        try await withLandingBook(posts: 18, longAt: [1, 3, 7, 11, 15], chapters: true) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            /// The navigator's note-row click (`openFromNavigator`): focus +
            /// reveal; then wait for the landing to settle AND hold.
            @MainActor func open(_ index: Int, _ what: String) async throws -> CGFloat {
                let anchor = BookOutlineRows.Row.noteAnchor(postIDs[index])
                model.focus(postIDs[index])
                model.requestReveal(postIDs[index])
                await settle(window, hosting, watchdog: watchdog, until: {
                    if let top = anchorTop(anchor) { return abs(top) <= BookView.landingTolerance }
                    return false
                }, maxTurns: 120)
                // The hold: a second later the expanded rows around the page
                // have loaded their heights — the anchor must still be there.
                await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 24)
                let top = try #require(anchorTop(anchor), "\(what): the opened story realized")
                print("LANDING TRACE (\(what)):", BookOutlineGeometry.trace.suffix(24), scrollFacts(hosting))
                return top
            }

            // The walk's state: three stories opened in turn (each the live
            // editor while it is the newest; the earlier two read-cheap).
            for (i, what) in [(3, "story 3"), (7, "story 7"), (11, "story 11")] {
                let top = try await open(i, what)
                #expect(abs(top) <= 4, "\(what) opens at its top, not \(top) pt away")
            }
            let editorHeight = writingEditor(in: hosting)?.frame.height ?? 0
            #expect(editorHeight > 3000, "the newest story's editor is tall: \(editorHeight)")

            // Far BELOW (three expanded stories above and between).
            let below = try await open(15, "far below")
            // **UNWRAPPED at 13u2b UNIT 1, exactly as `KnownIssuesAndTechDebt`
            // row 64 instructed it to be.** From RULING A-2 (2026-09-15) until
            // then this arm carried a hard ≤ 90 bound and the ≤ 4 aspiration
            // inside `withKnownIssue`, because the column's lazy runs answered
            // "how tall is a row I have not realized" with the AVERAGE of the
            // ones they had: arriving here de-realized the rows above, the
            // estimate for them was ~70 pt short, the content shrank and the
            // page slid off the story it had just landed on — 13 hops, 4.2 s,
            // a stable -73 pt, 3/3. The rows now stand at heights the column
            // KNOWS (`BookHeightManifest` / `OutlineRunRow`), so nothing above
            // a landed target can move: measured at 0 hops, and not one
            // content-height change during the landing.
            #expect(abs(below) <= 4,
                    "the story far below lands at its own top and stays there, not \(below) pt away")
            // Far ABOVE (four expanded stories below it now).
            let above = try await open(1, "far above")
            #expect(abs(above) <= 4,
                    "the story far above lands at its own top and stays there, not \(above) pt away")
            #expect(model.pendingReveal == nil, "the landing was consumed")
        }
    }
}

// MARK: - The Act 10 correction round, batch G — row 73

extension BookOutlineLandingTests {
    /// **Ladder R1-10, RESTATED AT 13u2 UNIT A2 — and the claim got
    /// stronger.** R1-10's fact was *"an expanded row performs no whole-note
    /// `renderPost`"*, which was true because the per-row read had been
    /// narrowed to collapsed rows after "expand all" on Sherlock was measured
    /// reading twelve full stories for nothing rendered.
    ///
    /// The per-row read is GONE (item 18: a card whose words arrive late is a
    /// card whose HEIGHT arrives late). The book primes every entry's opening
    /// in ONE bounded read as the entries arrive, so the fact to pin now is:
    /// **no row reads anything, ever — the book read each note's opening
    /// once, before the rows existed, and mounting, expanding and collapsing
    /// them all costs nothing more.** That covers R1-10's case and the one it
    /// could not state (a card scrolled away and back used to re-read the
    /// whole note every time).
    @Test func theBookPrimesEachNoteOnceAndNoRowEverReadsAgain() async throws {
        try await withLandingBook(posts: 5, longAt: [], chapters: false) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            BookCardPreviewReads.reset()
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID, limit: 300)
            })
            // The prime: ONE read, five notes — before any row exists.
            #expect(BookCardPreviewReads.reads == 1, "one bounded read for the book")
            #expect(BookCardPreviewReads.notes == 5, "five notes in it")
            for id in postIDs {
                #expect(!model.cardPreview(id).isEmpty,
                        "every entry's words are in hand before its first frame")
            }

            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            model.expandAll()
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 12)
            #expect(BookCardPreviewReads.reads == 1, "mounting five expanded stories reads nothing")

            // Collapsing DOES re-read the notes that were open — deliberately:
            // a note edited while open must not show its old opening words.
            // The cards keep the words they have while it runs, so no card is
            // ever empty and no height arrives late.
            model.collapseAll()
            await settle(window, hosting, watchdog: watchdog, until: {
                BookCardPreviewReads.reads > 1
            }, maxTurns: 40)
            #expect(BookCardPreviewReads.reads == 2, "one refresh read for the notes that closed")
            #expect(BookCardPreviewReads.notes == 10, "five primed, five refreshed")
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 10)
            #expect(BookCardPreviewReads.reads == 2, "and nothing reads again once they settle")
        }
    }

    /// **Row 73 (E's trace): an ascent INTO a not-yet-mounted book lands at
    /// the note, not at the top.** The Library panel's outline row and the
    /// membership chip's link both request a reveal BEFORE the book's
    /// entries have arrived; `landOutlineReveal` consumed the request at
    /// Outline's `onAppear` and only THEN found the note absent — dropped,
    /// the book opened at the top (reproduced twice in E's walk). Now a
    /// request whose note the entries have not delivered stays parked, and
    /// the entries' arrival lands it. RED ON OLD: the card never sits at the
    /// top (the settle times out, the anchor unreported).
    @Test func aRevealRequestedBeforeTheEntriesArriveLandsWhenTheyDo() async throws {
        try await withLandingBook(posts: 40, longAt: [], chapters: false) { session, db, readingID, postIDs, _ in
            // The model is EMPTY — no `adopt` — exactly the state an ascent
            // meets: the view's own observation delivers the entries after
            // the mount.
            let model = BookViewModel(session: session, readingID: readingID)
            #expect(model.entries.isEmpty, "the premise: the entries have not arrived")
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            // The ascent's request, BEFORE the mount.
            model.requestReveal(postIDs[25])
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let last = BookOutlineRows.Row.noteAnchor(postIDs[25])
            await settle(window, hosting, watchdog: watchdog, until: {
                if let top = anchorTop(last) { return abs(top) <= BookView.landingTolerance }
                return false
            }, maxTurns: 160)
            let top = try #require(anchorTop(last), "the revealed card realized once the entries arrived")
            print("LANDING TRACE (parked reveal):", BookOutlineGeometry.trace, scrollFacts(hosting))
            #expect(abs(top) <= 4, "the ascent's note sits at the top of the page, not \(top) pt away")
            #expect(model.pendingReveal == nil, "the landing was consumed — after the entries arrived")
        }
    }
}

// MARK: - 13u2b UNIT 1 — THE CLOSED ROAD'S GUARD (architect ruling AR-1, rider 1)

extension BookOutlineLandingTests {
    /// **The measurement `KnownIssuesAndTechDebt` row 64 asks a successor to
    /// make, made — because this unit builds BESIDE the road that row closed,
    /// and building beside a closed road means retiring its ambiguity rather
    /// than inheriting it.**
    ///
    /// The history in one paragraph: 13u2 UNIT A tried to stabilise the
    /// Outline by splitting the lazy runs BY SCALE, and closed that road on
    /// the evidence *"`editorHeight == 24` after 200 settle turns"* — a live
    /// editor that mounted empty and stayed empty. UNIT A2 then traced that
    /// symptom to a HARNESS artifact (the representable realizes twice under a
    /// pumped run loop, and "the first `EditorTextView` in the tree" returned
    /// the shadow), so the evidence was downgraded and row 64 wrote the
    /// successor's exact instruction: **measure with `textView.window != nil`
    /// and `index.entries.count`, never "the first editor"**.
    ///
    /// This unit did NOT rebuild that split — it leaves the expanded notes and
    /// the ONE live editor exactly where they were, as direct children of the
    /// column, and changes only the runs of headings and cards. So this pin is
    /// the guard on that claim, in row 64's own terms: with a 215-block story
    /// expanded and focused in the Outline, the editor she is writing in is ON
    /// SCREEN, it holds the note's blocks, and it is really laid out.
    @Test func theLiveEditorStillReachesTheScreenWithEveryBlockUnderTheNewRuns() async throws {
        try await withLandingBook(posts: 18, longAt: [4], chapters: true) { session, db, readingID, postIDs, _ in
            let longPostID = postIDs[4]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            model.focus(longPostID)
            await settle(window, hosting, watchdog: watchdog, until: {
                (writingEditor(in: hosting)?.frame.height ?? 0) > 3000
            }, maxTurns: 120)

            let editor = try #require(writingEditor(in: hosting), "the story's editor mounted")
            // Row 64's first term: the view REACHES A WINDOW. (It is also what
            // `EditorRouter.active` has meant since 13u2 UNIT B — the view that
            // reaches the screen claims it — so the two say the same thing here
            // and the pin says both out loud.)
            #expect(editor.window != nil, "the live editor is on screen, not an orphan off it")
            #expect(session.editorRouter.active != nil, "the router names an editor")
            // Row 64's second term: it holds the note's BLOCKS.
            let entries = session.editorRouter.active?.index.entries.count ?? 0
            #expect(entries == 215,
                    "the on-screen editor holds the story's 215 blocks, not \(entries)")
            // And it is laid out — the symptom the closed road was closed on.
            #expect(editor.frame.height > 3000,
                    "the editor is really laid out, not standing at a placeholder: \(editor.frame.height) pt")
            print("MOUNT GUARD (13u2b rider 1): window=\(editor.window != nil ? "Y" : "N") "
                + "entries=\(entries) height=\(editor.frame.height)")
        }
    }
}

// MARK: - 13u2b UNIT 1 — a landing on the row the page is ALREADY at

extension BookOutlineLandingTests {
    /// **Found on the unit's own dev-store walk, and it is a defect this unit
    /// introduced:** `gave up at top=unrealized after 15 hops, 4200 ms`,
    /// three times, on a click whose target was the row the page was already
    /// showing.
    ///
    /// The mechanism: a landing learns where its target is from geometry
    /// reports, and `onGeometryChange` reports a CHANGE. When the scroll moves
    /// nothing — because the page is already there — no report arrives, the
    /// landing's `lastTop` stays nil, and the loop reads that as "the target
    /// never realized" and hops until the watchdog stops it. Nothing moves on
    /// screen, so there is no visible stutter; there is a landing spinning for
    /// four seconds, and her own scroll would have been fighting its hops.
    ///
    /// It could not happen before this unit: a far row did not exist in a lazy
    /// container, so a landing's target always realized DURING the landing and
    /// always sent a first report. Now every row exists, and a row that has
    /// not moved has nothing to say.
    ///
    /// RED ON OLD: without the seed the landing ends `gave up … unrealized`.
    @Test func landingAgainOnTheRowThePageIsAlreadyAtSettlesInsteadOfSpinning() async throws {
        try await withLandingBook(posts: 40, longAt: [], chapters: false) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let target = BookOutlineRows.Row.noteAnchor(postIDs[25])
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })

            // Land there once, the ordinary way.
            model.requestReveal(postIDs[25])
            await settle(window, hosting, watchdog: watchdog, until: {
                if let top = anchorTop(target) { return abs(top) <= BookView.landingTolerance }
                return false
            }, maxTurns: 120)
            #expect(abs(try #require(anchorTop(target))) <= 4, "the first landing arrived")

            // Now ask for the SAME row again: the page is already there, so
            // the scroll moves nothing and no row reports.
            BookOutlineGeometry.trace = []
            model.requestReveal(postIDs[25])
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.trace.contains { $0.contains("DONE:") }
            }, maxTurns: 160)
            let story = BookOutlineGeometry.trace.joined(separator: " | ")
            print("LANDING TRACE (already there):", story)
            #expect(story.contains("DONE:"), "the second landing finished at all: \(story)")
            #expect(!story.contains("unrealized"),
                    "the landing knew where its target was: \(story)")
            #expect(!story.contains("gave up"),
                    "the landing settled rather than spending its whole budget: \(story)")
            #expect(abs(try #require(anchorTop(target))) <= 4, "and the page is still there")
        }
    }
}

// MARK: - VX-75 — the first click into editing holds the column steady

extension BookOutlineLandingTests {
    /// **VX-75 (her 2026-10-06 report):** *"when I click in to edit there's a
    /// dreadful flash of the whole screen and slight shake."* The road: a note
    /// EXPANDED and read-cheap, then a prose click — `focus(_:caret:)` — which
    /// swaps the row's read surface for the live inline editor. The contract
    /// this pins: the swap is INVISIBLE to the rest of the column. Every other
    /// realized anchor holds its top (the read↔live inset drift is ≤ ~48 pt;
    /// the tolerance is 150 so only the bug class — a dropped reservation, a
    /// placeholder collapse, a run remount — can cross it), the focused row's
    /// height never dips toward the editor's 24-pt birth height, and no
    /// watched anchor stops reporting mid-swap (a de-realized run row is her
    /// "text disappears for a split second"). Sampled EVERY settle turn —
    /// the flash is transient, and an end-state read would stay green through
    /// it.
    @Test func theFirstClickIntoEditingHoldsTheColumnSteady() async throws {
        try await withLandingBook(posts: 9, longAt: [1, 4], chapters: true) { session, db, readingID, postIDs, _ in
            let storyID = postIDs[1]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            // Her state before the click: the story unfolded READ-CHEAP (the
            // ▸, not a focus), its surface realized and remembered-size
            // settled — she "scrolled through everything fine".
            model.expand(storyID)
            let storyAnchor = BookOutlineRows.Row.noteAnchor(storyID)
            await settle(window, hosting, watchdog: watchdog, until: {
                (BookOutlineGeometry.rowHeights[storyAnchor] ?? 0) > 3000
            }, maxTurns: 120)
            let preHeight = try #require(BookOutlineGeometry.rowHeights[storyAnchor])
            #expect(preHeight > 3000, "the read surface realized tall: \(preHeight)")
            // One quiet beat so geometry is settled before the click.
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)

            // The witnesses: every anchor realized right now, where it sits.
            let before = BookOutlineGeometry.anchorTops
            #expect(before.count >= 4, "several rows are realized around the story: \(before.count)")

            // THE CLICK: the read tier's plain click reports an offset and
            // the container focuses — `ReadPostView.onFocusRequest`'s exact
            // call, mid-first-block.
            model.focus(storyID, caret: 120)

            // Sample EVERY turn while the swap settles: max top deviation per
            // witness, the focused row's height floor, any witness that stops
            // reporting.
            var maxShift: CGFloat = 0
            var shiftStory: [String] = []
            var heightFloor = preHeight
            var vanished: Set<String> = []
            for turn in 0..<60 {
                watchdog.beat()
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                pump(0.02)
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(20))
                watchdog.beat()
                let now = BookOutlineGeometry.anchorTops
                for (id, top) in before {
                    guard let current = now[id] else {
                        vanished.insert(id)
                        continue
                    }
                    let shift = abs(current - top)
                    if shift > maxShift {
                        maxShift = shift
                        shiftStory.append("turn \(turn): \(id) \(Int(top)) → \(Int(current))")
                    }
                }
                if let h = BookOutlineGeometry.rowHeights[storyAnchor], h < heightFloor {
                    heightFloor = h
                }
                // Stop once the live editor holds the story and a few quiet
                // turns have passed after it.
                if (writingEditor(in: hosting)?.string.count ?? 0) > 5000, turn > 20 { break }
            }

            // The swap really happened (the pin is not vacuously green).
            let editor = try #require(writingEditor(in: hosting))
            #expect(editor.string.count > 5000, "the live editor holds the story")

            print("VX-75 PIN: maxShift=\(Int(maxShift)) heightFloor=\(Int(heightFloor)) "
                + "of \(Int(preHeight)) vanished=\(vanished.sorted()) shifts=\(shiftStory.suffix(6))")
            #expect(maxShift <= 150,
                    "no neighbour moves under the swap — max shift \(Int(maxShift)) pt (\(shiftStory.suffix(4)))")
            #expect(heightFloor > preHeight - 200,
                    "the focused row never dips toward the editor's birth height: floor \(Int(heightFloor)) of \(Int(preHeight))")
            #expect(vanished.isEmpty,
                    "no realized row de-materializes under the swap: \(vanished.sorted())")
        }
    }
}

extension BookOutlineLandingTests {
    /// Every text view in the tree that is in a window and SHOWS real prose:
    /// a read surface holding it, or a live editor holding it at its real
    /// height (an editor at its 24-pt birth frame shows one line of it, and
    /// the host keeps it invisible until its height is in).
    @MainActor
    private func proseSurfaces(in view: NSView) -> [NSTextView] {
        var found: [NSTextView] = []
        func walk(_ v: NSView) {
            if let text = v as? NSTextView, text.window != nil, !text.isHiddenOrHasHiddenAncestor,
               text.string.count > 1000,
               !(text is EditorTextView) || text.frame.height > 1000 {
                found.append(text)
            }
            for sub in v.subviews { walk(sub) }
        }
        walk(view)
        return found
    }

    /// **VX-75 — THE MECHANISM, as she saw it** (the walk's frames: the
    /// column blank for ~9 frames, ~0.6 s, then the same text back at the
    /// same place). A plain click on a read-cheap story swaps the row's read
    /// surface for the live editor; the read surface is dismantled at once
    /// while the editor is born EMPTY and fills only when its first projection
    /// arrives from the store. Every displayed turn between those two moments
    /// shows no prose where the story was. The contract: from the click until
    /// the editor holds the story, some surface is always showing it.
    @Test func theFirstClickIntoEditingNeverShowsAnEmptyNote() async throws {
        try await withLandingBook(posts: 6, longAt: [1], chapters: true) { session, db, readingID, postIDs, _ in
            let storyID = postIDs[1]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)
            model.expand(storyID)
            await settle(window, hosting, watchdog: watchdog, until: {
                !proseSurfaces(in: hosting).isEmpty
            }, maxTurns: 120)
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)
            #expect(!proseSurfaces(in: hosting).isEmpty, "the story reads before the click")

            model.focus(storyID, caret: 120)

            var emptyTurns: [Int] = []
            var editorFilledAt: Int?
            for turn in 0..<80 {
                watchdog.beat()
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                if proseSurfaces(in: hosting).isEmpty { emptyTurns.append(turn) }
                if (writingEditor(in: hosting)?.string.count ?? 0) > 1000 {
                    editorFilledAt = editorFilledAt ?? turn
                    if turn > (editorFilledAt ?? 0) + 3 { break }
                }
                pump(0.02)
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(20))
            }
            print("VX-75 EMPTY: emptyTurns=\(emptyTurns) editorFilledAt=\(String(describing: editorFilledAt))")
            #expect(editorFilledAt != nil, "the live editor came to hold the story")
            #expect(emptyTurns.isEmpty,
                    "no displayed turn shows the story with no prose — empty at turns \(emptyTurns)")
        }
    }

    /// A surface SHOWING the story: in a window, not hidden, holding the
    /// story's text AT a real height. Tightened on BOTH kinds (the forward
    /// pin tightens only the editor): the inverse swap's failure is a fresh
    /// read surface whose storage fills a beat before its 40-pt frame grows,
    /// and a 40-pt sliver of a 9.7k-word story is not the story showing.
    @MainActor
    private func storySurfaces(in view: NSView) -> [NSTextView] {
        var found: [NSTextView] = []
        func walk(_ v: NSView) {
            if let text = v as? NSTextView, text.window != nil, !text.isHiddenOrHasHiddenAncestor,
               text.string.count > 1000, text.frame.height > 1000 {
                found.append(text)
            }
            for sub in v.subviews { walk(sub) }
        }
        walk(view)
        return found
    }

    /// **VX-82 — THE INVERSE SWAP** (found at VX-75's ladder, R1-4; her
    /// confirmation in the VX-75 build: "that pause is noticable"). Leaving
    /// edit mode — the click-out margin's `focus(nil)`, a click into another
    /// note — unmounted the live editor at once while a FRESH read surface
    /// mounted empty and filled only when its first projection arrived, so
    /// the row showed a reserved-height blank beat ∝ the story. The
    /// contract, the forward pin's mirror: from the leave until the read
    /// surface holds the story at its real height, SOME surface is always
    /// showing it — and the handover COMPLETES (the read surface back, the
    /// lingering editor gone; a beat, never a resident double).
    @Test func leavingEditModeNeverShowsAnEmptyNote() async throws {
        try await withLandingBook(posts: 6, longAt: [1], chapters: true) { session, db, readingID, postIDs, _ in
            let storyID = postIDs[1]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)
            model.expand(storyID)
            await settle(window, hosting, watchdog: watchdog, until: {
                !storySurfaces(in: hosting).isEmpty
            }, maxTurns: 120)

            /// Into editing, handover complete: the editor holds the story at
            /// a real height and the read surface has been released.
            @MainActor func enterEditing() async {
                model.focus(storyID, caret: 120)
                await settle(window, hosting, watchdog: watchdog, until: {
                    let showing = storySurfaces(in: hosting)
                    return !showing.isEmpty && showing.allSatisfy { $0 is EditorTextView }
                }, maxTurns: 160)
                await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 6)
            }

            /// Sample every displayed turn after a leave: turns with no
            /// surface showing the story, and when the read tier is back.
            @MainActor func sampleLeave(_ what: String) async -> (empty: [Int], readBackAt: Int?) {
                var emptyTurns: [Int] = []
                var readBackAt: Int?
                for turn in 0..<80 {
                    watchdog.beat()
                    hosting.layoutSubtreeIfNeeded()
                    window.layoutIfNeeded()
                    window.displayIfNeeded()
                    let showing = storySurfaces(in: hosting)
                    if showing.isEmpty { emptyTurns.append(turn) }
                    if showing.contains(where: { !($0 is EditorTextView) }) {
                        readBackAt = readBackAt ?? turn
                        if turn > (readBackAt ?? 0) + 3 { break }
                    }
                    pump(0.02)
                    await Task.yield()
                    try? await Task.sleep(for: .milliseconds(20))
                    watchdog.beat()
                }
                print("VX-82 LEAVE (\(what)): emptyTurns=\(emptyTurns) "
                    + "readBackAt=\(String(describing: readBackAt))")
                return (emptyTurns, readBackAt)
            }

            // LEG 1 — the click-out road (`focus(nil)`; the row stays
            // expanded).
            await enterEditing()
            let editor = try #require(writingEditor(in: hosting))
            #expect(editor.string.count > 5000, "the live editor holds the story")
            model.focus(nil)
            let leg1 = await sampleLeave("focus(nil)")

            // The handover completes: the story's lingering editor leaves.
            await settle(window, hosting, watchdog: watchdog, until: {
                (writingEditor(in: hosting)?.string.count ?? 0) < 5000
            }, maxTurns: 120)
            #expect((writingEditor(in: hosting)?.string.count ?? 0) < 5000,
                    "the outgoing editor unmounts once the read surface shows — the linger is a beat, not a resident double")

            // LEG 2 — her clicking-around road: leave by focusing ANOTHER
            // note (short, so its own editor never passes the story filter).
            await enterEditing()
            model.focus(postIDs[2], caret: 0)
            let leg2 = await sampleLeave("focus(other)")

            #expect(leg1.readBackAt != nil, "the read surface came back after the click-out")
            #expect(leg2.readBackAt != nil, "the read surface came back after focusing another note")
            #expect(leg1.empty.isEmpty,
                    "no displayed turn after the click-out shows the story's row empty — empty at \(leg1.empty)")
            #expect(leg2.empty.isEmpty,
                    "no displayed turn after focusing elsewhere shows the story's row empty — empty at \(leg2.empty)")
        }
    }

    /// **VX-91 — THE STRESS PROBE, built as the CONFIRM** (her report:
    /// rapid clicking across the expanded Sherlock outline sometimes
    /// jitters, worst case "the title that you clicked on will appear alone
    /// in the middle of the page, with no other text on the screen"; not
    /// reliably reproducible, seen on both Macs, pre-dates VX-75's fix. Her
    /// rule: no fix without a clear diagnosis and a pin — so this probe IS
    /// the diagnosis attempt. RED confirms a mechanism class and the hunt
    /// narrows from its story; GREEN acquits the harness-reachable classes
    /// and VX-91 records the findings).
    ///
    /// The storm is her gesture at her pace: everything expanded, then a
    /// focus+reveal (the navigator's click) on a different story every
    /// ~100 ms, twelve times, never waiting for a landing to finish. The
    /// asserts are about the AFTERMATH — a brief blank on a long jump is
    /// virtualization's normal beat; what must never happen is the state
    /// STICKING: anchors gone, a story row collapsed, a viewport of
    /// placeholders with no prose, a landing still spinning.
    @Test func rapidClickingAcrossExpandedStoriesSettlesWithProseOnScreen() async throws {
        try await withLandingBook(posts: 9, longAt: [1, 4, 7], chapters: true) { session, db, readingID, postIDs, _ in
            let stories = [postIDs[1], postIDs[4], postIDs[7]]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog(budget: 8)
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 4)

            // Her setup: ALL text expanded, the first story's surface real.
            model.expandAll()
            await settle(window, hosting, watchdog: watchdog, until: {
                !storySurfaces(in: hosting).isEmpty
            }, maxTurns: 160)
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 10)
            let anchors = stories.map { BookOutlineRows.Row.noteAnchor($0) }
            let before = BookOutlineGeometry.anchorTops
            #expect(before.count >= 6, "the expanded column is realized around the fold: \(before.count)")

            // THE STORM: twelve focus+reveal clicks across the three
            // stories, one every ~3 displayed turns (~100 ms), plus a
            // click-out mid-storm (she doesn't only click IN). Diagnostics
            // recorded per turn; no asserts in here.
            var stormBlankTurns = 0
            var turnsSinceClick = 0
            var clicks = 0
            var cycle = 0
            for _ in 0..<44 {
                watchdog.beat()
                if turnsSinceClick >= 3, clicks < 12 {
                    turnsSinceClick = 0
                    clicks += 1
                    if clicks == 7 {
                        model.focus(nil)  // the mid-storm click-out
                    } else {
                        let story = stories[cycle % stories.count]
                        cycle += 1
                        model.focus(story, caret: 120)
                        model.requestReveal(story)
                    }
                } else {
                    turnsSinceClick += 1
                }
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                if storySurfaces(in: hosting).isEmpty { stormBlankTurns += 1 }
                pump(0.02)
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(15))
                watchdog.beat()
            }

            // THE AFTERMATH: the storm is over; the state must settle.
            let target = stories[(cycle - 1) % stories.count]
            let targetAnchor = BookOutlineRows.Row.noteAnchor(target)
            await settle(window, hosting, watchdog: watchdog, until: {
                model.pendingReveal == nil && !storySurfaces(in: hosting).isEmpty
            }, maxTurns: 100)
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 20)

            let now = BookOutlineGeometry.anchorTops
            let vanished = before.keys.filter { now[$0] == nil }.sorted()
            let storyHeights = anchors.map { Int(BookOutlineGeometry.rowHeights[$0] ?? 0) }
            print("VX-91 PROBE: clicks=\(clicks) stormBlankTurns=\(stormBlankTurns) "
                + "vanished=\(vanished) storyHeights=\(storyHeights) "
                + "targetTop=\(String(describing: now[targetAnchor].map(Int.init))) "
                + "trace=\(BookOutlineGeometry.trace.suffix(18))")

            #expect(vanished.isEmpty,
                    "every anchor realized before the storm still reports after it: \(vanished)")
            #expect(model.pendingReveal == nil, "no landing is left spinning after the storm")
            #expect(!storySurfaces(in: hosting).isEmpty,
                    "prose is on screen after the storm — never a page of placeholders under the clicked title")
            for (anchor, height) in zip(anchors, storyHeights) {
                #expect(height > 1500,
                        "no expanded story's row collapsed under the storm: \(anchor) at \(height) pt")
            }
        }
    }

    /// **VX-91 — THE PRE-MOUNT CONSULT's truth table** (the fix's one pure
    /// brain: `BookViewModel.outlineRowPreMounts`). The width-matched-memory
    /// guard is load-bearing — an unreserved early mount would collapse a
    /// tall placeholder mid-scroll — so it is pinned beside the two arms.
    @Test func thePreMountConsultAsksForTheWayfarerAndAWidthMatchedMemory() async throws {
        // VX-1093 — the standing pattern (`FocusHandoffTests`,
        // `BookOutlineTravelTests`): `SurfaceSizeMemory.remember` drops every
        // report while `EditorTypography.fingerprint` is nil, i.e. until the
        // process-global `EditorTypography.isAdopted` is set — by
        // `ThemeStore.start`'s one door, or by whatever suite happened to run
        // earlier in the host. This test stands on two remembered sizes, so it
        // adopts a typography itself instead of inheriting one (it passed only
        // by running late): saved, adopted, restored as found.
        let typography = EditorTypography.current
        let adopted = EditorTypography.isAdopted
        defer {
            EditorTypography.current = typography
            EditorTypography.isAdopted = adopted
        }
        EditorTypography.adopt(EditorTypography.resolve(voice: .terminal, inlineComments: false))
        try await withLandingBook(posts: 6, longAt: [1], chapters: false) { session, db, readingID, postIDs, _ in
            let storyID = postIDs[1]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            // 431, not the harness's real ~696 column: `SurfaceSizeMemory`
            // PERSISTS (real UserDefaults — the test host is the dev app),
            // the fixture's `.incrementing` ids repeat across tests, and the
            // suite's mounted tests persist records for these very ids at
            // ~696 — a width-matched leak made the "no memory" arm honestly
            // TRUE on this suite's first full run. At 431 no leaked record
            // can match, and the arms test the consult, not the leak.
            model.reportOutlineContentWidth(431)
            #expect(!model.outlineRowPreMounts(storyID), "neither focused nor revealed ⇒ never")
            model.focus(storyID)
            #expect(!model.outlineRowPreMounts(storyID),
                    "focused but no WIDTH-MATCHED memory ⇒ the shipped road")
            model.rememberSurfaceSize(storyID, CGSize(width: 500, height: 16000))
            #expect(!model.outlineRowPreMounts(storyID),
                    "a memory from ANOTHER width reserves nothing, so it must not pre-mount")
            model.rememberSurfaceSize(storyID, CGSize(width: 431, height: 16000))
            #expect(model.outlineRowPreMounts(storyID), "focused + width-matched memory ⇒ pre-mounts")
            model.focus(nil)
            #expect(!model.outlineRowPreMounts(storyID), "focus released ⇒ back to the viewport's rule")
            model.requestReveal(storyID)
            #expect(model.outlineRowPreMounts(storyID), "the pending reveal's target pre-mounts too")
        }
    }

    /// **VX-91 — the integration pin, red-on-old with NO timing race.** Her
    /// navigator click on a far EXPANDED story used to land on a viewport of
    /// `Color.clear` placeholders — the clicked title alone, no text (the
    /// walk's film, `vx92-walk/leave.mov` f0235 / `storm.mov` s0060) —
    /// because the row's surfaces mounted only after ARRIVAL flipped
    /// `nearViewport`, and only then began story-sized fills. The structural
    /// claim, isolated from scroll timing by using a bare `focus` (which
    /// requests no scroll at all): a far expanded story with a
    /// width-matched memory mounts its surfaces WHEN SHE SETS OUT — the
    /// old gate never mounts them at all on this road.
    @Test func focusingAFarExpandedStoryMountsItsSurfacesWithoutWaitingForTheViewport() async throws {
        // 80 cards with the story at 70: the row must start BEYOND the near
        // BAND, not merely below the fold — `NearBand` makes a row near
        // whenever its top is within margin+margin (~5,000 pt), and this
        // pin's first cut staged the story at ~3,300 pt, where the ordinary
        // near road mounted it on BOTH trees and the pin was hollow (the
        // slot-2 revert run caught it green; the premise had only asked for
        // below-the-fold).
        //
        // VX-1093 — the same dependence as the consult's table above: the
        // story's width-matched memory below is written through
        // `SurfaceSizeMemory.remember`, which drops it while no typography is
        // adopted, and this mount starts no `ThemeStore`. The standing pattern:
        // saved, adopted, restored as found.
        let typography = EditorTypography.current
        let adopted = EditorTypography.isAdopted
        defer {
            EditorTypography.current = typography
            EditorTypography.isAdopted = adopted
        }
        EditorTypography.adopt(EditorTypography.resolve(voice: .terminal, inlineComments: false))
        try await withLandingBook(posts: 80, longAt: [70], chapters: false) { session, db, readingID, postIDs, _ in
            let storyID = postIDs[70]
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            model.expand(storyID)
            await settle(window, hosting, watchdog: watchdog, until: {
                model.outlineContentWidth > 0
                    && anchorTop(BookOutlineRows.Row.noteAnchor(storyID)) != nil
            }, maxTurns: 120)
            // Her steady state: a persisted record from an earlier
            // realization, at THIS width (the StableSurface write road).
            model.rememberSurfaceSize(
                storyID, CGSize(width: model.outlineContentWidth, height: 16000))
            // The premise: the story starts BEYOND the near band (top ≥
            // margin + margin — `NearBand.decide` can then never flip it
            // near without a scroll), and after quiet turns for any flip
            // that would dispute that, nothing of it is mounted.
            let top = try #require(anchorTop(BookOutlineRows.Row.noteAnchor(storyID)))
            #expect(top > 5200, "the story starts beyond the near band: \(Int(top))")
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 10)
            func storyMounted() -> Bool {
                var found = false
                func walk(_ v: NSView) {
                    if let text = v as? NSTextView, text.string.count > 5000 { found = true }
                    for sub in v.subviews where !found { walk(sub) }
                }
                walk(hosting)
                return found
            }
            #expect(!storyMounted(), "nothing holds the story before she sets out")

            // The bare focus — pure state, NO scroll request on this road
            // (the VX-75 record), so arrival can never mount it for us.
            model.focus(storyID)
            await settle(window, hosting, watchdog: watchdog, until: { storyMounted() }, maxTurns: 60)
            #expect(storyMounted(),
                    "the focused far story's surfaces mount and fill without waiting for the viewport — on the old gate nothing ever mounts on this road and the title lands alone")
        }
    }
}

// MARK: - VX-562 — the navigator follows what the page shows; the nav info pins

extension BookOutlineLandingTests {
    /// The Outline's scroll view: the tallest document on screen (the
    /// navigator's list is the other, short one) — `LibraryInfiniteScrollTests`'
    /// own reading of "the scroll that carries the page".
    private func outlineScroll(in view: NSView) -> NSScrollView? {
        var found: [NSScrollView] = []
        func walk(_ v: NSView) {
            if let scroll = v as? NSScrollView { found.append(scroll) }
            for sub in v.subviews { walk(sub) }
        }
        walk(view)
        return found.max {
            ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0)
        }
    }

    private func landingEnded(_ anchor: String) -> Bool {
        BookOutlineGeometry.trace.contains { $0.hasPrefix("\(anchor) DONE:") }
    }

    /// **THE RULE over the page's own facts** (VX-562 r1; r3 — R-562-D): the
    /// geometry oracle's tops and where the page stands in its scroll
    /// (`BookOutlineGeometry.outlineScrolls`, exactly what the follower read
    /// — the top edge, and the last note at the bottom), so a comparison is
    /// never a second reading of the scroll view against the follower's
    /// first.
    private func ruled(_ rows: [BookOutlineRows.Row], _ readingID: String) -> BookOutlineViewed.Pair {
        let scroll = BookOutlineGeometry.outlineScrolls[readingID] ?? BookOutlineViewed.Scroll()
        return BookOutlineViewed.rule(rows: rows, page: BookOutlineViewed.Page(tops: BookOutlineGeometry.anchorTops, scroll: scroll))
    }

    /// Move the Outline's page by `points` (negative = up) the programmatic
    /// way — the clip view (the `LibraryInfiniteScrollTests` road; a
    /// synthesized wheel does not move a SwiftUI scroll in this host, U8,
    /// and a clip scroll carries no scroll PHASE) — and let it report.
    /// Returns how far the page really moved.
    private func scrollPage(
        _ window: NSWindow, _ hosting: NSView, watchdog: MainThreadWatchdog,
        by points: CGFloat, turns: Int = 8
    ) async throws -> CGFloat {
        let scroll = try #require(outlineScroll(in: hosting), "the Outline's scroll view")
        let clip = scroll.contentView
        let before = clip.bounds.origin.y
        clip.scroll(to: NSPoint(x: 0, y: before + points))
        scroll.reflectScrolledClipView(clip)
        await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: turns)
        return clip.bounds.origin.y - before
    }

    /// **Her ruling, end to end:** *"it just follows what your view is"* —
    /// the caret is ignored. A long story is LIVE (the caret is in it); a
    /// reveal that does not move the caret takes the page to a far note.
    /// **R-562-A (FOLLOW): the follower adopts the landing's TARGET at the
    /// click** — the pair, the navigator's mark and the pinned line say the
    /// target while the page is still travelling (the Outline's one-second
    /// hold keeps the landing's end many turns away), exactly when the old
    /// focus mark moved. At the landing's end the navigator still marks THAT
    /// note and washes its chapter, the caret's note wears no mark, the
    /// book's focus is exactly what it was (the follower never writes it),
    /// and the pinned line says where the page is. The pinned line itself
    /// stands still while the page travels thousands of points — it is a
    /// sibling of the scroll, never in it — and the follower lets go when the
    /// Outline leaves.
    ///
    /// New capability — born with the code (no red-on-old by nature); on the
    /// pre-change tree the navigator marked the FOCUSED story and no pinned
    /// line existed. The at-the-click half is red on batch 1's freeze-only
    /// follower (which held the page she left until the landing's end).
    @Test func theNavigatorFollowsWhatThePageShowsNeverTheCaret() async throws {
        try await withLandingBook(posts: 24, longAt: [4], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] != nil
                    && BookOutlineGeometry.outlinePinFrames[readingID] != nil
            })
            // VX-724 (R-724-1, DELIBERATE SHAPE CHANGE): the pinned line is
            // the Outline's BOTTOM BAR — the position words leading, the
            // counts trailing, separated — recorded as its two halves by name.
            let counts = "book \u{B7} 8 chapters \u{B7} 24 notes"

            // At rest at the book's top the title block holds the page:
            // nothing viewed, nothing marked, the bar says the counts alone.
            #expect(model.viewedOutlinePair == .nothingViewed, "the title block holds the page at rest")
            #expect(BookOutlineGeometry.outlinePinLines[readingID]
                        == BookOutlineViewed.Bar(position: "", counts: counts),
                    "the counts alone, in the trailing half: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")
            let pinAtRest = try #require(BookOutlineGeometry.outlinePinFrames[readingID])
            // (WHERE the bar stands — below the page, the pane's foot — is
            // pinned beside the A6 ruling R-724-1 amends:
            // `OutlineWritingSurfaceTests.outlinesOnlyBottomChromeIsThePositionBar`.
            // Here, what it says and that the page never moves it.)

            // The caret: the long story, live.
            let story = postIDs[4]
            model.focus(story)
            await settle(window, hosting, watchdog: watchdog, until: {
                (writingEditor(in: hosting)?.frame.height ?? 0) > 3000
            }, maxTurns: 120)

            // The page travels to note 10 — a reveal, which moves no caret.
            let target = postIDs[10]
            let anchor = BookOutlineRows.Row.noteAnchor(target)
            let adopted = BookOutlineViewed.Pair(sectionID: sectionIDs[3], postID: target)
            let targetLine = BookOutlineViewed.Bar(position: "note 11 of 24 \u{B7} chapter 3", counts: counts)
            model.requestReveal(target)

            // R-562-A: from the CLICK on, the target — before the landing ends.
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.trace.contains("\(anchor) LAND")
            }, maxTurns: 20)
            try #require(BookOutlineGeometry.trace.contains("\(anchor) LAND"), "the landing started")
            #expect(model.viewedOutlinePair == adopted,
                    "the follower adopted the target at the click: \(model.viewedOutlinePair)")
            await settle(window, hosting, watchdog: watchdog, until: {
                (BookOutlineGeometry.navigatorNoteMarks[target] == true
                    && BookOutlineGeometry.outlinePinLines[readingID] == targetLine)
                    || landingEnded(anchor)
            }, maxTurns: 20)
            #expect(!landingEnded(anchor),
                    "the mark and the pin moved while the page was still travelling — at the click")
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == true,
                    "the navigator marks the target at the click")
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == targetLine,
                    "and the pinned line names it: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")

            await settle(window, hosting, watchdog: watchdog, until: {
                landingEnded(anchor)
            }, maxTurns: 200)
            await settle(window, hosting, watchdog: watchdog, until: {
                model.viewedOutlinePair.postID == target
            }, maxTurns: 10)
            print("VX-562 FOLLOW:", BookOutlineGeometry.trace.suffix(6), scrollFacts(hosting),
                  "pair=\(model.viewedOutlinePair)")
            let top = try #require(anchorTop(anchor), "the target note realized")
            #expect(abs(top) <= 4, "the page is at note 10, not \(top) pt away")

            #expect(model.viewedOutlinePair == adopted,
                    "the page shows chapter 3's note 10: \(model.viewedOutlinePair)")
            #expect(model.focusedPostID == story, "the follower never wrote the book's focus")
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == true,
                    "the navigator marks the note the page shows")
            #expect(BookOutlineGeometry.navigatorNoteMarks[story] == false,
                    "and NOT the note the caret is in — her ruling")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[3]] == true,
                    "its chapter wears the quieter wash")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[1]] == false,
                    "the caret's chapter does not")
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == targetLine,
                    "the pinned line says where the page is: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")

            // The pinned line never moved with the page.
            let pinAfter = try #require(BookOutlineGeometry.outlinePinFrames[readingID])
            #expect(abs(pinAfter.minY - pinAtRest.minY) <= 0.5
                        && abs(pinAfter.height - pinAtRest.height) <= 0.5,
                    "the pinned line stands still while the page scrolls: \(pinAtRest) → \(pinAfter)")

            // Leaving the Outline lets go: no page, nothing viewed in the
            // Outline's slot. **DELIBERATE FLIP (VX-645, A-648-8):** the
            // spread now has a viewed pair of its own — its LEFT page (the
            // spread seeds from the focus: the caret's story, chapter 1) — so
            // the wash moves to THAT chapter rather than leaving the
            // navigator; the Outline's chapter 3 wears none. The spread's NOTE
            // markers stay the shipped rule's (both pages and the focus).
            structure.mode = .spread
            await settle(window, hosting, watchdog: watchdog, until: {
                model.viewedOutlinePair == .nothingViewed
                    && BookOutlineGeometry.navigatorChapterMarks[sectionIDs[3]] == false
                    && BookOutlineGeometry.navigatorChapterMarks[sectionIDs[1]] == true
            }, maxTurns: 40)
            #expect(model.viewedOutlinePair == .nothingViewed, "the Outline left, and what it showed with it")
            #expect(model.leftPage?.postID == story, "the premise: the spread seeded from the focus")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[1]] == true,
                    "VX-645: in the spread the wash is the LEFT page's chapter")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[3]] == false,
                    "…never the chapter the Outline was showing")
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == BookNavigatorMark.note(
                        mode: .spread, postID: target, focusedPostID: model.focusedPostID,
                        viewedPostID: nil, spreadPostIDs: model.spreadEntries.map(\.postID)),
                    "the spread's note markers are the shipped rule's")
        }
    }

    /// **THE FREEZE, on the adopted target** (the record's §DESIGN piece 1 as
    /// R-562-A rules it): from the click, the follower IS the landing's
    /// target, and it holds that target through the whole travel — never an
    /// intermediate row the page passes, never the page she left — so the
    /// highlight never flickers; the pinned line names the target through
    /// the travel too (one slot, both faces). Sampled EVERY turn from the
    /// request to the landing's `DONE`, which the Outline's one-second
    /// minimum hold keeps many turns away; before the landing has started
    /// (its `LAND` line), the page she left stands.
    ///
    /// New capability. Its teeth: without the freeze the pair walks through
    /// the rows the jump passes; without the adoption (batch 1's freeze
    /// alone) it holds the page she LEFT until `DONE` — both strays.
    @Test func aLandingHoldsItsTargetFromTheClickUntilItEnds() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })

            // The first travel, to note 3, settled.
            let first = postIDs[3]
            let firstAnchor = BookOutlineRows.Row.noteAnchor(first)
            model.requestReveal(first)
            await settle(window, hosting, watchdog: watchdog, until: {
                landingEnded(firstAnchor)
            }, maxTurns: 200)
            await settle(window, hosting, watchdog: watchdog, until: {
                model.viewedOutlinePair.postID == first
            }, maxTurns: 10)
            let held = BookOutlineViewed.Pair(sectionID: sectionIDs[1], postID: first)
            #expect(model.viewedOutlinePair == held, "the page shows note 3: \(model.viewedOutlinePair)")

            // The second travel, to note 13, sampled every turn until it ends.
            let second = postIDs[13]
            let secondAnchor = BookOutlineRows.Row.noteAnchor(second)
            let target = BookOutlineViewed.Pair(sectionID: sectionIDs[4], postID: second)
            let targetLine = BookOutlineViewed.Bar(
                position: "note 14 of 30 \u{B7} chapter 4", counts: "book \u{B7} 10 chapters \u{B7} 30 notes")
            model.requestReveal(second)
            var beforeStart = 0
            var travelling = 0
            var strays: [String] = []
            var pinSaidTarget = false
            var ended = false
            for _ in 0..<240 {
                await settle(window, hosting, watchdog: watchdog, until: { true }, maxTurns: 1)
                if landingEnded(secondAnchor) {
                    ended = true
                    break
                }
                let pair = model.viewedOutlinePair
                if BookOutlineGeometry.trace.contains("\(secondAnchor) LAND") {
                    travelling += 1
                    if pair != target { strays.append("travelling, turn \(travelling): \(pair)") }
                    if BookOutlineGeometry.outlinePinLines[readingID] == targetLine { pinSaidTarget = true }
                } else {
                    beforeStart += 1
                    if pair != held { strays.append("before the landing, turn \(beforeStart): \(pair)") }
                }
            }
            print("VX-562 FREEZE: \(beforeStart) turns before LAND, \(travelling) travelling; strays: \(strays)",
                  BookOutlineGeometry.trace.suffix(4))
            #expect(ended, "the second landing ended")
            #expect(travelling > 1, "the landing travelled for sampled turns (its one-second hold)")
            #expect(strays.isEmpty,
                    "from the click to the landing's end the follower held the TARGET — no intermediate row, never the page she left: \(strays)")
            #expect(pinSaidTarget, "the pinned line named the target while the page travelled — one slot, both faces")

            // At the landing's end the target stands (it is on the page).
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == targetLine
            }, maxTurns: 10)
            #expect(model.viewedOutlinePair == target,
                    "at the landing's end: chapter 4's note 13 — \(model.viewedOutlinePair)")
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == targetLine,
                    "\(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")
        }
    }

    /// **Her scroll moves the follower — and after a landing it returns the
    /// follower to the rule** (her everyday road, and R-562-A's SCROLL). The
    /// page is moved the way the Library's infinite-scroll pin moves its list
    /// (a programmatic clip scroll — never a synthesized wheel, which does
    /// not move a SwiftUI scroll in this host: TEXTKIT2 §3, 18l-c U8), and
    /// the follower is checked against THE RULE over the geometry oracle's
    /// own tops, three times:
    /// 1. with no landing at all, the follower IS the rule;
    /// 2. a landing then makes its target the follower's, and once it has
    ///    ended the target STANDS (on the page, no scroll);
    /// 3. a scroll after it carries the target off the page, and the rule
    ///    resumes — a later note, the navigator's mark moved off the target.
    ///
    /// What this host can and cannot drive: the ruling's release on her
    /// scroll rides the user scroll PHASE (`.interacting` →
    /// `outlineUserScrolled`), which only a real hand on the page produces —
    /// the clip scroll here produces none, so step 3 proves the release's
    /// geometric halves ("a derivation that finds the adopted row off-screen
    /// resumes the rule by itself", and since R-562-C the page's offset
    /// moving). The phase half is the walk's (walk 2, leg 6: both a
    /// phase-less wheel and a phased scroll released). "The rule" is read
    /// over the page's own facts — the oracle's tops and where the page
    /// stands in its scroll (`ruled`, R-562-D).
    @Test func herScrollAfterALandingReturnsTheFollowerToTheRule() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            #expect(model.viewedOutlinePair == .nothingViewed, "at rest, the title block holds the page")
            let rows = BookOutlineRows.rows(grouped: structure.grouped(entries: model.entries))

            @MainActor func scrollDown(by points: CGFloat) async throws -> CGFloat {
                let scroll = try #require(outlineScroll(in: hosting), "the Outline's scroll view")
                let clip = scroll.contentView
                let before = clip.bounds.origin.y
                clip.scroll(to: NSPoint(x: 0, y: before + points))
                scroll.reflectScrolledClipView(clip)
                await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)
                return clip.bounds.origin.y - before
            }

            // 1 — no landing at all: the follower is the rule.
            let moved = try await scrollDown(by: 1_200)
            try #require(moved > 1_000, "the harness premise: the page moved (\(moved) pt)")
            let once = model.viewedOutlinePair
            let ruledOnce = ruled(rows, readingID)
            print("VX-562 SCROLL 1: moved \(moved) pair=\(once) rule=\(ruledOnce)", scrollFacts(hosting),
                  String(describing: BookOutlineGeometry.outlineScrolls[readingID]))
            #expect(once.postID != nil || once.sectionID != nil, "a page scrolled into the book shows something")
            #expect(once == ruledOnce, "the follower is the rule over the page's own facts")
            if let shown = once.postID {
                #expect(BookOutlineGeometry.navigatorNoteMarks[shown] == true,
                        "and the navigator marks it")
            }

            // 2 — a landing: its target is the follower's, and it STANDS once
            // the landing has ended (on the page, no scroll).
            let target = postIDs[13]
            let anchor = BookOutlineRows.Row.noteAnchor(target)
            let adopted = BookOutlineViewed.Pair(sectionID: sectionIDs[4], postID: target)
            model.requestReveal(target)
            await settle(window, hosting, watchdog: watchdog, until: {
                landingEnded(anchor)
            }, maxTurns: 200)
            try #require(landingEnded(anchor), "the landing ended")
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)
            print("VX-562 SCROLL 2 (landed): pair=\(model.viewedOutlinePair)",
                  BookOutlineGeometry.trace.suffix(2), scrollFacts(hosting))
            #expect(model.viewedOutlinePair == adopted,
                    "after the landing the target stands: \(model.viewedOutlinePair)")

            // 3 — a scroll after it: the target leaves the page, the rule resumes.
            let movedAgain = try await scrollDown(by: 900)
            try #require(movedAgain > 700, "the page moved again (\(movedAgain) pt)")
            let gone = try #require(anchorTop(anchor), "the target still reports")
            try #require(gone < -300, "the premise: the target scrolled wholly off the page's top (\(gone))")
            let after = model.viewedOutlinePair
            let ruledAfter = ruled(rows, readingID)
            print("VX-562 SCROLL 3: moved \(movedAgain) pair=\(after) rule=\(ruledAfter)")
            #expect(after != adopted, "the target left the page: no longer the follower's")
            #expect(after == ruledAfter, "the follower is the rule again")
            let targetPlace = BookOutlineViewed.noteOrdinal(of: target, in: rows) ?? 0
            let afterPlace = after.postID.flatMap { BookOutlineViewed.noteOrdinal(of: $0, in: rows) } ?? 0
            #expect(afterPlace > targetPlace,
                    "further down the page, a later note: \(targetPlace) → \(afterPlace)")
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorNoteMarks[target] == false
            }, maxTurns: 10)
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == false,
                    "the navigator's mark left the target")
            if let shown = after.postID {
                #expect(BookOutlineGeometry.navigatorNoteMarks[shown] == true,
                        "and marks the note the page shows")
            }
        }
    }

    /// **R-562-A's F-1 — a landing on a target in the book's LAST
    /// screenful ends on its TARGET, never the top row.** Such a row cannot
    /// reach the top (the column's foot — the window line, "+ new note in
    /// this book", the padding — follows it), so its landing corrects into a
    /// page that cannot move until the four-second watchdog gives up, and the
    /// rule over the settled page would name the row that IS at the top. The
    /// ruling: the clicked target is what she is viewing — adopted at the
    /// click, held through the whole (pre-existing, invisible) correction
    /// spin, and standing after it while it is on the page and she has not
    /// scrolled.
    ///
    /// Red on batch 1's follower (freeze, then the rule at the end): it held
    /// the page she left for the four seconds and then marked the top row.
    /// Its premises are `#require`s that SAY so if the geometry does not
    /// make the F-1 shape (the target at the top would be the ordinary case).
    ///
    /// **VX-562 r1:** the target is the note two above the LAST — since
    /// r1 the rule itself names the book's last note at the bottom of the
    /// page (r3: R-562-D's clamp,
    /// `herScrollToTheVeryEndClampsToTheLastNoteAndNinePointsUp…`), so the
    /// last note would no longer tell the adoption from the rule. The rule
    /// over the settled page is read over the page's own facts (`ruled`).
    @Test func aLandingOnTheLastScreenfulEndsOnItsTargetNeverTheTopRow() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            let rows = BookOutlineRows.rows(grouped: structure.grouped(entries: model.entries))

            // Two above the book's last note — a card in the last screenful.
            let last = postIDs[27]
            let anchor = BookOutlineRows.Row.noteAnchor(last)
            let target = BookOutlineViewed.Pair(sectionID: sectionIDs[9], postID: last)
            let targetLine = BookOutlineViewed.Bar(
                position: "note 28 of 30 \u{B7} chapter 9", counts: "book \u{B7} 10 chapters \u{B7} 30 notes")
            model.requestReveal(last)
            var travelling = 0
            var strays: [String] = []
            var ended = false
            for _ in 0..<320 {
                await settle(window, hosting, watchdog: watchdog, until: { true }, maxTurns: 1)
                if landingEnded(anchor) {
                    ended = true
                    break
                }
                if BookOutlineGeometry.trace.contains("\(anchor) LAND") {
                    travelling += 1
                    if model.viewedOutlinePair != target {
                        strays.append("travelling, turn \(travelling): \(model.viewedOutlinePair)")
                    }
                }
            }
            let done = BookOutlineGeometry.trace.last { $0.hasPrefix("\(anchor) DONE:") } ?? "no DONE"
            print("VX-562 F-1: \(travelling) travelling turns; \(done)", scrollFacts(hosting),
                  "pair=\(model.viewedOutlinePair)")
            #expect(ended, "the landing ended (the watchdog's give-up, in the F-1 shape)")
            #expect(strays.isEmpty, "the target from the click to the landing's end: \(strays)")

            // The premises that make this F-1: the target never reached the
            // top, and the rule over the settled page names another row (at
            // the page's bottom, R-562-D's clamp names the book's last note).
            let top = try #require(anchorTop(anchor), "the target reports")
            try #require(top > BookOutlineViewed.probe,
                         "the premise: the last screenful — the target stops \(top) pt down the page")
            let ruledPair = ruled(rows, readingID)
            try #require(ruledPair != target, "the premise: the rule names another row (\(ruledPair))")

            // The ruling: the target, never the top row — in the slot, the
            // navigator and the pinned line.
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == targetLine
            }, maxTurns: 10)
            #expect(model.viewedOutlinePair == target,
                    "the landing ended on its target, not on the rule's row \(ruledPair): \(model.viewedOutlinePair)")
            #expect(BookOutlineGeometry.navigatorNoteMarks[last] == true, "the navigator marks the target")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[9]] == true,
                    "and washes its chapter")
            if let ruledNote = ruledPair.postID {
                #expect(BookOutlineGeometry.navigatorNoteMarks[ruledNote] == false,
                        "the rule's row is not marked")
            }
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == targetLine,
                    "the pinned line names the target: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")

            // And it STANDS: on the page, no scroll, turns later.
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 12)
            #expect(model.viewedOutlinePair == target,
                    "the target stands while it is on the page and she has not scrolled")
        }
    }

    // MARK: - VX-562 ladder round 1 — the end of the book, the offset release, the click door

    /// **R-562-D (the r3 fix, superseding R-562-B's slide; ladder round 1's
    /// finding 1 — MAJOR, confirmed live on Sherlock at walk 2: notes 11–13
    /// on the page, the pin stuck at 10): her own scroll to the very end of
    /// the book ends on its LAST note — by the CLAMP**: within the end band
    /// (8 pt, R-562-C's release threshold reused) of the page's maximum
    /// offset the viewed pair is the last note and its chapter; nine points
    /// up, one point out of the band, the plain top-edge rule answers again
    /// — the row that owns the page's top, never a note ahead of it; back
    /// down into the band, the last note again; and on the way down the
    /// viewed note never goes backwards.
    ///
    /// SUPERSEDED (the ruling's own paragraph, `vx-562-ladder-round2.md`
    /// §R-562-D, is the recorded why): r1's version of this pin,
    /// `herScrollToTheVeryEndOfTheBookViewsEveryLastNoteAndEndsOnTheLast`,
    /// also asserted that every note of the last screenful was viewed on the
    /// way down — the slide's promise. Walk 3 read the slide's lead as the
    /// wrong note at reading speed (`w3/L2/n1.mov`), and R-562-D removed it:
    /// the last screenful's middle notes are reached by a click (R-562-A's
    /// adoption holds them), not by pure scrolling — the ruling's accepted,
    /// stated cost.
    ///
    /// RED ON OLD, two ways (the record's recipe H): with the slide restored
    /// (H — the pre-R-562-D tree's behaviour, `052d39c11`) nine points up
    /// names a note near the page's foot, not the top row — the ruling's
    /// differentiator; with the clamp off (H′ — the batch's edge rule
    /// everywhere, finding 1's MAJOR) the bottom names the top row. Its
    /// premises are `#require`s: the page really is at its end, the last
    /// note really stops below the edge, the edge rule really names another
    /// row, and the nine-point move really left the band by the page's own
    /// facts.
    @Test func herScrollToTheVeryEndClampsToTheLastNoteAndNinePointsUpTheTopEdgeAnswers() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            #expect(model.viewedOutlinePair == .nothingViewed, "at rest, the title block holds the page")
            let rows = BookOutlineRows.rows(grouped: structure.grouped(entries: model.entries))
            let scroll = try #require(outlineScroll(in: hosting), "the Outline's scroll view")
            let clip = scroll.contentView
            let page = clip.bounds.height
            let end = (scroll.documentView?.frame.height ?? 0) - page
            try #require(end > page * 2, "the premise: a book several pages long (end \(end), page \(page))")

            // Down to a little more than a page from the end in one move —
            // the top-edge rule's country — then the last page in 30-pt
            // steps, sampling the viewed note's place at every step.
            _ = try await scrollPage(window, hosting, watchdog: watchdog, by: end - page - 40)
            // The end, re-read at every step (a row settling its height moves it).
            let endNow = { (scroll.documentView?.frame.height ?? 0) - clip.bounds.height }
            var seen: [Int] = []
            while clip.bounds.origin.y < endNow() - 0.5 {
                let before = clip.bounds.origin.y
                _ = try await scrollPage(
                    window, hosting, watchdog: watchdog, by: min(30, endNow() - before), turns: 6)
                if clip.bounds.origin.y <= before { break }   // the page will not move: stop
                seen.append(model.viewedOutlinePair.postID
                    .flatMap { BookOutlineViewed.noteOrdinal(of: $0, in: rows) } ?? 0)
            }
            let last = postIDs[29]
            let expected = BookOutlineViewed.Pair(sectionID: sectionIDs[9], postID: last)
            let expectedLine = BookOutlineViewed.Bar(
                position: "note 30 of 30 \u{B7} chapter 9", counts: "book \u{B7} 10 chapters \u{B7} 30 notes")
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == expectedLine
            }, maxTurns: 10)
            let place = BookOutlineGeometry.outlineScrolls[readingID]
            print("VX-562 END: seen \(seen)", scrollFacts(hosting), "page=\(String(describing: place))",
                  "pair=\(model.viewedOutlinePair)")

            // The premises: the page is at its end by its own facts, the last
            // note stops below the edge (finding 1's shape), and the edge
            // rule names another row.
            let atEnd = try #require(place, "the page's scroll reported")
            try #require(atEnd.travel - atEnd.offset <= 1, "the premise: the page is at its end (\(atEnd))")
            let lastTop = try #require(anchorTop(BookOutlineRows.Row.noteAnchor(last)), "the last note reports")
            try #require(lastTop > BookOutlineViewed.probe,
                         "the premise: the last note cannot reach the page's top (\(lastTop))")
            let edgeRule = BookOutlineViewed.pair(rows: rows, tops: BookOutlineGeometry.anchorTops)
            try #require(edgeRule != expected, "the premise: the edge rule names another row (\(edgeRule))")

            // The clamp: the LAST note, in the slot, the navigator and the pin.
            #expect(model.viewedOutlinePair == expected,
                    "at the very end of the book: its LAST note — \(model.viewedOutlinePair), not \(edgeRule)")
            #expect(BookOutlineGeometry.navigatorNoteMarks[last] == true, "the navigator marks the last note")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[9]] == true, "and its chapter")
            if let topNote = edgeRule.postID, topNote != last {
                #expect(BookOutlineGeometry.navigatorNoteMarks[topNote] == false,
                        "the row at the top is not marked")
            }
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == expectedLine,
                    "the pin: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")

            // On the way down: never backwards.
            #expect(!seen.isEmpty, "the last page was stepped")
            #expect(zip(seen, seen.dropFirst()).allSatisfy { $0 <= $1 }, "never backwards: \(seen)")

            // NINE POINTS UP — one point out of the end band: the top edge
            // answers again, the row that owns the page's top (on the slide
            // tree, a note near the page's foot — the ruling's differentiator).
            let band = BookOutlineFollower.offsetRelease
            let up = try await scrollPage(window, hosting, watchdog: watchdog, by: -(band + 1))
            try #require(abs(up + band + 1) < 0.5, "the premise: the page moved up \(band + 1) pt (\(up))")
            let above = try #require(BookOutlineGeometry.outlineScrolls[readingID], "the page's scroll reported")
            try #require(above.travel - above.offset > band,
                         "the premise: out of the end band by the page's own facts (\(above))")
            let edgeAbove = BookOutlineViewed.pair(rows: rows, tops: BookOutlineGeometry.anchorTops)
            try #require(edgeAbove != expected,
                         "the premise: the top edge names another row (\(edgeAbove))")
            // The pin's words for that row, through the view's own brain and
            // inputs (`OutlineBottomBar`).
            let aboveLine = BookOutlineViewed.bar(
                gathering: structure.reading?.kind == .gathering,
                chapters: structure.sections.count, archived: 0,
                total: BookOutlineViewed.NoteTotal(count: model.entries.count, isAtLeast: model.truncated),
                pair: edgeAbove, rows: rows,
                chaptered: structure.chaptersActive, filtered: model.viewFilter != nil)
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == aboveLine
            }, maxTurns: 10)
            print("VX-562 END-9: moved \(up) page=\(above) edge=\(edgeAbove) pair=\(model.viewedOutlinePair)",
                  scrollFacts(hosting))
            #expect(model.viewedOutlinePair == edgeAbove,
                    "nine points up: the row that owns the page's top, \(edgeAbove) — got \(model.viewedOutlinePair)")
            #expect(model.viewedOutlinePair == ruled(rows, readingID), "the follower is THE RULE where the page stands")
            #expect(BookOutlineGeometry.navigatorNoteMarks[last] == false, "the last note's mark let go")
            if let shown = edgeAbove.postID {
                #expect(BookOutlineGeometry.navigatorNoteMarks[shown] == true, "and the top row's is on")
            }
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == aboveLine,
                    "the pin: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID])) — expected \(aboveLine)")

            // Back down into the band: the last note again.
            _ = try await scrollPage(window, hosting, watchdog: watchdog, by: band + 1)
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == expectedLine
            }, maxTurns: 10)
            let back = BookOutlineGeometry.outlineScrolls[readingID]
            try #require(back.map { $0.travel - $0.offset <= band } == true,
                         "the premise: back in the end band (\(String(describing: back)))")
            #expect(model.viewedOutlinePair == expected,
                    "back at the bottom: the last note again — \(model.viewedOutlinePair)")
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == expectedLine)
        }
    }

    /// **R-562-C (ladder round 1, finding 2): a scroll that keeps the landed
    /// target ON the page still returns the follower to the rule** — the
    /// page's own offset moving more than 8 pt from where the landing left
    /// it lets the hold go, whatever the input (walk 2 met the phase-less
    /// wheel and the phased scroll releasing through the PHASE; keyboard
    /// paging and a scroller drag were untried — the offset release takes
    /// every one of them, and makes the release drivable here, where no
    /// phase exists). A 4-pt wobble under the release keeps the target.
    ///
    /// RED ON OLD by behavioral revert (the record's recipe): set
    /// `BookOutlineFollower.offsetRelease` to `.infinity` — the clip scroll
    /// carries no phase and the target stays on the page, so the batch's
    /// hold kept the stale pair ("note 14 of 30" with notes 10–13 at the top).
    @Test func aScrollThatKeepsTheLandedTargetOnThePageReturnsTheFollowerToTheRule() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            let rows = BookOutlineRows.rows(grouped: structure.grouped(entries: model.entries))

            // A landing on note 13, mid-book: the target stands after it.
            let target = postIDs[13]
            let anchor = BookOutlineRows.Row.noteAnchor(target)
            let adopted = BookOutlineViewed.Pair(sectionID: sectionIDs[4], postID: target)
            model.requestReveal(target)
            await settle(window, hosting, watchdog: watchdog, until: {
                landingEnded(anchor)
            }, maxTurns: 200)
            try #require(landingEnded(anchor), "the landing ended")
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)
            #expect(model.viewedOutlinePair == adopted, "after the landing the target stands: \(model.viewedOutlinePair)")
            let landedOffset = try #require(
                BookOutlineGeometry.outlineScrolls[readingID]?.offset, "the page's scroll reported")

            // Settle wobble — under the release: the target stands.
            let wobble = try await scrollPage(window, hosting, watchdog: watchdog, by: 4)
            try #require(abs(wobble) >= 2 && abs(wobble) <= BookOutlineFollower.offsetRelease,
                         "the premise: a wobble under the release (\(wobble) pt)")
            #expect(model.viewedOutlinePair == adopted,
                    "a \(wobble)-pt wobble is not her scroll — the target stands: \(model.viewedOutlinePair)")

            // A real scroll UP, the target still on the page.
            let moved = try await scrollPage(window, hosting, watchdog: watchdog, by: -400)
            try #require(moved < -300, "the premise: the page moved up (\(moved) pt)")
            // The host premise: the scroll's own geometry heard the move (the
            // List header's VX-349 guard is this host's precedent — a clip
            // scroll reaches `onScrollGeometryChange`); without it the offset
            // release has nothing to read, which is a harness fact, not a
            // verdict on the release.
            let heard = (BookOutlineGeometry.outlineScrolls[readingID]?.offset ?? landedOffset) - landedOffset
            try #require(heard < -300, "the premise: the page's scroll facts heard the move (\(heard) pt)")
            let top = try #require(anchorTop(anchor), "the target reports")
            let viewport = BookOutlineGeometry.outlineScrolls[readingID]?.viewport ?? 0
            try #require(top > 0 && top < viewport,
                         "the premise: the target is still on the page (top \(top) of \(viewport))")
            let after = model.viewedOutlinePair
            let rule = ruled(rows, readingID)
            print("VX-562 RELEASE: wobble \(wobble) moved \(moved) target top \(top) pair=\(after) rule=\(rule)",
                  scrollFacts(hosting))
            #expect(after != adopted,
                    "the page moved \(moved) pt with the target still on it: the hold let go")
            #expect(after == rule, "the follower is the rule again: \(after) vs \(rule)")
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorNoteMarks[target] == false
            }, maxTurns: 10)
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == false,
                    "the navigator's mark left the target")
            if let shown = after.postID {
                #expect(BookOutlineGeometry.navigatorNoteMarks[shown] == true,
                        "and marks the note the page shows")
            }
        }
    }

    /// **Ladder round 1, finding 4 — the feature's main door, driven: the
    /// navigator's note-row click** (`BookNavigatorDoor.noteRowClicked` in
    /// Outline = `focus` + `requestReveal` in ONE act — `focus` unfolds the
    /// note, an EXPANSION-axis change, in the same act as the reveal). On a
    /// SHORT note in the book's last screenful (it stays short unfolded, so
    /// its landing still cannot reach the top), the follower says the
    /// clicked note from the click to the landing's end and after it — never
    /// the rule's row.
    ///
    /// The ORDER question, recorded rather than assumed: the axis release
    /// spares a travelling adoption (`BookOutlineFollower.axisChanged`'s
    /// pending guard). ANSWERED at window tests2 (recipe E): this host
    /// delivers the reveal's `onChange` before the expansion's, so this pin
    /// goes RED with the guard reverted — the guard is load-bearing on the
    /// real click road; the pure
    /// `theClicksOwnExpansionNeverReleasesItsTargetInEitherOrder` pins the
    /// guard in both orders regardless.
    @Test func aNavigatorClickOnAShortNoteInTheLastScreenfulEndsOnThatNote() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.forgetOutlinePins(readingID)
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })
            let rows = BookOutlineRows.rows(grouped: structure.grouped(entries: model.entries))

            // The second-to-last note — short, in the last screenful.
            let clicked = postIDs[28]
            let anchor = BookOutlineRows.Row.noteAnchor(clicked)
            let expected = BookOutlineViewed.Pair(sectionID: sectionIDs[9], postID: clicked)
            let expectedLine = BookOutlineViewed.Bar(
                position: "note 29 of 30 \u{B7} chapter 9", counts: "book \u{B7} 10 chapters \u{B7} 30 notes")
            let entry = try #require(model.entries.first { $0.postID == clicked }, "the note's entry")
            #expect(structure.mode == .outline, "the Outline's door")
            BookNavigatorDoor.noteRowClicked(entry, model: model, structure: structure)
            try #require(model.expandedPosts.contains(clicked),
                         "the premise: the click unfolded the note — the expansion axis moved in the same act")
            var travelling = 0
            var strays: [String] = []
            var ended = false
            for _ in 0..<320 {
                await settle(window, hosting, watchdog: watchdog, until: { true }, maxTurns: 1)
                if landingEnded(anchor) {
                    ended = true
                    break
                }
                if BookOutlineGeometry.trace.contains("\(anchor) LAND") {
                    travelling += 1
                    if model.viewedOutlinePair != expected {
                        strays.append("travelling, turn \(travelling): \(model.viewedOutlinePair)")
                    }
                }
            }
            let done = BookOutlineGeometry.trace.last { $0.hasPrefix("\(anchor) DONE:") } ?? "no DONE"
            print("VX-562 CLICK: \(travelling) travelling turns; \(done)", scrollFacts(hosting),
                  "pair=\(model.viewedOutlinePair)", BookOutlineGeometry.trace.suffix(6))
            #expect(ended, "the landing ended")
            #expect(strays.isEmpty, "the clicked note from the click to the landing's end: \(strays)")

            // The premises: the clicked note never reached the top, and the
            // rule over the settled page names another row.
            let top = try #require(anchorTop(anchor), "the clicked note reports")
            try #require(top > BookOutlineViewed.probe,
                         "the premise: unfolded, it still stops \(top) pt down the page")
            let ruledPair = ruled(rows, readingID)
            try #require(ruledPair != expected, "the premise: the rule names another row (\(ruledPair))")

            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.outlinePinLines[readingID] == expectedLine
            }, maxTurns: 10)
            #expect(model.viewedOutlinePair == expected,
                    "the click's note at the landing's end, not the rule's \(ruledPair): \(model.viewedOutlinePair)")
            #expect(BookOutlineGeometry.navigatorNoteMarks[clicked] == true, "the navigator marks it")
            #expect(BookOutlineGeometry.outlinePinLines[readingID] == expectedLine,
                    "the pin: \(String(describing: BookOutlineGeometry.outlinePinLines[readingID]))")
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 12)
            #expect(model.viewedOutlinePair == expected,
                    "and it stands, turns later, while she has not scrolled")
        }
    }
}

// MARK: - VX-645 / VX-646 (the VX-648 run, batch 4) — the navigator beyond Outline

extension BookOutlineLandingTests {
    /// The navigator's list: the scroll view standing furthest LEFT in the
    /// window (the book's leading column), whatever its document's height.
    private func navigatorScroll(in view: NSView) -> NSScrollView? {
        var found: [NSScrollView] = []
        func walk(_ v: NSView) {
            if let scroll = v as? NSScrollView { found.append(scroll) }
            for sub in v.subviews { walk(sub) }
        }
        walk(view)
        return found.min {
            $0.convert($0.bounds, to: nil).minX < $1.convert($1.bounds, to: nil).minX
        }
    }

    private func flowLanded(_ anchor: String) -> Bool {
        ReadingFlowGeometry.trace.contains { $0.hasPrefix("\(anchor) DONE:") }
    }

    /// **VX-645 — Read ▸ Scroll follows what its page shows, through VX-562's
    /// own brain.** At rest the flow's title holds the page: nothing viewed.
    /// A landing's target is adopted AT ITS START (R-562-A) — the slot, the
    /// navigator's note marker and its chapter's fill move at the click — and
    /// stands once it has landed. ⌘↑/⌘↓'s seam steps from it (A-648-6 (2):
    /// the interim standing-anchor source replaced). Her scroll past the
    /// target hands the highlight to THE RULE (a later note, the mark
    /// following); the bottom of the book clamps to its last note (R-562-D,
    /// over the flow's reachable travel); leaving Read empties the slot.
    ///
    /// New capability — red on old by construction (no flow slot existed;
    /// in Read the navigator marked the FOCUSED note).
    @Test func readScrollFollowsWhatItsPageShows() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            structure.mode = .read
            structure.readForm = .flow
            ReadingFlowGeometry.forgetAnchorTops()
            ReadingFlowGeometry.trace = []
            BookOutlineGeometry.resetNavigator()
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                ReadingFlowGeometry.anchorTops[postIDs[0]] != nil
            }, maxTurns: 120)
            try #require(ReadingFlowGeometry.anchorTops[postIDs[0]] != nil, "the flow drew its first note")
            #expect(model.viewedFlowPair == .nothingViewed, "at rest the flow's title holds the page")

            // A landing: the target is the follower's from its START.
            let target = postIDs[13]
            let anchor = FlowRows.anchor(target)
            let adopted = BookOutlineViewed.Pair(sectionID: sectionIDs[4], postID: target)
            model.requestReveal(target)
            await settle(window, hosting, watchdog: watchdog, until: {
                ReadingFlowGeometry.trace.contains("\(anchor) LAND")
            }, maxTurns: 40)
            try #require(ReadingFlowGeometry.trace.contains("\(anchor) LAND"), "the flow's landing started")
            #expect(model.viewedFlowPair == adopted, "adopted at the click: \(model.viewedFlowPair)")
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorNoteMarks[target] == true
                    && BookOutlineGeometry.navigatorChapterMarks[sectionIDs[4]] == true
            }, maxTurns: 40)
            #expect(BookOutlineGeometry.navigatorNoteMarks[target] == true, "the navigator marks it")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[4]] == true, "and fills its chapter")
            await settle(window, hosting, watchdog: watchdog, until: { flowLanded(anchor) }, maxTurns: 300)
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 8)
            print("VX-645 FLOW:", ReadingFlowGeometry.trace.suffix(3), "pair=\(model.viewedFlowPair)")
            #expect(model.viewedFlowPair == adopted, "landed, the target stands: \(model.viewedFlowPair)")

            // ⌘↓'s seam steps from the note the flow shows (A-648-6 (2)).
            let order = BookNoteStepDoor.order(structure: structure, entries: model.entries)
            let next = try #require(order.firstIndex(of: target).map { order[$0 + 1] })
            #expect(BookNoteStepDoor.step(.next, model: model, structure: structure, status: session.status))
            #expect(model.standingAnchorPostID == next, "⌘↓ lands the note after the one shown")
            await settle(window, hosting, watchdog: watchdog, until: {
                flowLanded(FlowRows.anchor(next)) || flowLanded(FlowRows.landingAnchor(
                    for: next, grouped: structure.grouped(entries: model.entries)))
            }, maxTurns: 300)
            #expect(model.viewedFlowPair.postID == next, "and the flow shows it: \(model.viewedFlowPair)")

            // Her scroll past it: THE RULE — a later note, the mark following.
            let moved = try await scrollPage(window, hosting, watchdog: watchdog, by: 1_500)
            try #require(moved > 1_000, "the harness premise: the page moved (\(moved) pt)")
            let rows = FlowRows.viewedRows(grouped: structure.grouped(entries: model.entries))
            let after = model.viewedFlowPair
            let place = { (id: String?) in id.flatMap { BookOutlineViewed.noteOrdinal(of: $0, in: rows) } ?? 0 }
            print("VX-645 FLOW SCROLL: moved \(moved) pair=\(after)")
            #expect(place(after.postID) > place(next), "further down, a later note: \(after)")
            if let shown = after.postID {
                await settle(window, hosting, watchdog: watchdog, until: {
                    BookOutlineGeometry.navigatorNoteMarks[shown] == true
                }, maxTurns: 20)
                #expect(BookOutlineGeometry.navigatorNoteMarks[shown] == true, "the mark follows the page")
                #expect(BookOutlineGeometry.navigatorNoteMarks[next] == false, "and left the stepped-to note")
            }

            // The bottom of the book: its last note (the clamp).
            let scroll = try #require(outlineScroll(in: hosting), "the flow's scroll")
            let clip = scroll.contentView
            let end = (scroll.documentView?.frame.height ?? 0) - clip.bounds.height
            clip.scroll(to: NSPoint(x: 0, y: end))
            scroll.reflectScrolledClipView(clip)
            await settle(window, hosting, watchdog: watchdog, until: {
                model.viewedFlowPair.postID == postIDs[29]
            }, maxTurns: 40)
            print("VX-645 FLOW END: pair=\(model.viewedFlowPair) end=\(end)")
            #expect(model.viewedFlowPair == .init(sectionID: sectionIDs[9], postID: postIDs[29]),
                    "at the bottom, the book's last note: \(model.viewedFlowPair)")

            // Leaving Read empties the flow's slot.
            structure.mode = .outline
            await settle(window, hosting, watchdog: watchdog, until: {
                model.viewedFlowPair == .nothingViewed
            }, maxTurns: 40)
            #expect(model.viewedFlowPair == .nothingViewed, "the flow left, and what it showed with it")
        }
    }

    /// **VX-645 (A-648-8) — the DISCRETE pages mark what they show.** The
    /// spread: its LEFT page's chapter wears the fill (one viewed chapter —
    /// the Outline's precedent), both pages keep their note markers. Read ▸
    /// Pages: the note the reader shows and its chapter — moving with the
    /// reader's own report, never with the focus.
    ///
    /// New capability — red on old by construction (no chapter mark outside
    /// Outline; Read marked the focused note).
    @Test func theDiscretePagesMarkTheirShownNoteAndItsChapter() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            structure.mode = .spread
            BookOutlineGeometry.resetNavigator()
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorNoteMarks[postIDs[0]] != nil
            }, maxTurns: 60)

            // THE SPREAD, straddling two chapters: 14 (chapter 4) | 15 (chapter 5).
            model.openSpread(leftIndex: 14)
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorChapterMarks[sectionIDs[4]] == true
            }, maxTurns: 40)
            #expect(model.leftPage?.postID == postIDs[14])
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[4]] == true,
                    "the LEFT page's chapter wears the fill")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[5]] == false,
                    "one viewed chapter — never the right page's")
            #expect(BookOutlineGeometry.navigatorNoteMarks[postIDs[14]] == true
                        && BookOutlineGeometry.navigatorNoteMarks[postIDs[15]] == true,
                    "both pages keep their note markers (the shipped rule)")

            // READ ▸ PAGES: the reader's shown note and its chapter.
            // JUSTIFIED EDIT (w2a's red — the pin's premise, never the arm):
            // the first cut set the focus in the SAME turn as the mode switch,
            // before the reader existed. The navigator row's `.turnThePages`
            // act reaches the reader through `PagedReadView`'s
            // `.onChange(of: focusedPostID)` — a reader ON SCREEN — and a
            // fresh reader's own arrival seed cannot land it: its `.task` seeds
            // from the focus BEFORE `adopt` gives the model its entries, so
            // the seed finds no note and the reader opens at the book's first
            // page (pre-existing since 13f W21 — the record's FINDING, ticket
            // owed). So the reader mounts and reports first, then the row's act.
            structure.mode = .read
            structure.readForm = .pages
            await settle(window, hosting, watchdog: watchdog, until: {
                model.pagedAnchorPostID != nil
            }, maxTurns: 120)
            try #require(model.pagedAnchorPostID != nil, "the premise: the reader is on screen and reported")
            model.focus(postIDs[20])   // the navigator row's road: the reader turns to it
            await settle(window, hosting, watchdog: watchdog, until: {
                model.pagedAnchorPostID == postIDs[20]
                    && BookOutlineGeometry.navigatorNoteMarks[postIDs[20]] == true
            }, maxTurns: 120)
            #expect(model.pagedAnchorPostID == postIDs[20], "the premise: the reader shows note 20")
            #expect(BookOutlineGeometry.navigatorNoteMarks[postIDs[20]] == true, "its note is marked")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[6]] == true, "and its chapter filled")
            // The reader turns on by itself (its report), the focus unmoved.
            model.notePagedAnchor(postIDs[22])
            await settle(window, hosting, watchdog: watchdog, until: {
                BookOutlineGeometry.navigatorNoteMarks[postIDs[22]] == true
            }, maxTurns: 20)
            #expect(model.focusedPostID == postIDs[20], "the premise: the focus stayed on 20")
            #expect(BookOutlineGeometry.navigatorNoteMarks[postIDs[22]] == true, "the mark follows the page shown")
            #expect(BookOutlineGeometry.navigatorNoteMarks[postIDs[20]] == false, "never the focused note")
            #expect(BookOutlineGeometry.navigatorChapterMarks[sectionIDs[7]] == true
                        && BookOutlineGeometry.navigatorChapterMarks[sectionIDs[6]] == false,
                    "the fill moved to the shown note's chapter")
        }
    }

    /// **VX-646 — the navigator keeps its highlighted row in view** (the Open
    /// list's idiom, superseding P-562-1's "no auto-scroll" at her word). A
    /// book whose navigator outgrows its list: a landing far down makes a
    /// row far below the list's foot the highlighted one — the list follows
    /// and shows it. Her HAND scroll of the list (the phase seam — the road
    /// `onScrollPhaseChange` takes; the host posts no wheel events) pauses the
    /// follow: she scrolls the list away and it stays; a RESIZE never pulls it
    /// back. The next highlighted row is the act — the list follows again.
    ///
    /// New capability — red on old by construction (the list never moved; no
    /// follow existed). P-562-1 was encoded by no pin, so nothing flips.
    @Test func theNavigatorKeepsItsHighlightedRowInView() async throws {
        try await withLandingBook(posts: 45, longAt: [], chapters: true) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.resetNavigator()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
                    && BookOutlineGeometry.navigatorNoteRows[postIDs[44]] != nil
            }, maxTurns: 120)
            let list = try #require(navigatorScroll(in: hosting), "the navigator's list")
            let listHeight = list.contentView.bounds.height
            let content = list.documentView?.frame.height ?? 0
            try #require(content > listHeight + 400,
                         "the premise: the navigator outgrows its list (\(content) in \(listHeight))")

            @MainActor func follows(_ postID: String) -> BookNavigatorFollowState? {
                guard let state = BookOutlineGeometry.navigatorFollows[readingID],
                      state.rowID == BookNavigatorFollow.noteRowID(postID) else { return nil }
                return state
            }

            // A landing far down: the highlighted row, far below the list's foot, comes into view.
            model.requestReveal(postIDs[40])
            await settle(window, hosting, watchdog: watchdog, until: {
                follows(postIDs[40])?.rowIsInView == true
            }, maxTurns: 120)
            let far = follows(postIDs[40])
            print("VX-646 FOLLOW:", String(describing: far), "list offset=\(list.contentView.bounds.origin.y)")
            #expect(far?.following == true, "the list follows its highlighted row")
            #expect(far?.rowIsInView == true, "RED ON OLD: note 40's row is in view: \(String(describing: far))")
            #expect(list.contentView.bounds.origin.y > 200, "the list itself moved down to it")

            // Her hand on the list: the follow pauses, and the list stays where she puts it.
            let seam = try #require(BookOutlineGeometry.navigatorPhaseSeams[readingID], "the phase seam")
            seam(.interacting)
            list.contentView.scroll(to: .zero)
            list.reflectScrolledClipView(list.contentView)
            seam(.idle)
            await settle(window, hosting, watchdog: watchdog, until: {
                follows(postIDs[40])?.rowIsInView == false
            }, maxTurns: 40)
            #expect(follows(postIDs[40])?.following == false, "a hand scroll pauses the follow")
            #expect(follows(postIDs[40])?.rowIsInView == false, "and the list stays where she put it")
            #expect(list.contentView.bounds.origin.y < 1, "at its top")

            // A resize never pulls it back.
            window.setContentSize(NSSize(width: 1200, height: 640))
            await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 12)
            #expect(follows(postIDs[40])?.rowIsInView == false, "a resize never pulls the list back")
            #expect(list.contentView.bounds.origin.y < 1)

            // The next act — a new highlighted row — follows again.
            model.requestReveal(postIDs[44])
            await settle(window, hosting, watchdog: watchdog, until: {
                follows(postIDs[44])?.rowIsInView == true
            }, maxTurns: 120)
            #expect(follows(postIDs[44])?.following == true, "the next highlighted row is the act")
            #expect(follows(postIDs[44])?.rowIsInView == true, "and the list shows it")
        }
    }
}

// MARK: - VX-624 (the VX-677 run, batch 2) — a landing settles at the page's floor

extension BookOutlineLandingTests {
    /// The landing story's numbers — "… after N hops, M ms" — off a DONE line.
    private func hopsAndMilliseconds(_ done: String) -> (hops: Int, ms: Int)? {
        guard let after = done.range(of: "after ", options: .backwards) else { return nil }
        let words = done[after.upperBound...].split(separator: " ")
        guard words.count >= 3, let hops = Int(words[0]),
              let ms = Int(words[2].trimmingCharacters(in: .punctuationCharacters)) else { return nil }
        return (hops, ms)
    }

    /// **VX-624 — a landing whose target cannot reach the top settles at the
    /// page's floor, at the hold.** The book's LAST note, a collapsed card: the
    /// column's foot follows it, so the page's maximum offset leaves it well
    /// below the top (F-1's shape — VX-562's trace). Old: the authority
    /// corrected into the immovable page every 0.25 s until the four-second
    /// watchdog (`gave up at top=… after ~15 hops, ~4100 ms`). New: the page's
    /// reach says it can move no further, so the landing is DONE where the
    /// target rests, within its one-second hold and with at most a correction
    /// or two spent.
    ///
    /// RED ON OLD (behavioural revert `rev624`: `decide` ignores the reach):
    /// the `settled` line, the hops line and the time line. The premises are
    /// `#require`s that say so if the geometry does not make the floor shape.
    @Test func aLandingThatCannotReachTheTopSettlesAtThePagesFloorWithinItsHold() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting, watchdog: watchdog, until: {
                anchorTop(BookOutlineRows.Row.noteAnchor(postIDs[0])) != nil
            })

            let last = postIDs[29]
            let anchor = BookOutlineRows.Row.noteAnchor(last)
            let asked = Date()
            model.requestReveal(last)
            var endedAfter: TimeInterval?
            for _ in 0..<320 {
                await settle(window, hosting, watchdog: watchdog, until: { true }, maxTurns: 1)
                if landingEnded(anchor) {
                    endedAfter = Date().timeIntervalSince(asked)
                    break
                }
            }
            let done = BookOutlineGeometry.trace.last { $0.hasPrefix("\(anchor) DONE:") } ?? "no DONE"
            print("VX-624 FLOOR: \(done) — ended \(String(describing: endedAfter)) s after the ask;",
                  scrollFacts(hosting))
            try #require(endedAfter != nil, "the landing ended at all")

            // The premise: the floor shape — the last note stops below the top.
            let top = try #require(anchorTop(anchor), "the last note reports")
            try #require(top > BookView.landingTolerance,
                         "the premise: the page cannot bring the last note to the top (it stops \(top) pt down)")

            #expect(done.contains("DONE: settled"),
                    "RED ON OLD: the landing SETTLED at the page's floor — never the watchdog's give-up: \(done)")
            #expect(done.contains("the page's floor"), "and its story says where it rests: \(done)")
            let numbers = hopsAndMilliseconds(done)
            #expect((numbers?.hops ?? .max) <= 2,
                    "RED ON OLD: at most a correction or two against a page that cannot move: \(done)")
            #expect((numbers?.ms ?? .max) < 2_500,
                    "RED ON OLD: within the hold (1 s) and a quiet look or two, not the 4-s watchdog: \(done)")
        }
    }
}

// MARK: - VX-681 (the VX-677 run, batch 2) — leaving Read ▸ Scroll carries the story on screen

extension BookOutlineLandingTests {
    /// The flow, mounted in a 30-note chaptered book, entered at note 3 and
    /// scrolled by HER (the clip road) to a later story — what the page now
    /// shows (`viewedFlowPair`, VX-645's follower) is returned.
    private func flowEnteredAtNote3AndScrolled(
        _ window: NSWindow, _ hosting: NSView, watchdog: MainThreadWatchdog,
        model: BookViewModel, structure: BookStructureModel, postIDs: [String]
    ) async throws -> String {
        await settle(window, hosting, watchdog: watchdog, until: {
            ReadingFlowGeometry.anchorTops[postIDs[0]] != nil
        }, maxTurns: 120)
        try #require(ReadingFlowGeometry.anchorTops[postIDs[0]] != nil, "the flow drew its first note")
        // She enters at note 3 (the carried place a mode switch lands).
        let entered = postIDs[3]
        let anchor = FlowRows.landingAnchor(for: entered, grouped: structure.grouped(entries: model.entries))
        model.requestReveal(entered)
        await settle(window, hosting, watchdog: watchdog, until: { flowLanded(anchor) }, maxTurns: 300)
        try #require(flowLanded(anchor), "the premise: the flow landed note 3")
        try #require(model.standingAnchorPostID == entered, "the premise: the standing anchor is where she arrived")
        // …and reads down: her own scroll (no landing).
        let moved = try await scrollPage(window, hosting, watchdog: watchdog, by: 1_400)
        try #require(moved > 1_000, "the harness premise: the page moved (\(moved) pt)")
        await settle(window, hosting, watchdog: watchdog, until: { false }, maxTurns: 6)
        let shown = try #require(model.viewedFlowPair.postID, "the premise: the page shows a story")
        let ordinal = try #require(postIDs.firstIndex(of: shown))
        try #require(ordinal > 3 && ordinal < 22,
                     "the premise: a later story, clear of the book's last screenful (note \(ordinal))")
        print("VX-681 FLOW: entered note 3, the page shows note \(ordinal) after \(moved) pt")
        return shown
    }

    /// **VX-681 — Read ▸ Scroll → Outline lands the story the page SHOWS.**
    /// She entered the flow at note 3 and read down; the mode door's carry
    /// (`switchMode` → `carryPlace`) names the story on screen, and the
    /// Outline lands it (its follower adopts the landing's target at the
    /// start — R-562-A). RED ON OLD (`rev681`): note 3, where she arrived.
    @Test func leavingReadScrollForOutlineLandsTheStoryItsPageShows() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            structure.mode = .read
            structure.readForm = .flow
            ReadingFlowGeometry.forgetAnchorTops()
            ReadingFlowGeometry.trace = []
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shown = try await flowEnteredAtNote3AndScrolled(
                window, hosting, watchdog: watchdog, model: model, structure: structure, postIDs: postIDs)
#if DEBUG
            let modeDoor = try #require(BookOutlineGeometry.modeDoors[readingID], "the book published its mode door")
            modeDoor(.outline)
            #expect(model.standingAnchorPostID == shown,
                    "RED ON OLD: the carry names the story on screen, not note 3 (\(String(describing: model.standingAnchorPostID)))")
            let anchor = BookOutlineRows.Row.noteAnchor(shown)
            await settle(window, hosting, watchdog: watchdog, until: { landingEnded(anchor) }, maxTurns: 300)
            #expect(structure.mode == .outline, "the click-over arrived in Outline")
            #expect(landingEnded(anchor), "RED ON OLD: the Outline landed the story on screen")
            #expect(model.viewedOutlinePair.postID == shown,
                    "RED ON OLD: and it is what the Outline shows (\(model.viewedOutlinePair))")
            let top = anchorTop(anchor)
            #expect(top.map { abs($0) <= 4 } == true,
                    "RED ON OLD: its row at the top of the page, not \(String(describing: top))")
#endif
        }
    }

    /// **VX-681 + VX-663 — Read ▸ Scroll → Pages opens at the story the page
    /// shows.** The read-form switch is the same carry (`switchReadForm`'s two
    /// statements, replayed — the precedent of the Index row menu's road):
    /// the paged reader opens at the shown story. RED on `rev681` (the reader
    /// opens at note 3) AND on `rev663` (the reader opens at page one) — the
    /// family's joint leg.
    @Test func leavingReadScrollForPagesOpensAtTheStoryItsPageShows() async throws {
        try await withLandingBook(posts: 30, longAt: [], chapters: true) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            structure.mode = .read
            structure.readForm = .flow
            ReadingFlowGeometry.forgetAnchorTops()
            ReadingFlowGeometry.trace = []
            let watchdog = MainThreadWatchdog()
            defer { watchdog.stop() }
            let (window, hosting) = mounted(
                session: session, readingID: readingID, model: model, structure: structure)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shown = try await flowEnteredAtNote3AndScrolled(
                window, hosting, watchdog: watchdog, model: model, structure: structure, postIDs: postIDs)
            // `BookView.switchReadForm(to: .pages)`, verbatim.
            model.carryPlace(from: structure.mode, readForm: structure.readForm)
            structure.readForm = .pages
            await settle(window, hosting, watchdog: watchdog, until: {
                model.pagedAnchorPostID != nil
            }, maxTurns: 160)
            #expect(model.pagedAnchorPostID == shown,
                    "RED ON rev681 (note 3) AND rev663 (page one): the reader opens at the story on screen — reported \(String(describing: model.pagedAnchorPostID))")
        }
    }
}
