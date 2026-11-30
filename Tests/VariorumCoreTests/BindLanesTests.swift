import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1037 — L-10 as R-1036-41 ruled it: binding a laned gathering turns each
// lane into a chapter holding the notes it showed, nothing moving on screen;
// intake keeps running and later arrivals seat unfiled; the un-bind takes the
// chapters on the revert's stamp and the redo brings the same ones back; the
// lanes value stays on the row (kept-as-dead) so the un-bind's gathering is
// laned again.
@Suite("Lanes — the bind turns each lane into a chapter (VX-1037, L-10)")
struct BindLanesTests {
    struct World {
        let gathering: Reading
        let week: VariorumCore.Tag, monday: VariorumCore.Tag, tuesday: VariorumCore.Tag, wednesday: VariorumCore.Tag
        let a: String, b: String, c: String, d: String
    }

    /// `#week`, lanes "start" (#monday) · tuesday · wednesday (empty).
    /// a tuesday · b monday · c monday + tuesday · d unfiled.
    private func world(_ ops: Operations) throws -> World {
        let week = try ops.createTag(name: "week")
        let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
        let wed = try ops.createTag(name: "wednesday")
        func note(_ tags: [VariorumCore.Tag]) throws -> String {
            let post = try ops.createPost(title: "n")
            for tag in [week] + tags { try ops.applyTag(tag.id, toPost: post.id) }
            return post.id
        }
        let a = try note([tue]), b = try note([mon]), c = try note([mon, tue]), d = try note([])
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
        try ops.setGatheringLanes(gathering.id, lanes: [
            .init(name: "start", rule: .tag(mon.id)), .init(rule: .tag(tue.id)), .init(rule: .tag(wed.id)),
        ])
        return World(gathering: gathering, week: week, monday: mon, tuesday: tue, wednesday: wed,
                     a: a, b: b, c: c, d: d)
    }

    private func chapters(_ db: AppDatabase, _ id: String) throws -> [(id: String, name: String)] {
        try db.read {
            try Row.fetchAll($0, sql: """
                SELECT id, name FROM reading_section WHERE reading_id = ? AND deleted_at IS NULL ORDER BY position, id
                """, arguments: [id]).map { ($0["id"], $0["name"]) }
        }
    }

    private func sectionOf(_ db: AppDatabase, _ readingID: String, _ postID: String) throws -> String? {
        try db.fetchString(
            "SELECT section_id FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
            [readingID, postID])
    }

    @Test func eachLaneBecomesAChapterHoldingTheNotesItShowedAndNothingMoves() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let seen = try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) }
            #expect(seen.map(\.postID) == [w.b, w.c, w.a, w.d])
            let lanesValue = try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [w.gathering.id])

            let result = try ops.convertSmartReadingToCurated(w.gathering.id)
            let made = try chapters(db, w.gathering.id)
            #expect(made.map(\.name) == ["start", "tuesday", "wednesday"],
                    "one chapter per lane, lane order, named as drawn — the empty lane's too")
            #expect(result.sectionIDs == made.map(\.id))
            #expect(try sectionOf(db, w.gathering.id, w.b) == made[0].id)
            #expect(try sectionOf(db, w.gathering.id, w.c) == made[0].id, "c filed under its FIRST lane")
            #expect(try sectionOf(db, w.gathering.id, w.a) == made[1].id)
            #expect(try sectionOf(db, w.gathering.id, w.d) == nil, "unfiled stays unsectioned")
            let bound = try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) }
            #expect(bound.map(\.postID) == seen.map(\.postID), "nothing moves on screen")
            #expect(bound.map(\.sectionPath) == ["start", "start", "tuesday", nil])
            #expect(try db.fetchString("SELECT kind FROM reading WHERE id = ?", [w.gathering.id]) == "book")
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [w.gathering.id]) == lanesValue,
                    "the lanes value stays on the row, kept-as-dead")
            #expect(try db.read { try Queries.gatheringLanes($0, readingID: w.gathering.id) }.isEmpty,
                    "a book's lanes are never read")
        }
    }

    @Test func intakeKeepsRunningAndALaterArrivalSeatsUnfiled() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try ops.convertSmartReadingToCurated(w.gathering.id)
            let late = try ops.createPost(title: "late").id
            try ops.applyTag(w.monday.id, toPost: late)
            try ops.applyTag(w.week.id, toPost: late)
            #expect(try db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [w.gathering.id, late]) == "member", "the bound book keeps collecting")
            #expect(try sectionOf(db, w.gathering.id, late) == nil,
                    "a book's chapters never collect (R-1036-4) — it seats unfiled, even wearing #monday")
        }
    }

    @Test func theUnbindTakesTheChaptersOnItsStampAndTheRedoBringsTheSameOnesBack() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            stack.removeAll()
            let laned = try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) }
            let result = try ops.convertSmartReadingToCurated(w.gathering.id)
            let made = try chapters(db, w.gathering.id).map(\.id)
            #expect(stack.depth == 1, "one entry — the bind's own, extended, never a second")

            _ = try stack.undo(with: ops)
            #expect(try chapters(db, w.gathering.id).isEmpty)
            let stamps = try db.read {
                Set(try String.fetchAll($0, sql: """
                    SELECT deleted_at FROM reading_section WHERE reading_id = ?
                    UNION ALL SELECT deleted_at FROM reading_post WHERE reading_id = ?
                    """, arguments: [w.gathering.id, w.gathering.id]))
            }
            #expect(stamps.count == 1, "chapters and memberships taken on the revert's ONE stamp")
            #expect(try db.fetchString("SELECT kind FROM reading WHERE id = ?", [w.gathering.id]) == "gathering")
            #expect(try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) } == laned,
                    "the lanes are back exactly as they were")

            _ = try stack.redoReporting(with: ops)
            #expect(try chapters(db, w.gathering.id).map(\.id) == made, "the same chapter ids")
            #expect(try sectionOf(db, w.gathering.id, w.a) == made[1], "memberships reattach for free")
            #expect(try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) }.map(\.postID)
                    == laned.map(\.postID), "the bound order again")
            #expect(result.membershipIDs.count == 4)
            _ = try stack.undo(with: ops)
            #expect(try chapters(db, w.gathering.id).isEmpty)
        }
    }

    @Test func aGatheringWithoutLanesBindsAsBefore() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try ops.setGatheringLanes(w.gathering.id, lanes: nil)
            let result = try ops.convertSmartReadingToCurated(w.gathering.id)
            #expect(result.sectionIDs.isEmpty)
            #expect(try chapters(db, w.gathering.id).isEmpty)
            #expect(try db.fetchInt(
                "SELECT COUNT(*) FROM reading_post WHERE reading_id = ? AND section_id IS NOT NULL",
                [w.gathering.id]) == 0)
        }
    }
}
