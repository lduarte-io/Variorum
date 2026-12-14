//
//  BookPanelDropLineTests.swift
//  VariorumTests
//
//  **The Book Panel's drags light only where the drop acts, exactly where
//  the thing will land** (R-1233-18; the sweep's suspect 6, VX-1276, and
//  VX-1228's class carried to the panel — R-1233-13). The panel's line
//  follows the book's one rule (`BookDropLine`, through
//  `BookPanelBrain.dropLine`): a note held over a chapter row lights under
//  the chapter's name (it joins the chapter at its top), never above the
//  row; a note's own row and the row after it light nothing; a chapter held
//  over a note's row lights the boundary it lands at.
//
//  THE ORACLE: each row's own hover act and where its lit line draws
//  (`BookPanelDropProbe` — the closures a real drag calls). RED ON OLD: every
//  claim but the guards — the old panel lit a line above every row it was
//  held over, for every drag.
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
@Suite("R-1233-18 — the Book Panel's drags light only where the drop acts", .serialized, .leftWindowsLetGo)
struct BookPanelDropLineTests {
    /// A hand-ordered book — walk · garden · harbour, two notes each — and
    /// its panel, open beside walk's first note.
    private func withPanel(
        _ body: @MainActor (_ model: BookPanelModel, _ chapters: [String], _ notes: [[String]],
                            _ settle: @MainActor (_ until: () -> Bool) async -> Void) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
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
                    try ops.addPostToReading(post.id, to: book.id)
                    try ops.assignPostToSection(post.id, in: book.id, section: chapter)
                    ids.append(post.id)
                }
                notes.append(ids)
            }
            let open = notes[0][0]
            let membership = NoteMembershipModel()
            let model = BookPanelModel(session: session, postID: open)
            let track = Task { await membership.track(session: session, postID: open) }
            let contents = Task { await model.observe(bookID: book.id) }
            defer { track.cancel(); contents.cancel() }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 340, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer { window.orderOut(nil); window.close() }
            let hosting = NSHostingView(rootView: BookPanelView(
                session: session, postID: open, membership: membership, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 340, height: 700)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            @MainActor func settle(_ until: () -> Bool) async {
                for _ in 0..<150 {
                    hosting.layoutSubtreeIfNeeded()
                    window.displayIfNeeded()
                    try? await Task.sleep(for: .milliseconds(30))
                    if until() { return }
                }
            }
            let rows = chapters.map(BookPanelBrain.Line.chapterID) + notes.flatMap { $0 }.map(BookPanelBrain.Line.noteID)
            await settle { rows.allSatisfy { (BookPanelDropProbe.regions[$0]?.frame.height ?? 0) > 0 } }
            try #require(rows.allSatisfy { BookPanelDropProbe.regions[$0] != nil }, "the panel's rows stand")
            try await body(model, chapters, notes, settle)
        }
    }

    /// Hovers the row `lineID` the way a drag's arrival does and returns the
    /// lit lines' names — waiting for `expect`, or a short while when nothing
    /// should light — then lets the drag leave.
    private func lit(
        _ lineID: String, expect: String?, _ settle: @MainActor (_ until: () -> Bool) async -> Void
    ) async throws -> Set<String> {
        let region = try #require(BookPanelDropProbe.regions[lineID], "\(lineID) stands")
        region.targeted(true)
        if let expect {
            await settle { BookPanelDropProbe.lines[expect] != nil }
        } else {
            var turns = 0
            await settle { turns += 1; return turns > 12 }
        }
        let names = Set(BookPanelDropProbe.lines.keys)
        region.targeted(false)
        await settle { BookPanelDropProbe.lines.isEmpty }
        return names
    }

    private static func above(_ lineID: String) -> String { BookPanelDropProbe.lineName(above: lineID) }
    private static func below(_ lineID: String) -> String { BookPanelDropProbe.lineName(below: lineID) }

    /// **RED ON OLD — D2's class.** A walk note held over garden's chapter
    /// row lights UNDER the chapter's name (it joins garden at its top), not
    /// above the row (where it read as "the end of walk").
    @Test func aNoteOverAChapterRowLightsUnderTheChaptersName() async throws {
        try await withPanel { model, chapters, notes, settle in
            let garden = BookPanelBrain.Line.chapterID(chapters[1])
            _ = model.dragToken(.note(notes[0][1]))
            let lines = try await lit(garden, expect: Self.below(garden), settle)
            #expect(lines == [Self.below(garden)], "one line, under garden's name (lit: \(lines.sorted()))")
        }
    }

    /// **RED ON OLD — suspect 6.** A garden note over its own row and the row
    /// after it lights nothing; over harbour's first note, above that row.
    /// A note already first in garden lights nothing over garden's row.
    @Test func aNoteLightsNothingWhereTheDropChangesNothing() async throws {
        try await withPanel { model, chapters, notes, settle in
            let (g0, g1, h0) = (notes[1][0], notes[1][1], notes[2][0])
            _ = model.dragToken(.note(g0))
            var lines = try await lit(BookPanelBrain.Line.noteID(g0), expect: nil, settle)
            #expect(lines.isEmpty, "its own row lights nothing (lit: \(lines.sorted()))")
            lines = try await lit(BookPanelBrain.Line.noteID(g1), expect: nil, settle)
            #expect(lines.isEmpty, "the row after it lights nothing (lit: \(lines.sorted()))")
            lines = try await lit(BookPanelBrain.Line.chapterID(chapters[1]), expect: nil, settle)
            #expect(lines.isEmpty, "already first in garden: its row lights nothing (lit: \(lines.sorted()))")
            let target = BookPanelBrain.Line.noteID(h0)
            lines = try await lit(target, expect: Self.above(target), settle)
            #expect(lines == [Self.above(target)], "another chapter's row: above it (lit: \(lines.sorted()))")
        }
    }

    /// **RED ON OLD — suspect 3's class in the panel.** Harbour held over
    /// walk's first note lights above walk's chapter row (it lands before
    /// walk); over its own chapter row nothing; walk over harbour's last
    /// note lights under the last row (it lands last).
    @Test func aChapterOverANotesRowLightsTheBoundaryItLandsAt() async throws {
        try await withPanel { model, chapters, notes, settle in
            let walk = BookPanelBrain.Line.chapterID(chapters[0])
            let harbour = BookPanelBrain.Line.chapterID(chapters[2])
            _ = model.dragToken(.chapter(chapters[2]))
            var lines = try await lit(BookPanelBrain.Line.noteID(notes[0][0]), expect: Self.above(walk), settle)
            #expect(lines == [Self.above(walk)], "above walk's row, where harbour lands (lit: \(lines.sorted()))")
            lines = try await lit(harbour, expect: nil, settle)
            #expect(lines.isEmpty, "harbour over its own row lights nothing (lit: \(lines.sorted()))")

            _ = model.dragToken(.chapter(chapters[0]))
            let last = BookPanelBrain.Line.noteID(notes[2][1])
            lines = try await lit(last, expect: Self.below(last), settle)
            #expect(lines == [Self.below(last)], "under the last row, where walk lands (lit: \(lines.sorted()))")
        }
    }

    /// The guard on the landing the D2 line points at — green on both sides
    /// (the drop is unchanged): the panel's own drop act files a walk note
    /// at garden's top.
    @Test func aNoteDroppedOnAChapterRowJoinsItAtItsTop() async throws {
        try await withPanel { model, chapters, notes, settle in
            let garden = try #require(BookPanelDropProbe.regions[BookPanelBrain.Line.chapterID(chapters[1])])
            let note = notes[0][1]
            _ = model.dragToken(.note(note))
            garden.accept(.note(note))
            @MainActor func gardenFirst() -> String? {
                guard let book = model.snapshot?.reading?.id else { return nil }
                return model.groups(for: book).first { $0.section?.id == chapters[1] }?.entries.first?.postID
            }
            await settle { gardenFirst() == note }
            #expect(gardenFirst() == note, "the walk note now stands first in garden")
            #expect(model.inFlight == nil, "the drop ended the flight")
        }
    }
}
