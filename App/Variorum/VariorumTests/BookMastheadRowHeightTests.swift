//
//  BookMastheadRowHeightTests.swift
//  VariorumTests
//
//  **VX-1106 — the book's mode row sits at one height in every mode** (her
//  report: "the distance of those 5 options from the top bar is changing when i
//  move between options, and it should not … it's differently only in index").
//
//  THE TRACE (by reading): the masthead (`BookView.bookMasthead`) is a bare
//  `@ViewBuilder` — its title line, mode row, look doors, Read's controls, the
//  Index grouping control and the state chip are several views, not one. Beside
//  every mode but Index it is composed into the navigator's
//  `VStack(spacing: 6)`, so those children stand 6 pt apart. In Index the
//  navigator steps aside and the Index column hosts the masthead as
//  `masthead().padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 8)`
//  — and a modifier on a multi-view builder applies to EACH view: every child
//  wore its own 12 pt above and 8 pt below, so the row stood 8 + 12 = 20 pt
//  under the title line instead of 6 (14 pt lower — her "about 13").
//
//  THE CLAIM, where she sees it: the mode row's distance under the book's title
//  line is ONE value across the five modes, in both voices, at the default
//  window and with the columns at their floors and the dial wrapped below the
//  modes; within a voice and a width the row's own top is one value too; and a
//  switch never draws the row at another height on the way. The oracle is the
//  masthead probe's two rectangles (`BookMastheadProbe`, DEBUG).
//
//  RED ON OLD: committed with the probe ALONE (a pins-only tree) — Index's row
//  stands 14 pt lower there.
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withRowBook(
    voice: ThemeVoice,
    _ body: @MainActor (_ session: AppSession, _ readingID: String, _ model: BookViewModel,
                        _ structure: BookStructureModel, _ theme: ThemeStore) async throws -> Void
) async throws {
    let db = try AppDatabase.inMemory()
    try await withDependencies {
        $0.database = db
        // The LIVE generator (the masthead suite's reason): parallel suites
        // mounting books must never share a probe key.
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1106))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let reading = try session.operations.createReading(name: "harbour notebook", kind: .book)
        var entries: [Queries.ReadingEntry] = []
        for n in 0..<3 {
            let post = try session.operations.createPost(title: "note \(n) on the harbour")
            _ = try session.operations.newBlock(in: post.id, text: "A line of prose in note \(n).")
            try session.operations.addPostToReading(post.id, to: reading.id)
            entries.append(Queries.ReadingEntry(
                postID: post.id, title: "note \(n) on the harbour", entryDate: nil, sectionPath: nil))
        }
        try session.operations.setThemeVoice(voice)
        let theme = ThemeStore(session: session)
        let observing = Task { await theme.start() }
        defer { observing.cancel() }
        let model = BookViewModel(session: session, readingID: reading.id)
        await model.adopt(entries)
        let structure = BookStructureModel(session: session, readingID: reading.id)
        structure.adopt(.init(
            reading: try await db.read { [id = reading.id] in try Queries.reading($0, id: id) },
            sections: [], deletedSections: [], assignments: [:]))
        structure.mode = .outline
        try await body(session, reading.id, model, structure, theme)
    }
}

