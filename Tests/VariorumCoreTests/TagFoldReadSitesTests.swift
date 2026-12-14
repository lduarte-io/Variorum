import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The read side's sites that ACT with, VALIDATE or preview a stored tag id
/// (notes/plans/vx-1186/design.md §7; each test names the sweep rows it pins),
/// on one store with a fold's rows written raw: `k` is the live "walk", `r` a
/// copy retired into it (as a fold leaves them — every wearing already on
/// `k`). A site that acts with a stored id acts with the survivor; a preview
/// reads it as the survivor.
@Suite("VX-1186 — the sites that act with a stored tag id act with its survivor")
struct TagFoldReadSitesTests {
    /// Mints the live tag and the copy (in `wing`), then retires the copy
    /// into the live one. Answers (survivor, retired).
    private func fold(_ ops: Operations, _ db: AppDatabase, path: String = "walk", wing: String? = nil) throws
        -> (survivor: String, retired: String)
    {
        let keeper = try ops.createTag(name: path, wingID: wing)
        let copy = try ops.createTag(name: path + "-copy", wingID: wing)
        try db.write { db in
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, folded_into = ? WHERE id = ?",
                arguments: ["2026-12-02T00:00:00.000Z", keeper.id, copy.id])
        }
        return (keeper.id, copy.id)
    }

    private func wears(_ db: AppDatabase, _ note: String) throws -> [String] {
        try db.read { db in
            try String.fetchAll(
                db, sql: "SELECT tag_id FROM post_tag WHERE post_id = ? AND deleted_at IS NULL ORDER BY tag_id",
                arguments: [note])
        }
    }

    /// S16, S19: the "+ new note" door plans the survivor and the note is
    /// born wearing it — through the rule's belt and a lane's.
    @Test func aNewNoteInAGatheringNamingTheRetiredCopyIsBornWearingTheSurvivor() throws {
        try withOperations { ops, db in
            let (survivor, retired) = try fold(ops, db)
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(retired)),
                lanes: [GatheringLanes.Lane(rule: .tag(retired))])
            guard case .plan(let plan) = try db.read({ db in
                try Queries.gatheringMintOutcome(db, reading: try #require(try Queries.reading(db, id: gathering.id)))
            }) else { Issue.record("the door greys"); return }
            #expect(plan.tagIDs == [survivor], "the hover's plan names the survivor")
            let minted = try ops.newPostInGathering(gathering.id)
            #expect(try wears(db, minted.post.id) == [survivor])
            let inLane = try ops.newPostInGathering(gathering.id, inLane: 0)
            #expect(try wears(db, inLane.post.id) == [survivor], "a lane's \"+\" too")
        }
    }

    /// S18: the collect door applies the survivor.
    @Test func theCollectDoorAppliesTheSurvivor() throws {
        try withOperations { ops, db in
            let (survivor, retired) = try fold(ops, db)
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(retired)))
            let note = try ops.createPost(title: "loose")
            let collected = try ops.collectPostIntoSmartReading(note.id, into: gathering.id)
            #expect(collected.appliedTagPaths == ["walk"])
            #expect(try wears(db, note.id) == [survivor])
            #expect(try ops.collectPostIntoSmartReading(note.id, into: gathering.id).alreadyMatched,
                    "and the gathering now shows it")
        }
    }

    /// S20: the wire's mint into a gathering — the plan and its belt.
    @Test func theWiresMintIntoAGatheringNamingTheRetiredCopyLands() throws {
        try withOperations { ops, db in
            let (survivor, retired) = try fold(ops, db)
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(retired)))
            let minted = try ops.createStructuredNote(
                title: "from a client", entryDate: nil, blocks: [.init(text: "One.")], in: .gathering(gathering.id),
                undoLabel: "claude-code's note")
            #expect(try wears(db, minted.post.id) == [survivor])
            #expect(minted.tagIDs == [survivor])
        }
    }

    /// S53: the wire's answer lists a book's tagging list in its order — a
    /// retired entry at its place, as its survivor.
    @Test func theWiresAddToABookListsTheTaggingListInItsOrder() throws {
        try withOperations { ops, db in
            let (zebra, retired) = try fold(ops, db, path: "zebra")
            let apple = try ops.createTag(name: "apple")
            let book = try ops.createReading(name: "a book", kind: .book, autoTagIDs: [retired, apple.id])
            let note = try ops.createPost(title: "a note")
            let added = try ops.addNoteToBookForClient(note.id, book: book.id, undoLabel: "claude-code's add")
            #expect(added.tagIDs == [zebra, apple.id], "the tagging list's own order")
            #expect(added.tagPaths == ["zebra", "apple"])
        }
    }

    /// S25: "Save this filter as a gathering" reads a book's tagging list
    /// through its fold class — the association keeps the entry as stored.
    @Test func aSavedFilterKeepsATaggingListEntryWhoseSurvivorIsLive() throws {
        try withOperations { ops, db in
            let (_, retired) = try fold(ops, db)
            let book = try ops.createReading(name: "a book", kind: .book, autoTagIDs: [retired])
            let association = try db.read { db in
                try Queries.filterAssociation(db, source: try #require(try Queries.reading(db, id: book.id)))
            }
            #expect(association.term == .tag(retired) && association.kind == .autoTag)
        }
    }

    /// S41: Move Everything's confirm counts a tag a moving reading names
    /// through a retired copy as carried — made in the destination.
    @Test func theWingMovePreviewCarriesATagNamedThroughARetiredCopy() throws {
        try withOperations { ops, db in
            let wing = try ops.createWing(name: "the bike wing").id
            let (_, retired) = try fold(ops, db, path: "bike", wing: wing)
            _ = try ops.createReading(
                name: "rides", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(retired)), wingId: wing)
            let preview = try db.read { try Queries.wingContentsMovePreview($0, from: wing, to: "") }
            #expect(preview.tags.made.contains("bike") && !preview.tags.lettingGo.contains("bike"),
                    "the gathering's tag travels — plan: \(preview.tags)")
        }
    }
}
