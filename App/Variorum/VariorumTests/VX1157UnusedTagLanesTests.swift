//
//  VX1157UnusedTagLanesTests.swift
//  VariorumTests (Mac)
//
//  VX-1157 — the Delete Unused Tags sheet names the lanes a checked tag is
//  named by, which stay when the tag goes (a tag named only by an empty lane
//  still counts unused; removing a tag never removes a lane). The words are
//  PROVISIONAL (P-1151-B4-2); the pins hold their facts: which lanes, in
//  which gathering, "empty" only where every such lane is a one-tag lane of a
//  checked tag, the boxes followed, the count past three gatherings.
//
//  An Improvement: the old sheet named no lane, so these are red on old by
//  construction. The read itself is pinned in core (`LaneTagUsesTests`).
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withSweepWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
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
        // A new wing's position is a fractional index with per-call jitter.
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1157))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

@MainActor
@Suite("VX-1157 — the sweep's confirm names the lanes a checked tag is named by", .serialized)
struct VX1157UnusedTagLanesTests {
    private typealias Use = Queries.LaneTagUse

    private static let week = Use(gatheringID: "g-week", gatheringName: "week", lanes: [
        .init(name: "monday", tagIDs: ["mon"], oneTagID: "mon"),
        .init(name: "midweek", tagIDs: ["tue", "wed"], oneTagID: nil),
    ])

