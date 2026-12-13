//
//  NewGatheringLanesListTests.swift
//  VariorumTests
//
//  **VX-1275 — New Gathering lists its lanes, and lets her order them.** Her
//  words (her look, step 11, four tags picked, the chip on): "if you choose a
//  lot of tags, the sentence goes off the side, and if it's in the order you
//  picked, it might as well let you re-arrange it." The quick path drew one
//  sentence — the names joined in the order picked — cut at the sheet's edge,
//  and the order could not change.
//
//  With the chip on, the lanes themselves are listed (PROVISIONAL
//  P-1232-B3-1): one row per lane in the order the mint will make them, each
//  name inside its own row, reordered by the same component as Gathering
//  Settings' Lanes (`ReorderLineList`, read through its DEBUG oracle,
//  `ReorderLineProbe`). With the chip off nothing is listed.
//
//  - the minted lanes follow the list after a reorder (the rule's terms keep
//    the order picked — the order lives beside the rule);
//  - eight tags with long names lay out inside the sheet at its narrowest,
//    in both voices;
//  - the chip off lists nothing and mints no lane.
//
//  Its tests join `GatheringRuleGateTests` (an extension of that serialized
//  suite): `MintGatheringProbe` is one process-wide slot, and that suite
//  mounts the same sheet.
//
//  RED ON OLD (the sheet before VX-1275): no lane row is listed, so the first
//  claim of the first two tests fails.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

