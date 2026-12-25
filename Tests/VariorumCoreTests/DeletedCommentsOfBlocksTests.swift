import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// VX-148 — the deleted-comments fold for many blocks in one statement
/// (`Queries.deletedBlockComments(_:blockIDs:)`, the wire's read): it can never list
/// what the single-block fold her panel reads would not, and it costs the asked
/// blocks' comments, never the table.
@Suite("VX-148 — the deleted-comments fold, for many blocks at once")
struct DeletedCommentsOfBlocksTests {
    /// Over every state a comment can be in — live, deleted, deleted twice at two stamps,
    /// asked to be deleted forever, that ask completed, restored and deleted again after
    /// one, gone with its block and back with it — each block's rows are the single-block
    /// read's, row for row and in its order, and a block with none is absent.
    @Test func eachBlocksRowsAreTheSingleFoldsOwn() throws {
        try withOperations { ops, db in
            let post = try ops.createPost(title: "note", profile: .generic)
            func block(_ comments: [String]) throws -> (id: String, comments: [String]) {
                let made = try ops.newBlock(in: post.id, text: "Prose.", at: .end)
                return (made.block.id, try comments.map { try ops.addBlockComment(to: made.block.id, text: $0).id })
            }
            func purge(_ id: String) throws {
                _ = try ops.requestPurge([SyncPurgeTarget(table: "block_comment", rowID: id)])
            }
            let mixed = try block(["live", "first gone", "second gone", "asked forever", "completed", "back and gone"])
            for id in mixed.comments.dropFirst() { try ops.deleteBlockComment(id) }
            for id in mixed.comments.suffix(3) { try purge(id) }
            try db.write { db in
                try db.execute(
                    sql: "UPDATE purge_intent SET deleted_at = '2027-01-01T00:00:00.000Z' WHERE row_id = ?",
                    arguments: [mixed.comments[4]])
            }
            try ops.restoreBlockComment(mixed.comments[5])  // voids its intent
            try ops.deleteBlockComment(mixed.comments[5])
            let liveOnly = try block(["still here"])
            let bare = try block([])
            let one = try block(["just one"])
            try ops.deleteBlockComment(one.comments[0])
            let returned = try block(["went with its block", "gone before it"])
            try ops.deleteBlockComment(returned.comments[1])
            try ops.deleteBlock(returned.id)
            try ops.restoreBlock(returned.id)
            let unasked = try block(["not asked about"])
            try ops.deleteBlockComment(unasked.comments[0])

            let asked = [mixed.id, liveOnly.id, bare.id, one.id, returned.id]
            let (together, single) = try db.read { db in
                (try Queries.deletedBlockComments(db, blockIDs: asked),
                 try asked.map { ($0, try Queries.deletedBlockComments(db, blockID: $0)) })
            }
            for (id, rows) in single { #expect(together[id] ?? [] == rows, "block \(id)") }
            #expect(Set(together.keys) == [mixed.id, one.id, returned.id], "a block with none is absent")
            #expect(together[mixed.id]?.map(\.id)
                    == [mixed.comments[5], mixed.comments[2], mixed.comments[1]], "newest deletion first")
            #expect(together[returned.id]?.map(\.id) == [returned.comments[1]])
            #expect(try db.read { try Queries.deletedBlockComments($0, blockIDs: []) }.isEmpty)
        }
    }

    /// P1 on the plan: the asked ids drive, each seeking its own comments; no table is
    /// scanned.
    @Test func theAskedBlocksDriveTheRead() throws {
        let database = try AppDatabase.inMemory()
        let plan = try database.read { db in
            try Row.fetchAll(
                db, sql: "EXPLAIN QUERY PLAN \(Queries.deletedCommentsOfBlocksSQL)", arguments: [#"["a","b"]"#])
                .map { ($0["detail"] as String?) ?? "" }
        }
        let said = plan.joined(separator: "\n")
        #expect(plan.first?.hasPrefix("SCAN j") == true, "the asked ids drive; plan:\n\(said)")
        #expect(said.contains("idx_block_comment_block (block_id=?)"), "each seeks its comments; plan:\n\(said)")
        #expect(!said.contains("SCAN block_comment") && !said.contains("SCAN pi"), "never a scan; plan:\n\(said)")
    }
}
