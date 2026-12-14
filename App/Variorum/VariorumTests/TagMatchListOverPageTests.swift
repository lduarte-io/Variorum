//
//  TagMatchListOverPageTests.swift
//  VariorumTests
//
//  **VX-1225 — the inline tag field's match list draws over the page.** Her
//  words (her look, step 13, "h" typed in a note's tag field, only the list's
//  top edge showing): "that looks like a bug - ican't see the tag fill in
//  options." The investigation (`notes/plans/vx-1233/inv-vx-1225.md`)
//  measured the masthead's mechanism: in a Debug build a geometry read
//  applied OUTSIDE `.zIndex(1)` drops the z-index, so the divider and the
//  page draw over the list. A book card's list was cut by its own card.
//
//  ORACLE — the investigation's pixel read, on the real view in the Debug
//  test host: the window drawn (`cacheDisplay`) with the field closed, then
//  open with a match, and the pixels inside the list's LOWER rows (its frame
//  from the DEBUG `TagMatchListProbe`) compared. Where the list draws over
//  the page, its rows' ground, border and words are there and the pixels
//  differ; where the page draws over it (or its card cuts it), that place is
//  exactly what it was with the field closed. One pin per host: the note's
//  masthead in Write and in Takes, and a book card in the Outline.
//
//  RED ON OLD (the tree before the fix): every host's band is unchanged.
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
@Suite("VX-1225 — the tag field's matches draw over the page", .serialized, .leftWindowsLetGo)
struct TagMatchListOverPageTests {
    /// Six tags a typed "h" matches — the list's six rows.
    private static let words = ["harbour", "heron", "hike", "hollow", "home", "husk"]