extension GatheringRuleGateTests {
    private func withLaneListTags<T>(
        _ names: [String],
        _ body: @MainActor (AppSession, AppDatabase, _ ids: [String]) async throws -> T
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1275))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let week = try session.operations.createTag(name: "week").id
            var ids: [String] = []
            for name in names {
                ids.append(try session.operations.createTag(parent: week, name: name).id)
            }
            return try await body(session, db, ids)
        }
    }

    /// One turn of the main run loop — synchronous: `RunLoop.run(until:)` is
    /// unavailable from an async context.
    private func laneListPump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.03))
    }

    private func laneListSettle(until condition: () -> Bool = { false }, turns: Int = 40) async {
        for _ in 0..<turns where !condition() {
            laneListPump()
            for _ in 0..<8 { await Task.yield() }
        }
    }

    /// The sheet mounted at `width` under its own probe scope; `frame` hands
    /// back the sheet's own frame (`.global`) as laid out.
    private func laneListMounted(
        _ view: some View, width: CGFloat, scope: String,
        _ run: (_ sheetFrame: () -> CGRect) async throws -> Void
    ) async throws {
        let box = LaneListFrameBox()
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: width, height: 900),
            styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer {
            window.orderOut(nil)
            window.close()
            ReorderLineProbe.forgetAll()
        }
        ReorderLineProbe.forgetAll()
        window.contentView = NSHostingView(rootView: view
            .frame(width: width)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { box.frame = $0 }
            .debugProbeScope(scope))
        window.orderFrontRegardless()
        await laneListSettle()
        try await run { box.frame }
    }

    /// Picks `ids` in order and turns the chip on through its own press.
    private func pickAndTurnOn(_ model: RuleEditorModel, _ ids: [String]) async throws {
        for id in ids { model.add(.tag(id), into: nil) }
        await laneListSettle(until: { MintGatheringProbe.pressQuickPath != nil })
        let press = try #require(MintGatheringProbe.pressQuickPath, "the chip is offered")
        press()
        await laneListSettle(until: { model.lanePerTagOn })
        try #require(model.lanePerTagOn, "the chip is on")
    }

    /// **The minted lanes follow the list after a reorder.** Monday, tuesday,
    /// wednesday picked, the chip on: the three rows listed in the order
    /// picked; monday dropped into the end zone lists last; Create makes the
    /// lanes tuesday · wednesday · monday, while the rule's terms keep the
    /// order picked. RED ON OLD at its first claim (no row is listed).
    @Test func theMintedLanesFollowTheListAfterAReorder() async throws {
        try await withLaneListTags(["monday", "tuesday", "wednesday"]) { session, db, ids in
            let readings = ReadingsViewModel(session: session)
            let model = RuleEditorModel(session: session, mintingIn: "")
            await model.load()
            model.mintName = "this week"
            MintGatheringProbe.pressQuickPath = nil
            let scope = "new-gathering-\(UUID().uuidString)"
            let name = MintGatheringSheet.lanesProbe
            try await laneListMounted(MintGatheringSheet(model: model, readings: readings), width: 560, scope: scope) { _ in
                try await pickAndTurnOn(model, ids)
                await laneListSettle(until: { ReorderLineProbe.gap(scope, name, 3) != nil })
                #expect(ReorderLineProbe.row(scope, name, 2) != nil, "the chip on lists one row per lane")
                guard let end = ReorderLineProbe.gap(scope, name, 3) else { return }
                #expect(ReorderLineProbe.row(scope, name, 3) == nil, "three lanes, three rows")
                #expect(model.quickPathLanes == ids, "listed in the order picked")

                #expect(end.accept([end.begin(0)]), "monday into the end zone acts")
                await laneListSettle(until: { model.quickPathLanes == [ids[1], ids[2], ids[0]] })
                #expect(model.quickPathLanes == [ids[1], ids[2], ids[0]], "monday lists last")
                #expect(RuleGrammar.decode(model.mintSpec) == .or(ids.map(RuleTerm.tag)),
                        "the rule's terms keep the order picked — the order lives beside the rule")

                let id = try #require(await model.mint(through: readings), "Create made the gathering")
                let lanes = try await db.read { try Queries.gatheringLanes($0, readingID: id) }
                #expect(lanes.map(\.lane.rule) == [.tag(ids[1]), .tag(ids[2]), .tag(ids[0])],
                        "the lanes are made in the order listed")
            }
        }
    }

    /// **Eight tags lay out inside the sheet at its narrowest** — the sheet at
    /// its 480-pt floor, eight lanes with long names: every row stands inside
    /// the sheet's padding, none off its side, in both voices. RED ON OLD at
    /// its first claim (no row is listed; the one sentence was cut instead).
    @Test(arguments: [ThemeVoice.terminal, .study])
    func eightTagsLayOutInsideTheSheetAtItsNarrowest(voice: ThemeVoice) async throws {
        let names = [
            "the long walk along the harbour wall", "sherlock holmes and the speckled band",
            "monday", "a very particular afternoon in the garden behind the house",
            "husk-tag", "vx980walk", "letters never sent to the lighthouse keeper", "tuesday",
        ]
        try await withLaneListTags(names) { session, _, ids in
            try await withAdoptedTheme(session: session) { store in
                store.setVoice(voice)
                await laneListSettle(until: { store.settings.voice == voice })
                let readings = ReadingsViewModel(session: session)
                let model = RuleEditorModel(session: session, mintingIn: "")
                await model.load()
                MintGatheringProbe.pressQuickPath = nil
                let scope = "new-gathering-8-\(UUID().uuidString)"
                let name = MintGatheringSheet.lanesProbe
                try await laneListMounted(
                    MintGatheringSheet(model: model, readings: readings).environment(store),
                    width: 480, scope: scope
                ) { sheetFrame in
                    try await pickAndTurnOn(model, ids)
                    await laneListSettle(until: { ReorderLineProbe.row(scope, name, ids.count - 1) != nil })
                    #expect(ReorderLineProbe.row(scope, name, ids.count - 1) != nil,
                            "(\(voice)) eight lanes, eight rows listed")
                    let rows = (0..<ids.count).compactMap { ReorderLineProbe.row(scope, name, $0) }
                    guard rows.count == ids.count else { return }
                    let sheet = sheetFrame()
                    print("VX-1275 EIGHT (\(voice)): sheet \(sheet) rows \(rows.map { "\(Int($0.minX))…\(Int($0.maxX)) h\(Int($0.height))" })")
                    #expect(abs(sheet.width - 480) <= 0.5, "(\(voice)) the sheet at its narrowest")
                    for (index, row) in rows.enumerated() {
                        #expect(row.minX >= sheet.minX + 16 - 0.5 && row.maxX <= sheet.maxX - 16 + 0.5,
                                "(\(voice)) row \(index) stands inside the sheet's padding: \(row) in \(sheet)")
                    }
                }
            }
        }
    }

    /// **The chip off lists nothing and mints no lane** — before it is ever
    /// pressed, and after it is turned on and off again.
    @Test func theChipOffListsNothingAndMintsNoLane() async throws {
        try await withLaneListTags(["monday", "tuesday", "wednesday"]) { session, db, ids in
            let readings = ReadingsViewModel(session: session)
            let model = RuleEditorModel(session: session, mintingIn: "")
            await model.load()
            model.mintName = "this week"
            MintGatheringProbe.pressQuickPath = nil
            let scope = "new-gathering-off-\(UUID().uuidString)"
            let name = MintGatheringSheet.lanesProbe
            try await laneListMounted(MintGatheringSheet(model: model, readings: readings), width: 560, scope: scope) { _ in
                for id in ids { model.add(.tag(id), into: nil) }
                await laneListSettle(until: { MintGatheringProbe.pressQuickPath != nil })
                #expect(ReorderLineProbe.row(scope, name, 0) == nil, "the chip off: nothing listed")

                let press = try #require(MintGatheringProbe.pressQuickPath)
                press()
                await laneListSettle(until: { model.lanePerTagOn })
                let pressOff = try #require(MintGatheringProbe.pressQuickPath)
                pressOff()
                await laneListSettle(until: { !model.lanePerTagOn && ReorderLineProbe.row(scope, name, 0) == nil })
                #expect(!model.lanePerTagOn)
                #expect(ReorderLineProbe.row(scope, name, 0) == nil, "turned off again: nothing listed")

                let id = try #require(await model.mint(through: readings), "Create made the gathering")
                let lanes = try await db.read { try Queries.gatheringLanes($0, readingID: id) }
                #expect(lanes.isEmpty, "the chip off mints no lane")
            }
        }
    }
}

@MainActor
private final class LaneListFrameBox {
    var frame: CGRect = .zero
}
