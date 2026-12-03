import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1085 batch 3 — the contracts carried in from batch 2's adjudications:
// (1) lanes ride `duplicateReading` (configuration copies); (2) a cross-wing
// move re-maps every lane rule's tags BY PATH, as the gathering's rule
// (`RuleGrammar.mapTagIDs`), the bulk preview counting a lane's tags as
// carried and the wire's book-move undo restoring the value; (3) a cross-wing
// adopt-by-path that MINTS a twin carries the source's colour while an
// existing twin keeps its own (PROVISIONAL).
@Suite("Lanes and tag colour — the carried contracts (VX-1085 batch 3)")
struct LaneCarriedContractsTests {
    private func lanes(_ db: AppDatabase, _ id: String) throws -> [GatheringLanes.Lane] {
        GatheringLanes.decode(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [id]))
    }

    private func tag(_ db: AppDatabase, path: String, wing: String) throws -> VariorumCore.Tag? {
        try db.read {
            try VariorumCore.Tag.fetchOne($0, sql: "SELECT * FROM tag WHERE path = ? AND wing_id = ? AND deleted_at IS NULL",
                                          arguments: [path, wing])
        }
    }

    // MARK: - (1) duplicateReading

    @Test func lanesRideABooksDuplicate() throws {
        try withOperations { ops, db in
            let week = try ops.createTag(name: "week"), mon = try ops.createTag(name: "monday")
            let g = try ops.createReading(name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            try ops.setGatheringLanes(g.id, lanes: [.init(name: "start", rule: .tag(mon.id))])
            try ops.convertSmartReadingToCurated(g.id)  // a bound book keeps its lanes value
            let copy = try ops.duplicateReading(g.id, name: "g again", deep: false).reading
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [copy.id])
                    == db.fetchString("SELECT lanes FROM reading WHERE id = ?", [g.id]),
                    "configuration copies — the lanes value rides as the rule does")
            #expect(try lanes(db, copy.id) == [.init(name: "start", rule: .tag(mon.id))])
        }
    }

    // MARK: - (2) the cross-wing re-map

    @Test func aMovedGatheringsLaneRulesAdoptTheDestinationsTagsByPath() throws {
        try withOperations { ops, db in
            let kitchen = try ops.createWing(name: "Kitchen")
            let week = try ops.createTag(name: "week"), mon = try ops.createTag(name: "monday")
            let tue = try ops.createTag(name: "tuesday"), done = try ops.createTag(name: "done")
            let kitchenMonday = try ops.createTag(name: "monday", wingID: kitchen.id)
            let g = try ops.createReading(name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            try ops.setGatheringLanes(g.id, lanes: [
                .init(name: "start", rule: .tag(mon.id)),
                .init(rule: .and([.tag(tue.id), .not(.tag(done.id))])),
                .init(rule: .tag("")),
            ])
            let move = try ops.moveReadingToWing(g.id, to: kitchen.id)
            let kitchenWeek = try #require(try tag(db, path: "week", wing: kitchen.id))
            let kitchenTue = try #require(try tag(db, path: "tuesday", wing: kitchen.id))
            let kitchenDone = try #require(try tag(db, path: "done", wing: kitchen.id))
            #expect(try lanes(db, g.id) == [
                .init(name: "start", rule: .tag(kitchenMonday.id)),
                .init(rule: .and([.tag(kitchenTue.id), .not(.tag(kitchenDone.id))])),
                .init(rule: .tag("")),
            ], "each lane re-pointed by path, shape, names and the dead term kept")
            #expect(move.adoptedTags >= 1 && move.mintedTags >= 3)

            // In its new wing the lanes file the new wing's notes.
            let note = try ops.createPost(title: "a kitchen note")
            try db.write {
                try $0.execute(sql: "UPDATE container SET wing_id = ? WHERE id = ?", arguments: [kitchen.id, note.id])
            }
            try ops.applyTag(kitchenWeek.id, toPost: note.id)
            try ops.applyTag(kitchenMonday.id, toPost: note.id)
            let entry = try db.read { try Queries.assembleReading($0, readingID: g.id) }.first { $0.postID == note.id }
            #expect(entry?.laneIndex == 0 && entry?.sectionPath == "start")
        }
    }

    @Test func theBulkPreviewCountsALanesTagsAsCarried() throws {
        try withOperations { ops, db in
            let fieldwork = try ops.createWing(name: "Fieldwork")
            let kitchen = try ops.createWing(name: "Kitchen")
            let week = try ops.createTag(name: "week", wingID: fieldwork.id)
            let laneOnly = try ops.createTag(name: "lane-only", wingID: fieldwork.id)
            let g = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)), wingId: fieldwork.id)
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(laneOnly.id))])
            let preview = try db.read { try Queries.wingContentsMovePreview($0, from: fieldwork.id, to: kitchen.id) }
            #expect(preview.tags.minted.contains("lane-only"),
                    "the act mints it for the lane, so the confirm names it")
            _ = try ops.moveWingContents(from: fieldwork.id, to: kitchen.id)
            #expect(try tag(db, path: "lane-only", wing: kitchen.id) != nil)
        }
    }

    @Test func theWiresBookMoveUndoRestoresTheLanesValue() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let kitchen = try ops.createWing(name: "Kitchen")
            let week = try ops.createTag(name: "week"), mon = try ops.createTag(name: "monday")
            let g = try ops.createReading(name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            try ops.setGatheringLanes(g.id, lanes: [.init(rule: .tag(mon.id))])
            try ops.convertSmartReadingToCurated(g.id)
            let kept = try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [g.id])
            stack.removeAll()
            try ops.mcpMoveBookToWing(g.id, to: kitchen.id, undoLabel: "a client's book wing move")
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [g.id]) != kept, "re-mapped")
            _ = try stack.undo(with: ops)
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [g.id]) == kept,
                    "the undo restores every column the move re-mapped")
        }
    }

    // MARK: - (3) a minted twin carries the source's colour (VX-1109, PROVISIONAL)

    @Test func aMintedTwinCarriesTheSourcesColourAndAnExistingTwinKeepsItsOwn() throws {
        try withOperations { ops, db in
            let kitchen = try ops.createWing(name: "Kitchen")
            let life = try ops.createTag(name: "life"), goals = try ops.createTag(parent: life.id, name: "goals")
            let mon = try ops.createTag(name: "monday")
            try ops.setTagColor(life.id, .token(.sea))
            try ops.setTagColor(goals.id, .token(.plum))
            try ops.setTagColor(mon.id, .token(.ochre))
            let kitchenMonday = try ops.createTag(name: "monday", wingID: kitchen.id)
            try ops.setTagColor(kitchenMonday.id, .token(.rose))
            let note = try ops.createPost(title: "n")
            try ops.applyTag(goals.id, toPost: note.id)
            try ops.applyTag(mon.id, toPost: note.id)

            try ops.moveNoteToWing(note.id, to: kitchen.id)
            #expect(try tag(db, path: "life", wing: kitchen.id)?.color == "sea", "each minted segment its own twin's colour")
            #expect(try tag(db, path: "life/goals", wing: kitchen.id)?.color == "plum")
            #expect(try tag(db, path: "monday", wing: kitchen.id)?.color == "rose", "an existing twin keeps its own")
        }
    }
}
