//
//  MobileBookPageLeavesTests.swift
//  VariorumMobileTests
//
//  The phone's book page leaves when the book it had shown is gone, whatever
//  road deleted it (PROVISIONAL P-1323-L3-1, the Mac's rule): her tag delete
//  in Manage Tags (R-1186-1 sends a gathering whose rule can never match
//  again to the Trash), or the book deleted straight through its operation,
//  as an AI client's `delete_book` or a sync apply lands the same tombstone.
//  It leaves as its own Delete Book leaves it: off its owning stack, back to
//  the Bookcase. Driven through the mounted shell, so the wiring is the one
//  the app runs (the shell's route, the page, its model).
//
//  RED ON OLD: the page's model set its reading to nil and nothing more, so
//  the page stood with no title over "No notes in this book yet.", and only
//  the page's own Delete Book left it.
//

import Foundation
import GRDB
import SwiftUI
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

@MainActor
@Suite("P-1323-L3-1 — the phone's book page leaves when its book is gone, whatever the road", .serialized)
struct MobileBookPageLeavesTests {
    /// Every element of `label` (case aside: the voice cases chrome) on the
    /// window — the band's other pages are a screen away.
    private func onWindow<V: View>(_ surface: HostedSurface<V>, _ label: String) -> [NSObject] {
        let window = surface.window.bounds.insetBy(dx: 1, dy: 1)
        return surface.visibleElements.filter {
            ($0.accessibilityLabel ?? "").lowercased() == label.lowercased()
                && window.intersects($0.accessibilityFrame)
        }
    }

    /// A book's contents page is what shows: its Details door is on the window.
    private func pageShows<V: View>(_ surface: HostedSurface<V>) -> Bool {
        !onWindow(surface, MobileBookView.detailsDoorTitle).isEmpty
    }

    /// The Bookcase ROOT is what shows: its New Book door is on the window.
    private func bookcaseShows<V: View>(_ surface: HostedSurface<V>) -> Bool {
        !onWindow(surface, "New Book").isEmpty
    }

    /// The shell mounted on the Bookcase, the row named `name` tapped, and the
    /// book's contents page showing before `body` runs.
    private func withOpenPage(
        _ session: AppSession, named name: String,
        _ body: @MainActor (HostedSurface<MobileShellView>) async throws -> Void
    ) async throws {
        let router = MobileShellRouter()
        try await withHostedSurface(
            MobileShellView(session: session, services: nil, router: router)
        ) { surface in
            await surface.settle(40)
            let window = surface.window.bounds.insetBy(dx: 1, dy: 1)
            let row = try #require(surface.visibleElements.first {
                ($0.accessibilityLabel ?? "").lowercased().hasPrefix(name.lowercased())
                    && window.intersects($0.accessibilityFrame)
            }, "the book's row on the Bookcase: \(surface.visibleLabels)")
            #expect(row.accessibilityActivate())
            await surface.settle(50)
            try #require(pageShows(surface), "premise: the book's page shows — \(surface.visibleLabels)")
            try await body(surface)
        }
    }

    /// Settles until the page has left, or gives up.
    private func settleUntilLeft(_ surface: HostedSurface<MobileShellView>) async {
        for _ in 0..<100 where pageShows(surface) {
            await surface.settle(2)
        }
        await surface.settle(20)
    }

    /// Her tag delete in Manage Tags, through its own model (the ask it reads,
    /// the plan it passes), the plan listing the open gathering: the page
    /// leaves for the Bookcase.
    @Test func herTagDeleteLeavesTheGatheringsPage() async throws {
        try await withEditorWorld { session, _ in
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            let note = try ops.createPost(title: "a walk")
            _ = try ops.applyTag(walk.id, toPost: note.id)
            try await withOpenPage(session, named: "walks") { surface in
                let tags = MobileTagsModel(session: session)
                let ask = try #require(await tags.deleteAsk(for: walk.id))
                #expect(ask.plan.gatheringsToTrash.map(\.id) == [gathering.id], "premise: the confirm lists it")
                await tags.delete(ask)
                await settleUntilLeft(surface)
                #expect(!pageShows(surface), "the page left — \(surface.visibleLabels)")
                #expect(bookcaseShows(surface), "the Bookcase shows — \(surface.visibleLabels)")
            }
        }
    }

    /// A delete from any other road — the book deleted straight through its
    /// operation — leaves the page the same way.
    @Test func aDeleteFromAnyRoadLeavesTheBooksPage() async throws {
        try await withEditorWorld { session, _ in
            let book = try session.operations.createReading(name: "Field Notes", kind: .book)
            try await withOpenPage(session, named: "Field Notes") { surface in
                _ = try await session.runner.run { ops in try ops.deleteReading(book.id) }
                await settleUntilLeft(surface)
                #expect(!pageShows(surface), "the page left — \(surface.visibleLabels)")
                #expect(bookcaseShows(surface), "the Bookcase shows — \(surface.visibleLabels)")
            }
        }
    }

    /// The controls: a book renamed, finished and archived is still there, so
    /// its page stays; and a page whose book was already gone when it opened
    /// (never seen live) reports nothing, asserted only after the observation
    /// has delivered.
    @Test func aBookStillThereKeepsItsPage() async throws {
        try await withEditorWorld { session, _ in
            let book = try session.operations.createReading(name: "Field Notes", kind: .book)
            try await withOpenPage(session, named: "Field Notes") { surface in
                try await session.runner.run { ops in
                    try ops.renameReading(book.id, name: "Strolls")
                    try ops.lockReading(book.id)
                    try ops.archiveReading(book.id)
                }
                await surface.settle(60)
                #expect(pageShows(surface), "a book still there keeps its page — \(surface.visibleLabels)")
            }

            #if DEBUG
            let gone = try session.operations.createReading(name: "gone", kind: .book)
            _ = try session.operations.deleteReading(gone.id)
            var heard = 0
            let cold = MobileBookViewModel(session: session, readingID: gone.id)
            cold.onBookDeleted = { heard += 1 }
            let observing = Task { await cold.start() }
            defer { observing.cancel() }
            for _ in 0..<500 where cold.deliveries == 0 {
                await Task.yield()
                try? await Task.sleep(for: .milliseconds(2))
            }
            try #require(cold.deliveries > 0, "premise: the observation delivered")
            #expect(cold.reading == nil && heard == 0, "never seen live: nothing reports")
            #endif
        }
    }
}
