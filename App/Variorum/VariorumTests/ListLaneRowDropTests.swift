//
//  ListLaneRowDropTests.swift
//  VariorumTests
//
//  **VX-1230 — a laned gathering's List takes a note's drop among a lane's
//  notes** (R-1233-8: "the list should accept the drop among a lane's notes,
//  but it's fine for it to be sorted in whatever way that the gathering
//  says"). A note dropped on any row of a lane moves into THAT lane through
//  the page's own road — the lane's own site to the book's one dispatcher, so
//  the ask, the receipt and the one ⌥⌘Z entry are the heading's — and then
//  stands where the gathering's order puts it. RED ON OLD: List's rows took
//  no drop at all (only its headings did), so no row stood as a target.
//
//  The lit target (PROVISIONAL P-1232-B2-2): while the note hovers a lane's
//  rows and the move there can work, the lane's heading lights its line under
//  the name (as on the page) and the lane's rows on screen wear a quiet lit
//  outline; never on the note's own lane, never where the planner refuses
//  (the false-offer rule).
//
//  A SwiftUI `dropDestination` cannot be driven by a synthetic drag in this
//  host (`EmptyLaneDropTests`' note), so the hover and the drop are each
//  row's own acts, read through the DEBUG oracle (`LaneDropProbe`: a row's
//  region and its outline are named `BookListRows.rowDropName`).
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
@Suite("VX-1230 — List takes a note's drop among a lane's notes", .serialized, .leftWindowsLetGo)
struct ListLaneRowDropTests {
    /// The week: `#week`, lanes "starred" (the star — no move's source or
    /// target) · monday · tuesday; one starred note, two monday notes, two
    /// tuesday notes, ordered by creation.
    struct Week {
        let session: AppSession
        let db: AppDatabase
        let gathering: String
        let starred: String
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1230))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let week = try ops.createTag(name: "week").id
            let monday = try ops.createTag(name: "monday").id
            let tuesday = try ops.createTag(name: "tuesday").id
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            try ops.setGatheringLanes(gathering.id, lanes: [
                .init(name: "starred", rule: .star), .init(rule: .tag(monday)), .init(rule: .tag(tuesday)),
            ])
            try ops.setReadingSort(gathering.id, field: .createdAt, direction: .asc)
            func note(_ title: String, _ tags: [String]) throws -> String {
                let post = try ops.createPost(title: title)
                _ = try ops.newBlock(in: post.id, text: "A line for \(title).")
                for tag in tags { try ops.applyTag(tag, toPost: post.id) }
                return post.id
            }
            let starred = try note("starred 0", [week])
            try ops.setStarred(.post(starred), starred: true)
            let mondays = try (0..<2).map { try note("monday \($0)", [week, monday]) }
            let tuesdays = try (0..<2).map { try note("tuesday \($0)", [week, tuesday]) }
            return try await body(Week(
                session: session, db: db, gathering: gathering.id, starred: starred,
                monday: mondays, tuesday: tuesdays))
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

    /// The week's List, mounted with both observations running by hand (a
    /// hosted `.task` does not fire under the test host).
    private func mountList(_ week: Week) async throws -> Rig {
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
        await settle(rig, until: { structure.lanes.count == 3 })
        try #require(structure.lanes.count == 3, "the premise: the three lanes are read")
        structure.mode = .list
        // The List laid out (its headings stand) and its rows' targets
        // registered — on a tree whose rows take no drop the second half never
        // holds, and the wait ends at its turns.
        let rows = (week.monday + week.tuesday + [week.starred]).map(BookListRows.rowDropName)
        await settle(rig, until: {
            LaneDropProbe.region(week.gathering, .list, named: BookLanes.key(2)) != nil
                && rows.allSatisfy { LaneDropProbe.region(week.gathering, .list, named: $0) != nil }
        }, turns: 60)
        try #require(LaneDropProbe.region(week.gathering, .list, named: BookLanes.key(2)) != nil,
                     "the premise: the List is laid out (tuesday's heading stands)")
        return rig
    }

    /// A monday note in flight — the planner lights the destinations its move
    /// can work for (tuesday and "unfiled"; never monday, never the star lane).
    private func fly(_ rig: Rig, _ week: Week) async throws -> BookDragToken {
        let payload = rig.structure.postDragPayload(week.monday[0])
        await settle(rig, until: { rig.structure.laneMoves.lights(.lane(2)) })
        try #require(rig.structure.laneMoves.lights(.lane(2)), "the premise: the planner lit tuesday")
        return payload
    }

    private func worn(_ db: AppDatabase, _ postID: String) async throws -> Set<String> {
        Set(try await db.read { db in
            try String.fetchAll(db, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                """, arguments: [postID])
        })
    }

    /// **RED ON OLD — the drop's road.** A monday note dropped on a tuesday
    /// row (the row's own drop act) moves into tuesday through the one lane
    /// move: the store's tags, the note filed under tuesday, the heading's
    /// receipt, and exactly one "Move to Lane" entry on the ⌥⌘Z stack.
    @Test func aDropOnALanesRowMovesTheNoteIntoThatLane() async throws {
        try await withWeek { week in
            let rig = try await mountList(week)
            defer { rig.close() }
            let g = week.gathering
            let row = LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.tuesday[1]))
            #expect(row != nil, "a lane's row in the List stands as a drop target")
            guard let row else { return }
            #expect(row.site.site == .chapter(BookLanes.key(2)), "its drop is its lane's: tuesday")

            let payload = try await fly(rig, week)
            let depth = week.session.undoStack.depth
            #expect(row.accept([payload]), "the row takes the drop")
            await settle(rig, until: { week.session.status.spoken?.kind == .receipt })
            #expect(try await worn(week.db, week.monday[0]) == ["week", "tuesday"])
            #expect(week.session.status.spoken?.text == "Moved to tuesday \u{2014} added #tuesday, removed #monday.")
            #expect(week.session.undoStack.depth == depth + 1, "one ⌥⌘Z entry")
            #expect(week.session.undoStack.topLabel == Operations.moveToLaneUndoLabel)
            await settle(rig, until: {
                rig.model.entries.first { $0.postID == week.monday[0] }?.laneIndex == 2
            })
            #expect(rig.model.entries.first { $0.postID == week.monday[0] }?.laneIndex == 2,
                    "the note now files under tuesday, where the gathering's order puts it")
        }
    }

    /// **RED ON OLD — the lit states.** Hovering a tuesday row with a monday
    /// note in flight lights tuesday's heading line and the tuesday rows'
    /// outline, and nothing of monday's; hovering a row of the note's OWN lane
    /// lights nothing and its drop writes nothing; hovering a row of the star
    /// lane (no move's target — the planner refuses) lights nothing.
    @Test func aLanesRowsLightOnlyWhereTheMoveCanWork() async throws {
        try await withWeek { week in
            let rig = try await mountList(week)
            defer { rig.close() }
            let g = week.gathering
            let tuesdayRow = LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.tuesday[0]))
            #expect(tuesdayRow != nil, "a lane's row in the List stands as a drop target")
            guard let tuesdayRow else { return }
            let payload = try await fly(rig, week)
            @MainActor func outline(_ postID: String) -> CGRect? {
                LaneDropProbe.line(g, .list, named: BookListRows.rowDropName(postID))
            }
            @MainActor func headingLine(_ lane: Int) -> CGRect? { LaneDropProbe.line(g, .list, named: BookLanes.key(lane)) }

            // Another lane, where the move works: its heading and its rows light.
            tuesdayRow.targeted(true)
            await settle(rig, until: { headingLine(2) != nil && outline(week.tuesday[1]) != nil })
            #expect(headingLine(2) != nil, "tuesday's heading lights its line under the name")
            #expect(outline(week.tuesday[0]) != nil && outline(week.tuesday[1]) != nil,
                    "tuesday's rows wear the lit outline")
            #expect(outline(week.monday[1]) == nil && outline(week.starred) == nil && headingLine(1) == nil,
                    "nothing of another lane lights")
            tuesdayRow.targeted(false)
            await settle(rig, until: { headingLine(2) == nil && outline(week.tuesday[0]) == nil })
            #expect(headingLine(2) == nil && outline(week.tuesday[0]) == nil, "the light leaves with the hover")

            // Its own lane: nothing lights.
            let mondayRow = try #require(
                LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.monday[1])), "monday's row")
            mondayRow.targeted(true)
            await settle(rig, until: { false }, turns: 10)
            #expect(headingLine(1) == nil && outline(week.monday[1]) == nil && outline(week.monday[0]) == nil,
                    "the note's own lane never lights")
            mondayRow.targeted(false)

            // The star lane: the planner refuses the move, so nothing lights
            // (the flight still stands: the planner's tuesday is lit).
            let starRow = try #require(
                LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.starred)), "the star lane's row")
            #expect(rig.structure.laneMoves.lights(.lane(2)), "the premise: the flight still stands")
            starRow.targeted(true)
            await settle(rig, until: { false }, turns: 10)
            #expect(headingLine(0) == nil && outline(week.starred) == nil, "a lane the move cannot enter never lights")
            starRow.targeted(false)

            // Its own lane's drop writes nothing (the heading's quiet nothing).
            let depth = week.session.undoStack.depth
            _ = mondayRow.accept([payload])
            await settle(rig, until: { false }, turns: 10)
            #expect(try await worn(week.db, week.monday[0]) == ["week", "monday"], "a drop on its own lane writes nothing")
            #expect(week.session.undoStack.depth == depth, "and registers nothing")
            #expect(week.session.status.spoken == nil, "and says nothing")
        }
    }

    /// **The hover passing between two rows of one lane keeps the lane lit**,
    /// whichever of the two hover acts arrives first (the record is kept by
    /// the row's id). A guard on the mechanism, green wherever the rows take a
    /// drop.
    @Test func aHoverPassingAlongALaneKeepsItLit() async throws {
        try await withWeek { week in
            let rig = try await mountList(week)
            defer { rig.close() }
            let g = week.gathering
            let first = LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.tuesday[0]))
            let second = LaneDropProbe.region(g, .list, named: BookListRows.rowDropName(week.tuesday[1]))
            #expect(first != nil && second != nil, "a lane's rows in the List stand as drop targets")
            guard let first, let second else { return }
            _ = try await fly(rig, week)
            let headingKey = BookLanes.key(2)
            first.targeted(true)
            // The next row's arrival before the first row's departure.
            second.targeted(true)
            first.targeted(false)
            await settle(rig, until: { LaneDropProbe.line(g, .list, named: headingKey) != nil })
            #expect(LaneDropProbe.line(g, .list, named: headingKey) != nil, "tuesday stays lit")
            second.targeted(false)
        }
    }
}
