//
//  WingsPaneCardTests.swift
//  VariorumTests (Mac)
//
//  Two findings of Settings ▸ Wings' walk (`notes/plans/vx-1086-execution-plan.md`
//  §9, "BATCH 2's WALK"), fixed in batch 4:
//
//  **WK-1 — a card's doors keep their words.** Beside a wing name longer than
//  about nine characters, Rename… and Delete… shrank to slivers ("F", "[",
//  "Renam…") while Move Everything… kept its width: the card's header handed
//  the shortage to the doors, which nothing held at their own width. The NAME
//  is what yields now (one line, cut with "…", its whole text on hover); the
//  doors hold their widths. A GEOMETRY oracle, both voices: a card whose wing
//  has a forty-character name draws each door at the width the same door has
//  on a card with a two-letter name.
//  RED ON OLD — its one revert: delete `.fixedSize(horizontal: true, vertical:
//  false)` from `WingsPane.doors(_:)`.
//
//  **WK-2 — a refusal born in the pane is said once, on the pane's line.** A
//  card's Delete… on a wing that still held something spoke twice: on the
//  pane's foot line and as a toast in the main window, because the Settings
//  window's wings brain spoke into the session's one seam, which the main
//  window's toast host draws. The Settings window's brain speaks into its own
//  centre (`AppSettingsView.paneWings`), so the pane's line is the one home.
//  RED ON OLD — its one revert: in `AppSettingsView.paneWings`, `return
//  WingsModel(session: session, status: status)` → `return
//  WingsModel(session: session)` (the main window's seam then carries it).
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
private func withPaneWorld(_ body: @MainActor (AppSession) async throws -> Void) async throws {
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
@Suite("VX-1088 — a Settings ▸ Wings card: its doors keep their words; its refusal is said on the pane alone",
       .serialized, .leftWindowsLetGo)
struct WingsPaneCardTests {
    // MARK: - Mounting

    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// The pane at the Settings window's detail width (the window's one size).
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

    // MARK: - WK-1 (RED ON OLD)

    /// A forty-character wing name yields; the card's three doors draw at the
    /// widths they have beside a two-letter name — Terminal (the widest
    /// voice) and Study alike — and the long name still shows some words.
    @Test func aLongNameYieldsAndTheCardsDoorsKeepTheirWidthsInBothVoices() async throws {
        try await withPaneWorld { session in
            let ops = session.operations
            let longName = "the long-winded third wing of walking ab"
            #expect(longName.count == 40)
            let short = try ops.createWing(name: "Ab")
            let long = try ops.createWing(name: longName)
            for voice in [ThemeVoice.terminal, .study] {
                let wings = AppSettingsView.paneWings(session: session)
                await wings.load()
                let tokens = VoiceTokens.resolve(voice: voice, dark: false)
                // A brain's identifier can be a freed one's: start its oracle clean.
                let key = ObjectIdentifier(wings)
                WingsPaneGeometry.partWidths[key] = nil
                let (window, host) = mount(WingsPane(session: session, wings: wings, tokens: tokens))
                defer { unmount(window) }
                func widths(_ id: String) -> [WingsPaneGeometry.Part: CGFloat] {
                    WingsPaneGeometry.partWidths[key]?[id] ?? [:]
                }
                await settle(host) { widths(short.id).count == 4 && widths(long.id).count == 4 }
                for door in [WingsPaneGeometry.Part.rename, .moveEverything, .delete] {
                    let roomy = widths(short.id)[door] ?? 0
                    let crowded = widths(long.id)[door] ?? 0
                    #expect(roomy > 30, "\(voice) \(door): the door at its own width (\(roomy) pt)")
                    #expect(abs(crowded - roomy) < 0.5,
                            "\(voice) \(door): beside a forty-character name it keeps its width — "
                                + "\(crowded) pt against \(roomy) pt")
                }
                let name = widths(long.id)[.name] ?? 0
                #expect(name > 40, "\(voice): the long name yields, and still shows words (\(name) pt)")
            }
        }
    }

    // MARK: - WK-2 (RED ON OLD)

    /// A card's Delete… on a wing that still holds something: the refusal is
    /// said on the pane's line, and the main window's seam says nothing.
    @Test func aCardsRefusalIsSaidOnThePanesLineAndNotInTheMainWindow() async throws {
        try await withPaneWorld { session in
            let ops = session.operations
            let attic = try ops.createWing(name: "Attic")
            _ = try ops.createPost(title: "kept", wingId: attic.id)
            let wings = AppSettingsView.paneWings(session: session)
            await wings.load()
            let key = ObjectIdentifier(wings)
            WingsPaneGeometry.partWidths[key] = nil
            WingsPaneGeometry.messageLines[key] = nil
            let (window, host) = mount(WingsPane(
                session: session, wings: wings, tokens: VoiceTokens.resolve(voice: .study, dark: false)))
            defer { unmount(window) }
            await settle(host) { (WingsPaneGeometry.partWidths[key]?[attic.id]?.count ?? 0) == 4 }

            #expect(await wings.deleteAsk(attic.id) == false, "a wing that holds something refuses")
            let contents = try await session.database.read { try Queries.wingContents($0, wingID: attic.id) }
            let words = WingWords.notEmpty("Attic", contents)
            await settle(host) { WingsPaneGeometry.messageLines[key] == words }
            #expect(WingsPaneGeometry.messageLines[key] == words, "the pane's line says it")
            #expect(wings.status.spoken?.kind == .refusal)
            #expect(session.status.spoken == nil && session.status.current == nil,
                    "the main window's seam says nothing of a message born in the pane")
        }
    }
}
