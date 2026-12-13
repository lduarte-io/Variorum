//
//  TakesRailGlideFirstShowingTests.swift
//  VariorumTests (Mac)
//
//  A note's FIRST showing on the Takes board never glides (A-1170-15): the
//  rail's engagement that arrives with the note's first projection is the
//  board learning the note's posture, so the column is drawn at its place;
//  every engagement change on a note the board already shows glides as
//  R-982-8 has it. The consequence pin is the walk arm's one settled landing
//  (`TakesSeededEntryLandingTests.theWalksNoteLandsOnceAndStays`, margin grid):
//  the glide at the mount moved her row's reported frame while the entry
//  landing aimed at it, and the landing spent its in-storm re-aims chasing it
//  (`notes/plans/vx-1170/unit-1-landing.md`, the mechanism).
//
//  The board is keyed by its note in both of its hosts (`PostDetailView`'s
//  `.id("takes-…")`, the book spread's `.id("spread-takes-…")`) and its model's
//  note is a `let`, so no mounted board ever changes note: every first showing
//  is a mount, which the hosted pin below stages.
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
@Suite("A note's first showing on the Takes board never glides (A-1170-15)", .serialized, .leftWindowsLetGo)
struct TakesRailGlideFirstShowingTests {

    /// The rule: an engagement change that arrives with the note's first
    /// showing has no motion; any later one has the glide's; Reduce Motion has
    /// none either way; and the one-argument form is the later-change form.
    @Test func theGlideRunsOnlyOnANoteTheBoardAlreadyShows() {
        #expect(TakesRailGlide.animation(reduceMotion: false, firstShowing: true) == nil,
                "RED ON OLD: the note's first showing draws the column at its place")
        #expect(TakesRailGlide.animation(reduceMotion: false, firstShowing: false) == PostDetailView.panelAnimation,
                "an engagement change on a note already shown glides")
        #expect(TakesRailGlide.animation(reduceMotion: true, firstShowing: false) == nil,
                "Reduce Motion: no glide")
        #expect(TakesRailGlide.animation(reduceMotion: true, firstShowing: true) == nil,
                "Reduce Motion on a first showing: no glide")
        #expect(TakesRailGlide.animation(reduceMotion: false)
                    == TakesRailGlide.animation(reduceMotion: false, firstShowing: false),
                "the one-argument form is the later-change form")
    }

    private static let sentence =
        "A paragraph of plain words long enough to wrap across the article's measure. "

    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// One turn of the app's loop; the `await`s let the board's `.task` load
    /// its projection (a run loop nested in a main-actor test runs no
    /// main-queue hop — TEXTKIT2 §3).
    private func turn(_ window: NSWindow, _ hosting: NSView) async {
        hosting.layoutSubtreeIfNeeded()
        window.layoutIfNeeded()
        window.displayIfNeeded()
        pump()
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(20))
    }

    private func settle(
        _ window: NSWindow, _ hosting: NSView, seconds: TimeInterval, until predicate: () -> Bool = { false }
    ) async {
        let deadline = Date().addingTimeInterval(seconds)
        repeat { await turn(window, hosting) } while !predicate() && Date() < deadline
    }

    /// The app's road: a BARE model on a margin-grid note whose one fan is
    /// remembered open for the session, mounted, its projection arriving on
    /// the board's own `.task` — the update that engages the rail. Then her
    /// own acts on the note now showing: the last fan closed (the rail lets
    /// go) and the fans opened again (it engages).
    /// ORACLE: the DEBUG glide oracle records every offset each column was
    /// drawn at, keyed by this session's probe scope (`TakesRailGlideOracle`).
    @Test func aNotesFirstShowingDrawsTheColumnAtItsPlaceAndHerOwnFanStillGlides() async throws {
        await HostLaunchSettle.wait()
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
        let tick = LockIsolated(0)
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1170))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            try ops.setFanStyle(.marginGrid)
            let post = try ops.createPost(title: "the rail on a first showing")
            var fanned: String?
            for i in 0..<3 {
                let minted = try ops.newBlock(in: post.id, text: String(repeating: Self.sentence, count: 3))
                if i == 1 {
                    let take = try ops.branchVariant(minted.block.id, from: minted.variant.id)
                    try ops.autosave(take.id, text: "The other take of the second paragraph.", charDelta: 40)
                    fanned = minted.block.id
                }
            }
            let fannedBlock = try #require(fanned)
            // Her fan, left open earlier this session (VX-428's memory): the
            // board is born with it open, before its first projection.
            session.editorRouter.takesExpandedBlocks[post.id] = [fannedBlock]

            let scope = session.debugProbeScope
            let header = "\(scope)|header"
            let article = "\(scope)|article"
            let none = TakesRailGlideOracle.Seen()
            TakesRailGlideOracle.reset(scope)

            let model = TakesViewModel(session: session, postID: post.id)
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1500, height: 1000),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(
                rootView: TakesBoardView(session: session, postID: post.id, model: model))
            hosting.frame = NSRect(x: 0, y: 0, width: 1500, height: 1000)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                window.contentView = nil
                model.teardown()
                window.orderOut(nil)
                window.close()
            }

            // THE FIRST SHOWING: the projection arrives and engages the rail.
            await settle(window, hosting, seconds: 5) { model.loaded }
            await settle(window, hosting, seconds: 0.8)
            #expect(model.loaded, "fixture: the note's first projection arrived")
            #expect(model.projection.fanStyle == .marginGrid, "fixture: margin grid")
            #expect(model.expandedBlocks.contains(fannedBlock),
                    "non-vacuity: her fan is open at the first showing — the rail engaged with it")
            let shownHeader = TakesRailGlideOracle.seen(header) ?? none
            let shownArticle = TakesRailGlideOracle.seen(article) ?? none
            #expect(shownArticle.draws > 0 && shownHeader.draws > 0,
                    "non-vacuity: both columns were drawn through the glide's effect (\(shownHeader), \(shownArticle))")
            #expect(shownHeader.peak == 0,
                    "RED ON OLD: the note's first showing draws the header's line at its place (\(shownHeader))")
            #expect(shownArticle.peak == 0,
                    "RED ON OLD: the note's first showing draws the article at its place (\(shownArticle))")

            // HER OWN ACTS on the note now showing glide as R-982-8 has it.
            model.followTheScroll = false
            await settle(window, hosting, seconds: 0.3)
            TakesRailGlideOracle.reset(scope)
            model.closeAllFans()
            await settle(window, hosting, seconds: 0.6)
            #expect(model.expandedBlocks.isEmpty, "fixture: her last fan closed")
            let freedHeader = TakesRailGlideOracle.seen(header) ?? none
            let freedArticle = TakesRailGlideOracle.seen(article) ?? none
            #expect(freedHeader.peak < -1 && freedArticle.peak < -1,
                    "the rail letting go on a note already shown glides (\(freedHeader), \(freedArticle))")
            #expect(freedHeader.last == 0 && freedArticle.last == 0, "…to rest where laid out")

            TakesRailGlideOracle.reset(scope)
            model.expandAllFans()
            await settle(window, hosting, seconds: 0.6)
            #expect(model.expandedBlocks.contains(fannedBlock), "fixture: her fan open again")
            let engagedHeader = TakesRailGlideOracle.seen(header) ?? none
            let engagedArticle = TakesRailGlideOracle.seen(article) ?? none
            #expect(engagedHeader.peak > 1 && engagedArticle.peak > 1,
                    "the rail engaging on a note already shown glides (\(engagedHeader), \(engagedArticle))")
            #expect(engagedHeader.last == 0 && engagedArticle.last == 0, "…to rest where laid out")
        }
    }
}
