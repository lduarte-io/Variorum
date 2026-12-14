//
//  LanedCardDropTests.swift
//  VariorumTests
//
//  **In a laned gathering no line ever stands between cards** (R-1233-18;
//  the sweep's suspect 1, VX-1276 — the walk's legs C1, C2 and C4). The
//  order inside a lane is the gathering's: a note dropped on a card of
//  another lane moves into THAT lane, where the gathering's order puts it
//  (with the move's tag ask), and on a card of its own lane it moves nothing
//  (the teaching offer speaks after the drop). So a hover on a card lights
//  the card's LANE — its heading's line under the name, and its cards' quiet
//  outline (P-1232-B2-2, the List's face) — where the move can work, and
//  nothing over the note's own lane. The same on the navigator's rows. In a
//  gathering with NO lanes every drop on a card is the teaching offer, so no
//  card lights at all (A-1232-18).
//
//  THE ORACLE: each target's own hover act and where lit lines and outlines
//  draw (`LaneDropProbe` — a line is 2 pt tall, an outline a card's height).
//  RED ON OLD: each claim — the old card drew a 2-pt line at its own top for
//  both hovers, and the lane's heading stayed dark.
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
@Suite("R-1233-18 — a laned gathering's cards light their lane, never a line between cards", .serialized, .leftWindowsLetGo)
struct LanedCardDropTests {
    /// The week: `#week`, lanes monday · tuesday; two notes in each.
    struct Week {
        let session: AppSession
        let db: AppDatabase
        let gathering: String
        let monday: [String]
        let tuesday: [String]
    }

    @MainActor
    struct Rig {
        let model: BookViewModel
        let structure: BookStructureModel
        let window: NSWindow
        let hosting: NSView
        let observe: [Task<Void, Never>]

        func close() {
            structure.laneMoves.endDrag()
            for task in observe { task.cancel() }
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
    }

