//
//  BookTagsSwitchPlaceTests.swift
//  VariorumTests
//
//  **The VX-1036 ladder, round 2 — R2-2 (MINOR, SPECULATIVE in magnitude; this
//  pin decides).** A move of the book's tags switch re-stands the Outline's
//  heights (R1-1 — the position rides `BookOutlineHeights`' stamp), but the
//  book did not RE-LAND her row: `.onChange(of: cardTags.position)` dropped
//  `stand`'s "anything moved" answer, while the width road re-lands the row at
//  the top exactly because a re-stand without one "silently relocates the page
//  mid-story" (QUESTIONS #115, the 13u2b trace). Showing tags puts each card's
//  pills in its header — on their own row under a title that fills the line —
//  so every card drawn above the page's top grows, and ⌘⇧I's flip to all tags
//  (P-1036-B2-5) fires wherever she is, usually deep in a book.
//
//  The claim, where she sees it: settled on a far note at the top of the page,
//  a switch move (the one road the switch's face and ⌘⇧I share —
//  `BookCardTagsModel.setPosition`) leaves that note at the top. The oracle is
//  `BookOutlineGeometry.anchorTops` (the landing suite's), read after every
//  landing the move could start has ended.
//
//  **HOW IT IS JUDGED (the hallucination guard):** committed ALONE first — a
//  pins-only tree — so the stage runs it before the fix exists. RED there
//  confirms the finding and the fix commit stands; GREEN there means the
//  finding is HOLLOW, and the fix commit is reverted (`git revert`) and
//  recorded record-only.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// The landing rig's window (`BookOutlineLandingTests`' numbers).
private let placeWindowWidth: CGFloat = 1200
private let placeWindowHeight: CGFloat = 760

/// A book of cards whose titles fill the header line (so shown pills take
/// their own row under each title), every note wearing two tags. With
/// `chapters`, every three notes are a chapter (VX-1102: her book's shape —
/// the first row under the title block is a chapter heading).
@MainActor
private func withTaggedBook<T>(
    posts: Int, chapters: Bool = false,
    _ body: @MainActor (
        AppSession, AppDatabase, _ readingID: String, _ postIDs: [String], _ sectionIDs: [String]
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1036))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let ops = session.operations
        let reading = try ops.createReading(name: "the allotment year", kind: .book)
        let week = try ops.createTag(name: "week")
        let plumber = try ops.createTag(name: "plumber")
        var postIDs: [String] = []
        for p in 0..<posts {
            // A title that fills the card's header line at the rig's width —
            // so the pills, once shown, sit on their own row under it.
            let post = try ops.createPost(
                title: "note \(p) — the long account of the spring we spent digging the "
                    + "allotment by hand, bed after bed, while the rain came in sideways")
            _ = try ops.newBlock(
                in: post.id,
                text: "Prose of note \(p). It was a cold morning of the early spring, and we "
                    + "sat after breakfast on either side of a cheery fire in the old room at "
                    + "Baker Street, with a thick fog rolling down between the lines of "
                    + "dun-coloured houses opposite.")
            try ops.applyTag(week.id, toPost: post.id)
            try ops.applyTag(plumber.id, toPost: post.id)
            try ops.addPostToReading(post.id, to: reading.id)
            postIDs.append(post.id)
        }
        var sectionIDs: [String] = []
        if chapters {
            for c in 0..<(posts / 3) {
                let section = try ops.createSection(in: reading.id, name: "chapter \(c)")
                sectionIDs.append(section.id)
                for i in (c * 3)..<min(c * 3 + 3, posts) {
                    try ops.assignPostToSection(postIDs[i], in: reading.id, section: section.id)
                }
            }
        }
        return try await body(session, db, reading.id, postIDs, sectionIDs)
    }
}

@MainActor
@Suite("VX-1036 ladder R2-2 — a tags switch move keeps her place in the Outline", .serialized, .leftWindowsLetGo)
struct BookTagsSwitchPlaceTests {
    /// The landing suite's pump (a synchronous hop: `run(until:)` is
    /// unavailable from an async context).
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, until predicate: () -> Bool, maxTurns: Int = 80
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