    @Test func oneLinePerGatheringNamingItsLanes() {
        #expect(TagManagerCopy.laneLines([Self.week], checked: ["mon"])
                == ["Also named by the lane \u{201C}monday\u{201D} in \u{201C}week\u{201D} \u{2014} the lane will stay, empty."])
        #expect(TagManagerCopy.laneLines([Self.week], checked: ["tue"])
                == ["Also named by the lane \u{201C}midweek\u{201D} in \u{201C}week\u{201D} \u{2014} the lane will stay."],
                "a longer rule is never said empty")
        #expect(TagManagerCopy.laneLines([Self.week], checked: ["mon", "wed"])
                == ["Also named by the lanes \u{201C}monday\u{201D} and \u{201C}midweek\u{201D} in \u{201C}week\u{201D} "
                    + "\u{2014} the lanes will stay."])
        let threeLanes = Use(gatheringID: "g", gatheringName: "days", lanes: [
            .init(name: "a", tagIDs: ["x"], oneTagID: "x"),
            .init(name: "b", tagIDs: ["y"], oneTagID: "y"),
            .init(name: "c", tagIDs: ["z"], oneTagID: "z"),
        ])
        #expect(TagManagerCopy.laneLines([threeLanes], checked: ["x", "y", "z"])
                == ["Also named by 3 lanes in \u{201C}days\u{201D} \u{2014} the lanes will stay, empty."])
        #expect(TagManagerCopy.laneLines([Self.week], checked: ["other"]).isEmpty, "no checked tag, no line")
        #expect(TagManagerCopy.laneLines([], checked: ["mon"]).isEmpty)
    }

    @Test func pastThreeGatheringsTheRestAreCounted() {
        let uses = (1...5).map { n in
            Use(gatheringID: "g\(n)", gatheringName: "g\(n)", lanes: [.init(name: "m", tagIDs: ["mon"], oneTagID: "mon")])
        }
        let five = TagManagerCopy.laneLines(uses, checked: ["mon"])
        #expect(five.count == 4)
        #expect(five.prefix(3).map { $0.contains("\u{201C}g1\u{201D}") || $0.contains("\u{201C}g2\u{201D}")
                                     || $0.contains("\u{201C}g3\u{201D}") } == [true, true, true])
        #expect(five.last == "Also named by lanes in 2 more gatherings.")
        #expect(TagManagerCopy.laneLines(Array(uses.prefix(4)), checked: ["mon"]).last
                == "Also named by lanes in 1 more gathering.")
        #expect(TagManagerCopy.laneLines(Array(uses.prefix(3)), checked: ["mon"]).count == 3)
    }

    /// The pane's road: the model reads the wing's lanes; the sheet's boxes
    /// decide which lines show — unchecking the tag takes its line away.
    @Test func theSheetFollowsItsBoxes() async throws {
        try await withSweepWorld { session, _ in
            let ops = session.operations
            let monday = try ops.createTag(name: "monday")
            let worn = try ops.createTag(name: "worn")
            let note = try ops.createPost(title: "a note")
            try ops.applyTag(worn.id, toPost: note.id)
            let gathering = try ops.createReading(
                name: "week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(worn.id)))
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(monday.id))])

            let model = TagsViewModel(session: session)
            let unused = try await session.database.read { try Queries.unusedTags($0, wingID: "") }
            #expect(unused.map(\.id) == [monday.id], "the premise: an empty lane's tag counts unused")
            var selection = TagManagerPane.selection(for: unused)
            let uses = await model.laneTagUses(wingID: "")
            #expect(TagManagerCopy.laneLines(uses, checked: Set(selection.checkedIDs))
                    == ["Also named by the lane \u{201C}monday\u{201D} in \u{201C}week\u{201D} \u{2014} the lane will stay, empty."])
            selection.toggle(monday.id)
            #expect(TagManagerCopy.laneLines(uses, checked: Set(selection.checkedIDs)).isEmpty)
        }
    }

    /// **The lane read names the wing the boxes list, not the app's wing.**
    /// A wing switch restarts the pane's unused listing, and until the new
    /// wing's listing lands the door's boxes are still the old wing's tags.
    /// The press hands the read the listing's own wing (`unusedWingID`), so
    /// the lines speak of the lanes those boxes' tags are named by; a read of
    /// the app's current wing would find the other wing's lanes, and the
    /// warning would be silently missing.
    ///
    /// RED ON OLD by behavioural revert — the read's wing back to the app's:
    /// `let wingID = session.wing.currentID` as the first line of
    /// `TagsViewModel.laneTagUses(wingID:)`.
    @Test func theLaneReadNamesTheWingTheBoxesListInASwitchsGap() async throws {
        try await withSweepWorld { session, _ in
            let ops = session.operations
            let monday = try ops.createTag(name: "monday")
            let worn = try ops.createTag(name: "worn")
            let note = try ops.createPost(title: "a note")
            try ops.applyTag(worn.id, toPost: note.id)
            let gathering = try ops.createReading(
                name: "week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(worn.id)))
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(monday.id))])
            let garden = try ops.createWing(name: "Garden")

            let model = TagsViewModel(session: session)
            let listing = Task { await model.startUnused() }
            defer { listing.cancel() }
            let deadline = Date().addingTimeInterval(5)
            while model.unused.map(\.id) != [monday.id], Date() < deadline {
                try await Task.sleep(for: .milliseconds(10))
            }
            #expect(model.unused.map(\.id) == [monday.id], "the premise: Home's listing landed")

            // The switch from the main window: the app's wing moves at once;
            // the pane's new listing has not landed.
            session.wing.switchTo(garden.id)
            #expect(session.wing.currentID == garden.id, "the premise: the app's wing moved")

            // The door's press: the boxes and the wing they are listed in.
            let selection = TagManagerPane.selection(for: model.unused)
            let wing = try #require(model.unusedWingID, "the listing names its wing")
            #expect(wing == "", "the boxes are Home's tags, so the listing's wing is Home")
            let uses = await model.laneTagUses(wingID: wing)
            #expect(TagManagerCopy.laneLines(uses, checked: Set(selection.checkedIDs))
                    == ["Also named by the lane \u{201C}monday\u{201D} in \u{201C}week\u{201D} \u{2014} the lane will stay, empty."],
                    "the lines name the lanes of the wing the boxes list: \(uses.map(\.gatheringName))")
        }
    }
}
