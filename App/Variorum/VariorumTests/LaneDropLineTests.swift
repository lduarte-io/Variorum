//
//  LaneDropLineTests.swift
//  VariorumTests
//
//  **The filled lane's drop line (R-1151-12).** A lane heading lights under a
//  note in flight only where the move can work (the false-offer rule,
//  SurfaceContracts "Lanes in a gathering"), and what the lit line shows must
//  be the lane the drop moves the note into. On a heading whose target takes
//  the air above it, a line drawn at the target's TOP stands just under the
//  previous lane's last note — it reads as "the end of the lane above" while
//  the drop moves the note into the lane below.
//
//  THE ORACLE, per face (page · navigator · List): light a heading's target
//  the way a drag does (its hover act, with a note in flight whose move there
//  can work) and read where its line draws (`LaneDropProbe.line`). The line
//  must hang from the foot of the heading — under the name of the lane the
//  drop moves the note into, never above it: its top within a point of the
//  heading target's foot, which is the name's own line on every face. RED ON
//  OLD: the line drew at the target's top (the air's top on the page; the
//  row's top edge, against the previous lane's last row, in the navigator and
//  List).
//
//  The rooms under an EMPTY lane's heading (VX-1146) keep their line at their
//  own top — right under that empty lane's name — a guard, green on both
//  sides.
//
//  A SwiftUI `dropDestination` cannot be driven by a synthetic drag in this
//  host (`EmptyLaneDropTests`' note), so the hover is the target's own act,
//  read through the DEBUG oracle.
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
@Suite("R-1151-12 — a lit lane line stands under the name of the lane it moves into", .serialized, .leftWindowsLetGo)
struct LaneDropLineTests {
    /// The week: `#week`, lanes monday · tuesday · wednesday · thursday (one
    /// tag each); notes in monday, tuesday and thursday, wednesday EMPTY, and
    /// one note wearing `#week` alone, so "unfiled" trails. Every kind of
    /// heading target stands: a filled lane under a filled lane (tuesday), an
    /// empty lane under a filled one (wednesday), a filled lane under an empty
    /// one (thursday — its air is wednesday's room), and "unfiled".
    struct Week {
        let session: AppSession
        let db: AppDatabase
        let gathering: String
        let monday: [String]
    }

    @MainActor
    struct Rig {
        let model: BookViewModel
        let structure: BookStructureModel
        let window: NSWindow
        let hosting: NSView
        let observe: Task<Void, Never>

        func close() {
            structure.laneMoves.endDrag()
            observe.cancel()
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
    }

    private func withWeek<T>(_ body: @MainActor (Week) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            // Live uuids: the drop oracle keys on the book's id, and suites run
            // in parallel.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 115_112))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            var tags: [String: String] = [:]
            for path in ["week", "monday", "tuesday", "wednesday", "thursday"] {
                tags[path] = try ops.createTag(name: path).id
            }
            let week = try #require(tags["week"])
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            var lanes: [GatheringLanes.Lane] = []
            for day in ["monday", "tuesday", "wednesday", "thursday"] {
                lanes.append(.init(rule: .tag(try #require(tags[day]))))
            }
            try ops.setGatheringLanes(gathering.id, lanes: lanes)
            func note(_ day: String?, _ n: Int) throws -> String {
                let post = try ops.createPost(title: "\(day ?? "loose") \(n)")
                _ = try ops.newBlock(in: post.id, text: "A line for \(day ?? "the week"), note \(n).")
                try ops.applyTag(week, toPost: post.id)
                if let day { try ops.applyTag(try #require(tags[day]), toPost: post.id) }
                return post.id
            }
            let monday = try (0..<2).map { try note("monday", $0) }
            _ = try (0..<2).map { try note("tuesday", $0) }
            _ = try note("thursday", 0)
            _ = try note(nil, 0)
            return try await body(Week(session: session, db: db, gathering: gathering.id, monday: monday))
        }
    }

    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    private func settle(_ rig: Rig, until predicate: () -> Bool, turns: Int = 150) async {
        for _ in 0..<turns {
            rig.hosting.layoutSubtreeIfNeeded()
            rig.window.layoutIfNeeded()
            rig.window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if predicate() { return }
        }
    }

    private func mount(_ week: Week) async throws -> Rig {
        let model = BookViewModel(session: week.session, readingID: week.gathering)
        await model.adopt(try await week.db.read { [id = week.gathering] in
            try Queries.assembleReading($0, readingID: id)
        })
        let structure = BookStructureModel(session: week.session, readingID: week.gathering)
        // The structure's observation, by hand (a hosted `.task` does not fire
        // under the test host — `LaneMoveFacesTests`' road).
        let observe = Task { await structure.start() }
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: 1200, height: 900),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(
            rootView: BookView(
                session: week.session, readingID: week.gathering, model: model, structure: structure))
        hosting.frame = NSRect(x: 0, y: 0, width: 1200, height: 900)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        let rig = Rig(model: model, structure: structure, window: window, hosting: hosting, observe: observe)
        await settle(rig, until: { structure.lanes.count == 4 && structure.mode == .outline })
        try #require(structure.lanes.count == 4, "the premise: the four lanes are read")
        structure.mode = .outline
        return rig
    }

    private func key(_ lane: Int) -> String { BookLanes.key(lane) }

    /// A monday note in flight — every other lane and "unfiled" can take it.
    private func fly(_ rig: Rig, _ week: Week) async throws {
        _ = rig.structure.postDragPayload(week.monday[0])
        await settle(rig, until: { rig.structure.laneMoves.lit.count >= 4 })
        try #require(rig.structure.laneMoves.lit.count >= 4, "the premise: the planner lit the destinations")
    }

    /// Lights the target named `name` on `face` the way a drag's arrival
    /// does, reads where its line draws, then lets the drag leave.
    private func litLine(
        _ rig: Rig, _ g: String, _ face: LaneDropSite.Face, _ name: String
    ) async throws -> (target: CGRect, line: CGRect) {
        let region = try #require(LaneDropProbe.region(g, face, named: name), "\(name) stands on the \(face)")
        try #require(
            rig.structure.dropLights(region.site.site, entries: rig.model.entries),
            "the premise: the move into \(name) can work, so its target lights")
        region.targeted(true)
        await settle(rig, until: { LaneDropProbe.line(g, face, named: name) != nil })
        let line = try #require(LaneDropProbe.line(g, face, named: name), "\(name)'s line draws while it is lit")
        let target = LaneDropProbe.region(g, face, named: name)?.frame ?? region.frame
        print("VX-1151 R-12 LINE (\(face.rawValue), \(name)): target", target, "· line", line)
        region.targeted(false)
        await settle(rig, until: { LaneDropProbe.line(g, face, named: name) == nil })
        return (target, line)
    }

    /// The claim on a HEADING: the line hangs from the heading's foot (the
    /// name's own line), never above the name.
    private func expectUnderTheName(_ lit: (target: CGRect, line: CGRect), _ what: String) {
        #expect(lit.line.minY >= lit.target.maxY - 0.5,
                "\(what): the lit line stands under the lane's name, not above it (line top \(lit.line.minY), heading foot \(lit.target.maxY))")
        #expect(lit.line.minY <= lit.target.maxY + 1,
                "\(what): the lit line hangs from the heading's foot (line top \(lit.line.minY), heading foot \(lit.target.maxY))")
    }