    /// Turns for at least `seconds` of wall time (a landing's hold is wall
    /// time, so a turn count alone would not cover it).
    private func hold(_ window: NSWindow, _ hosting: NSView, seconds: TimeInterval) async {
        let until = Date().addingTimeInterval(seconds)
        await settle(window, hosting, until: { Date() >= until }, maxTurns: 400)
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

    /// Every landing this book started since `mark` has ended (each `LAND`
    /// line has a `DONE:` after it) — the authority's own storyboard.
    private func landingsQuiet(since mark: Int, anchors: Set<String>) -> Bool {
        let lines = BookOutlineGeometry.trace.count > mark
            ? Array(BookOutlineGeometry.trace[mark...]) : []
        var open: Set<String> = []
        for line in lines {
            if line.hasSuffix(" LAND") {
                let anchor = String(line.dropLast(" LAND".count))
                if anchors.contains(anchor) { open.insert(anchor) }
            } else if let range = line.range(of: " DONE:") {
                open.remove(String(line[..<range.lowerBound]))
            }
        }
        return open.isEmpty
    }

    /// The row at the top of the page, by the oracle: the realized anchor
    /// nearest the top edge at or below it (the book's own `topRow` rule —
    /// `outlineAnchorMoved` — read off the same reports).
    private func topRow(of anchors: [String]) -> (id: String, top: CGFloat)? {
        let tops = BookOutlineGeometry.anchorTops
        return anchors
            .compactMap { id in tops[id].map { (id: id, top: $0) } }
            .filter { $0.top >= -BookView.landingTolerance }
            .min { $0.top < $1.top }
    }

    /// **RED ON OLD — R2-2's confirm.** Settled on a far note at the top, the
    /// switch moved to all tags (every card's pills on their own row) and back
    /// to hidden: each move leaves the note at the top of the page, within
    /// the suite's 4-pt landing reading (the policy's tolerance is 2).
    @Test func aTagsSwitchMoveLeavesTheRowAtTheTopOfThePageWhereItWas() async throws {
        try await withTaggedBook(posts: 40) { session, db, readingID, postIDs, _ in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            let suite = "BookTagsSwitchPlaceTests.\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let tags = BookCardTagsModel(readingID: readingID, defaults: defaults)
            try #require(tags.position == .hidden, "the default: hidden")

            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: placeWindowWidth, height: placeWindowHeight),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: readingID, model: model,
                    structure: structure, cardTags: tags))
            hosting.frame = NSRect(x: 0, y: 0, width: placeWindowWidth, height: placeWindowHeight)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }
            let anchors = postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(window, hosting, until: { BookOutlineGeometry.anchorTops[anchors[0]] != nil })

            // Where she is: deep in the book, a far note at the top of the page.
            let target = anchors[28]
            let above = anchors[27]
            try #require((BookOutlineGeometry.anchorTops[target] ?? 0) > placeWindowHeight,
                         "the premise: the note starts far below the fold")
            model.requestReveal(postIDs[28])
            await settle(window, hosting, until: {
                BookOutlineGeometry.trace.contains { $0.hasPrefix("\(target) DONE:") }
                    && abs(BookOutlineGeometry.anchorTops[target] ?? .infinity) <= BookView.landingTolerance
            })
            let settled = try #require(BookOutlineGeometry.anchorTops[target], "the note realized")
            try #require(abs(settled) <= BookView.landingTolerance,
                         "the premise: the reveal settled the note at the top (\(settled))")
            try #require(topRow(of: anchors)?.id == target, "the premise: it IS the row at the top")

            for (position, grows) in [(BookTagsShown.allTags, true), (.hidden, false)] {
                let before = try #require(
                    BookOutlineGeometry.rowHeights[above], "the card above the top is drawn")
                let mark = BookOutlineGeometry.trace.count
                // THE SWITCH'S ROAD — the face's choice and ⌘⇧I's flip alike.
                tags.setPosition(position)
                // The pills' read, by hand (the held read's own delivery, if
                // the host runs its task, lands the same rows).
                let snapshot = try await db.read { [postIDs] in
                    try BookCardTagsModel.fetch($0, postIDs: postIDs, wingID: "", ruleTagIDs: [])
                }
                tags.adopt(snapshot)

                // The premise: the move reached the cards — the one above the
                // top grew by its pill row (or gave it back).
                await settle(window, hosting, until: {
                    let now = BookOutlineGeometry.rowHeights[above] ?? before
                    return grows ? now > before + 4 : now < before - 4
                })
                let now = BookOutlineGeometry.rowHeights[above] ?? before
                try #require(grows ? now > before + 4 : now < before - 4,
                             "\(position): the card above the top changed height (\(before) → \(now))")
                #expect(model.outlineHeights.tagsShown == position, "R1-1: the heights stand at it")

                // Every landing the move could start has had its hold and
                // ended; then where is the page?
                await hold(window, hosting, seconds: BookView.landingMinimumHold + 0.75)
                await settle(window, hosting, until: { landingsQuiet(since: mark, anchors: Set(anchors)) },
                             maxTurns: 200)
                let top = BookOutlineGeometry.anchorTops[target]
                let row = topRow(of: anchors)
                print("R2-2 PLACE (\(position)):", "target top=\(String(describing: top))",
                      "top row=\(String(describing: row))",
                      BookOutlineGeometry.trace[min(mark, BookOutlineGeometry.trace.count)...]
                        .suffix(12).joined(separator: " | "))
                #expect(row?.id == target,
                        "\(position): the note she was at is still the row at the top, not \(String(describing: row))")
                #expect(abs(top ?? .infinity) <= 4,
                        "\(position): …and still AT the top, not \(String(describing: top)) pt away")
            }
        }
    }
}

extension BookTagsSwitchPlaceTests {
    /// **The VX-1101 ladder's R1-2 — where the keep home puts a knocked-off
    /// row back at once** (`BookPageKeepHome.putsBackAtOnce`): only on a page
    /// whose policy corrects at the quiet interval — the Outline's — never on
    /// one that spaces its corrections by the hold (Read ▸ Scroll's flow, row
    /// 100's reason), whose keep home stays exactly as it was. Pure.
    @Test func theKeepHomePutsBackAtOnceOnlyWhereThePolicyCorrectsAtTheQuietInterval() {
        #expect(BookPageKeepHome.putsBackAtOnce(.quiet))
        #expect(!BookPageKeepHome.putsBackAtOnce(.spacedByTheHold))
        #expect(BookPageKeepHome.putsBackAtOnce(LandingPolicy.bookOutline.correctionPace), "the Outline's page")
        #expect(!BookPageKeepHome.putsBackAtOnce(LandingPolicy.readingFlow.correctionPace),
                "Read ▸ Scroll's flow keeps its spacing")
    }
}

