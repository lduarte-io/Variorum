//
//  BookDropFaceTests.swift
//  VariorumTests
//
//  **A book's drags light only where the drop acts, exactly where the thing
//  will land — on the page and in the navigator** (R-1233-18; the sweep's
//  suspects 2 to 5, VX-1276). The lit line follows the one rule
//  (`BookDropLine`): a note's own row and the row after it light nothing; a
//  CHAPTER held over a note's row lights the chapter boundary it lands at,
//  never the note's row; a chapter heading lights only where its drop moves
//  something (never itself, the heading after it, a note already first
//  there, or a drag that carries nothing of this book); the end zones draw
//  their line over the zone (never a bar that pushes the zone down), light
//  for a note where it lands, and — in the navigator — take the whole room
//  under the last row. In a stamp order (A-1232-18) a note held over another
//  chapter's card lights that chapter whole (its heading's line under the
//  name, its cards' quiet outline), and nothing inside its own chapter.
//
//  THE ORACLE: each target's own hover and drop acts and where lit lines
//  draw (`LaneDropProbe` — the closures a real drag calls; a SwiftUI
//  `dropDestination` cannot be driven by a synthetic drag in this host).
//  The thing in flight is recorded where its payload is made, as a drag
//  does. RED ON OLD per test, said at each.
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
@Suite("R-1233-18 — a book's drags light only where the drop acts", .serialized, .leftWindowsLetGo)
struct BookDropFaceTests {
    /// A hand-ordered book: chapters walk · garden · harbour, two notes each;
    /// with `loose`, one more note in no chapter, last in the book's order.
    struct Shelf {
        let session: AppSession
        let db: AppDatabase
        let book: String
        let chapters: [String]
        let notes: [[String]]
        let loose: String?
    }

    @MainActor
    struct Rig {
        let book: String
        let model: BookViewModel
        let structure: BookStructureModel
        let window: NSWindow
        let hosting: NSView
        let observe: [Task<Void, Never>]

        /// Lets go of what the test mounted, at the test's end — the leaving
        /// road `BookLeavingSavepointTests` drives: the window's content goes
        /// FIRST, while the window still stands, and the run loop turns until
        /// the book's own leaving has run (`BookView`'s `onDisappear` releases
        /// every DEBUG oracle registration it made, `BookOutlineGeometry.
        /// release(owner:)`, the doors and drop regions whose closures hold
        /// the book's models, its session and its store among them — the drop
        /// regions' leaving says when it has run); only then does the window
        /// order out and close. Bounded at about a second, and it expects
        /// nothing: a verdict is the test's own.
        func close() {
            for task in observe { task.cancel() }
            window.contentView = nil
            for _ in 0..<50 {
                if [LaneDropSite.Face.page, .navigator, .list].allSatisfy({
                    LaneDropProbe.regions(book, $0).isEmpty
                }) { break }
                RunLoop.main.run(until: Date().addingTimeInterval(0.02))
            }
            window.orderOut(nil)
            window.close()
        }
    }

