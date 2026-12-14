//
//  ChapterDropLineTests.swift
//  VariorumTests
//
//  **A chapter heading's lit line shows where the thing in flight lands
//  (R-1233-13, the lanes' rule — R-1151-12 — carried to chapters).** A NOTE
//  dropped on a chapter's heading joins that chapter at its top
//  (`BookStructureModel.postDropPlan`'s `.chapter` arm, in a hand-ordered
//  book); a line drawn at the TOP of the heading's reach stood under the
//  previous chapter's last note and read as "the end of the chapter above".
//  So for a note in flight the line hangs just under the chapter's own name;
//  for a CHAPTER in flight (the chapters' own reorder — it lands before this
//  heading) the line stays where the chapter would go.
//
//  THE ORACLE, per face (the page · the navigator): light a chapter
//  heading's target the way a drag does (its hover act, with the thing in
//  flight recorded where its payload is made) and read where its line draws
//  (`LaneDropProbe.line`, the lane headings' oracle — one drop target serves
//  both). RED ON OLD (every chapter heading's line at the top of its target,
//  whatever was in flight): the note's claims. The chapter's are guards,
//  green on both sides.
//
//  A SwiftUI `dropDestination` cannot be driven by a synthetic drag in this
//  host (`EmptyLaneDropTests`' note), so the hover and the drop are the
//  target's own acts, read through the DEBUG oracle.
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
@Suite("R-1233-13 — a chapter heading's lit line shows where the thing in flight lands", .serialized, .leftWindowsLetGo)
struct ChapterDropLineTests {
    /// A hand-ordered book: chapters walk · garden · harbour, two notes each.
    struct Shelf {
        let session: AppSession
        let db: AppDatabase
        let book: String
        let chapters: [String]
        let notes: [[String]]
    }

    @MainActor
    struct Rig {
        let model: BookViewModel
        let structure: BookStructureModel
        let window: NSWindow
        let hosting: NSView
        let observe: [Task<Void, Never>]

        func close() {
            for task in observe { task.cancel() }
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
    }

