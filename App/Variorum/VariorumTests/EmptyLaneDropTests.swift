//
//  EmptyLaneDropTests.swift
//  VariorumTests
//
//  **VX-1146 — an empty lane takes a drop.** Her report: in a laned
//  gathering, dragging a note onto a lane that holds no notes drops nothing.
//  The contract: an EMPTY lane keeps its heading on the page, the navigator
//  and List — "a drop target and a '+'" — and the lane move is "a drag under
//  another lane's heading" (SurfaceContracts, "Lanes in a gathering").
//
//  A SwiftUI `dropDestination` cannot be driven by a synthetic drag in this
//  host (`PoolDragTests`' fake dragging info reaches AppKit destinations
//  only), so these pins read the drop targets through their DEBUG oracle
//  (`LaneDropProbe`): which target's frame holds a point on each face, what a
//  drop there means, and the target's own drop act — the closure a real drop
//  calls.
//
//  - `anEmptyLanesHeadingTakesTheDropOnEveryFaceAsAFilledLanesDoes` — the
//    brief's pin: the empty lane's HEADING target on the page, the navigator
//    and List moves the note through the one lane move, lit by the
//    false-offer rule exactly as a filled lane's heading is.
//  - `theRoomUnderAnEmptyLanesHeadingIsThatLanesOnThePage` /
//    `…InTheList` — the room UNDER an empty lane's heading, where its first
//    note would stand, is that lane's target. RED ON OLD: on the page that
//    room was the NEXT heading's 28-pt air (a drop there went to the next
//    lane, or — from the next lane — did nothing), and under a last empty
//    lane, or in List's gap under an empty heading, no target stood at all.
//  - `everyLaneDropTargetTakesItsWholeRow` — the wiring, read: a lane drop
//    target's hit area is its whole row, never the glyphs (List's heading
//    drew no background and set no content shape). RED ON OLD.
//  - `theRoomUnderAnEmptyLaneIsTheNextHeadingsAirOrThePagesEnd` — the pure
//    rule the page's rooms read (`BookLanes.emptyLaneRooms`).
//  - `aLanesMenuOpensFromItsTitleLineOnly` / `theListsRoomUnderAnEmptyLaneOffersNoMenu`
//    — the wiring, read: a lane's menu opens from its title line (the
//    page) or its heading row (List, the navigator); the room under an
//    empty lane and the air above a title carry none (R-1233-12).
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
@Suite("VX-1146 — an empty lane takes a drop", .serialized, .leftWindowsLetGo)
struct EmptyLaneDropTests {
    /// The week: `#week`, lanes monday · tuesday · wednesday · thursday ·
    /// friday (one tag each); notes in monday and wednesday only, so tuesday
    /// and thursday stand empty between filled lanes and friday empty at the
    /// page's end.
    struct Week {
        let session: AppSession
        let db: AppDatabase
        let gathering: String
        let tags: [String: String]
        let monday: [String]
        let wednesday: [String]
    }

    @MainActor
    struct Rig {
        let model: BookViewModel
        let structure: BookStructureModel
        let window: NSWindow
        let hosting: NSView
        let observe: Task<Void, Never>

        func close() {
            observe.cancel()
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
    }