    /// `stamped`: the book reads in a stamp order (created, oldest first —
    /// the hand order's own sequence, so the groups read the same).
    private func withShelf<T>(
        loose: Bool = false, stamped: Bool = false, _ body: @MainActor (Shelf) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            // Live uuids: the drop oracle keys on the book's id, and suites run
            // in parallel.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1276))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let book = try ops.createReading(name: "shared name", kind: .book)
            var chapters: [String] = []
            var notes: [[String]] = []
            for name in ["walk", "garden", "harbour"] {
                let chapter = try ops.createSection(in: book.id, name: name).id
                chapters.append(chapter)
                var ids: [String] = []
                for n in 0..<2 {
                    let post = try ops.createPost(title: "\(name) \(n)")
                    _ = try ops.newBlock(in: post.id, text: "A line for \(name), note \(n).")
                    try ops.addPostToReading(post.id, to: book.id)
                    try ops.assignPostToSection(post.id, in: book.id, section: chapter)
                    ids.append(post.id)
                }
                notes.append(ids)
            }
            var looseID: String?
            if loose {
                let post = try ops.createPost(title: "loose")
                _ = try ops.newBlock(in: post.id, text: "A note in no chapter.")
                try ops.addPostToReading(post.id, to: book.id)
                looseID = post.id
            }
            if stamped {
                try ops.setReadingSort(book.id, field: .createdAt, direction: .asc)
            }
            return try await body(Shelf(
                session: session, db: db, book: book.id, chapters: chapters, notes: notes, loose: looseID))
        }
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    private func settle(_ rig: Rig, until predicate: () -> Bool, turns: Int = 150) async {
        for _ in 0..<turns {
            rig.hosting.layoutSubtreeIfNeeded()
            rig.window.layoutIfNeeded()
            rig.window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    private func mount(_ shelf: Shelf) async throws -> Rig {
        let model = BookViewModel(session: shelf.session, readingID: shelf.book)
        await model.adopt(try await shelf.db.read { [id = shelf.book] in
            try Queries.assembleReading($0, readingID: id)
        })
        let structure = BookStructureModel(session: shelf.session, readingID: shelf.book)
        // The two observations, by hand (a hosted `.task` does not fire under
        // the test host — `LaneMoveFacesTests`' road).
        let observe = [Task { await model.start() }, Task { await structure.start() }]
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 1200, height: 900),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: BookView(
                session: shelf.session, readingID: shelf.book, model: model, structure: structure))
        hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        let rig = Rig(
            book: shelf.book, model: model, structure: structure, window: window, hosting: hosting,
            observe: observe)
        await settle(rig, until: { structure.chaptersActive && structure.mode == .outline })
        try #require(structure.chaptersActive, "the premise: the three chapters are read")
        structure.mode = .outline
        let names = shelf.notes.flatMap { $0 }.map(LaneDropSite.noteName) + shelf.chapters + [LaneDropSite.endName]
        await settle(rig, until: {
            names.allSatisfy { name in
                [LaneDropSite.Face.page, .navigator].allSatisfy {
                    (LaneDropProbe.region(shelf.book, $0, named: name)?.frame.height ?? 0) > 0
                }
            }
        })
        return rig
    }

    /// Every line name a book's face can draw.
    private func lineNames(_ shelf: Shelf) -> [String] {
        shelf.notes.flatMap { $0 }.map(LaneDropSite.noteName)
            + (shelf.loose.map { [LaneDropSite.noteName($0)] } ?? [])
            + shelf.chapters + [LaneDropSite.endName, LaneDropSite.unfiledHeadingName]
    }

