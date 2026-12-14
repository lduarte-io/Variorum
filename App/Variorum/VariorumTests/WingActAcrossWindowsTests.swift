//
//  WingActAcrossWindowsTests.swift
//  VariorumTests (Mac)
//
//  **A wing act from Settings ▸ Wings re-asks the main window's one-shot wing
//  reads.** The Settings window holds its own wings brain, so Move
//  Everything… from a card bumped THAT brain's act count, while the main
//  window's sidebar keyed its one-shot reads (the Open rows' cross-wing mark,
//  the note rows' Move/Copy to Wing doors) on its OWN brain's count — and the
//  move changes no `wing` row, so nothing else re-asked them: an Open row of a
//  note that moved kept naming the wing it left. The act count is the
//  session's now (`WingState.actGeneration`), read by every window's brain.
//  RED ON OLD — its one revert: in `WingsModel`, `var actGeneration: Int {
//  session.wing.actGeneration }` → `var actGeneration: Int { 0 }` (each brain's
//  count no longer reaches the other window's reads).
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
@Suite("VX-1088 — a wing act from Settings ▸ Wings re-asks the main window's wing reads",
       .serialized, .leftWindowsLetGo)
struct WingActAcrossWindowsTests {
    private func withMountedWorld<T>(
        _ body: @MainActor (AppSession) async throws -> T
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1088))
        } operation: { @MainActor in
            try await body(AppSession(database: db))
        }
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.01))
    }

    private func poll(_ condition: () -> Bool) async -> Bool {
        for _ in 0..<300 {
            if condition() { return true }
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    /// A note in Work, open in the main window while she stands in Home: its
    /// row names Work. Settings ▸ Wings' own brain moves everything in Work
    /// to Home: the row names no wing (the note is Home's now).
    @Test func moveEverythingFromSettingsRedrawsTheMainWindowsOpenRow() async throws {
        try await withMountedWorld { session in
            let ops = session.operations
            let work = try ops.createWing(name: "Work")
            let away = try ops.createPost(title: "away note", wingId: work.id)
            let workspace = WorkspaceModel()
            workspace.visit(.post(away.id))
            workspace.select(.library)
            let stars = StarsModel(session: session)
            let observing = Task { await stars.start() }
            defer { observing.cancel() }
            let wings = WingsModel(session: session)
            let tracking = Task { await wings.track() }
            defer { tracking.cancel() }
            let theme = ThemeStore(session: session)
            SidebarGeometry.forgetSections(for: workspace)
            defer { SidebarGeometry.forgetSections(for: workspace) }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 230, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            window.contentView = NSHostingView(rootView: SidebarView(
                session: session, model: LibraryViewModel(session: session),
                pool: PoolViewModel(session: session), workspace: workspace, stars: stars,
                selection: Binding(
                    get: { workspace.selections[workspace.focusedPane] },
                    set: { picked in if let picked { workspace.select(picked) } }),
                wings: wings)
                .frame(width: 230)
                .environment(theme))
            window.makeKeyAndOrderFront(nil)
            let key = SidebarGeometry.bodyKey(for: workspace)
            #expect(await poll { SidebarGeometry.openRowWingNames[key]?[away.id] == "Work" },
                    "the premise: the row names Work — \(String(describing: SidebarGeometry.openRowWingNames[key]))")
            #expect(session.wing.currentID == "", "the premise: she stands in Home")

            // Settings ▸ Wings' own brain — not the main window's.
            let settings = AppSettingsView.paneWings(session: session)
            await settings.load()
            let ask = try #require(await settings.contentsMoveAsk(from: work.id, to: ""))
            await settings.moveContents(ask)
            let landed = try await session.database.read { try Queries.effectiveWing($0, ofPost: away.id) }
            #expect(landed == "", "the premise: the note is Home's now")

            #expect(await poll { SidebarGeometry.openRowWingNames[key]?[away.id] == nil },
                    "the row names no wing — \(String(describing: SidebarGeometry.openRowWingNames[key]))")
        }
    }
}
