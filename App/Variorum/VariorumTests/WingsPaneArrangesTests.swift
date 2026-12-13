//
//  WingsPaneArrangesTests.swift
//  VariorumTests (Mac)
//
//  **Settings ▸ Wings arranges the wings and never goes into one**
//  (P-1086-R1-1, `notes/plans/vx-1086/round-1-fixes-record.md`):
//  the Settings window's wings brain (`AppSettingsView.paneWings`) makes a
//  wing WITHOUT moving the main window into it — the masthead's New Wing…
//  still switches — and the one switch it cannot avoid, deleting the wing she
//  stands in, is said in the MAIN window ("Now in Home."), while the pane's
//  own line keeps its receipt.
//
//  Pins of a provisional reading, both arms (the masthead's arm is the
//  parity cell).
//

import Dependencies
import Foundation
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withArrangeWorld(_ body: @MainActor (AppSession) async throws -> Void) async throws {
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
@Suite("VX-1088 — Settings ▸ Wings arranges the wings and never goes into one", .serialized)
struct WingsPaneArrangesTests {
    /// New Wing… from the pane makes the wing and leaves her where she
    /// stands; its receipt, on the pane's line, does not say she is in it;
    /// the main window says nothing. From the masthead the same act still
    /// takes her into the new wing.
    @Test func aWingMadeInSettingsIsNotStoodInAndTheMastheadsStillIs() async throws {
        try await withArrangeWorld { session in
            let settings = AppSettingsView.paneWings(session: session)
            await settings.load()
            #expect(await settings.mint(named: "Loft"))
            #expect(settings.wings.contains { $0.name == "Loft" }, "the wing is made")
            #expect(session.wing.currentID == "", "she stays in Home")
            #expect(settings.status.spoken?.text == WingCopy.mintedStayingPut("Loft"),
                    "the pane's line says the wing was made")
            #expect(session.status.spoken == nil, "the main window says nothing")

            let masthead = WingsModel(session: session)
            await masthead.load()
            #expect(await masthead.mint(named: "Porch"))
            let porch = try #require(masthead.wings.first { $0.name == "Porch" })
            #expect(session.wing.currentID == porch.id, "the masthead's New Wing… still takes her in")
            #expect(session.status.spoken?.text == WingCopy.minted("Porch"))
        }
    }

    /// Delete… of the wing she stands in, from the pane: she returns Home and
    /// the main window says so; the pane's line keeps the delete's receipt.
    /// Deleting another wing moves her nowhere and says nothing there.
    @Test func deletingTheStandingWingFromSettingsIsSaidInTheMainWindow() async throws {
        try await withArrangeWorld { session in
            let ops = session.operations
            let attic = try ops.createWing(name: "Attic")
            let shed = try ops.createWing(name: "Shed")
            session.wing.switchTo(attic.id)
            let settings = AppSettingsView.paneWings(session: session)
            await settings.load()

            await settings.delete(shed.id)
            #expect(session.wing.currentID == attic.id, "another wing's delete moves her nowhere")
            #expect(session.status.spoken == nil, "and says nothing in the main window")

            await settings.delete(attic.id)
            #expect(session.wing.currentID == "", "the standing wing's delete returns her Home")
            #expect(session.status.spoken?.text == WingFollow.nowIn(WingWords.home, isHome: true),
                    "the main window says where she is now")
            #expect(settings.status.spoken?.text == WingCopy.deleted("Attic"), "the pane's line keeps its receipt")
        }
    }
}
