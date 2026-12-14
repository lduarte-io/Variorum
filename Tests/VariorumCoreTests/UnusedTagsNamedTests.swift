//
//  UnusedTagsNamedTests.swift
//  VariorumCoreTests
//
//  VX-1277 (R-1233-17, widened by R-1186-5; notes/plans/vx-1323/design.md
//  D-6): a tag that a rule, a lane, a tagging list or a stored group-by names
//  is not "unused". Delete Unused Tags never offers it — on a live, finished,
//  archived or Trash-revivable reading, and through a copy a sync fold
//  retired — and a stale sheet that confirms it deletes nothing of it. A tag
//  nothing wears or names is still listed and deleted.
//
//  RED ON OLD by behavioural revert: `Queries.NamedTagSubtrees.holds`
//  answering `false` (the naming half emptied; the API kept) — every "not
//  listed" and "deletes nothing" expectation below fails, the controls stay
//  green.
//

import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

/// A day after the harness clock starts: inside the Trash's window.
private let listedAt = Date(timeIntervalSince1970: 1_782_864_000 + 86_400)

private func unusedPaths(_ db: AppDatabase, wing: String = "") throws -> [String] {
    try db.read { try Queries.unusedTags($0, wingID: wing, now: listedAt).map(\.path) }
}

private func livePaths(_ db: AppDatabase) throws -> [String] {
    try db.read {
        try String.fetchAll($0, sql: "SELECT path FROM tag WHERE deleted_at IS NULL ORDER BY path")
    }
}

private func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