    /// Hovers `target` on `face` the way a drag's arrival does and returns
    /// the names of every line lit on that face — waiting for `expect` to
    /// draw, or a short while when nothing should — then lets the drag leave.
    private func lit(
        _ rig: Rig, _ shelf: Shelf, _ face: LaneDropSite.Face, over target: String, expect: String?
    ) async throws -> [String: CGRect] {
        let region = try #require(
            LaneDropProbe.region(shelf.book, face, named: target), "\(target) stands on the \(face)")
        region.targeted(true)
        if let expect {
            await settle(rig, until: { LaneDropProbe.line(shelf.book, face, named: expect) != nil })
        } else {
            await settle(rig, until: { false }, turns: 12)
        }
        var lines: [String: CGRect] = [:]
        for name in lineNames(shelf) {
            if let line = LaneDropProbe.line(shelf.book, face, named: name) { lines[name] = line }
        }
        region.targeted(false)
        await settle(rig, until: {
            lineNames(shelf).allSatisfy { LaneDropProbe.line(shelf.book, face, named: $0) == nil }
        })
        return lines
    }

    private func name(_ shelf: Shelf, _ lines: [String: CGRect]) -> [String] {
        lines.keys.map { key in
            if let i = shelf.chapters.firstIndex(of: key) { return ["walk", "garden", "harbour"][i] }
            for (c, ids) in shelf.notes.enumerated() {
                if let n = ids.firstIndex(where: { LaneDropSite.noteName($0) == key }) {
                    return "note \(["walk", "garden", "harbour"][c]) \(n)"
                }
            }
            return key
        }.sorted()
    }

    // MARK: - Suspect 2: a note's own row and the row after it

    /// **RED ON OLD** (every row lit for every note — the own-row claim). A
    /// garden note held over its own row and the row after it lights
    /// nothing; over the row before it, and over another chapter's row, the
    /// line stands above that row.
    private func noteRows(_ face: LaneDropSite.Face) async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let (g0, g1) = (shelf.notes[1][0], shelf.notes[1][1])
            let h0 = shelf.notes[2][0]

            _ = rig.structure.postDragPayload(g0)
            var lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(g0), expect: nil)
            #expect(lines.isEmpty, "\(face): a note over its own row lights nothing (lit: \(name(shelf, lines)))")
            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(g1), expect: nil)
            #expect(lines.isEmpty, "\(face): a note over the row right after it lights nothing (lit: \(name(shelf, lines)))")
            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(h0), expect: LaneDropSite.noteName(h0))
            #expect(Set(lines.keys) == [LaneDropSite.noteName(h0)],
                    "\(face): over another chapter's row, one line above it (lit: \(name(shelf, lines)))")

            _ = rig.structure.postDragPayload(g1)
            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(g0), expect: LaneDropSite.noteName(g0))
            #expect(Set(lines.keys) == [LaneDropSite.noteName(g0)],
                    "\(face): over the row before it, one line above that row (lit: \(name(shelf, lines)))")
        }
    }

    @Test func onThePageANoteRowLightsOnlyWhereTheDropChangesTheOrder() async throws {
        try await noteRows(.page)
    }

    @Test func inTheNavigatorANoteRowLightsOnlyWhereTheDropChangesTheOrder() async throws {
        try await noteRows(.navigator)
    }

    // MARK: - Suspect 3: a chapter over notes' rows

    /// **RED ON OLD** (the note row's own line lights). Harbour held over
    /// walk's first note lights walk's heading (it lands before walk), never
    /// the row; harbour over garden's last note — the boundary before harbour
    /// itself — lights nothing; walk over harbour's last note lights the end.
    private func chapterOverRows(_ face: LaneDropSite.Face) async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let (walk, harbour) = (shelf.chapters[0], shelf.chapters[2])

            _ = rig.structure.chapterDragPayload(harbour)
            var lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(shelf.notes[0][0]), expect: walk)
            #expect(Set(lines.keys) == [walk],
                    "\(face): harbour over walk's first note lights walk's heading, nothing else (lit: \(name(shelf, lines)))")
            if let line = lines[walk], let heading = LaneDropProbe.region(shelf.book, face, named: walk) {
                #expect(abs(line.minY - heading.frame.minY) <= 0.5,
                        "\(face): at the top of the heading's reach, where the chapter lands (line \(line.minY), heading \(heading.frame.minY))")
            }
            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(shelf.notes[1][1]), expect: nil)
            #expect(lines.isEmpty,
                    "\(face): harbour over garden's last note — the boundary harbour stands at — lights nothing (lit: \(name(shelf, lines)))")

            _ = rig.structure.chapterDragPayload(walk)
            lines = try await lit(
                rig, shelf, face, over: LaneDropSite.noteName(shelf.notes[2][1]), expect: LaneDropSite.endName)
            #expect(Set(lines.keys) == [LaneDropSite.endName],
                    "\(face): walk over harbour's last note lights the end, where walk lands (lit: \(name(shelf, lines)))")
        }
    }

    @Test func onThePageAChapterOverANotesRowLightsTheBoundaryItLandsAt() async throws {
        try await chapterOverRows(.page)
    }

    @Test func inTheNavigatorAChapterOverANotesRowLightsTheBoundaryItLandsAt() async throws {
        try await chapterOverRows(.navigator)
    }

    // MARK: - Suspect 4: a chapter heading lights for itself

    /// **RED ON OLD** (a heading lit for whatever hovers it). Walk over its
    /// own heading and over garden's (where it already stands) lights
    /// nothing; over harbour's it lights. A garden note already first in
    /// garden lights nothing over garden's heading. A drag that carries
    /// nothing of this book lights nothing.
    private func headingNoOps(_ face: LaneDropSite.Face) async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let (walk, garden, harbour) = (shelf.chapters[0], shelf.chapters[1], shelf.chapters[2])

            _ = rig.structure.chapterDragPayload(walk)
            var lines = try await lit(rig, shelf, face, over: walk, expect: nil)
            #expect(lines.isEmpty, "\(face): walk over its own heading lights nothing (lit: \(name(shelf, lines)))")
            lines = try await lit(rig, shelf, face, over: garden, expect: nil)
            #expect(lines.isEmpty, "\(face): walk over the heading right after it lights nothing (lit: \(name(shelf, lines)))")
            lines = try await lit(rig, shelf, face, over: harbour, expect: harbour)
            #expect(Set(lines.keys) == [harbour], "\(face): walk over harbour's heading lights it (lit: \(name(shelf, lines)))")

            _ = rig.structure.postDragPayload(shelf.notes[1][0])
            lines = try await lit(rig, shelf, face, over: garden, expect: nil)
            #expect(lines.isEmpty, "\(face): a note already first in garden lights nothing there (lit: \(name(shelf, lines)))")

            // A drag that carries nothing of this book (a lens block, a scrap):
            // the flight record is empty, as after any drop.
            _ = rig.structure.acceptDrop(
                [], chapter: .end, post: .unfiled, entries: rig.model.entries, viewOrder: nil)
            lines = try await lit(rig, shelf, face, over: harbour, expect: nil)
            #expect(lines.isEmpty, "\(face): a foreign drag lights nothing (lit: \(name(shelf, lines)))")
        }
    }

    @Test func onThePageAChapterHeadingLightsOnlyWhereItsDropActs() async throws {
        try await headingNoOps(.page)
    }

    @Test func inTheNavigatorAChapterHeadingLightsOnlyWhereItsDropActs() async throws {
        try await headingNoOps(.navigator)
    }

    // MARK: - Suspect 5: the end zones

    /// **RED ON OLD** (a sibling bar above the zone that pushes it down). A
    /// chapter held over an end zone: the line draws inside the zone's own
    /// frame, near its top, and the zone does not move while it is lit.
    private func endZoneLine(_ face: LaneDropSite.Face) async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let before = try #require(LaneDropProbe.region(shelf.book, face, named: LaneDropSite.endName)).frame
            _ = rig.structure.chapterDragPayload(shelf.chapters[0])
            let region = try #require(LaneDropProbe.region(shelf.book, face, named: LaneDropSite.endName))
            region.targeted(true)
            await settle(rig, until: { LaneDropProbe.line(shelf.book, face, named: LaneDropSite.endName) != nil })
            let line = try #require(
                LaneDropProbe.line(shelf.book, face, named: LaneDropSite.endName), "\(face): the end zone lights for walk")
            let during = try #require(LaneDropProbe.region(shelf.book, face, named: LaneDropSite.endName)).frame
            print("R-1233-18 END (\(face.rawValue)): zone before", before, "· lit", during, "· line", line)
            #expect(abs(during.minY - before.minY) <= 0.5 && abs(during.height - before.height) <= 0.5,
                    "\(face): the zone stands still while lit (before \(before), lit \(during))")
            #expect(line.minY >= during.minY - 0.5 && line.maxY <= during.minY + 24,
                    "\(face): the line draws over the zone, near its top (line \(line), zone \(during))")
            region.targeted(false)
        }
    }

    @Test func onThePageTheEndZoneDrawsItsLineOverTheZone() async throws {
        try await endZoneLine(.page)
    }

    @Test func inTheNavigatorTheEndZoneDrawsItsLineOverTheZone() async throws {
        try await endZoneLine(.navigator)
    }

    /// **RED ON OLD** (the end zone's bar lights for any note). A garden note
    /// held over the end zone leaves its chapter and keeps its place in the
    /// book's order — before the loose note: the line stands above the loose
    /// note's row. The loose note itself lights nothing there. A chapter lands
    /// last, before "unfiled": the line stands at the unfiled heading.
    private func endZoneForANote(_ face: LaneDropSite.Face) async throws {
        try await withShelf(loose: true) { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let loose = try #require(shelf.loose)
            await settle(rig, until: { (LaneDropProbe.region(shelf.book, face, named: LaneDropSite.noteName(loose))?.frame.height ?? 0) > 0 })

            _ = rig.structure.postDragPayload(shelf.notes[1][0])
            var lines = try await lit(rig, shelf, face, over: LaneDropSite.endName, expect: LaneDropSite.noteName(loose))
            #expect(Set(lines.keys) == [LaneDropSite.noteName(loose)],
                    "\(face): a garden note over the end zone lights above the loose note, where it lands (lit: \(name(shelf, lines)))")

            _ = rig.structure.postDragPayload(loose)
            lines = try await lit(rig, shelf, face, over: LaneDropSite.endName, expect: nil)
            #expect(lines.isEmpty, "\(face): a note already unfiled lights nothing (lit: \(name(shelf, lines)))")

            _ = rig.structure.chapterDragPayload(shelf.chapters[0])
            lines = try await lit(rig, shelf, face, over: LaneDropSite.endName, expect: LaneDropSite.unfiledHeadingName)
            #expect(Set(lines.keys) == [LaneDropSite.unfiledHeadingName],
                    "\(face): a chapter lands last, before unfiled — the line at the unfiled heading (lit: \(name(shelf, lines)))")
        }
    }

    @Test func onThePageANoteOverTheEndZoneLightsWhereItLands() async throws {
        try await endZoneForANote(.page)
    }

    @Test func inTheNavigatorANoteOverTheEndZoneLightsWhereItLands() async throws {
        try await endZoneForANote(.navigator)
    }

    // MARK: - A stamp-ordered book (A-1232-18)

    /// **RED ON OLD** (every card lit a line at its own top for every note).
    /// In a stamp order a note joins another chapter where the order places
    /// it, never at a slot: a garden note held over a harbour card lights
    /// HARBOUR — its heading's line under the name and its cards' quiet
    /// outline — and no line between cards; held over the loose note's card
    /// it lights the notes outside every chapter the same way (the "unfiled"
    /// heading's line under its name, the loose card's outline). Inside the
    /// note's own chapter a drop moves nothing (the row right after it) or
    /// refuses with its road (a re-place the stamp order cannot take):
    /// nothing lights.
    private func stampOrderedCards(_ face: LaneDropSite.Face) async throws {
        try await withShelf(loose: true, stamped: true) { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            try #require(!rig.structure.repositionsOnDrop(viewOrder: rig.model.viewOrder),
                         "the premise: the book reads in a stamp order")
            let loose = try #require(shelf.loose)
            await settle(rig, until: { (LaneDropProbe.region(shelf.book, face, named: LaneDropSite.noteName(loose))?.frame.height ?? 0) > 0 })
            let harbour = shelf.chapters[2]
            let harbourCards = shelf.notes[2].map(LaneDropSite.noteName)
            let (g0, g1) = (shelf.notes[1][0], shelf.notes[1][1])

            _ = rig.structure.postDragPayload(g0)
            var lines = try await lit(rig, shelf, face, over: harbourCards[1], expect: harbour)
            #expect(Set(lines.keys) == Set([harbour] + harbourCards),
                    "\(face): harbour lights whole — its heading and its cards, nothing else (lit: \(name(shelf, lines)))")
            for card in harbourCards {
                #expect((lines[card]?.height ?? 0) > 4,
                        "\(face): a harbour card wears the chapter's outline, never a 2-pt line between cards (\(card): \(String(describing: lines[card])))")
            }
            if let line = lines[harbour], let heading = LaneDropProbe.region(shelf.book, face, named: harbour) {
                #expect(line.minY >= heading.frame.maxY - 0.5 && line.minY <= heading.frame.maxY + 1,
                        "\(face): the heading's line hangs under its name (line top \(line.minY), heading foot \(heading.frame.maxY))")
            }

            lines = try await lit(
                rig, shelf, face, over: LaneDropSite.noteName(loose), expect: LaneDropSite.unfiledHeadingName)
            #expect(Set(lines.keys) == [LaneDropSite.unfiledHeadingName, LaneDropSite.noteName(loose)],
                    "\(face): out of every chapter — the unfiled notes light whole (lit: \(name(shelf, lines)))")
            #expect((lines[LaneDropSite.noteName(loose)]?.height ?? 0) > 4,
                    "\(face): the loose card wears the outline, never a 2-pt line")

            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(g1), expect: nil)
            #expect(lines.isEmpty, "\(face): the row right after it lights nothing (lit: \(name(shelf, lines)))")
            _ = rig.structure.postDragPayload(g1)
            lines = try await lit(rig, shelf, face, over: LaneDropSite.noteName(g0), expect: nil)
            #expect(lines.isEmpty,
                    "\(face): a re-place inside its own chapter, which the stamp order refuses with its road, lights nothing (lit: \(name(shelf, lines)))")
        }
    }

    @Test func onThePageAStampOrderedBookLightsTheChapterANoteJoins() async throws {
        try await stampOrderedCards(.page)
    }

    @Test func inTheNavigatorAStampOrderedBookLightsTheChapterANoteJoins() async throws {
        try await stampOrderedCards(.navigator)
    }

    /// **RED ON OLD** (the zone starts a group's gap below the last row and is
    /// 28 pt tall — the dead band). Every point under the navigator's last
    /// row, from 2 pt to 160 pt down, is the end zone; walk dropped there —
    /// near the row and far under it — lands last.
    @Test func theNavigatorsEndZoneTakesTheWholeRoomUnderTheLastRow() async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let (walk, garden) = (shelf.chapters[0], shelf.chapters[1])
            let last = try #require(
                LaneDropProbe.region(shelf.book, .navigator, named: LaneDropSite.noteName(shelf.notes[2][1]))).frame
            let depths: [CGFloat] = [2, 10, 20, 30, 45, 60, 100, 160]
            for depth in depths {
                let hit = LaneDropProbe.region(
                    at: CGPoint(x: last.midX, y: last.maxY + depth), shelf.book, .navigator)
                #expect(hit?.site.name == LaneDropSite.endName,
                        "\(depth) pt under the last row is the end zone (hit: \(hit?.site.name ?? "nothing"))")
            }
            @MainActor func order() -> [String] { rig.structure.sections.map(\.id) }
            for depth in [depths.first!, depths.last!] {
                let zone = try #require(LaneDropProbe.region(
                    at: CGPoint(x: last.midX, y: last.maxY + depth), shelf.book, .navigator),
                    "the end zone at \(depth) pt")
                #expect(zone.accept([rig.structure.chapterDragPayload(walk)]), "the zone takes walk at \(depth) pt")
                await settle(rig, until: { order().last == walk })
                #expect(order().last == walk, "walk dropped \(depth) pt under the last row lands last")
                await rig.structure.moveChapter(walk, before: garden)
                await settle(rig, until: { order().first == walk })
                try #require(order().first == walk, "walk put back first")
            }
        }
    }

    /// **RED ON OLD** (the page's zone starts the column's row gap below the
    /// last card). A point just under the page's last card is the end zone.
    @Test func thePagesEndZoneReachesUpToTheLastRow() async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let last = try #require(
                LaneDropProbe.region(shelf.book, .page, named: LaneDropSite.noteName(shelf.notes[2][1]))).frame
            for depth: CGFloat in [2, 8, 30] {
                let hit = LaneDropProbe.region(at: CGPoint(x: last.midX, y: last.maxY + depth), shelf.book, .page)
                #expect(hit?.site.name == LaneDropSite.endName,
                        "\(depth) pt under the page's last card is the end zone (hit: \(hit?.site.name ?? "nothing"))")
            }
        }
    }
}
