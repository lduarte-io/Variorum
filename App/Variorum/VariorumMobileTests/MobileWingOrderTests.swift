//
//  MobileWingOrderTests.swift
//  VariorumMobileTests
//
//  VX-1088 (P-1086-A-2) — the phone's wing list follows HER order: the shared
//  wings brain (`Shared/WingsModel.swift`) reads the wing choices beside the
//  wings, and its rows — which the phone's interim wing door lists — sort Home
//  and the additional wings by her order (Home first until she places it).
//  The order is set on the Mac (Settings ▸ Wings) and arrives here as synced
//  rows; the phone draws no colour and no Wings pane (MobileSoul's rows).
//

import Foundation
import GRDB
import Testing
import VariorumCore
@testable import VariorumMobile

@MainActor
@Suite("VX-1088 — the phone's wing list follows her order", .serialized)
struct MobileWingOrderTests {
    nonisolated private static func phoneWords(_ error: Error) -> String {
        OpsRefusalCopy.sentence(for: error, roads: .phone)
    }

    @Test func thePhonesListFollowsHerOrder() async throws {
        try await withEditorWorld { session, _ in
            let world = try TwoWingWorld.make(session)
            let attic = try session.operations.createWing(name: "Attic").id
            let wings = WingsModel(session: session, refusalWords: Self.phoneWords)
            await wings.load()
            #expect(wings.rows.map(\.id) == ["", world.work, attic], "no order stored: Home first, as before")

            // Her order, written as the Mac's pane writes it.
            try session.operations.placeWing(attic, .before(""))
            try session.operations.placeWing("", .after(world.work))
            await wings.load()
            #expect(wings.rows.map(\.name) == ["Attic", "Work", "Home"])
            #expect(wings.switcherRows.map(\.id) == [attic, world.work, ""], "the door's switcher reads it too")
        }
    }
}
