//
//  LaneReorderTests.swift
//  VariorumTests
//
//  **VX-1274 — Gathering Settings ▸ Lanes reorders by the app's drag
//  mechanic.** Her words (her look, step 11): "the drag is awkward, doesn't
//  have the line showing where it'll drop. we should never have a bad drag
//  mechanic in this app!!" The rows had a bare `.draggable` and
//  `.dropDestination`: no targeted state, no line, the whole row as the drag's
//  image, and no slot after the last lane at all.
//
//  The pins read the reorder list's DEBUG oracle (`ReorderLineProbe` — a
//  SwiftUI drop cannot be driven by a synthetic drag in this host): a gap's
//  hover act and drop act are the very closures a real drag calls, and the
//  lit line's frame is recorded where it draws.
//
//  - the order rule, pure, for every row and every gap (the end included);
//  - a lane held over each gap lights ONE line, centred in that gap — and
//    the dragged lane's own two gaps, and a drag of no lane of this list,
//    light nothing;
//  - a drop writes the whole set once, in its new order, and a drop that
//    would change nothing writes nothing;
//  - the drag's twins, Move Up / Move Down, are the row's right-click.
//
//  RED ON OLD (the sheet before VX-1274): no gap target stands, so the first
//  claim of each mounted test fails.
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
@Suite("VX-1274 — a gathering's lanes reorder with a line where they land", .serialized, .leftWindowsLetGo)
struct LaneReorderTests {
    private func pump(_ seconds: TimeInterval = 0.03) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(until condition: () -> Bool = { false }, turns: Int = 40) async {
        for _ in 0..<turns where !condition() {
            pump()
            for _ in 0..<5 { await Task.yield() }
        }
    }

