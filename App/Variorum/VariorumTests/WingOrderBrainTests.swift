//
//  WingOrderBrainTests.swift
//  VariorumTests (Mac)
//
//  VX-1088 — the wings' brain (`Shared/WingsModel.swift`) reads her choices
//  beside the wings in its one tracked read, so its rows follow HER order —
//  the masthead ▾ list, ⌘L's sheet, ⌘1–⌘9, both cycles and the phone's wing
//  list all read them — and each wing wears its colour (`WingColor`). The
//  choice acts (`Shared/WingChoiceActs.swift`) run their one operation each;
//  a refusal speaks the operations layer's words. The switcher's alerts carry
//  the wing they act on (`WingActAsks`), so Settings ▸ Wings opens the same
//  ones for any card's wing.
//
//  These are FEATURE pins (the order and the colours are new): they hold the
//  contract, and the parity cell holds that a store with no choices reads
//  exactly as before.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withWingWorld<T>(
    _ body: @MainActor (AppSession, WingsModel) async throws -> T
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1088))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        let wings = WingsModel(session: session)
        return try await body(session, wings)
    }
}

@MainActor
private func settle(until condition: () -> Bool) async {
    for _ in 0..<400 where !condition() {
        try? await Task.sleep(for: .milliseconds(5))
    }
}

@MainActor
@Suite("VX-1088 — the wings' brain follows her order and wears her colours", .serialized)
struct WingOrderBrainTests {
    /// THE PARITY CELL: a store with no choices reads exactly as before —
    /// Home first, then the wings in their rows' order; every wing takes part;
    /// Starred lists this wing's; each wing wears its default colour.
    @Test func aStoreWithNoChoicesReadsAsBefore() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            let b = try session.operations.createWing(name: "Attic")
            await wings.load()
            #expect(wings.rows.map(\.id) == ["", a.id, b.id])
            #expect(wings.rows.map(\.name) == ["Home", "Studio", "Attic"])
            #expect(wings.switcherRows.map(\.id) == ["", a.id, b.id])
            #expect(wings.choices == WingChoices())
            #expect(wings.color(of: "") == .token(.sea))
            #expect(wings.color(of: a.id) == .token(.clay))
            #expect(wings.color(of: b.id) == .token(.ochre))
            #expect(wings.color(of: "no-such-wing") == .token(.sea), "a gone wing reads as Home's")
        }
    }

    /// Her order moves every reader of the rows at once: the switcher's list,
    /// the cycles' next wing, ⌘1–⌘9's decision, the move destinations.
    @Test func everyReaderOfTheRowsFollowsHerOrder() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            let b = try session.operations.createWing(name: "Attic")
            await wings.load()
            await wings.place(b.id, .before(""))
            await wings.place("", .after(a.id))
            #expect(wings.rows.map(\.id) == [b.id, a.id, ""], "Attic, Studio, then Home")
            #expect(wings.switcherRows.map(\.id) == [b.id, a.id, ""])
            #expect(WingNumberKeys.decide(number: 1, available: true, holder: .other, wings: wings.switcherRows)
                    == .goTo(b.id), "⌘1 is the first wing in her order")
            #expect(WingNumberKeys.decide(number: 3, available: true, holder: .other, wings: wings.switcherRows)
                    == .goTo(""), "⌘3 is Home, third")
            #expect(wings.nextWing?.id == b.id, "from Home the cycle wraps to the first in her order")
            session.wing.switchTo(b.id)
            #expect(wings.nextWing?.id == a.id)
            #expect(wings.destinations(from: a.id).map(\.id) == [b.id, ""], "the move lists keep her order")
        }
    }

    /// The one tracked read: a choice written by another road (another
    /// window, a sync apply) redraws the model.
    @Test func aChoiceFromAnotherRoadReachesTheTrackedModel() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            let tracking = Task { await wings.track() }
            defer { tracking.cancel() }
            await settle { wings.rows.count == 2 }
            try session.operations.setWingColor(a.id, .token(.iris))
            await settle { wings.color(of: a.id) == .token(.iris) }
            #expect(wings.color(of: a.id) == .token(.iris))
            try session.operations.placeWing("", .after(a.id))
            await settle { wings.rows.first?.id == a.id }
            #expect(wings.rows.map(\.id) == [a.id, ""])
            try session.operations.setWingTakesPartInAll(a.id, false)
            await settle { !wings.choices.takesPartInAll(a.id) }
            #expect(!wings.choices.takesPartInAll(a.id))
        }
    }

    @Test func theChoiceActsWriteAndMoveUpAndDownStopAtTheEnds() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            await wings.load()
            #expect(!wings.canMove("", up: true) && wings.canMove("", up: false))
            #expect(wings.canMove(a.id, up: true) && !wings.canMove(a.id, up: false))
            await wings.moveDown("")
            #expect(wings.rows.map(\.id) == [a.id, ""])
            await wings.moveDown("")  // at the bottom: nothing
            #expect(wings.rows.map(\.id) == [a.id, ""])
            await wings.moveUp("")
            #expect(wings.rows.map(\.id) == ["", a.id])

            await wings.setColor("", .custom(0x3E8C77))
            #expect(wings.color(of: "") == .custom(0x3E8C77))
            await wings.setColor("", nil)
            #expect(wings.color(of: "") == .token(.sea), "none returns Home to its default")
            await wings.setShownInAllStarred(a.id, false)
            #expect(!wings.choices.showsInAllStarred(a.id))
            await wings.setStarredScope(.all)
            #expect(wings.choices.starredScope == .all)
            #expect(session.status.spoken == nil, "a choice that lands says nothing")
        }
    }

    @Test func aChoiceOnAWingThatIsGoneSpeaksTheRefusal() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            try session.operations.deleteWing(a.id)
            await wings.setTakesPartInAll(a.id, false)
            #expect(session.status.spoken?.kind == .refusal)
            #expect(session.status.spoken?.text == OpsRefusalCopy.message(for: OperationError.wingNotFound(id: a.id)))
        }
    }

    /// Move Everything's ask names the wing it acts on — Settings ▸ Wings'
    /// card — while the masthead's door keeps acting on the current wing.
    @Test func theContentsMoveAskActsOnTheWingItNames() async throws {
        try await withWingWorld { session, wings in
            let a = try session.operations.createWing(name: "Studio")
            _ = try session.operations.createPost(title: "in studio", wingId: a.id)
            await wings.load()
            #expect(wings.currentID == "", "she stands in Home")
            let ask = try #require(await wings.contentsMoveAsk(from: a.id, to: ""))
            #expect(ask.sourceID == a.id && ask.wingID == "")
            #expect(await wings.contentsMoveAsk(from: "", to: a.id) == nil, "Home is never the source")
            #expect(await wings.contentsMoveAsk(to: a.id) == nil, "the masthead's door acts on the current wing")
        }
    }

    /// The switcher's asks carry the wing each acts on.
    @Test func theAsksCarryTheirWing() {
        var asks = WingActAsks()
        asks.askRename("w-a", name: "Studio")
        #expect(asks.renaming == "w-a" && asks.field == "Studio")
        asks.askNew()
        #expect(asks.naming == .new && asks.renaming == nil && asks.field.isEmpty)
        asks.askDelete("w-b")
        #expect(asks.deleting == "w-b")
    }
}