// MARK: - VX-1102 — a switch move never moves a page that had no reason to move

/// A book mounted on the rig's window, the R2-2 test's own mount — shared by
/// the VX-1102 pins below.
@MainActor
private struct PlaceRig {
    let model: BookViewModel
    let tags: BookCardTagsModel
    let window: NSWindow
    let hosting: NSHostingView<BookView>
    let suiteName: String

    func close() {
        window.orderOut(nil)
        window.contentView = nil
        window.close()
        UserDefaults().removePersistentDomain(forName: suiteName)
    }
}

extension BookTagsSwitchPlaceTests {
    fileprivate func mountBook(
        session: AppSession, db: AppDatabase, readingID: String
    ) async throws -> PlaceRig {
        let model = BookViewModel(session: session, readingID: readingID)
        await model.adopt(try await db.read { [readingID] in
            try Queries.assembleReading($0, readingID: readingID)
        })
        let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
        let suite = "BookTagsSwitchPlaceTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        let tags = BookCardTagsModel(readingID: readingID, defaults: defaults)
        try #require(tags.position == .hidden, "the default: hidden")
        BookOutlineGeometry.forgetAnchorTops()
        BookOutlineGeometry.forgetRowHeights()
        BookOutlineGeometry.forgetOutlinePins(readingID)
        BookOutlineGeometry.trace = []
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: placeWindowWidth, height: placeWindowHeight),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: BookView(
                session: session, readingID: readingID, model: model,
                structure: structure, cardTags: tags))
        hosting.frame = NSRect(x: 0, y: 0, width: placeWindowWidth, height: placeWindowHeight)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return PlaceRig(model: model, tags: tags, window: window, hosting: hosting, suiteName: suite)
    }

    /// The switch's road (the face's choice and ⌘⇧I's flip alike), with the
    /// pills' read adopted by hand — the R2-2 test's own two lines.
    fileprivate func move(
        _ tags: BookCardTagsModel, to position: BookTagsShown, db: AppDatabase, postIDs: [String]
    ) async throws {
        tags.setPosition(position)
        let snapshot = try await db.read { [postIDs] in
            try BookCardTagsModel.fetch($0, postIDs: postIDs, wingID: "", ruleTagIDs: [])
        }
        tags.adopt(snapshot)
    }

    /// Every landing the move could start has had its hold and ended.
    fileprivate func afterTheMove(_ rig: PlaceRig, since mark: Int, anchors: [String]) async {
        await hold(rig.window, rig.hosting, seconds: BookView.landingMinimumHold + 0.75)
        await settle(rig.window, rig.hosting, until: {
            landingsQuiet(since: mark, anchors: Set(anchors))
        }, maxTurns: 200)
    }

    /// **R1-2's oracle — a landing's own story about one row**, read off the
    /// authority's trace since `mark`: every top the row REPORTED while its
    /// landing was pending (`outlineAnchorMoved`'s DEBUG line `<id> top=<top>
    /// hops=<n>` — the raw top), from the landing's `LAND` to its `DONE:`, and
    /// the `DONE:` line itself (`… after <n> hops, …`).
    fileprivate func keepLandingStory(of anchor: String, since mark: Int) -> (reportedTops: [CGFloat], done: String?) {
        let lines = BookOutlineGeometry.trace.count > mark ? Array(BookOutlineGeometry.trace[mark...]) : []
        guard let land = lines.firstIndex(of: "\(anchor) LAND") else { return ([], nil) }
        var tops: [CGFloat] = []
        for line in lines[(land + 1)...] {
            if line.hasPrefix("\(anchor) DONE:") { return (tops, line) }
            guard line.hasPrefix("\(anchor) top="),
                  let value = line.dropFirst("\(anchor) top=".count).split(separator: " ").first,
                  let top = Double(value)
            else { continue }
            tops.append(CGFloat(top))
        }
        return (tops, nil)
    }

    /// Where the page stands in its scroll — the follower's own reading
    /// (`BookOutlineGeometry.outlineScrolls`: 0 at the page's top).
    fileprivate func pageOffset(_ readingID: String) -> CGFloat? {
        BookOutlineGeometry.outlineScrolls[readingID]?.offset
    }

    /// The Outline's scroll view: the tallest document on screen (the
    /// navigator's list is the other, short one) — the landing suite's reading.
    fileprivate func outlineScroll(in view: NSView) -> NSScrollView? {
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

    /// Move the page by `points` (positive = down) the programmatic way — the
    /// clip view (the landing suite's `scrollPage` road; a synthesized wheel
    /// does not move a SwiftUI scroll in this host, and a clip scroll carries
    /// no scroll phase).
    fileprivate func scrollPage(_ rig: PlaceRig, by points: CGFloat) throws {
        let scroll = try #require(outlineScroll(in: rig.hosting), "the Outline's scroll view")
        let clip = scroll.contentView
        clip.scroll(to: NSPoint(x: 0, y: clip.bounds.origin.y + points))
        scroll.reflectScrolledClipView(clip)
    }

    /// **VX-1102 — RED ON OLD (her report).** At the top of a chaptered book —
    /// the book's title block standing above the first chapter — a switch
    /// move leaves the page AT ITS TOP: nothing stands above the page's top
    /// edge, so nothing the move resizes can move what she sees. Old: the
    /// R2-2 re-land took the row nearest the top edge (the first chapter's
    /// heading, ~100 pt down) and put it AT the edge, scrolling the title
    /// block away — "changing what tags are visible scrolls me down to the
    /// first chapter".
    @Test func fromTheTopOfTheBookASwitchMoveLeavesThePageAtItsTop() async throws {
        try await withTaggedBook(posts: 12, chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let rig = try await mountBook(session: session, db: db, readingID: readingID)
            defer { rig.close() }
            let heading = BookOutlineRows.Row.chapterAnchor(sectionIDs[0])
            let card = BookOutlineRows.Row.noteAnchor(postIDs[0])
            let anchors = sectionIDs.map(BookOutlineRows.Row.chapterAnchor)
                + postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(rig.window, rig.hosting, until: {
                BookOutlineGeometry.anchorTops[heading] != nil
                    && BookOutlineGeometry.rowHeights[card] != nil
                    && pageOffset(readingID) != nil
            })
            let start = try #require(pageOffset(readingID), "the page reported its scroll")
            try #require(abs(start) <= 1, "the premise: the page stands at its top (\(start))")
            let headingTop = try #require(BookOutlineGeometry.anchorTops[heading])
            try #require(headingTop > 40,
                         "the premise: the book's title block stands above the first chapter (\(headingTop))")
            try #require(topRow(of: anchors)?.id == heading,
                         "the premise: the first chapter's heading is the row nearest the top edge")

            for (position, grows) in [(BookTagsShown.allTags, true), (.hidden, false)] {
                let before = try #require(BookOutlineGeometry.rowHeights[card])
                let mark = BookOutlineGeometry.trace.count
                try await move(rig.tags, to: position, db: db, postIDs: postIDs)
                await settle(rig.window, rig.hosting, until: {
                    let now = BookOutlineGeometry.rowHeights[card] ?? before
                    return grows ? now > before + 4 : now < before - 4
                })
                let now = BookOutlineGeometry.rowHeights[card] ?? before
                try #require(grows ? now > before + 4 : now < before - 4,
                             "\(position): the move reached the cards (\(before) → \(now))")
                await afterTheMove(rig, since: mark, anchors: anchors)
                let offset = pageOffset(readingID)
                let top = BookOutlineGeometry.anchorTops[heading]
                print("VX-1102 AT TOP (\(position)):", "offset=\(String(describing: offset))",
                      "heading top=\(String(describing: top)) (was \(headingTop))",
                      BookOutlineGeometry.trace[min(mark, BookOutlineGeometry.trace.count)...]
                        .suffix(8).joined(separator: " | "))
                #expect(abs(offset ?? .infinity) <= 1,
                        "\(position): the page is still at its top, not \(String(describing: offset)) pt down")
                #expect(abs((top ?? .infinity) - headingTop) <= 1,
                        "\(position): the first chapter is where it was, the title block above it on the page")
            }
        }
    }

    /// **VX-1102 — RED ON OLD.** The first chapter's heading partly scrolled
    /// off the top: nothing ABOVE the top edge is a note (the title block and a
    /// heading — rows a switch move never resizes), so the move leaves the page
    /// exactly where it was. Old: the re-land put the first card — the row
    /// nearest the edge, half a heading below it — AT the edge.
    @Test func withTheFirstHeadingPartlyScrolledASwitchMoveLeavesThePageWhereItWas() async throws {
        try await withTaggedBook(posts: 12, chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let rig = try await mountBook(session: session, db: db, readingID: readingID)
            defer { rig.close() }
            let heading = BookOutlineRows.Row.chapterAnchor(sectionIDs[0])
            let card = BookOutlineRows.Row.noteAnchor(postIDs[0])
            let anchors = sectionIDs.map(BookOutlineRows.Row.chapterAnchor)
                + postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(rig.window, rig.hosting, until: {
                BookOutlineGeometry.rowHeights[heading] != nil
                    && BookOutlineGeometry.rowHeights[card] != nil
                    && pageOffset(readingID) != nil
            })
            let headingTop = try #require(BookOutlineGeometry.anchorTops[heading])
            let headingHeight = try #require(BookOutlineGeometry.rowHeights[heading])
            try scrollPage(rig, by: headingTop + headingHeight / 2)
            await settle(rig.window, rig.hosting, until: {
                (BookOutlineGeometry.anchorTops[heading] ?? 0) < -4
                    && topRow(of: anchors)?.id == card
            })
            let offset0 = try #require(pageOffset(readingID))
            let cardTop0 = try #require(BookOutlineGeometry.anchorTops[card])
            try #require((BookOutlineGeometry.anchorTops[heading] ?? 0) < -4,
                         "the premise: the heading straddles the top edge")
            try #require(cardTop0 > 12 && cardTop0 < placeWindowHeight / 2,
                         "the premise: the first card sits below the top edge (\(cardTop0))")
            try #require(topRow(of: anchors)?.id == card, "the premise: it IS the row at the top")

            for (position, grows) in [(BookTagsShown.allTags, true), (.hidden, false)] {
                let before = try #require(BookOutlineGeometry.rowHeights[card])
                let mark = BookOutlineGeometry.trace.count
                try await move(rig.tags, to: position, db: db, postIDs: postIDs)
                await settle(rig.window, rig.hosting, until: {
                    let now = BookOutlineGeometry.rowHeights[card] ?? before
                    return grows ? now > before + 4 : now < before - 4
                })
                let now = BookOutlineGeometry.rowHeights[card] ?? before
                try #require(grows ? now > before + 4 : now < before - 4,
                             "\(position): the move reached the cards (\(before) → \(now))")
                await afterTheMove(rig, since: mark, anchors: anchors)
                let offset = pageOffset(readingID)
                let top = BookOutlineGeometry.anchorTops[card]
                print("VX-1102 NEAR TOP, A HEADING ABOVE (\(position)):",
                      "offset=\(String(describing: offset)) (was \(offset0))",
                      "card top=\(String(describing: top)) (was \(cardTop0))",
                      BookOutlineGeometry.trace[min(mark, BookOutlineGeometry.trace.count)...]
                        .suffix(8).joined(separator: " | "))
                #expect(abs((offset ?? .infinity) - offset0) <= 2,
                        "\(position): the page stands where it stood, not \(String(describing: offset)) (was \(offset0))")
                #expect(abs((top ?? .infinity) - cardTop0) <= 4,
                        "\(position): the first card is where it was on the page, not \(String(describing: top)) (was \(cardTop0))")
            }
        }
    }

    /// **VX-1102 — RED ON OLD (the keep arm).** A book without chapters, its
    /// first card straddling the top edge: the move resizes a row ABOVE the
    /// edge (the card's header gains its pill row, or gives it back), so the
    /// page has a reason to move — and the row she was reading, the second
    /// card half a card below the edge, stays where it was ON THE PAGE. Old:
    /// the re-land put that card AT the edge (and with no re-land at all, the
    /// grown card above would push it down).
    @Test func withACardAboveTheTopEdgeTheRowSheWasReadingStaysWhereItWas() async throws {
        try await withTaggedBook(posts: 12) { session, db, readingID, postIDs, _ in
            let rig = try await mountBook(session: session, db: db, readingID: readingID)
            defer { rig.close() }
            let first = BookOutlineRows.Row.noteAnchor(postIDs[0])
            let second = BookOutlineRows.Row.noteAnchor(postIDs[1])
            let anchors = postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(rig.window, rig.hosting, until: {
                BookOutlineGeometry.rowHeights[first] != nil
                    && BookOutlineGeometry.rowHeights[second] != nil
                    && pageOffset(readingID) != nil
            })
            let firstTop = try #require(BookOutlineGeometry.anchorTops[first])
            let firstHeight = try #require(BookOutlineGeometry.rowHeights[first])
            try scrollPage(rig, by: firstTop + firstHeight / 2)
            await settle(rig.window, rig.hosting, until: {
                (BookOutlineGeometry.anchorTops[first] ?? 0) < -4
                    && topRow(of: anchors)?.id == second
            })
            let secondTop0 = try #require(BookOutlineGeometry.anchorTops[second])
            try #require((BookOutlineGeometry.anchorTops[first] ?? 0) < -4,
                         "the premise: the first card straddles the top edge")
            try #require(secondTop0 > 12 && secondTop0 < placeWindowHeight / 2,
                         "the premise: the second card sits below the top edge (\(secondTop0))")
            try #require(topRow(of: anchors)?.id == second, "the premise: it IS the row at the top")
            // **The VX-1101 ladder, round 1 — R1-1 (MAJOR): the navigator shows
            // the note the page is SHOWING** (SurfaceContracts, "The Outline
            // follows the page"). With the first card straddling the top edge,
            // the viewed rule — the last row whose top is at or above the probe
            // — names THAT card; the row at the top (the keep arm's anchor) is
            // the next one. A move that keeps her place moves nothing she sees,
            // so the "you are here" mark and "note N of M" must not move either.
            // Old: the keep landing ADOPTED its anchor (`landOutline` →
            // `adoptLandingTarget`), and the follower keeps an adopted target
            // while it is on screen — which the kept row is by construction.
            await settle(rig.window, rig.hosting, until: { rig.model.viewedOutlinePair.postID == postIDs[0] })
            try #require(rig.model.viewedOutlinePair.postID == postIDs[0],
                         "the premise: the page shows the straddling first card — the viewed pair names it, not \(String(describing: rig.model.viewedOutlinePair.postID))")
            let viewed0 = rig.model.viewedOutlinePair

            for (position, grows) in [(BookTagsShown.allTags, true), (.hidden, false)] {
                let before = try #require(BookOutlineGeometry.rowHeights[first])
                let keptTop = try #require(BookOutlineGeometry.anchorTops[second], "the kept row's top before the move")
                let mark = BookOutlineGeometry.trace.count
                try await move(rig.tags, to: position, db: db, postIDs: postIDs)
                await settle(rig.window, rig.hosting, until: {
                    let now = BookOutlineGeometry.rowHeights[first] ?? before
                    return grows ? now > before + 4 : now < before - 4
                })
                let now = BookOutlineGeometry.rowHeights[first] ?? before
                try #require(grows ? now > before + 4 : now < before - 4,
                             "\(position): the card above the edge changed height (\(before) → \(now))")
                await afterTheMove(rig, since: mark, anchors: anchors)
                // **The VX-1101 ladder, round 1 — R1-2 (MINOR), restated at
                // round 2: the kept row comes home without a correction hop
                // and stays home.** The keep landing aims inside the switch's
                // `onChange`, before the move's layout, so its first aim moves
                // nothing; the grown card above then pushes the kept row down
                // by its growth. Before the fix the row came home only at the
                // authority's next quiet-interval look (0.25 s, the policy's
                // pace) — a correction HOP, the text she is reading shifted
                // for a quarter second and then jumping back. The fix queues
                // a put-back for the next main-queue turn after the report
                // that knocked the row off (`BookPageKeepHome`). What the
                // stage measured on the fixed tree: ONE excursion of about
                // 20 pt before the put-back's turn — the kept row's reports
                // `[80, 82, 82, 62]` against a kept top of 61.75 (hidden →
                // all), `[42, 42, 62]` (all → hidden) — then home, with no
                // second excursion; on screen, one displaced frame, ticketed
                // for her eye as VX-1126. So the landing's own story (the
                // trace) is read two ways: (a) the kept row comes home (a
                // report within 4 pt of its kept top), and from that first
                // home report on every report stays within 4 pt — no second
                // excursion; (b) the landing settles with NO correction hop
                // ("after 0 hops"), never by the quiet look — (b) is the
                // red-on-old confirm (red with the put-back reverted).
                let story = keepLandingStory(of: second, since: mark)
                print("R1-2 KEPT (\(position)):", "kept=\(keptTop)",
                      "reports=\(story.reportedTops.map { Int($0.rounded()) })",
                      "done=\(story.done ?? "none")")
                #expect(story.done != nil, "\(position): the keep landing on the row ended in the trace")
                let home = story.reportedTops.firstIndex { abs($0 - keptTop) <= 4 }
                #expect(home != nil,
                        "\(position): the kept row comes home within 4 pt of \(keptTop), not \(story.reportedTops)")
                if let home {
                    #expect(story.reportedTops[home...].allSatisfy { abs($0 - keptTop) <= 4 },
                            "\(position): once home, every later report of the kept row stays within 4 pt of \(keptTop) (no second excursion), not \(story.reportedTops)")
                }
                #expect(story.done?.contains("after 0 hops") == true,
                        "\(position): the row is home without a quiet-interval correction, not \(story.done ?? "none")")
                let top = BookOutlineGeometry.anchorTops[second]
                let row = topRow(of: anchors)
                print("VX-1102 NEAR TOP, A CARD ABOVE (\(position)):",
                      "second top=\(String(describing: top)) (was \(secondTop0))",
                      "top row=\(String(describing: row))",
                      BookOutlineGeometry.trace[min(mark, BookOutlineGeometry.trace.count)...]
                        .suffix(10).joined(separator: " | "))
                #expect(row?.id == second,
                        "\(position): the card she was reading is still the row at the top, not \(String(describing: row))")
                #expect(abs((top ?? .infinity) - secondTop0) <= 4,
                        "\(position): …and still where it was on the page, not \(String(describing: top)) (was \(secondTop0))")
                // R1-1: and the navigator still names what the page shows.
                print("R1-1 VIEWED (\(position)):", "now=\(String(describing: rig.model.viewedOutlinePair.postID))",
                      "was=\(String(describing: viewed0.postID))")
                #expect(rig.model.viewedOutlinePair == viewed0,
                        "\(position): the navigator still names the card the page shows (the straddling first), not \(String(describing: rig.model.viewedOutlinePair.postID))")
            }
        }
    }

    /// **VX-1102's class sweep — the WIDTH road, from the top (RED ON OLD):**
    /// the same defect on the width road (13u2b UNIT 1's re-land, the R2-2
    /// re-land's model): a width change at the top of a chaptered book put the
    /// first chapter's heading at the top edge, scrolling the title block
    /// away. Nothing stands above the top edge of a page at its top, so the
    /// page stays there — the same guard.
    @Test func fromTheTopOfTheBookAWidthChangeLeavesThePageAtItsTop() async throws {
        try await withTaggedBook(posts: 12, chapters: true) { session, db, readingID, postIDs, sectionIDs in
            let rig = try await mountBook(session: session, db: db, readingID: readingID)
            defer { rig.close() }
            let heading = BookOutlineRows.Row.chapterAnchor(sectionIDs[0])
            let anchors = sectionIDs.map(BookOutlineRows.Row.chapterAnchor)
                + postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(rig.window, rig.hosting, until: {
                BookOutlineGeometry.anchorTops[heading] != nil
                    && pageOffset(readingID) != nil
                    && rig.model.outlineContentWidth > 0
            })
            let start = try #require(pageOffset(readingID))
            try #require(abs(start) <= 1, "the premise: the page stands at its top (\(start))")
            let headingTop = try #require(BookOutlineGeometry.anchorTops[heading])
            try #require(headingTop > 40, "the premise: the title block stands above the first chapter")
            let width0 = rig.model.outlineContentWidth

            let mark = BookOutlineGeometry.trace.count
            // A narrower window: the pane falls below the prose column's
            // measure, so the column re-measures (the width road).
            rig.window.setContentSize(NSSize(width: 860, height: placeWindowHeight))
            await settle(rig.window, rig.hosting, until: {
                abs(rig.model.outlineContentWidth - width0) > 1
            })
            try #require(abs(rig.model.outlineContentWidth - width0) > 1,
                         "the premise: the column's measure moved (\(width0) → \(rig.model.outlineContentWidth))")
            await afterTheMove(rig, since: mark, anchors: anchors)
            let offset = pageOffset(readingID)
            print("VX-1102 WIDTH AT TOP:", "offset=\(String(describing: offset))",
                  "heading top=\(String(describing: BookOutlineGeometry.anchorTops[heading])) (was \(headingTop))",
                  BookOutlineGeometry.trace[min(mark, BookOutlineGeometry.trace.count)...]
                    .suffix(8).joined(separator: " | "))
            #expect(abs(offset ?? .infinity) <= 1,
                    "the page is still at its top after the width change, not \(String(describing: offset)) pt down")
            #expect((BookOutlineGeometry.anchorTops[heading] ?? 0) > 40,
                    "the title block is still above the first chapter, on the page")
        }
    }
}