    /// **RED ON OLD — the page.** Each kind of heading target's line stands
    /// under its lane's name; wednesday's room (the air above thursday's
    /// name) keeps its line at its own top, right under wednesday's name.
    @Test func onThePageTheLitLineStandsUnderTheLanesName() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            let names = [key(1), key(2), key(3), "unfiled", "air-" + key(3)]
            await settle(rig, until: {
                names.allSatisfy { (LaneDropProbe.region(g, .page, named: $0)?.frame.height ?? 0) > 0 }
            })
            try await fly(rig, week)

            expectUnderTheName(try await litLine(rig, g, .page, key(1)), "tuesday (under monday's notes)")
            let wednesday = try await litLine(rig, g, .page, key(2))
            expectUnderTheName(wednesday, "wednesday (empty, under tuesday's notes)")
            expectUnderTheName(try await litLine(rig, g, .page, key(3)), "thursday (under wednesday's room)")
            expectUnderTheName(try await litLine(rig, g, .page, "unfiled"), "unfiled (under thursday's note)")

            // The guard: the room under empty wednesday keeps its line at its
            // own top — under wednesday's name, above thursday's.
            let room = try await litLine(rig, g, .page, "air-" + key(3))
            #expect(abs(room.line.minY - room.target.minY) <= 0.5, "the room's line stands at the room's top")
            #expect(room.line.minY >= wednesday.target.maxY - 0.5, "…which is under wednesday's name")
        }
    }

    /// **RED ON OLD — the navigator.** A lane row's line stands under its
    /// name, never on the edge it shares with the previous lane's last row.
    @Test func inTheNavigatorTheLitLineStandsUnderTheLanesName() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            let names = [key(1), key(2), key(3), "unfiled"]
            await settle(rig, until: {
                names.allSatisfy { (LaneDropProbe.region(g, .navigator, named: $0)?.frame.height ?? 0) > 0 }
            })
            try await fly(rig, week)

            expectUnderTheName(try await litLine(rig, g, .navigator, key(1)), "tuesday's row")
            expectUnderTheName(try await litLine(rig, g, .navigator, key(2)), "wednesday's row (empty)")
            expectUnderTheName(try await litLine(rig, g, .navigator, key(3)), "thursday's row")
            expectUnderTheName(try await litLine(rig, g, .navigator, "unfiled"), "unfiled's row")
        }
    }

    /// **RED ON OLD — List.** A lane heading's line stands under its name;
    /// the section gap under empty wednesday (its room) keeps its line at its
    /// own top.
    @Test func inTheListTheLitLineStandsUnderTheLanesName() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            rig.structure.mode = .list
            let names = [key(1), key(2), key(3), "unfiled", "room-" + key(2)]
            await settle(rig, until: {
                names.allSatisfy { (LaneDropProbe.region(g, .list, named: $0)?.frame.height ?? 0) > 0 }
            })
            try await fly(rig, week)

            expectUnderTheName(try await litLine(rig, g, .list, key(1)), "tuesday's heading")
            let wednesday = try await litLine(rig, g, .list, key(2))
            expectUnderTheName(wednesday, "wednesday's heading (empty)")
            expectUnderTheName(try await litLine(rig, g, .list, key(3)), "thursday's heading")
            expectUnderTheName(try await litLine(rig, g, .list, "unfiled"), "unfiled's heading")

            let room = try await litLine(rig, g, .list, "room-" + key(2))
            #expect(abs(room.line.minY - room.target.minY) <= 0.5, "the room's line stands at the room's top")
            #expect(room.line.minY >= wednesday.target.maxY - 0.5, "…which is under wednesday's name")
        }
    }
}