    private func withLanesWorld<T>(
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1274))
        } operation: { @MainActor in
            try await body(AppSession(database: db), db)
        }
    }

    /// A gathering of the week with four one-tag lanes, mounted in its
    /// settings sheet under its own probe scope.
    private func withMountedLanes(
        _ body: @MainActor (AppSession, AppDatabase, _ readingID: String, _ lanes: [GatheringLanes.Lane],
                            _ scope: String) async throws -> Void
    ) async throws {
        try await withLanesWorld { session, db in
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            var lanes: [GatheringLanes.Lane] = []
            for day in ["monday", "tuesday", "wednesday", "thursday"] {
                lanes.append(.init(rule: .tag(try ops.createTag(parent: week, name: day).id)))
            }
            let g = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(g.id, lanes: lanes)
            let reading = try #require(try await db.read { try Queries.reading($0, id: g.id) })
            let settings = BookSettingsModel(session: session, readingID: g.id)
            await settings.load(for: reading)
            let structure = BookStructureModel(session: session, readingID: g.id)
            structure.adopt(.init(reading: reading, sections: [], deletedSections: [], assignments: [:]))

            let scope = "lane-reorder-\(UUID().uuidString)"
            ReorderLineProbe.forgetAll()
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 560, height: 900),
                styleMask: [.titled, .resizable], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
                ReorderLineProbe.forgetAll()
            }
            window.contentView = NSHostingView(
                rootView: BookSettingsSheet(structure: structure, model: settings).debugProbeScope(scope))
            window.orderFrontRegardless()
            await settle(until: { ReorderLineProbe.gap(scope, BookSettingsSheet.lanesProbe, lanes.count) != nil })
            try await body(session, db, g.id, lanes, scope)
        }
    }

    private func stored(_ db: AppDatabase, _ id: String) async throws -> [GatheringLanes.Lane] {
        try await db.read { GatheringLanes.decode(try Queries.reading($0, id: id)?.lanes) }
    }

    // MARK: - The order rule, pure

    /// Every row into every gap of lists of one to six: the row lands in that
    /// slot (the oracle: take it out, put it back where the gap stood), and
    /// its own two gaps change nothing. `GatheringLaneEdits.moved` — the
    /// sheet's write — answers the same over lanes; Move Up / Move Down are
    /// the one-step moves, nil at the edges.
    @Test func theOrderRuleMovesEveryRowToEveryGap() {
        for count in 1...6 {
            let items = Array(0..<count)
            let lanes = items.map { GatheringLanes.Lane(rule: .tag("t\($0)")) }
            for from in 0..<count {
                for gap in 0...count {
                    let before = ReorderGaps.before(gap: gap, count: count)
                    let expected: [Int]? = {
                        guard gap != from, gap != from + 1 else { return nil }
                        var new = items
                        let item = new.remove(at: from)
                        new.insert(item, at: gap > from ? gap - 1 : gap)
                        return new
                    }()
                    #expect(ReorderGaps.changes(from: from, gap: gap, count: count) == (expected != nil),
                            "count \(count): row \(from) into gap \(gap)")
                    #expect(ReorderGaps.moved(items, from: from, before: before) == expected,
                            "count \(count): row \(from) into gap \(gap)")
                    #expect(GatheringLaneEdits.moved(lanes, from: from, before: before)
                            == expected.map { $0.map { lanes[$0] } },
                            "lanes — count \(count): row \(from) into gap \(gap)")
                }
                #expect(ReorderGaps.moved(items, at: from, up: true)
                        == (from == 0 ? nil : ReorderGaps.moved(items, from: from, before: from - 1)))
                #expect(ReorderGaps.moved(items, at: from, up: false)
                        == (from == count - 1 ? nil : ReorderGaps.moved(
                            items, from: from, before: ReorderGaps.before(gap: from + 2, count: count))))
            }
        }
        // A `before` past either end is held to it.
        #expect(ReorderGaps.moved([0, 1, 2], from: 2, before: -4) == [2, 0, 1])
        #expect(ReorderGaps.moved([0, 1, 2], from: 0, before: 9) == [1, 2, 0])
        #expect(ReorderGaps.moved([0, 1, 2], from: 3, before: 0) == nil, "no such row")
    }

    /// New Gathering keeps her order beside the rule: the arranged ids still
    /// picked, then the ones picked since, in the order picked.
    @Test func herArrangementSurvivesAPickAndADrop() {
        #expect(GatheringLaneEdits.arranged(["a", "b", "c"], order: []) == ["a", "b", "c"])
        #expect(GatheringLaneEdits.arranged(["a", "b", "c"], order: ["c", "a", "b"]) == ["c", "a", "b"])
        #expect(GatheringLaneEdits.arranged(["a", "b", "c", "d"], order: ["c", "a", "b"]) == ["c", "a", "b", "d"],
                "a tag picked after she arranged the list joins the end")
        #expect(GatheringLaneEdits.arranged(["a", "c"], order: ["c", "a", "b"]) == ["c", "a"],
                "a tag taken out of the rule leaves the list; the rest keep her order")
    }

    // MARK: - The line (mounted)

    /// **The lit line stands in the gap the lane will land in — and only
    /// where the order would change.** Monday (row 0) in flight: gaps 0 and 1
    /// are its own place and light nothing; gaps 2 and 3 light a line centred
    /// on the gap between two rows, the end zone (gap 4) one centred just
    /// under the last row. Wednesday (row 2) in flight: its own gaps 2 and 3
    /// light nothing, gap 0 lights above monday. A target left clears its
    /// line; a drag of no lane of this list lights nothing. RED ON OLD at the
    /// first claim: no gap target stands.
    @Test func aLaneHeldOverAGapLightsOneLineCentredInThatGap() async throws {
        try await withMountedLanes { _, _, _, lanes, scope in
            let name = BookSettingsSheet.lanesProbe
            let count = lanes.count
            #expect(ReorderLineProbe.gap(scope, name, 0) != nil,
                    "each lane row stands as a drop target naming the gap before it")
            guard let first = ReorderLineProbe.gap(scope, name, 0) else { return }
            let rows = (0..<count).compactMap { ReorderLineProbe.row(scope, name, $0) }
            try #require(rows.count == count, "every row's frame is recorded")

            for from in [0, 2] {
                _ = first.begin(from)
                for gap in 0...count {
                    let target = try #require(ReorderLineProbe.gap(scope, name, gap), "gap \(gap)")
                    target.targeted(true)
                    await settle(turns: 6)
                    let line = ReorderLineProbe.line(scope, name)
                    if ReorderGaps.changes(from: from, gap: gap, count: count) {
                        let drawn = try #require(line, "row \(from) over gap \(gap): the line draws")
                        let seat = gap < count ? rows[gap].minY : rows[count - 1].maxY
                        print("VX-1274 LINE row \(from) gap \(gap): line midY \(drawn.midY) seat \(seat) h \(drawn.height)")
                        #expect(abs(drawn.midY - seat) <= 1.5,
                                "row \(from) over gap \(gap): the line is centred in the gap (\(drawn.midY) vs \(seat))")
                        #expect(abs(drawn.height - ReorderLineMetrics.lineThickness) <= 0.5)
                        #expect(drawn.minX >= rows[0].minX - 0.5 && drawn.maxX <= rows[0].maxX + 0.5,
                                "the line spans the rows, no wider")
                    } else {
                        #expect(line == nil, "row \(from) over its own gap \(gap): nothing lights")
                    }
                    target.targeted(false)
                    await settle(turns: 4)
                    #expect(ReorderLineProbe.line(scope, name) == nil, "the line leaves with the hover (gap \(gap))")
                }
                // A drop on a target that is not this list's ends the flight.
                #expect(first.accept([ReorderRowToken(listID: "another list", index: from)]) == false,
                        "another list's row is never taken")
            }

            // Nothing of this list in flight: no line anywhere.
            let end = try #require(ReorderLineProbe.gap(scope, name, count))
            end.targeted(true)
            await settle(turns: 6)
            #expect(ReorderLineProbe.line(scope, name) == nil, "a drag that began elsewhere lights nothing")
            end.targeted(false)
        }
    }

    /// **The drop writes the whole set once, in its new order** — monday into
    /// the end zone stands last — and a drop on the dragged lane's own gap
    /// writes nothing and says no (the image slides back). RED ON OLD at the
    /// first claim: no gap target stands.
    @Test func aDropWritesTheWholeSetInItsNewOrder() async throws {
        try await withMountedLanes { _, db, readingID, lanes, scope in
            let name = BookSettingsSheet.lanesProbe
            let count = lanes.count
            #expect(ReorderLineProbe.gap(scope, name, count) != nil, "the end zone stands under the last lane")
            guard let end = ReorderLineProbe.gap(scope, name, count) else { return }

            let token = end.begin(0)
            #expect(end.accept([token]), "monday into the end zone acts")
            let moved = [lanes[1], lanes[2], lanes[3], lanes[0]]
            for _ in 0..<100 {
                if try await stored(db, readingID) == moved { break }
                await settle(turns: 2)
            }
            #expect(try await stored(db, readingID) == moved, "monday is the last lane; the rest keep their order")

            // A drop on the dragged lane's own gap: nothing written.
            let own = try #require(ReorderLineProbe.gap(scope, name, 1))
            let again = own.begin(1)
            #expect(own.accept([again]) == false, "a drop that changes nothing is refused")
            await settle(turns: 10)
            #expect(try await stored(db, readingID) == moved, "nothing written")
        }
    }

    // MARK: - The twins

    /// Move Up / Move Down are the drag's twins on the row's own right-click:
    /// declared once, `.contextMenu` doors, rendered by the sheet's rows and
    /// by New Gathering's lanes list (the registry walk unions both).
    @Test func theDragsTwinsAreTheRowsMenu() {
        for act in [CapabilityID.moveLaneUp, .moveLaneDown] {
            #expect(CapabilityRegistry.all.filter { $0.id == act }.count == 1, "\(act) declared once")
            #expect(CapabilityRegistry.capability(act).doors.contains(.contextMenu))
            #expect(BookSettingsSheet.contextMenuCapabilities.contains(act), "\(act) on a Lanes row's menu")
            #expect(MintGatheringSheet.contextMenuCapabilities.contains(act), "\(act) on New Gathering's lane rows")
        }
    }
}
