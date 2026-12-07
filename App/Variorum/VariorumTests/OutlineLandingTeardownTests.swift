//
//  OutlineLandingTeardownTests.swift
//  VariorumTests
//
//  **18l-b UNIT U4, item 1 — the book Outline's landing dies WITH the Outline
//  (the 13u2b ladder's R2-12, brought to the one adopter that never carried
//  it).** The health review's §1.3 item 4: *"the book Outline is the only
//  authority adopter without `.onDisappear { landing.end() }` (the flow and
//  Index both carry it, citing ladder R2-12)."*
//
//  **The mechanism, traced at the code.** The Outline's `LandingAuthority` is
//  `BookView`'s `@State`, not the Outline body's — so a MODE SWITCH (Outline →
//  Index, Read, the spread) removes the Outline's scroll view and its rows but
//  leaves the authority alive with its check armed. Nothing reports any more,
//  so the next look decides on the target's LAST report: at the top ⇒ `DONE:
//  settled` once the hold is over; anywhere else ⇒ corrections aimed through a
//  DEAD `ScrollViewProxy` until the watchdog files `gave up` — a landing
//  "ending" on a surface that is gone, and (in Release) a signpost line in her
//  Console for a landing she never saw finish. The flow's pin
//  (`ReadingFlowLandingTests.aFlowTornDownMidLandingLeaksNoDoneIntoTheNextFlow`)
//  is this claim for the flow, whose authority dies with the flow's own view;
//  the Outline's road to the same leak is the mode switch, so this pin takes
//  that road. Its book is built here in `BookOutlineLandingTests`' shape (not
//  shared), and its waits are the shared `HostedEventWait`.
//
//  RED ON OLD: the Outline's landing wrote a `DONE` after the switch.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// A book of forty short cards — long enough that a reveal of the twenty-sixth
/// has to travel (`BookOutlineLandingTests.anOffScreenCollapsedNoteIsRevealedAtTheTop`'s
/// own shape).
@MainActor
private func withCardBook<T>(
    posts: Int,
    _ body: @MainActor (
        AppSession, AppDatabase, _ readingID: String, _ postIDs: [String]
    ) async throws -> T
) async throws -> T {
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 52))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let reading = try session.operations.createReading(name: "the teardown", kind: .book)
        var postIDs: [String] = []
        for p in 0..<posts {
            let post = try session.operations.createPost(title: "note \(p)")
            _ = try session.operations.newBlock(
                in: post.id,
                text: "Prose of note \(p). It was a cold morning of the early spring, and we "
                    + "sat after breakfast on either side of a cheery fire in the old room at "
                    + "Baker Street, with a thick fog rolling down between the lines of "
                    + "dun-coloured houses opposite.")
            try session.operations.addPostToReading(post.id, to: reading.id)
            postIDs.append(post.id)
        }
        return try await body(session, db, reading.id, postIDs)
    }
}

@MainActor
@Suite("18l-b U4 — the Outline's landing dies with the Outline (R2-12 parity)", .serialized, .leftWindowsLetGo)
struct OutlineLandingTeardownTests {
    private func loadedStructure(
        session: AppSession, db: AppDatabase, readingID: String
    ) async throws -> BookStructureModel {
        let structure = BookStructureModel(session: session, readingID: readingID)
        structure.adopt(.init(
            reading: try await db.read { [readingID] in try Queries.reading($0, id: readingID) },
            sections: try await db.read { [readingID] in
                try Queries.readingSections($0, readingID: readingID)
            },
            deletedSections: [],
            assignments: try await db.read { [readingID] in
                try Queries.sectionAssignments($0, readingID: readingID)
            }))
        return structure
    }

    /// **THE PIN.** Land far down the Outline, switch modes inside the
    /// landing's one-second hold, and wait past its whole time budget: the
    /// Outline's landing must write NO `DONE` — it ended, silently, with the
    /// Outline (`LandingAuthority.end`, silent by the authority's own rule:
    /// nothing landed and the surface is gone). RED ON OLD: `DONE: settled`
    /// after the hold, or `gave up` at the watchdog, written by a landing
    /// whose surface was already gone.
    @Test func aModeSwitchMidLandingLeavesTheOutlinesLandingNoDoneToWrite() async throws {
        try await switchModesMidLanding()
    }