    private func withShelf<T>(_ body: @MainActor (Shelf) async throws -> T) async throws -> T {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1228))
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
            return try await body(Shelf(
                session: session, db: db, book: book.id, chapters: chapters, notes: notes))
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
        let rig = Rig(model: model, structure: structure, window: window, hosting: hosting, observe: observe)
        await settle(rig, until: { structure.chaptersActive && structure.mode == .outline })
        try #require(structure.chaptersActive, "the premise: the three chapters are read")
        structure.mode = .outline
        return rig
    }

    /// Lights the chapter heading `sectionID` on `face` the way a drag's
    /// arrival does, reads where its line draws, then lets the drag leave.
    private func litLine(
        _ rig: Rig, _ book: String, _ face: LaneDropSite.Face, _ sectionID: String
    ) async throws -> (target: CGRect, line: CGRect) {
        let region = try #require(
            LaneDropProbe.region(book, face, named: sectionID), "the chapter heading stands on the \(face)")
        region.targeted(true)
        await settle(rig, until: { LaneDropProbe.line(book, face, named: sectionID) != nil })
        let line = try #require(
            LaneDropProbe.line(book, face, named: sectionID), "the heading's line draws while it is lit")
        let target = LaneDropProbe.region(book, face, named: sectionID)?.frame ?? region.frame
        print("R-1233-13 LINE (\(face.rawValue)): target", target, "· line", line)
        region.targeted(false)
        await settle(rig, until: { LaneDropProbe.line(book, face, named: sectionID) == nil })
        return (target, line)
    }

    /// The note's claim: the line hangs from the heading's foot — under the
    /// chapter's name — never above it.
    private func expectUnderTheName(_ lit: (target: CGRect, line: CGRect), _ what: String) {
        #expect(lit.line.minY >= lit.target.maxY - 0.5,
                "\(what): a note's lit line stands under the chapter's name, not above it (line top \(lit.line.minY), heading foot \(lit.target.maxY))")
        #expect(lit.line.minY <= lit.target.maxY + 1,
                "\(what): a note's lit line hangs from the heading's foot (line top \(lit.line.minY), heading foot \(lit.target.maxY))")
    }

    /// The chapter's guard: the line stands at the top of the heading's
    /// reach, where the chapter would land.
    private func expectBeforeTheHeading(_ lit: (target: CGRect, line: CGRect), _ what: String) {
        #expect(abs(lit.line.minY - lit.target.minY) <= 0.5,
                "\(what): a chapter's lit line stands at the top of the heading's reach (line top \(lit.line.minY), target top \(lit.target.minY))")
    }

    /// **RED ON OLD — the page.** A walk note in flight over garden's heading
    /// and harbour's: each line under that chapter's name. A chapter in flight
    /// (harbour) over walk's and garden's headings: each line at the top of
    /// the heading's reach (the guard).
    @Test func onThePageANotesLineStandsUnderTheChaptersName() async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let book = shelf.book
            await settle(rig, until: {
                shelf.chapters.allSatisfy { (LaneDropProbe.region(book, .page, named: $0)?.frame.height ?? 0) > 0 }
            })

            _ = rig.structure.postDragPayload(shelf.notes[0][0])
            expectUnderTheName(try await litLine(rig, book, .page, shelf.chapters[1]), "garden, a walk note in flight")
            expectUnderTheName(try await litLine(rig, book, .page, shelf.chapters[2]), "harbour, a walk note in flight")

            // Harbour moves before either heading (walk right before garden
            // would be its own place, which lights nothing — `BookDropFaceTests`).
            _ = rig.structure.chapterDragPayload(shelf.chapters[2])
            expectBeforeTheHeading(try await litLine(rig, book, .page, shelf.chapters[0]), "walk, harbour in flight")
            expectBeforeTheHeading(try await litLine(rig, book, .page, shelf.chapters[1]), "garden, harbour in flight")
        }
    }

    /// **RED ON OLD — the navigator.** The same on a chapter's navigator row.
    @Test func inTheNavigatorANotesLineStandsUnderTheChaptersName() async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let book = shelf.book
            await settle(rig, until: {
                shelf.chapters.allSatisfy {
                    (LaneDropProbe.region(book, .navigator, named: $0)?.frame.height ?? 0) > 0
                }
            })

            _ = rig.structure.postDragPayload(shelf.notes[0][0])
            expectUnderTheName(try await litLine(rig, book, .navigator, shelf.chapters[1]), "garden's row, a walk note in flight")
            expectUnderTheName(try await litLine(rig, book, .navigator, shelf.chapters[2]), "harbour's row, a walk note in flight")

            _ = rig.structure.chapterDragPayload(shelf.chapters[2])
            expectBeforeTheHeading(try await litLine(rig, book, .navigator, shelf.chapters[1]), "garden's row, harbour in flight")
        }
    }

    /// **The landing the line points at — a guard, green on both sides (the
    /// drop's landing is unchanged).** A walk note dropped on garden's heading
    /// (the target's own drop act) joins garden at its top in this
    /// hand-ordered book — right under the name, where the line hangs.
    @Test func aNoteDroppedOnAChaptersHeadingJoinsItAtItsTop() async throws {
        try await withShelf { shelf in
            let rig = try await mount(shelf)
            defer { rig.close() }
            let book = shelf.book
            await settle(rig, until: { (LaneDropProbe.region(book, .page, named: shelf.chapters[1])?.frame.height ?? 0) > 0 })
            let region = try #require(LaneDropProbe.region(book, .page, named: shelf.chapters[1]), "garden's heading")
            let note = shelf.notes[0][0]
            let payload = rig.structure.postDragPayload(note)
            #expect(region.accept([payload]), "the heading takes a note's drop")
            @MainActor func gardenFirst() -> String? {
                rig.structure.grouped(entries: rig.model.entries)
                    .first { $0.section?.id == shelf.chapters[1] }?.entries.first?.postID
            }
            await settle(rig, until: { gardenFirst() == note })
            #expect(gardenFirst() == note, "the walk note now stands first in garden")
            #expect(rig.structure.inFlight == nil, "the drop ended the flight")
        }
    }
}
