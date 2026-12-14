//
//  AllWingsSwitchedOutTests.swift
//  VariorumTests (Mac)
//
//  **A wing switched out of all wings while the All Wings Library shows
//  leaves it at once** (P-1086-A-6: a switched-out wing is absent). The span
//  of wings taking part is read inside each listing's own read, but the
//  Library's re-ask and its Timeline's were keyed on the All Wings Library's
//  one key — constant for as long as it shows — and nothing else re-asked on
//  the `setting` row, so a wing she switched out in Settings ▸ Wings stayed
//  listed (and one switched back in stayed missing) until her next question.
//  Each re-ask now keys on the wings switched out too
//  (`AllWingsLibraryKey.reask`).
//
//  RED ON OLD, by behavioural revert (one each, never combined):
//  - the Library — in `LibraryCatalogView`, `.task(id: listingKey)` →
//    `.task(id: model.wingKey)`: Studio's note stays listed;
//  - the Timeline — in `TimelineView`, the `.task(id:)`'s All Wings arm
//    `AllWingsLibraryKey.reask(outOfAll: wings?.choices.outOfAll ?? [])` →
//    `AllWingsLibraryKey.place`: Studio's note stays on the lens.
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1041 — a wing switched out leaves the All Wings Library at once", .serialized, .leftWindowsLetGo)
struct AllWingsSwitchedOutTests {
    private final class Clock: @unchecked Sendable {
        private let state = LockIsolated(Date(timeIntervalSince1970: 1_782_864_000))
        func next() -> Date {
            state.withValue { value in
                defer { value = value.addingTimeInterval(11) }
                return value
            }
        }
    }

    /// Home and Studio, each holding a note saying "ferry". The window's wings
    /// brain TRACKS the store (its choices included), as a main window's does.
    private func withWorld(
        _ body: @MainActor (AppSession, WingsModel, _ studio: String, _ home1: String, _ studio1: String)
            async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let clock = Clock()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator { clock.next() }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1041))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let studio = try ops.createWing(name: "Studio").id
            func note(_ title: String, _ wing: String) throws -> String {
                let post = try ops.createPost(title: title, wingId: wing)
                _ = try ops.newBlock(in: post.id, text: "\(title) took the ferry")
                return post.id
            }
            let home1 = try note("home one", "")
            let studio1 = try note("studio one", studio)
            let wings = WingsModel(session: session)
            await wings.load()
            let tracking = Task { await wings.track() }
            defer { tracking.cancel() }
            try await body(session, wings, studio, home1, studio1)
        }
    }

    private nonisolated static func pumpRunLoop(_ seconds: TimeInterval) {
        MainActor.assumeIsolated {
            RunLoop.main.run(until: Date().addingTimeInterval(seconds))
        }
    }

    private static func settle(
        _ window: NSWindow, _ hosting: NSView, within seconds: TimeInterval = 3, until condition: () -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline, !condition() {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pumpRunLoop(0.03)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    private static func mount(_ view: some View, width: CGFloat) -> (NSWindow, NSView) {
        let window = NSWindow(
            contentRect: NSRect(x: 40, y: 40, width: width, height: 700),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: AnyView(view))
        hosting.frame = NSRect(x: 0, y: 0, width: width, height: 700)
        window.contentView = hosting
        window.orderFrontRegardless()
        return (window, hosting)
    }

    private static func unmount(_ window: NSWindow) {
        window.orderOut(nil)
        window.contentView = nil
        window.close()
    }

    /// The Library in All wings lists Home's and Studio's notes; Studio
    /// switched out (by a write that does not pass through this window's
    /// brain — Settings ▸ Wings' own, or another device's) leaves the listing,
    /// and switched back in it returns — with no question asked.
    @Test func theLibraryDropsAndTakesBackAWingSwitchedOutAndIn() async throws {
        try await withWorld { session, wings, studio, home1, studio1 in
            let suite = "vx-1041-switched-out-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let model = LibraryCatalogModel(session: session, defaults: defaults)
            RootView.wireAllWings(wings: wings, catalog: model)
            model.showAllWings()
            let theme = ThemeStore(session: session)
            let (window, hosting) = Self.mount(
                LibraryCatalogView(
                    session: session, model: model, library: LibraryViewModel(session: session),
                    tags: TagsViewModel(session: session), onOpen: { _ in }, wings: wings)
                .environment(theme)
                .environment(wings),
                width: 1_100)
            defer { Self.unmount(window) }
            @MainActor func listed() -> Set<String> { Set(model.noteHits.map(\.id)) }
            await Self.settle(window, hosting) { listed() == [home1, studio1] }
            #expect(listed() == [home1, studio1], "the premise: both wings listed")

            try session.operations.setWingTakesPartInAll(studio, false)
            await Self.settle(window, hosting) { listed() == [home1] }
            #expect(listed() == [home1], "Studio switched out leaves the listing")

            try session.operations.setWingTakesPartInAll(studio, true)
            await Self.settle(window, hosting) { listed() == [home1, studio1] }
            #expect(listed() == [home1, studio1], "switched back in, it returns")
        }
    }

    /// The Timeline in All wings: the same.
    @Test func theTimelineDropsAWingSwitchedOut() async throws {
        try await withWorld { session, wings, studio, home1, studio1 in
            let model = TimelineViewModel(session: session)
            var view = TimelineView(session: session, model: model) { _ in }
            view.allWings = true
            let (window, hosting) = Self.mount(view.environment(wings), width: 640)
            defer { Self.unmount(window) }
            @MainActor func listed() -> Set<String> { Set(model.items.map(\.postID)) }
            await Self.settle(window, hosting) { listed() == [home1, studio1] }
            #expect(listed() == [home1, studio1], "the premise: both wings on the lens")

            try session.operations.setWingTakesPartInAll(studio, false)
            await Self.settle(window, hosting) { listed() == [home1] }
            #expect(listed() == [home1], "Studio switched out leaves the lens")
        }
    }
}
