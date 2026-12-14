//
//  WingsPaneHoldsReadTests.swift
//  VariorumTests (Mac)
//
//  **A reorder in Settings ▸ Wings reads nothing the wings hold** (P1). What
//  each card holds is the delete ask's own count (`Queries.wingContents`), a
//  count over the wing's notes — so the pane reads it once as it appears and
//  again after a wing act, never because her ORDER changed. The read was
//  keyed on the wings in her order, so every drag, Move Up and Move Down
//  re-ran one whole-wing count per wing, each unchanged.
//  RED ON OLD — its one revert: in `WingsPane.holdsKey`, drop `.sorted()`
//  (`rows.map(\.id).sorted().joined(…)` → `rows.map(\.id).joined(…)`).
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
private func withHoldsWorld(_ body: @MainActor (AppSession) async throws -> Void) async throws {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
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

@MainActor
@Suite("VX-1088 — Settings ▸ Wings: a reorder reads nothing the wings hold",
       .serialized, .leftWindowsLetGo)
struct WingsPaneHoldsReadTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// The pane at the Settings window's detail width.
    private func mount<V: View>(_ view: V) -> (NSWindow, NSView) {
        let size = NSSize(width: AppSettingsView.detailWidth, height: 760)
        let window = NSWindow(
            contentRect: NSRect(origin: NSPoint(x: 40, y: 40), size: size),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: view)
        hosting.frame = NSRect(origin: .zero, size: size)
        window.contentView = hosting
        window.orderFrontRegardless()
        return (window, hosting)
    }

    private func unmount(_ window: NSWindow) {
        window.orderOut(nil)
        window.close()
        pump()
    }

    /// Lets layout, tasks and observations deliver until `condition` holds.
    private func settle(_ host: NSView, until condition: () -> Bool, turns: Int = 200) async {
        for _ in 0..<turns {
            host.layoutSubtreeIfNeeded()
            host.window?.displayIfNeeded()
            if condition() { return }
            pump()
            await Task.yield()
        }
    }

    /// Three wings; the pane reads what they hold once as it appears. A wing
    /// moved (the drag's and Move Up's one road, `WingsModel.place`) redraws
    /// the cards in the new order and reads nothing more; a wing act still
    /// re-reads.
    @Test func aReorderRedrawsTheCardsAndReadsNothingTheWingsHold() async throws {
        try await withHoldsWorld { session in
            let ops = session.operations
            let studio = try ops.createWing(name: "Studio")
            let attic = try ops.createWing(name: "Attic")
            let wings = AppSettingsView.paneWings(session: session)
            await wings.load()
            let key = ObjectIdentifier(wings)
            WingsPaneGeometry.holdsReads[key] = nil
            WingsPaneGeometry.partWidths[key] = nil
            let (window, host) = mount(WingsPane(
                session: session, wings: wings, tokens: VoiceTokens.resolve(voice: .study, dark: false)))
            defer { unmount(window) }
            @MainActor func reads() -> Int { WingsPaneGeometry.holdsReads[key] ?? 0 }
            await settle(host) {
                reads() >= 1 && (WingsPaneGeometry.partWidths[key]?[attic.id]?.count ?? 0) == 4
            }
            #expect(reads() == 1, "premise: the pane read what the wings hold once as it appeared")
            #expect(wings.rows.map(\.id) == ["", studio.id, attic.id], "premise: her order")

            await wings.place(attic.id, .before(studio.id))
            #expect(wings.rows.map(\.id) == ["", attic.id, studio.id], "the wing moved")
            // Long enough for a re-keyed read to run and land: the counter is
            // the oracle, so the wait stops early only on a second read.
            await settle(host, until: { reads() >= 2 }, turns: 60)
            #expect(reads() == 1, "a reorder reads nothing the wings hold (\(reads()) reads)")

            // A wing act still re-reads (the key's other half).
            wings.wingActLanded()
            await settle(host) { reads() >= 2 }
            #expect(reads() == 2, "a wing act re-reads what the wings hold")
        }
    }
}