    private func withWeek<T>(_ body: @MainActor (Week) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_864_000)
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
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1146))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            var tags: [String: String] = [:]
            for path in ["week", "monday", "tuesday", "wednesday", "thursday", "friday"] {
                tags[path] = try ops.createTag(name: path).id
            }
            let week = try #require(tags["week"])
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week)))
            var lanes: [GatheringLanes.Lane] = []
            for day in ["monday", "tuesday", "wednesday", "thursday", "friday"] {
                lanes.append(.init(rule: .tag(try #require(tags[day]))))
            }
            try ops.setGatheringLanes(gathering.id, lanes: lanes)
            func note(_ day: String, _ n: Int) throws -> String {
                let post = try ops.createPost(title: "\(day) \(n)")
                _ = try ops.newBlock(in: post.id, text: "A line for \(day), note \(n).")
                try ops.applyTag(week, toPost: post.id)
                try ops.applyTag(try #require(tags[day]), toPost: post.id)
                return post.id
            }
            let monday = try (0..<3).map { try note("monday", $0) }
            let wednesday = try (0..<2).map { try note("wednesday", $0) }
            return try await body(Week(
                session: session, db: db, gathering: gathering.id, tags: tags,
                monday: monday, wednesday: wednesday))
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
        await settle(rig, until: { structure.lanes.count == 5 && structure.mode == .outline })
        try #require(structure.lanes.count == 5, "the premise: the five lanes are read")
        structure.mode = .outline
        return rig
    }

    private func worn(_ week: Week, _ postID: String) async throws -> Set<String> {
        Set(try await week.db.read { db in
            try String.fetchAll(db, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                """, arguments: [postID])
        })
    }

    /// Waits (a bounded poll) for the note to wear `expected` — the drop's
    /// move runs on the operations runner after the drop act returns.
    private func settledWorn(_ week: Week, _ postID: String, _ expected: Set<String>) async throws -> Set<String> {
        for _ in 0..<150 {
            let now = try await worn(week, postID)
            if now == expected { return now }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return try await worn(week, postID)
    }

    private func payload(_ postID: String, _ rig: Rig) -> BookDragToken {
        rig.structure.token(for: .post(postID))
    }

    private func key(_ lane: Int) -> String { BookLanes.key(lane) }

    private func describe(_ region: LaneDropProbe.Region?) -> String {
        guard let region else { return "no target" }
        return "\(region.site.name) → \(region.site.site) at \(region.frame)"
    }

    /// **The brief's pin.** On each face the empty lane's HEADING is a drop
    /// target whose drop moves the note there through the one lane move, and
    /// it lights for the note in flight exactly as a filled lane's heading
    /// does (the false-offer rule).
    @Test func anEmptyLanesHeadingTakesTheDropOnEveryFaceAsAFilledLanesDoes() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            await settle(rig, until: {
                LaneDropProbe.region(g, .page, named: key(1)) != nil
                    && LaneDropProbe.region(g, .navigator, named: key(3)) != nil
            })

            // The false-offer rule: a monday note in flight lights the empty
            // tuesday's heading as it lights the filled wednesday's.
            let entries = rig.model.entries
            _ = rig.structure.postDragPayload(week.monday[0])
            await settle(rig, until: { !rig.structure.laneMoves.lit.isEmpty })
            #expect(rig.structure.dropLights(.chapter(key(1)), entries: entries), "empty tuesday lights")
            #expect(rig.structure.dropLights(.chapter(key(2)), entries: entries), "filled wednesday lights")
            #expect(!rig.structure.dropLights(.chapter(key(0)), entries: entries), "its own lane never")
            rig.structure.laneMoves.endDrag()

            // The page: tuesday's heading.
            let page = try #require(LaneDropProbe.region(g, .page, named: key(1)), "tuesday's heading on the page")
            #expect(page.site.site == .chapter(key(1)))
            #expect(page.frame.height > 0)
            #expect(page.accept([payload(week.monday[0], rig)]), "the page heading takes the drop")
            #expect(try await settledWorn(week, week.monday[0], ["week", "tuesday"]) == ["week", "tuesday"])

            // The navigator: thursday's row.
            let navigator = try #require(
                LaneDropProbe.region(g, .navigator, named: key(3)), "thursday's row in the navigator")
            #expect(navigator.site.site == .chapter(key(3)))
            #expect(navigator.frame.height > 0)
            #expect(navigator.accept([payload(week.monday[1], rig)]), "the navigator row takes the drop")
            #expect(try await settledWorn(week, week.monday[1], ["week", "thursday"]) == ["week", "thursday"])

            // List: friday's heading.
            rig.structure.mode = .list
            await settle(rig, until: { LaneDropProbe.region(g, .list, named: key(4)) != nil })
            let list = try #require(LaneDropProbe.region(g, .list, named: key(4)), "friday's heading in List")
            #expect(list.site.site == .chapter(key(4)))
            #expect(list.accept([payload(week.monday[2], rig)]), "the List heading takes the drop")
            #expect(try await settledWorn(week, week.monday[2], ["week", "friday"]) == ["week", "friday"])
        }
    }

    /// **RED ON OLD — the page.** The room under an EMPTY lane's heading —
    /// where its first note would stand, down to the next heading's title — is
    /// that lane's target, lit for a note whose move there can work, and a
    /// drop there moves the note into it. Under a lane with notes the room is
    /// its notes; under the LAST lane, when it is empty, the page's end.
    @Test func theRoomUnderAnEmptyLanesHeadingIsThatLanesOnThePage() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            await settle(rig, until: {
                (LaneDropProbe.region(g, .page, named: key(1))?.frame.height ?? 0) > 0
                    && (LaneDropProbe.region(g, .page, named: key(4))?.frame.height ?? 0) > 0
            })
            let entries = rig.model.entries
            _ = rig.structure.postDragPayload(week.wednesday[0])
            await settle(rig, until: { !rig.structure.laneMoves.lit.isEmpty })

            for (empty, name) in [(1, "tuesday"), (4, "friday")] {
                let heading = try #require(
                    LaneDropProbe.region(g, .page, named: key(empty)), "\(name)'s heading on the page")
                // The room: from just under the heading's row (past the column's
                // row gap) down the next 28 pt — the air a heading stands under.
                for depth: CGFloat in [2, 12, 24] {
                    let point = CGPoint(
                        x: heading.frame.midX,
                        y: heading.frame.maxY + BookOutlineHeights.rowSpacing + depth)
                    let region = LaneDropProbe.region(at: point, g, .page)
                    print("VX-1146 PAGE ROOM (\(name), +\(Int(depth))):", describe(region),
                          "· heading", heading.frame)
                    #expect(region?.site.site == .chapter(key(empty)),
                            "\(name): the room under its heading is its own target, not \(describe(region))")
                    if let region {
                        #expect(rig.structure.dropLights(region.site.site, entries: entries) == true,
                                "\(name): the room lights for a wednesday note (the move can work)")
                    }
                }
            }
            rig.structure.laneMoves.endDrag()

            // A drop in tuesday's room moves the note into tuesday.
            let tuesday = try #require(LaneDropProbe.region(g, .page, named: key(1)))
            let room = CGPoint(
                x: tuesday.frame.midX, y: tuesday.frame.maxY + BookOutlineHeights.rowSpacing + 12)
            let target = try #require(LaneDropProbe.region(at: room, g, .page), "a target under tuesday")
            #expect(target.accept([payload(week.wednesday[0], rig)]))
            #expect(try await settledWorn(week, week.wednesday[0], ["week", "tuesday"]) == ["week", "tuesday"],
                    "the note moved into tuesday, never into the lane below it")

            // A filled lane's heading is unchanged: the point on wednesday's
            // title is wednesday's.
            let wednesday = try #require(LaneDropProbe.region(g, .page, named: key(2)))
            let title = CGPoint(x: wednesday.frame.midX, y: wednesday.frame.maxY - 4)
            #expect(LaneDropProbe.region(at: title, g, .page)?.site.site == .chapter(key(2)))
        }
    }

    /// **RED ON OLD — List.** Under an empty lane's heading List draws its
    /// section gap; that room is the empty lane's target.
    @Test func theRoomUnderAnEmptyLanesHeadingIsThatLanesInTheList() async throws {
        try await withWeek { week in
            let rig = try await mount(week)
            defer { rig.close() }
            let g = week.gathering
            rig.structure.mode = .list
            await settle(rig, until: {
                (LaneDropProbe.region(g, .list, named: key(1))?.frame.height ?? 0) > 0
                    && (LaneDropProbe.region(g, .list, named: key(2))?.frame.height ?? 0) > 0
            })
            let heading = try #require(LaneDropProbe.region(g, .list, named: key(1)), "tuesday's heading in List")
            let next = try #require(LaneDropProbe.region(g, .list, named: key(2)), "wednesday's heading in List")
            try #require(next.frame.minY > heading.frame.maxY + 4, "the premise: a gap stands between them")
            let point = CGPoint(x: heading.frame.midX, y: (heading.frame.maxY + next.frame.minY) / 2)
            let region = LaneDropProbe.region(at: point, g, .list)
            print("VX-1146 LIST ROOM:", describe(region), "· heading", heading.frame, "· next", next.frame)
            #expect(region?.site.site == .chapter(key(1)),
                    "the room under tuesday's heading is tuesday's target, not \(describe(region))")
            if let region {
                #expect(region.accept([payload(week.monday[0], rig)]))
                #expect(try await settledWorn(week, week.monday[0], ["week", "tuesday"]) == ["week", "tuesday"])
            }
        }
    }

    /// The rule under the page's rooms, pure: an EMPTY lane's room is the next
    /// heading's air (a lane's or "unfiled"'s), or the page's end; a lane
    /// holding notes gives its air to nobody.
    @Test func theRoomUnderAnEmptyLaneIsTheNextHeadingsAirOrThePagesEnd() {
        func lane(_ i: Int) -> Queries.LaneHeading {
            Queries.LaneHeading(index: i, name: "lane \(i)", lane: .init(rule: .tag("t\(i)")))
        }
        func note(_ id: String, _ i: Int?) -> BookOutlineRows.Row {
            .note(Queries.ReadingEntry(postID: id, title: id, entryDate: nil, sectionPath: nil, laneIndex: i))
        }
        // lane 0 (a note) · lane 1 (empty) · lane 2 (a note) · lane 3 (empty) · lane 4 (empty, last)
        let rows: [BookOutlineRows.Row] = [
            .lane(lane(0)), note("a", 0), .lane(lane(1)), .lane(lane(2)), note("b", 2),
            .lane(lane(3)), .lane(lane(4)),
        ]
        let rooms = BookLanes.emptyLaneRooms(rows: rows)
        #expect(rooms.airAbove[BookOutlineRows.Row.lane(lane(2)).id] == lane(1), "lane 2's air is empty lane 1's room")
        #expect(rooms.airAbove[BookOutlineRows.Row.lane(lane(4)).id] == lane(3), "lane 4's air is empty lane 3's room")
        #expect(rooms.airAbove.count == 2, "a lane under a lane holding notes keeps its own air")
        #expect(rooms.end == lane(4), "the page ends on empty lane 4 — its room is the end room")

        // An empty last lane over "unfiled": unfiled's air is its room, and the
        // page's end belongs to nobody.
        let unfiled: [BookOutlineRows.Row] = [.lane(lane(0)), note("a", 0), .lane(lane(1)), .unfiledHeading, note("c", nil)]
        let over = BookLanes.emptyLaneRooms(rows: unfiled)
        #expect(over.airAbove == ["unfiled": lane(1)])
        #expect(over.end == nil)

        #expect(BookLanes.emptyLaneRooms(rows: [.lane(lane(0)), note("a", 0)]) == .init(), "no empty lane, no room")
    }

    /// **RED ON OLD — the wiring, read.** A lane drop target takes the drop
    /// over its whole row: `LaneDropTarget` gives the content a full content
    /// shape before its drop destination. Without it a host that draws no
    /// background — List's heading at rest — took drops only on its glyphs.
    @Test func everyLaneDropTargetTakesItsWholeRow() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Variorum")
        let source = try String(
            contentsOf: root.appendingPathComponent("Features/BookView/BookLanes.swift"), encoding: .utf8)
        let start = try #require(source.range(of: "struct LaneDropTarget: ViewModifier"))
        let end = try #require(source.range(of: "struct LaneDropSite", range: start.upperBound..<source.endIndex))
        let body = String(source[start.upperBound..<end.lowerBound])
        let shape = body.range(of: ".contentShape(Rectangle())")
        let drop = try #require(body.range(of: ".dropDestination("))
        #expect(shape != nil, "the target's hit area is its whole row")
        if let shape { #expect(shape.lowerBound < drop.lowerBound, "…given before the drop destination") }
    }

    /// **The wiring, read: a lane's menu opens from its title line only**
    /// (R-1233-12). The room under an EMPTY lane's heading takes that lane's
    /// drop and carries no menu; the air above a title line (a heading's
    /// reach for a drop) carries none either — the menu is on the title line,
    /// inside the padding the air is made of. The navigator's lane row keeps
    /// its menu. RED ON OLD: the room carried the empty lane's menu, and with
    /// no empty lane above, the menu was applied after the air's padding, so
    /// the air above a title opened it.
    @Test func aLanesMenuOpensFromItsTitleLineOnly() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Variorum")
        let source = try String(
            contentsOf: root.appendingPathComponent("Features/BookView/BookView.swift"), encoding: .utf8)
        let menuCall = ".contextMenu { laneMenu(lane) }"
        func body(of signature: String) throws -> String {
            let start = try #require(source.range(of: signature), "\(signature) stands in BookView.swift")
            let end = try #require(source.range(of: "\n    }\n", range: start.upperBound..<source.endIndex))
            return String(source[start.upperBound..<end.lowerBound])
        }
        // The room: its drop, and no menu.
        let room = try body(of: "private func laneRoom(")
        #expect(room.contains(".modifier(laneDropTarget("), "the room keeps the empty lane's drop")
        #expect(!room.contains(".contextMenu"), "the room under an empty lane carries no menu")
        // The heading: no menu of its own — the title line carries it.
        let header = try body(of: "private func laneHeader(")
        #expect(!header.contains(".contextMenu"),
                "the heading (its air, an empty lane's room) carries no menu; only its title line does")
        #expect(header.components(separatedBy: "laneMenuLine(lane)").count - 1 == 2,
                "both arms of the heading draw the title line that carries the menu")
        // With no empty lane above, the air is padding OUTSIDE the menu's line.
        if let line = header.range(of: "laneMenuLine(lane)\n                .padding(.top, ") {
            let drop = header.range(of: ".modifier(laneDropTarget(", range: line.upperBound..<header.endIndex)
            #expect(drop != nil, "…and the drop target, after the padding, still reaches the air")
        } else {
            Issue.record("the air above a title is padded outside the line that carries the menu")
        }
        let titleLine = try body(of: "private func laneMenuLine(")
        #expect(titleLine.contains(menuCall), "the title line carries its lane's menu")
        #expect(!titleLine.contains(".padding"), "…with no air inside it")
        // Exactly two menus for a lane in the file: the title line's and the
        // navigator row's.
        #expect(source.components(separatedBy: menuCall).count - 1 == 2,
                "a lane's menu on the page's title line and the navigator's row — nowhere else")
    }

    /// **The wiring, read: List keeps the same rule.** The gap under an EMPTY
    /// lane's List heading is that lane's drop target and carries no menu; a
    /// lane's menu opens from its heading row (R-1233-12). RED ON OLD: the
    /// List's room carried the empty lane's menu.
    @Test func theListsRoomUnderAnEmptyLaneOffersNoMenu() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Variorum")
        let source = try String(
            contentsOf: root.appendingPathComponent("Features/BookView/BookListView.swift"), encoding: .utf8)
        let gap = try #require(source.range(of: "private func sectionGap("))
        let branch = try #require(source.range(of: "if group.entries.isEmpty, case .lane(let lane)?", range: gap.upperBound..<source.endIndex))
        let other = try #require(source.range(of: "} else {", range: branch.upperBound..<source.endIndex))
        let room = String(source[branch.upperBound..<other.lowerBound])
        #expect(room.contains(".modifier(laneTarget("), "List's room keeps the empty lane's drop")
        #expect(!room.contains(".contextMenu"), "List's room under an empty lane carries no menu")
        let header = try #require(source.range(of: "private func header("))
        let headerEnd = try #require(source.range(of: "\n    }\n", range: header.upperBound..<source.endIndex))
        #expect(source[header.upperBound..<headerEnd.lowerBound].contains("laneMenu(lane)"),
                "a lane's List heading keeps its menu")
    }
}