// MARK: - VX-1126 — the keep case draws no displaced frame

/// **A sampler of what each frame showed** — a run-loop observer at the
/// `beforeWaiting` stage ordered AFTER Core Animation's commit (order
/// 2,000,000), so it runs once per run-loop turn with that turn's layout
/// already committed. Each sample is the page's scroll mark
/// (`BookPageScroll.mark`) and how long the Outline's story was at that
/// moment; the pin pairs it with the kept row's last report BEFORE it (a
/// report carries the mark it was taken at), which gives where the row stood
/// in the frame that turn committed: `top − (mark now − mark at the report)`.
@MainActor
private final class CommitSampler {
    struct Sample {
        let traceCount: Int
        let mark: CGFloat
    }

    private(set) var samples: [Sample] = []
    private weak var scroll: NSScrollView?
    private var observer: CFRunLoopObserver?

    init(scroll: NSScrollView) {
        self.scroll = scroll
        let observer = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault, CFRunLoopActivity.beforeWaiting.rawValue, true, 2_000_001
        ) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.sample() }
        }
        self.observer = observer
        CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
    }

    private func sample() {
        guard let scroll else { return }
        samples.append(Sample(traceCount: BookOutlineGeometry.trace.count, mark: BookPageScroll.mark(scroll)))
    }

    func stop() {
        guard let observer else { return }
        CFRunLoopRemoveObserver(CFRunLoopGetMain(), observer, .commonModes)
        CFRunLoopObserverInvalidate(observer)
        self.observer = nil
    }
}

