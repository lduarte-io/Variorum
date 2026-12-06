import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// What a `tag.path` fold leaves behind in the places that name a tag BY ID
/// rather than by application: a gathering's rule, a lane's rule and a book's
/// outflow set. The fold re-points the duplicate's applications to the keeper
/// (SyncSpec §7) and nothing else, so a term naming the retired id is a dead
/// term — and dead terms match nothing (`Domain/RuleGrammar.swift`).
@Suite("tag.path fold — terms naming the retired duplicate")
struct TagPathFoldTermsTests {
    /// B mints "monday" offline, wears it on a shared note, and names it in a
    /// gathering's rule, in a lane's rule and in a book's outflow set; A mints
    /// the same path offline with the smaller id. After the fold the note wears
    /// A's tag on both devices — and every term still naming B's retired id
    /// reaches nothing: the gathering assembles empty, the lane files nothing,
    /// and a note written in the book wears no outflow tag.
    @Test func termsNamingTheRetiredDuplicateReachNothingAfterTheFold() async throws {
        let (a, b, server) = try furniturePair()
        let noteID = try a.with { ops, _ in
            try ops.createPost(title: "monday's note", profile: .generic).id
        }
        try await productionQuiescence(a, b, server: server)

        let world = try b.with { ops, _ in
            let monday = try ops.createTag(name: "monday")
            let week = try ops.createTag(name: "week")
            _ = try ops.applyTag(monday.id, toPost: noteID)
            _ = try ops.applyTag(week.id, toPost: noteID)
            let byRule = try ops.createReading(
                name: "mondays", kind: .gathering,
                querySpec: try RuleGrammar.encode(.tag(monday.id)))
            let byLane = try ops.createReading(
                name: "the week", kind: .gathering,
                querySpec: try RuleGrammar.encode(.tag(week.id)),
                lanes: [GatheringLanes.Lane(rule: .tag(monday.id))])
            let byOutflow = try ops.createReading(
                name: "monday book", kind: .book, autoTagIDs: [monday.id])
            return (monday: monday.id, byRule: byRule.id, byLane: byLane.id, byOutflow: byOutflow.id)
        }
        /// A note written in the outflow book — one road for the note before
        /// the fold and the notes after it.
        func writtenInTheBook(_ client: SyncClient) throws -> String {
            try client.with { ops, _ in try ops.newPostInReading(world.byOutflow).id }
        }
        /// How many live tags with the path "monday" the post wears.
        func wornMonday(_ client: SyncClient, _ postID: String) throws -> Int? {
            try client.db.fetchInt(
                """
                SELECT COUNT(*) FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL
                  AND t.deleted_at IS NULL AND t.path = 'monday'
                """, [postID])
        }
        // Before the fold each of the three terms reaches its note on B —
        // plain, so a term that never worked is not read as the dead term
        // below.
        let reachedBefore = try await b.db.read { db in
            (rule: try Queries.assembleReading(db, readingID: world.byRule).map(\.postID),
             lane: try Queries.assembleReading(db, readingID: world.byLane).first { $0.postID == noteID }?.laneIndex)
        }
        #expect(reachedBefore.rule.contains(noteID), "B, before the fold: the gathering's rule reaches the note")
        #expect(reachedBefore.lane == 0, "B, before the fold: the lane's rule files the note")
        #expect(try wornMonday(b, try writtenInTheBook(b)) == 1,
                "B, before the fold: a note written in the book wears the outflow's path")
        let keeper = try a.with { ops, _ in try ops.createTag(name: "monday").id }
        #expect(keeper < world.monday, "A's copy is the fold's keeper")

        try await productionQuiescence(a, b, server: server)
        #expect(try a.syncedDump() == b.syncedDump())

        for client in [a, b] {
            // The fold itself: B's copy retired, the note's application on A's.
            #expect(try client.db.deletedAt("tag", world.monday) != nil)
            #expect(try client.db.deletedAt("tag", keeper) == nil)
            #expect(try client.db.fetchInt(
                """
                SELECT COUNT(*) FROM post_tag
                WHERE post_id = ? AND tag_id = ? AND deleted_at IS NULL
                """, [noteID, keeper]) == 1,
                "\(client.name): the note's application was re-pointed to the keeper")

            let byRule = try await client.db.read { db in
                try Queries.assembleReading(db, readingID: world.byRule).map(\.postID)
            }
            let laneEntry = try await client.db.read { db in
                try Queries.assembleReading(db, readingID: world.byLane).first { $0.postID == noteID }
            }
            #expect(laneEntry != nil, "\(client.name): the lane's gathering still assembles the note by its live rule")
            let worn = try wornMonday(client, try writtenInTheBook(client))

            // Each term still names the retired id — plain: that is the dead
            // term's premise, so only the term being dead is the known issue,
            // one place at a time.
            let terms = try await client.db.read { db in
                try [("query_spec", world.byRule), ("lanes", world.byLane), ("auto_tag_ids", world.byOutflow)]
                    .map { column, readingID in
                        (column, try String.fetchOne(
                            db, sql: "SELECT \(column) FROM reading WHERE id = ?", arguments: [readingID]) ?? "")
                    }
            }
            for (column, spec) in terms {
                #expect(spec.contains(world.monday), "\(client.name): reading.\(column) still names the retired duplicate")
            }
            withKnownIssue("a term naming a retired tag.path duplicate is a dead term") {
                #expect(byRule.contains(noteID),
                        "\(client.name): the gathering's rule reaches the note wearing the path")
            }
            withKnownIssue("a term naming a retired tag.path duplicate is a dead term") {
                #expect(laneEntry?.laneIndex == 0,
                        "\(client.name): the lane's rule files the note wearing the path")
            }
            withKnownIssue("a term naming a retired tag.path duplicate is a dead term") {
                #expect(worn == 1,
                        "\(client.name): a note written in the book wears the outflow's path")
            }
        }
    }
}
