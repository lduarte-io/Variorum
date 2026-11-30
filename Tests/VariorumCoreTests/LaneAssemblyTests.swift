import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1037 — lanes resolve in the ONE order home (`Queries.assembleReading`,
// L-4): each note's lane (first lane wins, R-1036-6) and its "also" (L-5); the
// page grouped lane by lane in lane order, each lane in the gathering's own
// order (L-3), the unfiled trailing (L-9), before the window; the headings
// read carries every lane, empty ones included (R-1036-41).
@Suite("Lanes — the assembly (VX-1037, L-4)")
struct LaneAssemblyTests {
    struct World {
        let gathering: Reading
        let week: VariorumCore.Tag, monday: VariorumCore.Tag, tuesday: VariorumCore.Tag
        let wednesday: VariorumCore.Tag, thursday: VariorumCore.Tag
        let a: String, b: String, c: String, d: String, e: String
    }

    /// `#week`, lanes monday · tuesday · wednesday · thursday (thursday stays
    /// empty). Created in order a…e: a tuesday · b monday · c monday +
    /// wednesday · d none · e wednesday.
    private func world(_ ops: Operations) throws -> World {
        let week = try ops.createTag(name: "week")
        let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
        let wed = try ops.createTag(name: "wednesday"), thu = try ops.createTag(name: "thursday")
        func note(_ title: String, _ tags: [VariorumCore.Tag]) throws -> String {
            let post = try ops.createPost(title: title)
            for tag in [week] + tags { try ops.applyTag(tag.id, toPost: post.id) }
            return post.id
        }
        let a = try note("a", [tue]), b = try note("b", [mon]), c = try note("c", [mon, wed])
        let d = try note("d", []), e = try note("e", [wed])
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
        try ops.setGatheringLanes(gathering.id, lanes: [mon, tue, wed, thu].map { .init(rule: .tag($0.id)) })
        return World(gathering: gathering, week: week, monday: mon, tuesday: tue, wednesday: wed,
                     thursday: thu, a: a, b: b, c: c, d: d, e: e)
    }

    private func entries(
        _ db: AppDatabase, _ id: String, limit: Int? = nil, order: Queries.ReadingOrder? = nil
    ) throws -> [Queries.ReadingEntry] {
        try db.read { try Queries.assembleReading($0, readingID: id, limit: limit, order: order) }
    }

    @Test func eachNoteFilesUnderItsFirstLaneTheLanesInLaneOrderTheUnfiledTrailing() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let page = try entries(db, w.gathering.id)
            #expect(page.map(\.postID) == [w.b, w.c, w.a, w.e, w.d],
                    "monday (b, c) · tuesday (a) · wednesday (e) · unfiled (d) — each lane in created order")
            #expect(page.map(\.laneIndex) == [0, 0, 1, 2, nil])
            #expect(page.map(\.sectionPath) == ["monday", "monday", "tuesday", "wednesday", nil],
                    "the lane's name stands where a chapter's would")
            #expect(page.first { $0.postID == w.c }?.alsoLanes == [2], "c also matches wednesday — never twice")
            #expect(page.allSatisfy { $0.sectionID == nil }, "a lane is never a chapter")
        }
    }

    @Test func theWindowAndTheOrderDialReadTheLaneGroupedPage() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            #expect(try entries(db, w.gathering.id, limit: 2).map(\.postID) == [w.b, w.c],
                    "the window is over what she sees, lanes first")
            let newest = Queries.ReadingOrder(field: .createdAt, direction: .desc)
            #expect(try entries(db, w.gathering.id, order: newest).map(\.postID) == [w.c, w.b, w.a, w.e, w.d],
                    "inside a lane, the gathering's order (L-3)")
        }
    }

    @Test func lanesPartitionAndNeverChangeWhoIsInTheGathering() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let laned = Set(try entries(db, w.gathering.id).map(\.postID))
            try ops.setGatheringLanes(w.gathering.id, lanes: nil)
            let plain = try entries(db, w.gathering.id)
            #expect(Set(plain.map(\.postID)) == laned)
            #expect(plain.map(\.postID) == [w.a, w.b, w.c, w.d, w.e], "no lanes: the gathering's order alone")
            #expect(plain.allSatisfy { $0.laneIndex == nil && $0.alsoLanes.isEmpty && $0.sectionPath == nil })
        }
    }

    @Test func aMalformedLanesValueReadsAsNoLanes() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET lanes = '[{\"name\":\"x\"}]' WHERE id = ?",
                               arguments: [w.gathering.id])
            }
            #expect(try entries(db, w.gathering.id).map(\.postID) == [w.a, w.b, w.c, w.d, w.e])
            #expect(try db.read { try Queries.gatheringLanes($0, readingID: w.gathering.id) }.isEmpty)
        }
    }

    @Test func lanesWinOverAGroupingTagAndABooksKeptValueIsNeverRead() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET grouping_tag_id = ? WHERE id = ?",
                               arguments: [w.week.id, w.gathering.id])
            }
            #expect(try entries(db, w.gathering.id).map(\.sectionPath)
                    == ["monday", "monday", "tuesday", "wednesday", nil])
            let book = try ops.createReading(name: "a book", kind: .book)
            try ops.addPostToReading(w.b, to: book.id)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET lanes = (SELECT lanes FROM reading WHERE id = ?) WHERE id = ?",
                               arguments: [w.gathering.id, book.id])
            }
            let shelf = try entries(db, book.id)
            #expect(shelf.map(\.postID) == [w.b] && shelf.allSatisfy { $0.laneIndex == nil && $0.sectionPath == nil },
                    "lanes are a gathering's only (R-1036-4): a book's value is kept-as-dead")
            #expect(try db.read { try Queries.gatheringLanes($0, readingID: book.id) }.isEmpty)
        }
    }

    @Test func theHeadingsCarryEveryLaneTheEmptyOneIncluded() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try ops.setGatheringLanes(w.gathering.id, lanes: [
                .init(name: "start", rule: .tag(w.monday.id)), .init(rule: .tag(w.tuesday.id)),
                .init(rule: .tag(w.wednesday.id)), .init(rule: .tag(w.thursday.id)),
            ])
            let headings = try db.read { try Queries.gatheringLanes($0, readingID: w.gathering.id) }
            #expect(headings.map(\.name) == ["start", "tuesday", "wednesday", "thursday"])
            #expect(headings.map(\.index) == [0, 1, 2, 3])
            #expect(!(try entries(db, w.gathering.id)).contains { $0.laneIndex == 3 },
                    "thursday holds nothing — its heading comes from the headings read (R-1036-41)")
            #expect(try entries(db, w.gathering.id).first?.sectionPath == "start")
        }
    }

    @Test func aStarLaneFilesTheStarredNotes() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            try ops.setStarred(.post(w.d), starred: true)
            try ops.setGatheringLanes(w.gathering.id, lanes: [.init(name: "starred", rule: .star),
                                                              .init(rule: .tag(w.monday.id))])
            let page = try entries(db, w.gathering.id)
            #expect(page.first?.postID == w.d && page.first?.laneIndex == 0)
            #expect(page.filter { $0.laneIndex == 1 }.map(\.postID) == [w.b, w.c])
        }
    }
}
