//
//  DeadGatheringFacesTests.swift
//  VariorumTests
//
//  The walk's two faults on a gathering whose rule can never match (VX-1327;
//  notes/plans/vx-1323/stage-windows.md window 8, W-1 and W-2):
//
//  - W-1: the Outline drew the page's sentence in the controls row's width,
//    one line, cut off ("This gathering c…") beside its Delete Gathering…
//    door, in both voices. Read on the mounted face through the empty state's
//    oracle (`BookEmptyStateProbe`): the words as drawn against the same
//    words with no line limit at the same width. RED ON OLD: the drawn line
//    was one line high where the whole sentence needs several.
//  - W-2: Delete Gathering… pressed on the page sent the gathering to the
//    Trash and left the page open as a husk. The door's act (the state doors'
//    perform, which the confirm runs) now tells the book it is gone, and the
//    shell leaves every pane showing it for the Bookcase. RED ON OLD: nothing
//    heard the landed delete, and the pane kept showing the dead book.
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
@Suite("VX-1327 — the dead gathering's page: its sentence whole, its door leaves", .serialized, .leftWindowsLetGo)
struct DeadGatheringFacesTests {
    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// A gathering whose four tags were all deleted — the longest shape of
    /// the sentence ("…tags its rule needs, #alpha-walk, #beta-walk and 2
    /// more, were deleted.").
    private func withDeadGathering(
        voice: ThemeVoice,
        _ body: @MainActor (AppSession, AppDatabase, Reading, ThemeStore) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            // Live uuids: the oracle keys on the gathering's id.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1327))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let tags = try ["alpha-walk", "beta-walk", "gamma-walk", "delta-walk"].map { try ops.createTag(name: $0) }
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.and(tags.map { .tag($0.id) })))
            for tag in tags { try ops.deleteTag(tag.id, removing: .empty) }
            try ops.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            try await body(session, db, gathering, theme)
        }
    }

    // MARK: - W-1

    @Test(arguments: [ThemeVoice.study, .terminal])
    func theOutlineDrawsTheWholeSentence(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withDeadGathering(voice: voice) { session, _, gathering, theme in
            let model = BookViewModel(session: session, readingID: gathering.id)
            let structure = BookStructureModel(session: session, readingID: gathering.id)
            structure.mode = .outline
            let observe = [Task { await model.start() }, Task { await structure.start() }]
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1100, height: 760),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: .aqua)
            let hosting = NSHostingView(rootView: BookView(
                session: session, readingID: gathering.id, model: model, structure: structure)
                .environment(theme))
            hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 760)
            window.contentView = hosting
            window.orderFrontRegardless()
            defer {
                for task in observe { task.cancel() }
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }
            let key = BookEmptyStateProbe.key(gathering.id, face: "outline")
            let expected = "This gathering can never show a note: tags its rule needs, #alpha-walk, #beta-walk "
                + "and 2 more, were deleted."
            var drawn: BookEmptyStateProbe.Drawn?
            var still = 0
            for _ in 0..<250 {
                hosting.layoutSubtreeIfNeeded()
                window.layoutIfNeeded()
                window.displayIfNeeded()
                pump()
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(20))
                if structure.mode != .outline { structure.mode = .outline }
                let now = BookEmptyStateProbe.drawn[key]
                guard theme.settings.voice == voice, let now, now.words == expected, now.whole > 0 else {
                    still = 0
                    continue
                }
                still = now == drawn ? still + 1 : 0
                drawn = now
                if still >= 10 { break }
            }
            let line = try #require(drawn, "(\(voice)) the Outline drew the dead gathering's sentence")
            #expect(line.shown.height >= line.whole - 0.5,
                    "(\(voice)) the sentence is drawn whole, not cut off: drawn \(line.shown), whole \(line.whole)")
            #expect(line.shown.width > 300, "(\(voice)) it is given the page's width, not the controls row's: \(line.shown)")
        }
        #endif
    }

    // MARK: - W-2

    /// The page's door runs the state doors' delete (its confirm's act); when
    /// it lands the book hears it, and the shell sends every pane showing the
    /// book to the Bookcase, leaving other panes alone.
    @Test func aDeleteLandedFromThePagesDoorLeavesThePage() async throws {
        try await withDeadGathering(voice: .study) { session, db, gathering, _ in
            let structure = BookStructureModel(session: session, readingID: gathering.id)
            let workspace = WorkspaceModel()
            workspace.select(.reading(gathering.id))
            workspace.openBeside(.library)
            var heard: [String] = []
            structure.onBookDeleted = { id in
                heard.append(id)
                workspace.booksDeleted([id])
            }
            #expect(await structure.stateDoors.perform(.deleteBook, readingID: gathering.id))
            let row = try await db.read { try Reading.fetchOne($0, key: gathering.id) }
            #expect(row?.deletedAt != nil, "premise: the gathering went to the Trash")
            #expect(heard == [gathering.id], "the book heard its own delete land")
            #expect(workspace.selections[.primary] == .shelf, "the page left for the Bookcase")
            #expect(workspace.panes.contains { workspace.selections[$0] == .library }, "another pane is left alone")
        }
    }
}