@Suite("VX-1277 — a tag a rule, lane or tagging list names is not unused")
struct UnusedTagsNamedTests {
    /// Every place that names a tag holds it: a one-tag (so empty) lane, a
    /// gathering's rule, a book's collecting rule, a tagging list and a
    /// stored group-by — and a tag under a named tag keeps its parent too.
    /// The control, which nothing wears or names, is listed.
    @Test func whatANamedTagIsNeverListed() throws {
        try withOperations { ops, db in
            let idle = try ops.createTag(name: "idle")
            let lane = try ops.createTag(name: "lane")
            let rule = try ops.createTag(name: "rule")
            let collects = try ops.createTag(name: "collects")
            let list = try ops.createTag(name: "list")
            let group = try ops.createTag(name: "group")
            let parent = try ops.createTag(name: "parent")
            let child = try ops.createTag(parent: parent.id, name: "child")
            let starredOnly = try ops.createReading(name: "lanes", kind: .gathering, querySpec: spec(.star))
            try ops.setGatheringLanes(starredOnly.id, lanes: [.init(rule: .tag(lane.id))])
            _ = try ops.createReading(name: "gathering", kind: .gathering, querySpec: spec(.not(.tag(rule.id))))
            _ = try ops.createReading(name: "book", kind: .book, querySpec: spec(.tag(collects.id)))
            _ = try ops.createReading(name: "listing", kind: .book, autoTagIDs: [list.id])
            _ = try ops.createReading(name: "grouped", kind: .book, groupingTagId: group.id)
            _ = try ops.createReading(name: "children", kind: .gathering, querySpec: spec(.tag(child.id)))
            _ = idle

            #expect(try unusedPaths(db) == ["idle"],
                    "only the tag nothing wears or names is offered")
        }
    }

    /// A finished, an archived and a Trash-revivable reading hold their tags;
    /// a reading past the Trash's window, or with a purge intent standing,
    /// holds nothing.
    @Test func whereTheNamingReadingStands() throws {
        try withOperations { ops, db in
            let finished = try ops.createTag(name: "finished")
            let archived = try ops.createTag(name: "archived")
            let trashed = try ops.createTag(name: "trashed")
            let expired = try ops.createTag(name: "expired")
            let purging = try ops.createTag(name: "purging")
            let book = try ops.createReading(name: "done", kind: .book, querySpec: spec(.tag(finished.id)))
            try ops.lockReading(book.id)
            let kept = try ops.createReading(name: "kept", kind: .gathering, querySpec: spec(.tag(archived.id)))
            try ops.archiveReading(kept.id)
            let binned = try ops.createReading(name: "binned", kind: .gathering, querySpec: spec(.tag(trashed.id)))
            _ = try ops.deleteReading(binned.id)
            let old = try ops.createReading(name: "old", kind: .gathering, querySpec: spec(.tag(expired.id)))
            _ = try ops.deleteReading(old.id)
            try db.write {
                try $0.execute(
                    sql: "UPDATE reading SET deleted_at = ? WHERE id = ?",
                    arguments: [
                        DateFormatter.variorumISO8601.string(from: listedAt.addingTimeInterval(-31 * 86_400)), old.id,
                    ])
            }
            let going = try ops.createReading(name: "going", kind: .gathering, querySpec: spec(.tag(purging.id)))
            _ = try ops.deleteReading(going.id)
            try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: going.id)])

            #expect(try unusedPaths(db) == ["expired", "purging"])
            // Put back: the Trash's gathering is live again and still names it.
            try ops.restoreReading(binned.id)
            #expect(try unusedPaths(db) == ["expired", "purging"])
        }
    }

    /// A reference to a copy a sync fold retired is a reference to its
    /// survivor.
    @Test func throughARetiredCopy() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            _ = try ops.createTag(name: "idle")
            try db.write {
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at, deleted_at, folded_into)
                    VALUES ('walk-copy', 'walk', 'walk', '', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z', '2026-06-02T00:00:00.000Z', ?)
                    """, arguments: [walk.id])
            }
            let gathering = try ops.createReading(name: "walks", kind: .gathering, querySpec: spec(.star))
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag("walk-copy"))])
            #expect(try unusedPaths(db) == ["idle"])
        }
    }

    /// A bound book's kept lanes value is inert and names nothing, so a tag
    /// only it names IS offered, and the sweep takes it (A-1323-1); a
    /// gathering's lane still holds its tag.
    ///
    /// RED ON OLD by behavioural revert: `tagReferences` decoding `lanes` on
    /// every kind — `walk` is held by the book's kept lane.
    @Test func aBoundBooksKeptLanesHoldNothing() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let held = try ops.createTag(name: "held")
            let bound = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: spec(.star),
                lanes: [.init(name: "walking", rule: .tag(walk.id))])
            _ = try ops.createReading(
                name: "still a gathering", kind: .gathering, querySpec: spec(.star),
                lanes: [.init(rule: .tag(held.id))])
            #expect(try unusedPaths(db).isEmpty, "premise: both lanes hold their tags while both are gatherings")
            _ = try ops.convertSmartReadingToCurated(bound.id)

            #expect(try unusedPaths(db) == ["walk"], "only the bound book's kept lane named it")
            #expect(try ops.deleteUnusedTags([walk.id, held.id]) == [walk.id])
            #expect(try livePaths(db) == ["held"])
        }
    }

    /// Each wing's listing reads its own readings: another wing's reading
    /// holding this wing's id does not keep it.
    @Test func eachWingsReadingsHoldItsOwn() throws {
        try withOperations { ops, db in
            let far = try ops.createWing(name: "Far")
            let home = try ops.createTag(name: "walk")
            let away = try ops.createTag(name: "walk", wingID: far.id)
            let farReading = try ops.createReading(
                name: "far", kind: .gathering, querySpec: spec(.tag(away.id)), wingId: far.id)
            #expect(try unusedPaths(db) == ["walk"])
            #expect(try unusedPaths(db, wing: far.id) == [])
            try db.write {
                try $0.execute(sql: "UPDATE reading SET query_spec = ? WHERE id = ?",
                               arguments: [try spec(.tag(home.id)), farReading.id])
            }
            #expect(try unusedPaths(db) == ["walk"], "Far's reading does not hold Home's tag")
            #expect(try unusedPaths(db, wing: far.id) == ["walk"])
        }
    }

    /// The act re-asks inside its write: a sheet drawn before a rule, a lane
    /// or a tagging list named the tag deletes nothing of it; the tag nothing
    /// wears or names still goes, with one entry.
    @Test func aStaleSheetDeletesNothingANamedTag() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let idle = try ops.createTag(name: "idle")
            let lane = try ops.createTag(name: "lane")
            let rule = try ops.createTag(name: "rule")
            let list = try ops.createTag(name: "list")
            let parent = try ops.createTag(name: "parent")
            let child = try ops.createTag(parent: parent.id, name: "child")
            let sheet = try db.read { try Queries.unusedTags($0, wingID: "", now: listedAt) }
            #expect(sheet.map(\.path) == ["idle", "lane", "list", "parent", "parent/child", "rule"])

            // Between the sheet and the press, each comes to be named.
            let gathering = try ops.createReading(name: "g", kind: .gathering, querySpec: spec(.tag(rule.id)))
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(lane.id))])
            _ = try ops.createReading(name: "b", kind: .book, autoTagIDs: [list.id])
            _ = try ops.createReading(name: "c", kind: .gathering, querySpec: spec(.tag(child.id)))
            stack.removeAll()

            let taken = try ops.deleteUnusedTags(sheet.map(\.id))
            #expect(taken == [idle.id], "only the tag nothing names went")
            #expect(try livePaths(db) == ["lane", "list", "parent", "parent/child", "rule"])
            #expect(stack.depth == 1 && stack.topLabel == "Delete Unused Tags")

            // A press with only named tags writes nothing at all.
            try db.clearOutbox()
            #expect(try ops.deleteUnusedTags([lane.id, rule.id, list.id, parent.id, child.id]).isEmpty)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM sync_outbox") == 0)
            #expect(stack.depth == 1)
        }
    }

    /// The subtree decides the naming half too, and the listing's shortcut
    /// (a named tag holds its ancestors) agrees with asking each tag's own
    /// subtree of `tagReferences`, tag by tag. Home's listing also holds a
    /// gone wing's tags: a same-path tag there is another subtree, so Home's
    /// named `x` does not hold it.
    @Test func theSubtreeDecidesTagByTag() throws {
        try withOperations { ops, db in
            let a = try ops.createTag(name: "a")
            let b = try ops.createTag(parent: a.id, name: "b")
            let c = try ops.createTag(parent: b.id, name: "c")
            _ = try ops.createTag(parent: a.id, name: "d")
            _ = try ops.createTag(name: "e")
            let x = try ops.createTag(name: "x")
            try db.write {
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at)
                    VALUES ('stray-x', 'x', 'x', 'a-gone-wing', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z'),
                           ('stray-y', 'y', 'x/y', 'a-gone-wing', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z')
                    """)
            }
            _ = try ops.createReading(name: "deep", kind: .gathering, querySpec: spec(.tag(c.id)))
            _ = try ops.createReading(name: "x", kind: .book, autoTagIDs: [x.id])
            _ = b

            #expect(try unusedPaths(db) == ["a/d", "e", "x", "x/y"],
                    "a, a/b and a/b/c hold the named c; Home's x is named; the gone wing's x and x/y are not")
            try db.read { database in
                let listed = Set(try Queries.unusedTags(database, wingID: "", now: listedAt).map(\.id))
                for tag in try Queries.allTags(database, wingID: "") {
                    let subtree = try Queries.tagSubtree(database, rootID: tag.id).map(\.id)
                    let named = try !Queries.tagReferences(database, tagIDs: subtree, now: listedAt).isEmpty
                    let worn = try Queries.tagSubtreeIsWorn(
                        database, tagID: tag.id, scope: .library(countingTrashRevivable: true))
                    #expect(listed.contains(tag.id) == (!named && !worn), "\(tag.wingId)/\(tag.path)")
                }
            }
        }
    }

    /// The control: a tag nothing wears or names is listed and deleted —
    /// a reading naming another tag changes nothing for it.
    @Test func aTagNothingWearsOrNamesIsStillSwept() throws {
        try withOperations { ops, db in
            let idle = try ops.createTag(name: "idle")
            let other = try ops.createTag(name: "other")
            _ = try ops.createReading(name: "g", kind: .gathering, querySpec: spec(.tag(other.id)))
            #expect(try unusedPaths(db) == ["idle"])
            #expect(try ops.deleteUnusedTags([idle.id]) == [idle.id])
            #expect(try livePaths(db) == ["other"])
        }
    }
}