    private func pump(_ seconds: TimeInterval = 0.03) {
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
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    private func world<T>(
        _ body: @MainActor (AppSession, AppDatabase) async throws -> T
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1225))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            for word in Self.words { _ = try session.operations.createTag(name: word) }
            return try await body(session, db)
        }
    }

    // MARK: - The pixels

    private static func snapshot(_ view: NSView) -> NSBitmapImageRep? {
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    /// The list's lower rows: its lower 55%, inset from its edges — well
    /// under the field, the masthead's divider and a short card's foot.
    private static func lowerRows(_ list: CGRect) -> CGRect {
        CGRect(x: list.minX + 6, y: list.minY + list.height * 0.45,
               width: max(0, list.width - 12), height: max(0, list.height * 0.55 - 4))
    }

    /// How many pixels inside `band` (the view's own top-left space) differ
    /// between the two drawings, of how many.
    private static func differing(
        _ a: NSBitmapImageRep, _ b: NSBitmapImageRep, in band: CGRect, view: NSView
    ) -> (differ: Int, total: Int) {
        let scale = CGFloat(a.pixelsHigh) / view.bounds.height
        func row(_ y: CGFloat) -> Int { Int((view.isFlipped ? y : view.bounds.height - y) * scale) }
        let r0 = max(0, min(row(band.minY), row(band.maxY)))
        let r1 = min(a.pixelsHigh - 1, b.pixelsHigh - 1, max(row(band.minY), row(band.maxY)))
        let x0 = max(0, Int(band.minX * scale))
        let x1 = min(a.pixelsWide - 1, b.pixelsWide - 1, Int(band.maxX * scale))
        guard r0 < r1, x0 < x1 else { return (0, 0) }
        var differ = 0
        var total = 0
        for y in stride(from: r0, through: r1, by: 1) {
            for x in stride(from: x0, through: x1, by: 1) {
                total += 1
                guard let p = a.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB),
                      let q = b.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                let distance = abs(p.redComponent - q.redComponent)
                    + abs(p.greenComponent - q.greenComponent)
                    + abs(p.blueComponent - q.blueComponent)
                if distance > 0.06 { differ += 1 }
            }
        }
        return (differ, total)
    }

    /// Whether a text FIELD holds the keyboard (its field editor) — never
    /// the note's own editor, which is a text view too.
    private func fieldHoldsTheKeyboard(_ window: NSWindow) -> Bool {
        (window.firstResponder as? NSTextView)?.isFieldEditor == true
    }

    /// Types `letters` into the field that holds the keyboard (the tag field
    /// takes it as it opens).
    private func type(_ letters: String, in window: NSWindow) -> Bool {
        guard fieldHoldsTheKeyboard(window), let editor = window.firstResponder as? NSTextView else { return false }
        editor.insertText(letters, replacementRange: NSRange(location: NSNotFound, length: 0))
        return true
    }

    /// The claim, per host: inside the list's lower rows the window's pixels
    /// are the list's, not what stood there with the field closed.
    private func expectListDrawn(
        _ host: String, closed: NSBitmapImageRep, open: NSBitmapImageRep, list: CGRect, view: NSView
    ) {
        let band = Self.lowerRows(list)
        let (differ, total) = Self.differing(open, closed, in: band, view: view)
        let share = total == 0 ? 0 : Double(differ) / Double(total)
        print("VX-1225 LIST (\(host)): list \(list) band \(band) differing \(differ) of \(total) (\(String(format: "%.3f", share)))")
        #expect(total > 200, "(\(host)) the band is a real place on the window")
        #expect(share >= 0.02, """
            (\(host)) inside the list's lower rows the pixels are the list's — \(differ) of \(total) differ \
            from the window with the field closed; none differing means the page (or a card) drew over it
            """)
    }

    // MARK: - The note's masthead (Write, Takes)

    private func withMountedNote(
        mode: PostMode,
        _ body: @MainActor (AppSession, String, NSWindow, NSView) async throws -> Void
    ) async throws {
        try await world { session, _ in
            let post = try session.operations.createPost(title: "a short note")
            _ = try session.operations.newBlock(in: post.id, text: "a line.")
            NoteMemoryDefaults.store.set(mode.rawValue, forKey: "postMode.\(post.id)")
            try await withAdoptedTheme(session: session) { store in
                store.setVoice(.terminal)
                let window = NSWindow(
                    contentRect: NSRect(x: 80, y: 80, width: 1100, height: 750),
                    styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                defer {
                    window.orderOut(nil)
                    window.close()
                    NoteMemoryDefaults.store.removeObject(forKey: "postMode.\(post.id)")
                    TagMatchListProbe.forgetAll()
                }
                let hosting = NSHostingView(
                    rootView: PostDetailView(session: session, postID: post.id).environment(store))
                hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 750)
                window.contentView = hosting
                window.makeKeyAndOrderFront(nil)
                await settle(window, hosting, until: { session.commandRouter.activePostID == post.id })
                await settle(window, hosting, maxTurns: 20)
                try await body(session, post.id, window, hosting)
            }
        }
    }

    private func mastheadListIsDrawnOverThePage(mode: PostMode) async throws {
        try await withMountedNote(mode: mode) { session, _, window, hosting in
            let scope = session.debugProbeScope
            let closed = try #require(Self.snapshot(hosting), "the window drew")
            try #require(session.commandRouter.requestTagField(), "the masthead's field opened")
            await settle(window, hosting, until: { fieldHoldsTheKeyboard(window) })
            try #require(type("h", in: window), "the field holds the keyboard")
            await settle(window, hosting, until: { (TagMatchListProbe.frame(scope)?.height ?? 0) > 100 })
            // The field slides in (its transition); the list's frame is read
            // once the window has settled, from the same state as the drawing.
            await settle(window, hosting, maxTurns: 10)
            let list = try #require(TagMatchListProbe.frame(scope), "the match list is drawn")
            let open = try #require(Self.snapshot(hosting))
            expectListDrawn("masthead, \(mode.rawValue)", closed: closed, open: open, list: list, view: hosting)
        }
    }

    /// **The note's masthead, Write** — the page under the list is the
    /// editor's. RED ON OLD: the DEBUG geometry read outside `.zIndex(1)`
    /// drops the masthead's lift; the band is the page, unchanged.
    @Test func inANotesMastheadInWriteTheMatchesDrawOverThePage() async throws {
        try await mastheadListIsDrawnOverThePage(mode: .write)
    }

    /// **The note's masthead, Takes** — no AppKit editor under it: the same
    /// claim over the board. RED ON OLD as in Write.
    @Test func inANotesMastheadInTakesTheMatchesDrawOverTheBoard() async throws {
        try await mastheadListIsDrawnOverThePage(mode: .takes)
    }

    // MARK: - A book card (the Outline)

    /// **A book card's "+" field** — three short notes in a book, tags shown,
    /// the first card's field open with "h" typed: its six matches hang past
    /// the card's foot, over the card below. RED ON OLD: the card cut the list
    /// at its own rounded edge, so the band is the next card, unchanged.
    @Test func onABookCardTheMatchesDrawOverTheCardsBelow() async throws {
        try await world { session, db in
            let ops = session.operations
            let book = try ops.createReading(name: "a short book", kind: .book)
            var notes: [String] = []
            for title in ["first", "second", "third", "fourth"] {
                let note = try ops.createPost(title: title)
                _ = try ops.addPostToReading(note.id, to: book.id)
                notes.append(note.id)
            }
            let model = BookViewModel(session: session, readingID: book.id)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: book.id) })
            let structure = BookStructureModel(session: session, readingID: book.id)
            structure.adopt(.init(
                reading: try await db.read { try Queries.reading($0, id: book.id) },
                sections: [], deletedSections: [], assignments: [:]))
            let suite = "TagMatchListOverPageTests.\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let tags = BookCardTagsModel(readingID: book.id, defaults: defaults)
            tags.setPosition(.allTags)
            tags.adopt(try await db.read { [notes] in
                try BookCardTagsModel.fetch($0, postIDs: notes, wingID: "", ruleTagIDs: [])
            })

            let scope = "book-card-\(UUID().uuidString)"
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1100, height: 760),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: book.id, model: model,
                    structure: structure, cardTags: tags)
                    .debugProbeScope(scope))
            hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 760)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
                TagMatchListProbe.forgetAll()
            }
            await settle(window, hosting, maxTurns: 40)
            let closed = try #require(Self.snapshot(hosting), "the window drew")

            tags.fieldPostID = notes[0]
            await settle(window, hosting, until: { fieldHoldsTheKeyboard(window) })
            try #require(type("h", in: window), "the card's field holds the keyboard")
            await settle(window, hosting, until: { (TagMatchListProbe.frame(scope)?.height ?? 0) > 100 })
            await settle(window, hosting, maxTurns: 10)
            let list = try #require(TagMatchListProbe.frame(scope), "the match list is drawn")
            let open = try #require(Self.snapshot(hosting))
            expectListDrawn("book card", closed: closed, open: open, list: list, view: hosting)
        }
    }
}
