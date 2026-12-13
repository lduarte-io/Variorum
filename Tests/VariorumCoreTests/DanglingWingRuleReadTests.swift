import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1086 batch 1, the sweep's O1 and O2 (the architect's rulings in the
// plan's §9, taken on the tag fold's yes): every rule match scopes its notes
// by ONE wing predicate (`Queries.ruleMatchSQL`), and an applying act finds
// the books that hear it by the note's wing (`livingBooks`). Both compared
// the STORED ids, so a gathering or living book whose wing is gone saw only
// the notes stored in that gone wing, and a Home one never saw a note stored
// there — though every listing reads both as Home's ("It reads as Home's,
// everywhere"). The worlds are written raw, as a sync apply would leave them.

private let deadStamp = "2026-06-30T00:00:00.000Z"

private func tombstoneWing(_ db: AppDatabase, _ wingID: String) throws {
    try db.write { try $0.execute(
        sql: "UPDATE wing SET deleted_at = ? WHERE id = ?", arguments: [deadStamp, wingID]) }
}

private func assembled(_ db: AppDatabase, _ readingID: String) throws -> Set<String> {
    Set(try db.read { try Queries.assembleReading($0, readingID: readingID) }.map(\.postID))
}

private func memberStatus(_ db: AppDatabase, _ readingID: String, _ postID: String) throws -> String? {
    try db.fetchString(
        "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
        [readingID, postID])
}

@Suite("VX-1086 O1 · O2 — rule matches read a gone wing as Home's")
struct DanglingWingRuleReadTests {
    /// O1: a gathering whose wing is gone assembles Home's matching notes
    /// beside the ones stored in the gone wing. RED ON OLD: only the latter.
    @Test func aGoneWingsGatheringAssemblesHomesMatchingNotes() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let idea = try ops.createTag(name: "idea", wingID: studio.id)
            let gathering = try ops.createReading(
                name: "ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(idea.id)),
                wingId: studio.id)
            let stray = try ops.createPost(title: "stray", wingId: studio.id)
            _ = try ops.applyTag(idea.id, toPost: stray.id)
            try tombstoneWing(db, studio.id)
            let home = try ops.createPost(title: "home")
            _ = try ops.applyTag(idea.id, toPost: home.id)
            #expect(try assembled(db, gathering.id) == [stray.id, home.id])
        }
    }

    /// O1: a Home gathering assembles a matching note stored in a gone wing.
    /// RED ON OLD.
    @Test func aHomeGatheringAssemblesAGoneWingsNote() throws {
        try withOperations { ops, db in
            let essays = try ops.createTag(name: "essays")
            let gathering = try ops.createReading(
                name: "essays", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(essays.id)))
            let studio = try ops.createWing(name: "Studio")
            let stray = try ops.createPost(title: "stray", wingId: studio.id)
            try tombstoneWing(db, studio.id)
            _ = try ops.applyTag(essays.id, toPost: stray.id)
            #expect(try assembled(db, gathering.id) == [stray.id])
        }
    }

    /// O1 + O2: a Home living book collects a note stored in a gone wing when
    /// it is tagged. RED ON OLD, and under EITHER row's revert alone: O2's
    /// revert never hands the book the act; O1's revert fails the note's wing.
    @Test func aHomeLivingBookCollectsAGoneWingsNote() throws {
        try withOperations { ops, db in
            let essays = try ops.createTag(name: "essays")
            let book = try ops.createReading(
                name: "collecting", kind: .book, querySpec: try RuleGrammar.encode(.tag(essays.id)))
            let studio = try ops.createWing(name: "Studio")
            let stray = try ops.createPost(title: "stray", wingId: studio.id)
            try tombstoneWing(db, studio.id)
            _ = try ops.applyTag(essays.id, toPost: stray.id)
            #expect(try memberStatus(db, book.id, stray.id) == "member")
        }
    }

    /// O1 + O2: a living book whose wing is gone collects a Home note when it
    /// is tagged. RED ON OLD, and under either row's revert alone.
    @Test func aGoneWingsLivingBookCollectsAHomeNote() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio")
            let idea = try ops.createTag(name: "idea", wingID: studio.id)
            let book = try ops.createReading(
                name: "collecting", kind: .book, querySpec: try RuleGrammar.encode(.tag(idea.id)),
                wingId: studio.id)
            try tombstoneWing(db, studio.id)
            let home = try ops.createPost(title: "home")
            _ = try ops.applyTag(idea.id, toPost: home.id)
            #expect(try memberStatus(db, book.id, home.id) == "member")
        }
    }

    /// Held, green on both sides: live wings are unchanged. A star rule is
    /// scoped by the wing predicate alone, so it isolates the predicate: Home's
    /// gathering shows Home's starred note and never a live wing's, and the
    /// live wing's shows its own and never Home's.
    @Test func liveWingsAreUnchanged() throws {
        try withOperations { ops, db in
            let kitchen = try ops.createWing(name: "Kitchen")
            let star = try RuleGrammar.encode(.star)
            let homeStars = try ops.createReading(name: "home stars", kind: .gathering, querySpec: star)
            let kitchenStars = try ops.createReading(
                name: "kitchen stars", kind: .gathering, querySpec: star, wingId: kitchen.id)
            let home = try ops.createPost(title: "home")
            let soup = try ops.createPost(title: "soup", wingId: kitchen.id)
            try ops.setStarred(.post(home.id), starred: true)
            try ops.setStarred(.post(soup.id), starred: true)
            #expect(try assembled(db, homeStars.id) == [home.id])
            #expect(try assembled(db, kitchenStars.id) == [soup.id])
        }
    }
}