extension BookTagsSwitchPlaceTests {
    /// The keep home's story about one row since `mark`
    /// (`BookPageKeepHome`'s DEBUG lines): every report of the kept row with
    /// its index in the trace and the scroll mark it was taken at, every move
    /// the home made and when it ran, and the landing's `LAND` / `DONE:`
    /// indices.
    fileprivate struct KeepStory {
        var land: Int?
        var done: Int?
        var reports: [(index: Int, top: CGFloat, mark: CGFloat)] = []
        var moves: [(when: String, distance: CGFloat)] = []
    }

    fileprivate func keepStory(of anchor: String, since mark: Int) -> KeepStory {
        var story = KeepStory()
        let lines = BookOutlineGeometry.trace
        guard lines.count > mark else { return story }
        func number(_ line: String, after key: String) -> CGFloat? {
            guard let range = line.range(of: key) else { return nil }
            let rest = line[range.upperBound...].split(separator: " ").first.map(String.init) ?? ""
            return Double(rest).map { CGFloat($0) }
        }
        for index in mark..<lines.count {
            let line = lines[index]
            if story.land == nil, line == "\(anchor) LAND" {
                story.land = index
            } else if story.land != nil, story.done == nil, line.hasPrefix("\(anchor) DONE:") {
                story.done = index
            } else if line.hasPrefix("\(anchor) KEEP report "),
                      let top = number(line, after: "top="), let at = number(line, after: "mark=") {
                story.reports.append((index, top, at))
            } else if line.hasPrefix("\(anchor) KEEP move "),
                      let distance = number(line, after: "d=") {
                let when = line.dropFirst("\(anchor) KEEP move ".count).split(separator: " ").first.map(String.init) ?? ""
                story.moves.append((when, distance))
            }
        }
        return story
    }