@MainActor
@Suite("VX-1106 — the book's mode row sits at one height in every mode", .serialized, .leftWindowsLetGo)
struct BookMastheadRowHeightTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(_ window: NSWindow, _ hosting: NSView, turns: Int = 12, until done: () -> Bool = { false }) async {
        for _ in 0..<turns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump(0.02)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if done() { return }
        }
    }

    /// The two remembered column widths, put back as found (the test host is
    /// the dev-store app — its defaults are real): at their floors when
    /// `narrow` (the masthead suite's `withColumnsAtTheirFloors`), as found
    /// otherwise.
    private func withColumns<T>(narrow: Bool, _ body: () async throws -> T) async rethrows -> T {
        let defaults = UserDefaults.standard
        let navigator = defaults.object(forKey: BookNavigatorLayout.widthKey)
        let index = defaults.object(forKey: BookIndexColumn.widthKey)
        defer {
            if let navigator { defaults.set(navigator, forKey: BookNavigatorLayout.widthKey) }
            else { defaults.removeObject(forKey: BookNavigatorLayout.widthKey) }
            if let index { defaults.set(index, forKey: BookIndexColumn.widthKey) }
            else { defaults.removeObject(forKey: BookIndexColumn.widthKey) }
        }
        if narrow {
            defaults.set(Double(BookNavigatorLayout.minimumWidth), forKey: BookNavigatorLayout.widthKey)
            defaults.set(Double(BookIndexColumn.minimumWidth), forKey: BookIndexColumn.widthKey)
        }
        return try await body()
    }

    #if DEBUG
    /// One measurement: the row's distance under the title line, and its top.
    private struct RowReading: CustomStringConvertible {
        var step: String
        var gap: CGFloat
        var top: CGFloat
        var tops: [CGFloat]
        var description: String {
            "\(step): gap \(Int((gap * 2).rounded()) / 2) top \(Int(top.rounded())) path \(tops.map { Int($0.rounded()) })"
        }
    }

    private func read(_ readingID: String, step: String) -> RowReading? {
        guard let title = BookMastheadProbe.titleLineFrames[readingID],
              let row = BookMastheadProbe.modeRowFrames[readingID] else { return nil }
        return RowReading(
            step: step, gap: row.minY - title.maxY, top: row.minY,
            tops: BookMastheadProbe.modeRowTops[readingID] ?? [])
    }
    #endif

    /// **RED ON OLD — VX-1106.** Every mode, both voices, the default window
    /// and the columns at their floors with the dial wrapped: the row's gap
    /// under the title line is one value; its top is one value per width; no
    /// switch draws it anywhere else on the way.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func theModeRowSitsAtOneHeightInEveryMode(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withRowBook(voice: voice) { session, readingID, model, structure, theme in
            var gaps: [RowReading] = []
            var wrong: [String] = []
            for narrow in [false, true] {
                try await withColumns(narrow: narrow) {
                    BookMastheadProbe.reset(readingID)
                    structure.mode = .outline
                    // The narrow arm wraps the dial below the modes: the widest
                    // face (a look — R3-2's "Major revision ↓").
                    model.viewOrder = narrow
                        ? Queries.ReadingOrder(field: .lastMajorRevision, direction: .desc) : nil
                    let window = NSWindow(
                        contentRect: NSRect(x: 80, y: 80, width: 1100, height: 700),
                        styleMask: [.titled], backing: .buffered, defer: false)
                    window.isReleasedWhenClosed = false
                    window.appearance = NSAppearance(named: .aqua)
                    let hosting = NSHostingView(rootView: BookView(
                        session: session, readingID: readingID, model: model, structure: structure)
                        .environment(theme))
                    hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
                    window.contentView = hosting
                    window.orderFrontRegardless()
                    defer {
                        window.orderOut(nil)
                        window.contentView = nil
                        window.close()
                        BookMastheadProbe.reset(readingID)
                    }
                    await settle(window, hosting, turns: 40, until: {
                        theme.settings.voice == voice && read(readingID, step: "mount") != nil
                    })
                    await settle(window, hosting, turns: 4)
                    let width = narrow ? "at the floors" : "default"
                    if narrow {
                        let placed = try #require(BookMastheadProbe.placed[readingID], "the row placed")
                        try #require(placed.arrangement.widthClass == .twoLines,
                                     "\(voice) \(width): the premise — the dial wraps below the modes")
                    }
                    var tops: [CGFloat] = []
                    let mode = try #require(BookOutlineGeometry.modeDoors[readingID], "the book's mode door")
                    for step in [BookStructureModel.ViewMode.list, .index, .spread, .read, .outline, .index, .outline] {
                        BookMastheadProbe.forgetRowTops(readingID)
                        // The tabs' own act (`switchMode`).
                        mode(step)
                        await settle(window, hosting, turns: 14)
                        guard let now = read(readingID, step: "\(voice) \(width) \(step)") else {
                            wrong.append("\(voice) \(width) \(step): no masthead measured")
                            continue
                        }
                        gaps.append(now)
                        tops.append(now.top)
                        // On the way: every top the row reported since the
                        // switch is the one it settled at.
                        if let away = now.tops.first(where: { abs($0 - now.top) > 0.5 }) {
                            wrong.append("\(now.step): the row passed through top \(away) on the way to \(now.top)")
                        }
                    }
                    if let first = tops.first, let off = tops.first(where: { abs($0 - first) > 0.5 }) {
                        wrong.append("\(voice) \(width): the row's top moved between modes (\(first) vs \(off))")
                    }
                }
            }
            print("VX-1106 ROW (\(voice)):", gaps.map(\.description).joined(separator: " | "))
            if let first = gaps.first {
                for reading in gaps where abs(reading.gap - first.gap) > 0.5 {
                    wrong.append("\(reading.step): the row stands \(reading.gap) pt under the title line, not \(first.gap)")
                }
            }
            #expect(!gaps.isEmpty, "\(voice): the masthead was measured")
            #expect(wrong.isEmpty, "\(voice): \(wrong.prefix(6))")
        }
        #endif
    }
}