    /// `laned` false: the same gathering with no lanes.
    private func withWeek<T>(laned: Bool = true, _ body: @MainActor (Week) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1276))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let tuesday = try ops.createTag(name: "tuesday").id
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            if laned {
                try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(monday)), .init(rule: .tag(tuesday))])
            }
            try ops.setReadingSort(gathering.id, field: .createdAt, direction: .asc)
            func note(_ title: String, _ tags: [String]) throws -> String {
                let post = try ops.createPost(title: title)
                _ = try ops.newBlock(in: post.id, text: "A line for \(title).")
                for tag in tags { try ops.applyTag(tag, toPost: post.id) }
                return post.id
            }
            let mondays = try (0..<2).map { try note("monday \($0)", [week, monday]) }
            let tuesdays = try (0..<2).map { try note("tuesday \($0)", [week, tuesday]) }
            return try await body(Week(
                session: session, db: db, gathering: gathering.id, monday: mondays, tuesday: tuesdays))
        }
    }

    /// The run loop's turn, outside the async settle (`RunLoop.run(until:)`
    /// is unavailable from an async context).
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

    private func mount(_ week: Week, laned: Bool = true) async throws -> Rig {
        let model = BookViewModel(session: week.session, readingID: week.gathering)
        await model.adopt(try await week.db.read { [id = week.gathering] in
            try Queries.assembleReading($0, readingID: id)
        })
        let structure = BookStructureModel(session: week.session, readingID: week.gathering)
        let observe = [Task { await model.start() }, Task { await structure.start() }]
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
        if laned {
            await settle(rig, until: { structure.lanes.count == 2 })
            try #require(structure.lanes.count == 2, "the premise: the two lanes are read")
        } else {
            await settle(rig, until: { structure.reading?.kind == .gathering })
            try #require(structure.reading?.kind == .gathering && !structure.lanesActive,
                         "the premise: a gathering with no lanes is read")
        }
        structure.mode = .outline
        let notes = (week.monday + week.tuesday).map(LaneDropSite.noteName)
        await settle(rig, until: {
            [LaneDropSite.Face.page, .navigator].allSatisfy { face in
                notes.allSatisfy { (LaneDropProbe.region(week.gathering, face, named: $0)?.frame.height ?? 0) > 0 }
            }
        })
        return rig
    }

    /// A monday note in flight — the planner lights tuesday (never monday).
    private func fly(_ rig: Rig, _ week: Week) async throws {
        _ = rig.structure.postDragPayload(week.monday[0])
        await settle(rig, until: { rig.structure.laneMoves.lights(.lane(1)) })
        try #require(rig.structure.laneMoves.lights(.lane(1)), "the premise: the planner lit tuesday")
    }

    /// Hovers `target` and returns every lit line or outline on `face`.
    private func lit(
        _ rig: Rig, _ week: Week, _ face: LaneDropSite.Face, over target: String, expect: String?
    ) async throws -> [String: CGRect] {
        let names = [BookLanes.key(0), BookLanes.key(1), "unfiled"]
            + (week.monday + week.tuesday).map(LaneDropSite.noteName)
        let region = try #require(LaneDropProbe.region(week.gathering, face, named: target), "\(target) stands")
        region.targeted(true)
        if let expect {
            await settle(rig, until: { LaneDropProbe.line(week.gathering, face, named: expect) != nil })
        } else {
            await settle(rig, until: { false }, turns: 12)
        }
        var out: [String: CGRect] = [:]
        for name in names {
            if let line = LaneDropProbe.line(week.gathering, face, named: name) { out[name] = line }
        }
        region.targeted(false)
        await settle(rig, until: { names.allSatisfy { LaneDropProbe.line(week.gathering, face, named: $0) == nil } })
        return out
    }

    private func crossLane(_ face: LaneDropSite.Face) async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            try await fly(rig, week)
            let tuesdayHeading = BookLanes.key(1)
            let card = LaneDropSite.noteName(week.tuesday[0])
            let lines = try await lit(rig, week, face, over: card, expect: tuesdayHeading)
            #expect(lines[tuesdayHeading] != nil, "\(face): tuesday's heading lights its line (lit: \(lines.keys.sorted()))")
            for name in week.tuesday.map(LaneDropSite.noteName) {
                let frame = lines[name]
                #expect((frame?.height ?? 0) > 4,
                        "\(face): a tuesday row wears the lane's outline, never a 2-pt line between cards (\(name): \(String(describing: frame)))")
            }
            #expect(week.monday.allSatisfy { lines[LaneDropSite.noteName($0)] == nil } && lines[BookLanes.key(0)] == nil,
                    "\(face): nothing of monday lights (lit: \(lines.keys.sorted()))")
        }
    }

    private func inLane(_ face: LaneDropSite.Face) async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            try await fly(rig, week)
            let lines = try await lit(rig, week, face, over: LaneDropSite.noteName(week.monday[1]), expect: nil)
            #expect(lines.isEmpty,
                    "\(face): a card of the note's own lane lights nothing — the drop there moves nothing (lit: \(lines.keys.sorted()))")
        }
    }

    /// **RED ON OLD.** A monday note held over a tuesday card on the page.
    @Test func onThePageACardOfAnotherLaneLightsThatLane() async throws {
        try await crossLane(.page)
    }

    /// **RED ON OLD.** The same through the navigator's rows (leg C4).
    @Test func inTheNavigatorARowOfAnotherLaneLightsThatLane() async throws {
        try await crossLane(.navigator)
    }

    /// **RED ON OLD.** A monday note held over a monday card on the page.
    @Test func onThePageACardOfTheNotesOwnLaneLightsNothing() async throws {
        try await inLane(.page)
    }

    /// **RED ON OLD.** The same through the navigator's rows.
    @Test func inTheNavigatorARowOfTheNotesOwnLaneLightsNothing() async throws {
        try await inLane(.navigator)
    }

    // MARK: - A gathering with no lanes (A-1232-18)

    /// A gathering with NO lanes has no order of hers to place a note in:
    /// every drop on a card is the teaching offer, which moves nothing, so no
    /// card lights — over a card of its own tags or of others' alike. The drop
    /// still acts: the offer speaks (the guard, green on both sides).
    private func unlaned(_ face: LaneDropSite.Face) async throws {
        try await withWeek(laned: false) { week in
            let rig = try await mount(week, laned: false)
            defer { rig.close() }
            let payload = rig.structure.postDragPayload(week.monday[0])
            for target in [week.monday[1], week.tuesday[0]] {
                let lines = try await lit(rig, week, face, over: LaneDropSite.noteName(target), expect: nil)
                #expect(lines.isEmpty,
                        "\(face): a card of a gathering with no lanes lights nothing (lit: \(lines.keys.sorted()))")
            }
            let card = try #require(
                LaneDropProbe.region(week.gathering, face, named: LaneDropSite.noteName(week.tuesday[0])))
            #expect(card.accept([payload]), "\(face): the drop still acts")
            #expect(week.session.status.spoken?.text == BindCopy.teachingOffer,
                    "\(face): the teaching offer speaks after the drop")
        }
    }

    /// **RED ON OLD** (the card lit a 2-pt line at its own top).
    @Test func onThePageACardOfAGatheringWithNoLanesLightsNothing() async throws {
        try await unlaned(.page)
    }

    /// **RED ON OLD.** The same through the navigator's rows.
    @Test func inTheNavigatorARowOfAGatheringWithNoLanesLightsNothing() async throws {
        try await unlaned(.navigator)
    }
}