    /// Run-loop turns only — never a forced layout or display — so the app's
    /// own update-then-commit order is what the sampler sees (a forced
    /// `layoutSubtreeIfNeeded` outside the display cycle would lay the move
    /// out before the turn's queued work ran and hide the very frame this pin
    /// is about).
    fileprivate func turns(until predicate: () -> Bool, seconds: TimeInterval) async {
        let until = Date().addingTimeInterval(seconds)
        while Date() < until {
            pump(0.016)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(8))
            if predicate() { return }
        }
    }

    /// **VX-1126 — RED ON OLD (the pins-only tree).** The keep case of
    /// `withACardAboveTheTopEdgeTheRowSheWasReadingStaysWhereItWas` (a book
    /// without chapters, the first card straddling the top edge, the second
    /// card the row she was reading), each move watched FRAME BY FRAME. Her
    /// eye on the R1-2 tree: the row comes home, but one frame shows the page
    /// about 20 pt lower first — the cards above the edge change height in one
    /// update, and the put-back ran on the next main-queue turn, after that
    /// update's frame was committed.
    ///
    /// Two readings of the same moves:
    /// - **(a) the frames** — every frame committed from the kept row's first
    ///   report to its landing's end shows the row within 4 pt of where it
    ///   was (`CommitSampler`, paired with the report before it);
    /// - **(b) the moves** — every move the keep home made that moved the page
    ///   (more than half a point) was made IN THE REPORT'S OWN UPDATE (`now`),
    ///   none by the next-turn put-back or by a landing correction. On the
    ///   fixed tree a `next-turn` move with a distance means SwiftUI undid
    ///   the same-update move and the backstop put the row back — the frame
    ///   is still shown, and (b) says why.
    @Test func withACardAboveTheTopEdgeNoFrameShowsTheRowSheWasReadingAway() async throws {
        try await withTaggedBook(posts: 12) { session, db, readingID, postIDs, _ in
            let rig = try await mountBook(session: session, db: db, readingID: readingID)
            defer { rig.close() }
            let first = BookOutlineRows.Row.noteAnchor(postIDs[0])
            let second = BookOutlineRows.Row.noteAnchor(postIDs[1])
            let anchors = postIDs.map(BookOutlineRows.Row.noteAnchor)
            await settle(rig.window, rig.hosting, until: {
                BookOutlineGeometry.rowHeights[first] != nil
                    && BookOutlineGeometry.rowHeights[second] != nil
                    && pageOffset(readingID) != nil
            })
            let firstTop = try #require(BookOutlineGeometry.anchorTops[first])
            let firstHeight = try #require(BookOutlineGeometry.rowHeights[first])
            try scrollPage(rig, by: firstTop + firstHeight / 2)
            await settle(rig.window, rig.hosting, until: {
                (BookOutlineGeometry.anchorTops[first] ?? 0) < -4
                    && topRow(of: anchors)?.id == second
            })
            try #require((BookOutlineGeometry.anchorTops[first] ?? 0) < -4,
                         "the premise: the first card straddles the top edge")
            try #require(topRow(of: anchors)?.id == second, "the premise: the second card is the row at the top")
            let scroll = try #require(outlineScroll(in: rig.hosting), "the Outline's scroll view")

            for (position, grows) in [(BookTagsShown.allTags, true), (.hidden, false)] {
                // Quiet first: the previous move's landing has ended.
                await settle(rig.window, rig.hosting, until: {
                    landingsQuiet(since: 0, anchors: Set(anchors))
                }, maxTurns: 200)
                let before = try #require(BookOutlineGeometry.rowHeights[first])
                let keptTop = try #require(BookOutlineGeometry.anchorTops[second], "the kept row's top before the move")
                let mark = BookOutlineGeometry.trace.count
                let sampler = CommitSampler(scroll: scroll)
                defer { sampler.stop() }
                try await move(rig.tags, to: position, db: db, postIDs: postIDs)
                await turns(until: {
                    let story = keepStory(of: second, since: mark)
                    return story.done != nil
                }, seconds: BookView.landingMinimumHold + BookView.landingTimeBudget)
                // A few more frames after the end, so the last one is sampled.
                await turns(until: { false }, seconds: 0.1)
                sampler.stop()

                let now = BookOutlineGeometry.rowHeights[first] ?? before
                try #require(grows ? now > before + 4 : now < before - 4,
                             "\(position): the premise — the card above the edge changed height (\(before) → \(now))")
                try #require(BookOutlineGeometry.trace.count < DebugOracleLog.limit,
                             "the premise: the story was not trimmed under its bound")
                let story = keepStory(of: second, since: mark)
                let land = try #require(story.land, "\(position): the premise — the move started a keep landing on the row")
                let done = try #require(story.done, "\(position): the premise — the keep landing ended")
                let reports = story.reports.filter { $0.index > land && $0.index < done }
                try #require(!reports.isEmpty, "\(position): the premise — the kept row reported while it homed")

                // (a) THE FRAMES: each committed frame from the first report to
                // the landing's end, paired with the report before it.
                var shown: [CGFloat] = []
                for sample in sampler.samples where sample.traceCount > reports[0].index {
                    guard let last = reports.last(where: { $0.index < sample.traceCount }) else { continue }
                    shown.append(last.top - (sample.mark - last.mark))
                    if sample.traceCount > done { break }
                }
                let away = shown.filter { abs($0 - keptTop) > 4 }
                print("VX-1126 FRAMES (\(position)):", "kept=\(keptTop)",
                      "reports=\(reports.map { Int($0.top.rounded()) })",
                      "shown=\(shown.map { Int($0.rounded()) })",
                      "moves=\(story.moves.map { "\($0.when) \(Int($0.distance.rounded()))" })",
                      "samples=\(sampler.samples.count)")
                #expect(!shown.isEmpty, "\(position): non-vacuity — frames were sampled while the row homed")
                #expect(away.isEmpty,
                        "\(position): no frame shows the row she was reading away from \(keptTop) — not \(shown.map { Int($0.rounded()) })")
                // (b) THE MOVES: made in the report's own update, never a turn later.
                let late = story.moves.filter { $0.when != "now" && abs($0.distance) > 0.5 }
                #expect(late.isEmpty,
                        "\(position): every move the keep home made was made in the report's own update — not \(late.map { "\($0.when) \($0.distance)" })")
            }
        }
    }
}
