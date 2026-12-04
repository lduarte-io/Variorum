//
//  NewGatheringQuickPathTests.swift
//  VariorumTests
//
//  **VX-1139 — the New Gathering sheet's lanes quick path (Suspected).** The
//  lanes walk saw the mint sheet draw no "a lane for each tag" chip, with ONE
//  parent tag picked (`#week`, five children), and asked whether L-8's second
//  door was unbuilt or unreachable. L-8: "The New Gathering sheet offers the
//  same quick path: pick tags in order → the gathering gathers any of them
//  and gets one lane per tag."
//
//  The pin mounts the sheet and reads what it drew (`MintGatheringProbe` —
//  the chip recorded with the sheet's other faces, and its own press) in the
//  walk's state and on the road the quick path is drawn for: two or more tags
//  picked, in order. The chip shows as soon as two are picked, and its on
//  switches the rule to "any of these" (R-1151-14).
//
//  Its tests join `GatheringRuleGateTests` (an extension of that serialized
//  suite): the sheet's probe is one process-wide slot, and that suite mounts
//  the same sheet, so the two must never run side by side.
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
    private func withQuickPathTags<T>(
        _ body: @MainActor (AppSession, AppDatabase, _ week: String, _ days: [String]) async throws -> T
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1139))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let week = try session.operations.createTag(name: "week").id
            var days: [String] = []
            for day in ["monday", "tuesday", "wednesday"] {
                days.append(try session.operations.createTag(parent: week, name: day).id)
            }
            return try await body(session, db, week, days)
        }
    }

    private func quickPathPump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }

    private func quickPathSettle(until condition: () -> Bool = { false }) async {
        for _ in 0..<30 where !condition() {
            quickPathPump()
            for _ in 0..<10 { await Task.yield() }
        }
    }

    private func quickPathMounted(_ view: some View, _ run: () async throws -> Void) async throws {
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 640, height: 640),
            styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer {
            window.orderOut(nil)
            window.close()
        }
        window.contentView = NSHostingView(rootView: view)
        window.orderFrontRegardless()
        await quickPathSettle()
        try await run()
    }

    private func quickPathGroupRow(_ model: RuleEditorModel) -> RuleEditing.Row? {
        model.rows.first { if case .group = $0.kind { true } else { false } }
    }

    /// **The walk's state**: one parent tag picked — no quick path is offered
    /// (the rule gathers one tag; L-8's path is "pick tags in order").
    @Test func oneParentTagPickedOffersNoQuickPath() async throws {
        try await withQuickPathTags { session, _, week, _ in
            let model = RuleEditorModel(session: session, mintingIn: "")
            await model.load()
            MintGatheringProbe.drawn = nil
            try await quickPathMounted(MintGatheringSheet(model: model, readings: ReadingsViewModel(session: session))) {
                model.add(.tag(week), into: nil)
                await quickPathSettle(until: { MintGatheringProbe.drawn?.createEnabled == true })
                #expect(MintGatheringProbe.drawn?.createEnabled == true, "the rule is drafted")
                #expect(MintGatheringProbe.drawn?.quickPath == nil, "one tag: no quick path")
            }
        }
    }

    /// **The road the quick path is drawn for**: monday then tuesday picked —
    /// "all of these", the chip, off; "any of these" — still off; turned on,
    /// Create makes the gathering with one lane per tag, in the order picked.
    @Test func tagsPickedInOrderAsAnyOfOfferTheQuickPathAndMakeOneLanePerTag() async throws {
        try await withQuickPathTags { session, db, _, days in
            let readings = ReadingsViewModel(session: session)
            let model = RuleEditorModel(session: session, mintingIn: "")
            await model.load()
            model.mintName = "this week"
            MintGatheringProbe.drawn = nil
            try await quickPathMounted(MintGatheringSheet(model: model, readings: readings)) {
                model.add(.tag(days[0]), into: nil)
                model.add(.tag(days[1]), into: nil)
                await quickPathSettle(until: { MintGatheringProbe.drawn?.createEnabled == true })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false),
                        "a second pick makes \"all of these\" — the chip is drawn there, off (R-1151-14)")

                let group = try #require(quickPathGroupRow(model), "the rule's group row")
                model.setCombinator(.any, of: group)
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath != nil })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false),
                        "\"any of these\": the chip is drawn, off")
                #expect(model.quickPathTagIDs == [days[0], days[1]], "the tags in the order picked")

                model.mintLanePerTag = true
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: true) })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: true))

                let id = try #require(await model.mint(through: readings), "Create made the gathering")
                let lanes = try await db.read { try Queries.gatheringLanes($0, readingID: id) }
                #expect(lanes.map(\.lane.rule) == [.tag(days[0]), .tag(days[1])], "one lane per tag, in order")
                let reading = try await db.read { try Queries.reading($0, id: id) }
                #expect(RuleGrammar.decode(reading?.querySpec) == .or([.tag(days[0]), .tag(days[1])]),
                        "the gathering gathers any of them")
            }
        }
    }

    /// **R-1151-14 — the chip with two tags.** It is offered as soon as two
    /// tags are picked, under "all of these" too; pressing it ON switches the
    /// rule to "any of these" (a lane per tag needs that); pressing it OFF
    /// leaves the rule as it stands; and a lane per tag is never born under
    /// "all of these". RED ON OLD: two picks make "all of these", where the
    /// chip was not drawn.
    @Test func twoTagsPickedOfferTheChipAndTurningItOnGathersAnyOfThem() async throws {
        try await withQuickPathTags { session, db, _, days in
            let readings = ReadingsViewModel(session: session)
            let model = RuleEditorModel(session: session, mintingIn: "")
            await model.load()
            model.mintName = "this week"
            MintGatheringProbe.drawn = nil
            MintGatheringProbe.pressQuickPath = nil
            let any = RuleTerm.or([.tag(days[0]), .tag(days[1])])
            let all = RuleTerm.and([.tag(days[0]), .tag(days[1])])
            try await quickPathMounted(MintGatheringSheet(model: model, readings: readings)) {
                model.add(.tag(days[0]), into: nil)
                model.add(.tag(days[1]), into: nil)
                await quickPathSettle(until: { MintGatheringProbe.drawn?.createEnabled == true })
                try #require(RuleGrammar.decode(model.mintSpec) == all, "the premise: two picks make \"all of these\"")
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false),
                        "two tags picked: the chip is drawn, off — under \"all of these\" too")
                #expect(model.quickPathTagIDs == [days[0], days[1]], "the tags in the order picked")

                // On: the rule switches to "any of these".
                let press = try #require(MintGatheringProbe.pressQuickPath, "the chip's own press")
                press()
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: true) })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: true), "pressed: on")
                #expect(RuleGrammar.decode(model.mintSpec) == any, "turning it on switches the rule to \"any of these\"")

                // Off: the rule stays as it stands.
                let pressOff = try #require(MintGatheringProbe.pressQuickPath, "the chip's own press")
                pressOff()
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false) })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false), "pressed again: off")
                #expect(RuleGrammar.decode(model.mintSpec) == any, "turning it off leaves the rule as it stands")

                // On again, then "all of these" chosen on the group row: the
                // chip reads off there, and Create makes no lane.
                let pressOn = try #require(MintGatheringProbe.pressQuickPath, "the chip's own press")
                pressOn()
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: true) })
                let group = try #require(quickPathGroupRow(model), "the rule's group row")
                model.setCombinator(.all, of: group)
                await quickPathSettle(until: { RuleGrammar.decode(model.mintSpec) == all })
                #expect(RuleGrammar.decode(model.mintSpec) == all, "\"all of these\" is hers to choose")
                await quickPathSettle(until: { MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false) })
                #expect(MintGatheringProbe.drawn?.quickPath == BookLanesCopy.quickPathChip(on: false),
                        "under \"all of these\" the chip reads off")
                let id = try #require(await model.mint(through: readings), "Create made the gathering")
                let lanes = try await db.read { try Queries.gatheringLanes($0, readingID: id) }
                #expect(lanes.isEmpty, "no lane per tag is born under \"all of these\"")
            }
        }
    }
}