    /// The pin's body. The landing is decided on the WALL clock (its quiet
    /// interval and its one-second hold, `LandingPolicy.bookOutline`), only at
    /// this body's awaits. VX-1227's red was the claim — a `DONE` written
    /// after the switch — once, in a loaded whole run; the order behind it is
    /// not reproduced (the main thread held past the hold between the
    /// landing's begin and the switch, the teardown still ran inside the next
    /// forced draw and its `end()` cancelled the due look). So the pin is
    /// built by construction instead: the fine poll sees the landing begin
    /// and the switch follows with no await between; the teardown is seen by
    /// its own signal; and a `DONE` written before the teardown fails the
    /// premise that the landing was still pending, by name — the shape
    /// VX-1227's red would now take.
    ///
    /// `beforeSwitch` is a seam for a forcing (nil in the pin): whatever it
    /// does to the window runs after the landing is seen to begin and before
    /// the switch.
    func switchModesMidLanding(
        beforeSwitch: (@MainActor (NSWindow, NSView) async -> Void)? = nil
    ) async throws {
        try await withCardBook(posts: 40) { session, db, readingID, postIDs in
            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { [readingID] in
                try Queries.assembleReading($0, readingID: readingID)
            })
            let structure = try await loadedStructure(session: session, db: db, readingID: readingID)
            #expect(structure.mode == .outline, "the premise: the book opens in Outline")
            #if DEBUG
            BookOutlineGeometry.forgetAnchorTops()
            BookOutlineGeometry.trace = []
            #endif
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1200, height: 760),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: readingID, model: model, structure: structure))
            hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 760)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            defer {
                window.orderOut(nil)
                window.close()
            }
            #if DEBUG
            @MainActor func story(_ n: Int = 8) -> [String] { Array(BookOutlineGeometry.trace.suffix(n)) }
            @MainActor func dones() -> [String] { BookOutlineGeometry.trace.filter { $0.contains(" DONE: ") } }
            let mounted = await HostedEventWait.until(window, hosting) {
                BookOutlineGeometry.anchorTops[BookOutlineRows.Row.noteAnchor(postIDs[0])] != nil
            }
            try #require(mounted, Comment(rawValue:
                "premise: the Outline's first card reported its place within "
                    + "\(Int(HostedEventWait.bound)) s"))

            // The navigator's reveal of a card far below the fold; the landing
            // begins in the update that takes the request.
            model.requestReveal(postIDs[25])
            let landed = await HostedEventWait.poll(window, hosting) {
                BookOutlineGeometry.trace.contains { $0.hasSuffix(" LAND") }
            }
            // No await from here to the switch: a landing's decision runs only
            // at an await of this body.
            try #require(landed, Comment(rawValue:
                "premise: the Outline's landing began within \(Int(HostedEventWait.bound)) s: \(story())"))
            let landSeen = Date()
            if let beforeSwitch { await beforeSwitch(window, hosting) }
            let travellingAtSwitch = model.travelingTo
            let viewedAtSwitch = model.viewedOutlinePair
            let doneAtSwitch = dones()
            // Her mode switch.
            structure.mode = .index
            let switched = Date()

            // The teardown: the Outline's `onDisappear` — the one writer that
            // empties the page's viewed pair (`forgetViewedPair`), beside the
            // `landing.end()` this pin holds. Forced draws first (nothing paced
            // by a clock can run inside one), then the fine poll.
            @MainActor func tornDown() -> Bool { model.viewedOutlinePair == .nothingViewed }
            var forcedDraws = 0
            while !tornDown(), forcedDraws < 3 {
                HostedEventWait.draw(window, hosting)
                forcedDraws += 1
            }
            let seenByDraws = tornDown()
            let seen = seenByDraws ? true : await HostedEventWait.poll(window, hosting) { tornDown() }
            let doneAtTeardown = dones()
            let teardownAt = Date()
            let how = seenByDraws
                ? "after \(forcedDraws) forced draw(s)"
                : "after \(forcedDraws) forced draws and \(HostedEventWait.ms(since: switched, teardownAt)) ms of awaits"
            let timeline = "the landing seen to begin → the switch \(HostedEventWait.ms(since: landSeen, switched)) ms; "
                + "the switch → the teardown \(HostedEventWait.ms(since: switched, teardownAt)) ms (\(how))"

            try #require(travellingAtSwitch == postIDs[25], Comment(rawValue:
                "premise: the reveal was travelling to card 25 at the switch "
                    + "(travelling to \(travellingAtSwitch ?? "nothing")): \(story())"))
            try #require(viewedAtSwitch != .nothingViewed, Comment(rawValue:
                "premise: the Outline's page was showing its cards at the switch (its viewed pair is "
                    + "the teardown's signal): \(story())"))
            try #require(doneAtSwitch.isEmpty, Comment(rawValue:
                "premise: nothing finished before the switch: \(doneAtSwitch); \(story())"))
            try #require(seen, Comment(rawValue:
                "premise: the Outline was torn down within \(Int(HostedEventWait.bound)) s of the switch "
                    + "(its viewed pair never emptied): \(story())"))
            try #require(doneAtTeardown.isEmpty, Comment(rawValue:
                "premise: the landing was still pending when the Outline was torn down — it had "
                    + "already finished, \(doneAtTeardown) (\(timeline)); a DONE before the teardown "
                    + "is the order VX-1227's red took, not reproduced since"))

            // Past the Outline's whole time budget (4 s) and then some. An
            // absence has no event to wait for: the teardown's `end()` cancelled
            // the landing's armed check (a cancelled work item never runs), and
            // the red-on-old `DONE` comes at the one-second hold, well inside
            // this wait on the same wall clock.
            let quietUntil = Date().addingTimeInterval(BookView.landingTimeBudget + 1.5)
            while Date() < quietUntil { await HostedEventWait.turn(window, hosting) }
            #expect(structure.mode == .index, "the book is still in Index")
            let doneAfter = dones()
            print("[18l-b U4 item 1] \(timeline); DONE lines after the teardown: \(doneAfter); "
                + "story tail: \(story(12))")
            #expect(doneAfter.isEmpty, Comment(rawValue:
                "the Outline's landing ended WITH the Outline — no DONE written by a landing "
                    + "whose surface was gone: \(doneAfter) (\(timeline))"))
            #endif
        }
    }
}
