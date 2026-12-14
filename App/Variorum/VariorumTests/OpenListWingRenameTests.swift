//
//  OpenListWingRenameTests.swift
//  VariorumTests (Mac)
//
//  VX-1222 — after a wing is renamed, the sidebar's Open list names it by its
//  new name. The cross-wing indicator's read is one-shot, keyed on the rows,
//  the wing she stands in and the window's wing acts — none of which a rename
//  changes — so it kept the old name; the sighting was the wire's
//  `rename_wing`, and a rename arriving by sync takes the same road. The
//  indicator now draws the name the window's wings model holds (it tracks the
//  `wing` table).
//
//  RED ON OLD, by behavioural revert (the record names it): make
//  `SidebarView.openRowWingName` return the read's name (`return read`) — the
//  row keeps "Work".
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
@Suite("VX-1222 — the Open list names a renamed wing by its new name", .serialized, .leftWindowsLetGo)
struct OpenListWingRenameTests {
    private func withMountedWorld<T>(
        _ body: @MainActor (AppSession, AppDatabase) async throws -> T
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1222))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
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

    /// A note in Work, open while she stands in Home: its row names Work. The
    /// wing is renamed by a write that does not pass through the window's
    /// wings model (the road a sync apply and the wire's `rename_wing` take):
    /// the row names the new name.
    @Test func aRenameFromAnyRoadRedrawsTheRowsWingName() async throws {
        try await withMountedWorld { session, _ in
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

            try ops.renameWing(work.id, to: "Atelier")
            #expect(await poll { SidebarGeometry.openRowWingNames[key]?[away.id] == "Atelier" },
                    "the row names the new name — \(String(describing: SidebarGeometry.openRowWingNames[key]))")
        }
    }
}
