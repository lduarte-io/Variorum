//
//  TimelineWingScopeHostedTests.swift
//  VariorumTests (Mac)
//
//  VX-1188 — the Library's Timeline mode lists the wing she stands in on all
//  four lenses: the three stamp lenses pass the standing wing to
//  `Queries.timelinePage` as the total lens passes it to `Queries.library`,
//  and the view reloads when the wing changes in place (the Library
//  masthead's word switches the wing without leaving the Library).
//
//  RED ON OLD, by behavioural revert (the record names each):
//  - the model leg — drop `wingID: wing` from `TimelineViewModel.loadMore`'s
//    stamp branch: every stamp lens lists Studio's notes beside Home's;
//  - the view leg — key the view's load `.task` on nothing again: after the
//    switch the rows stay Home's (the premise waits for the mounted view's
//    own first load, so the switch lands after it).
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
@Suite("VX-1188 — the Timeline's lenses list the wing she stands in", .serialized, .leftWindowsLetGo)
struct TimelineWingScopeHostedTests {
    private func withWorld<T>(_ body: @MainActor (AppSession, AppDatabase) async throws -> T) async throws -> T {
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1188))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// Home's notes on odd days, Studio's on even ones, every stamp written on
    /// the note's day. Returns Studio's id.
    private func world(_ session: AppSession, _ db: AppDatabase) throws -> String {
        let ops = session.operations
        let studio = try ops.createWing(name: "Studio")
        var notes: [(id: String, day: Int)] = []
        for day in [1, 3] { notes.append((try ops.createPost(title: "home \(day)").id, day)) }
        for day in [2, 4] { notes.append((try ops.createPost(title: "studio \(day)", wingId: studio.id).id, day)) }
        try db.write { db in
            for note in notes {
                let day = String(format: "2026-07-%02d", note.day)
                let stamp = "\(day)T12:00:00.000Z"
                try db.execute(
                    sql: """
                        UPDATE container SET entry_date = ?, last_touched_at = ?, last_major_revision_at = ?
                        WHERE id = ?
                        """,
                    arguments: [day, stamp, stamp, note.id])
            }
        }
        return studio.id
    }

    /// The model leg: each stamp lens lists the standing wing's notes, and a
    /// reload after a switch lists the new wing's.
    @Test func everyStampLensListsTheStandingWing() async throws {
        try await withWorld { session, db in
            let studio = try world(session, db)
            let model = TimelineViewModel(session: session)
            for lens in [TimelineViewModel.Lens.entryDate, .lastTouched, .lastMajorRevision] {
                await model.setLens(lens)
                #expect(model.items.compactMap(\.title) == ["home 3", "home 1"], "\(lens)")
            }
            session.wing.switchTo(studio)
            for lens in [TimelineViewModel.Lens.entryDate, .lastTouched, .lastMajorRevision] {
                await model.setLens(lens)
                #expect(model.items.compactMap(\.title) == ["studio 4", "studio 2"], "\(lens)")
            }
        }
    }

    private nonisolated static func pumpRunLoop(_ seconds: TimeInterval) {
        MainActor.assumeIsolated {
            RunLoop.main.run(until: Date().addingTimeInterval(seconds))
        }
    }

    private func settle(_ window: NSWindow, _ hosting: NSView, until condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(3)
        while Date() < deadline, !condition() {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            Self.pumpRunLoop(0.03)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// The view leg: mounted on a stamp lens, a switch made in place lists the
    /// new wing's notes with no lens change.
    ///
    /// The premise is the VIEW's own first load: the model is handed over
    /// unread (its default lens, Last touched, is a stamp lens), so Home's rows
    /// can only come from the mounted view's task. (Read first by hand, the
    /// rows were Home's before the view ever ran, the switch landed before the
    /// view's first task, and that task read Studio with or without the key,
    /// so the pin could not fail.)
    @Test func aSwitchInPlaceReloadsTheMountedTimeline() async throws {
        try await withWorld { session, db in
            let studio = try world(session, db)
            let model = TimelineViewModel(session: session)
            #expect(model.items.isEmpty, "the premise: nothing read before the view mounts")

            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 640, height: 420),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(rootView: TimelineView(session: session, model: model) { _ in })
            hosting.frame = NSRect(x: 0, y: 0, width: 640, height: 420)
            window.contentView = hosting
            window.orderFrontRegardless()
            defer {
                window.orderOut(nil)
                window.close()
            }
            await settle(window, hosting) { model.items.compactMap(\.title) == ["home 3", "home 1"] }
            #expect(model.items.compactMap(\.title) == ["home 3", "home 1"], "the premise: Home's rows")

            session.wing.switchTo(studio)
            await settle(window, hosting) { model.items.compactMap(\.title) == ["studio 4", "studio 2"] }
            #expect(model.items.compactMap(\.title) == ["studio 4", "studio 2"],
                    "the switch lists Studio's rows without a lens change")
        }
    }
}
