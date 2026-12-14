//
//  TagReferencesTests.swift
//  VariorumCoreTests
//
//  VX-1323 (notes/plans/vx-1323/design.md D-2): `Queries.tagReferences` —
//  every reading of the asked tag's wing that names it in its collecting
//  rule, a lane's rule, its tagging list or its stored group-by, live
//  (finished and archived included) or in the Trash while it could still come
//  back; a stored id read through its fold class. Exact values throughout.
//  A new read: no old tree answered it, so these are red on old by
//  construction.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1323 D-2 — what names a tag")
struct TagReferencesTests {
    private typealias Reference = Queries.TagReference

    /// The harness clock starts 2026-07-01 and ticks a second per read; the
    /// question is asked a day later, so a row deleted by the harness is in
    /// the Trash's window.
    private static let start = Date(timeIntervalSince1970: 1_782_864_000)
    private static let now = start.addingTimeInterval(86_400)

    private static func references(_ db: AppDatabase, _ ids: [String]) throws -> [Reference] {
        try db.read { try Queries.tagReferences($0, tagIDs: ids, now: now) }
    }

    private static func encoded(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    /// The four places on a live reading, each said as itself; a reading
    /// that names only other tags is not listed.
    @Test func theFourPlacesOnALiveReading() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let rule = try ops.createReading(
                name: "a rule", kind: .gathering, querySpec: Self.encoded(.and([.tag(garden.id), .not(.tag(walk.id))])))
            let laned = try ops.createReading(
                name: "b lanes", kind: .gathering, querySpec: Self.encoded(.star),
                lanes: [
                    .init(name: "gardens", rule: .tag(garden.id)),
                    .init(rule: .tag(walk.id)),
                    .init(name: "both", rule: .or([.tag(walk.id), .tag(garden.id)])),
                ])
            let listed = try ops.createReading(name: "c list", kind: .book, autoTagIDs: [garden.id, walk.id])
            let grouped = try ops.createReading(name: "d group-by", kind: .book, groupingTagId: walk.id)
            _ = try ops.createReading(name: "e other", kind: .gathering, querySpec: Self.encoded(.tag(garden.id)))

            #expect(try Self.references(db, [walk.id]) == [
                Reference(readingID: rule.id, readingName: "a rule", kind: .gathering, standing: .live,
                          ruleTagIDs: [walk.id], lanes: [], taggingListTagIDs: [], groupByTagID: nil),
                Reference(readingID: laned.id, readingName: "b lanes", kind: .gathering, standing: .live,
                          ruleTagIDs: [], lanes: [
                              .init(index: 1, heading: "walk", lane: .init(rule: .tag(walk.id)), tagIDs: [walk.id]),
                              .init(index: 2, heading: "both",
                                    lane: .init(name: "both", rule: .or([.tag(walk.id), .tag(garden.id)])),
                                    tagIDs: [walk.id]),
                          ], taggingListTagIDs: [], groupByTagID: nil),
                Reference(readingID: listed.id, readingName: "c list", kind: .book, standing: .live,
                          ruleTagIDs: [], lanes: [], taggingListTagIDs: [walk.id], groupByTagID: nil),
                Reference(readingID: grouped.id, readingName: "d group-by", kind: .book, standing: .live,
                          ruleTagIDs: [], lanes: [], taggingListTagIDs: [], groupByTagID: walk.id),
            ])
            // Asked about both, each place says which.
            let both = try Self.references(db, [walk.id, garden.id])
            #expect(both.map(\.readingName) == ["a rule", "b lanes", "c list", "d group-by", "e other"])
            #expect(both[0].ruleTagIDs == [walk.id, garden.id])
            #expect(both[1].lanes.map(\.index) == [0, 1, 2])
            #expect(both[1].lanes.map(\.tagIDs) == [[garden.id], [walk.id], [walk.id, garden.id]])
            #expect(both[2].taggingListTagIDs == [walk.id, garden.id])
            #expect(both.map(\.tagIDs) == [[walk.id, garden.id], [walk.id, garden.id], [walk.id, garden.id],
                                           [walk.id], [garden.id]])
        }
    }

    /// Where the reading stands: live (finished included), archived, and in
    /// the Trash while it could come back — not past its window, and not
    /// with a purge intent standing.
    @Test func whereTheReadingStands() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let spec = try Self.encoded(.tag(walk.id))
            let finished = try ops.createReading(name: "finished", kind: .book, querySpec: spec)
            try ops.lockReading(finished.id)
            let archived = try ops.createReading(name: "archived", kind: .gathering, querySpec: spec)
            try ops.archiveReading(archived.id)
            let trashed = try ops.createReading(name: "trashed", kind: .gathering, querySpec: spec)
            _ = try ops.deleteReading(trashed.id)
            let expired = try ops.createReading(name: "expired", kind: .gathering, querySpec: spec)
            _ = try ops.deleteReading(expired.id)
            let purging = try ops.createReading(name: "purging", kind: .book, autoTagIDs: [walk.id])
            _ = try ops.deleteReading(purging.id)
            try ops.requestPurge([SyncPurgeTarget(table: "reading", rowID: purging.id)])
            try db.write {
                try $0.execute(
                    sql: "UPDATE reading SET deleted_at = ? WHERE id = ?",
                    arguments: [
                        DateFormatter.variorumISO8601.string(from: Self.now.addingTimeInterval(-31 * 86_400)),
                        expired.id,
                    ])
            }

            let found = try Self.references(db, [walk.id])
            #expect(found.map(\.readingName) == ["archived", "finished", "trashed"])
            #expect(found.map(\.standing) == [.archived, .live, .trash])
            #expect(found.map(\.readingID) == [archived.id, finished.id, trashed.id])
            // The window is the asked moment's: thirty-one days on, the
            // Trash's row is past it too.
            let later = try db.read {
                try Queries.tagReferences($0, tagIDs: [walk.id], now: Self.now.addingTimeInterval(31 * 86_400))
            }
            #expect(later.map(\.readingName) == ["archived", "finished"])
            // The Trash arm is exactly the Trash's own predicate.
            try db.read { database in
                for id in [trashed.id, expired.id, purging.id] {
                    let listed = found.contains { $0.readingID == id }
                    let isRow = try Queries.isTrashRow(database, book: id, now: Self.now)
                    #expect(isRow == listed)
                }
            }
        }
    }

    /// A stored id is read through its fold class: a reference to a copy a
    /// fold retired is its survivor's; one to a tag deleted outright is that
    /// tag's; an id this store does not hold, and `""`, name nothing.
    @Test func throughTheFoldClass() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let gone = try ops.createTag(name: "gone")
            try db.write {
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at, deleted_at, folded_into)
                    VALUES ('walk-copy', 'walk', 'walk', '', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z', '2026-06-02T00:00:00.000Z', ?)
                    """, arguments: [walk.id])
            }
            let viaCopy = try ops.createReading(
                name: "via the copy", kind: .gathering, querySpec: Self.encoded(.tag("walk-copy")),
                lanes: [.init(name: "copy lane", rule: .tag("walk-copy"))])
            let both = try ops.createReading(name: "both", kind: .book, groupingTagId: "walk-copy")
            try db.write {
                try $0.execute(sql: "UPDATE reading SET auto_tag_ids = ? WHERE id = ?",
                               arguments: [Reading.encodeOutflow(["walk-copy", walk.id]), both.id])
            }
            let deadRule = try ops.createReading(
                name: "dead", kind: .gathering, querySpec: Self.encoded(.or([.tag(gone.id), .tag("nowhere"), .tag("")])))
            try ops.deleteTag(gone.id, removing: .empty)

            #expect(try Self.references(db, [walk.id]) == [
                Reference(readingID: both.id, readingName: "both", kind: .book, standing: .live,
                          ruleTagIDs: [], lanes: [], taggingListTagIDs: [walk.id], groupByTagID: walk.id),
                Reference(readingID: viaCopy.id, readingName: "via the copy", kind: .gathering, standing: .live,
                          ruleTagIDs: [walk.id],
                          lanes: [.init(index: 0, heading: "copy lane", lane: .init(name: "copy lane", rule: .tag("walk-copy")),
                                        tagIDs: [walk.id])],
                          taggingListTagIDs: [], groupByTagID: nil),
            ])
            #expect(try Self.references(db, ["walk-copy"]).isEmpty, "the retired copy is read as its survivor")
            #expect(try Self.references(db, [gone.id]).map(\.readingID) == [deadRule.id],
                    "a deleted tag is still named by what holds its id")
            #expect(try Self.references(db, ["nowhere", ""]).isEmpty)
        }
    }

    /// Exact over the asked tags: a tag under the asked one is named only
    /// when it is asked too.
    @Test func aTagUnderTheAskedOneIsItsOwn() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let fast = try ops.createTag(parent: walk.id, name: "fast")
            let reading = try ops.createReading(name: "fast walks", kind: .gathering, querySpec: Self.encoded(.tag(fast.id)))
            #expect(try Self.references(db, [walk.id]).isEmpty)
            let subtree = try Self.references(db, [walk.id, fast.id])
            #expect(subtree.map(\.readingID) == [reading.id])
            #expect(subtree.first?.ruleTagIDs == [fast.id])
        }
    }

    /// The asked tag's wing only, as surfaces read a wing: another wing's
    /// reading that holds the id is not counted; a reading or a tag whose
    /// wing pointer dangles is Home's.
    @Test func theTagsWingOnlyADanglingWingIsHomes() throws {
        try withOperations { ops, db in
            let far = try ops.createWing(name: "Far")
            let walk = try ops.createTag(name: "walk")
            let farTag = try ops.createTag(name: "walk", wingID: far.id)
            let home = try ops.createReading(name: "home", kind: .gathering, querySpec: Self.encoded(.tag(walk.id)))
            let away = try ops.createReading(
                name: "away", kind: .gathering, querySpec: Self.encoded(.tag(farTag.id)), wingId: far.id)
            let crossing = try ops.createReading(
                name: "crossing", kind: .gathering, querySpec: Self.encoded(.tag(farTag.id)), wingId: far.id)
            let stray = try ops.createReading(
                name: "stray", kind: .gathering, querySpec: Self.encoded(.tag(farTag.id)), wingId: far.id)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET query_spec = ? WHERE id = ?",
                               arguments: [try Self.encoded(.tag(walk.id)), crossing.id])
                try $0.execute(sql: "UPDATE reading SET query_spec = ?, wing_id = 'a-gone-wing' WHERE id = ?",
                               arguments: [try Self.encoded(.tag(walk.id)), stray.id])
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at)
                    VALUES ('lost', 'lost', 'lost', 'a-gone-wing', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z')
                    """)
            }
            let lost = try ops.createReading(name: "lost things", kind: .gathering, querySpec: Self.encoded(.tag("lost")))

            #expect(try Self.references(db, [walk.id]).map(\.readingID) == [home.id, stray.id],
                    "the Far reading holding Home's id is not Home's; the stray one is")
            #expect(try Self.references(db, [farTag.id]).map(\.readingID) == [away.id])
            #expect(try Self.references(db, ["lost"]).map(\.readingID) == [lost.id],
                    "a tag whose wing is gone is Home's, and so are Home's readings")
            #expect(try Self.references(db, [walk.id, farTag.id]).map(\.readingID) == [away.id, home.id, stray.id])
        }
    }

    /// A lanes value is read on a gathering only: a book bound from a laned
    /// gathering keeps the old value on its row, inert, and it names nothing
    /// (A-1323-1). Its rule still names what it names.
    ///
    /// RED ON OLD by behavioural revert: `tagReferences` decoding `lanes` on
    /// every kind — the bound book is listed by its kept lane.
    @Test func aBoundBooksKeptLanesNameNothing() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: Self.encoded(.star),
                lanes: [.init(name: "walking", rule: .tag(walk.id))])
            let gardens = try ops.createReading(
                name: "gardens", kind: .gathering, querySpec: Self.encoded(.tag(garden.id)),
                lanes: [.init(name: "walking", rule: .tag(walk.id))])
            // Premise: as a gathering, its lane names walk.
            #expect(try Self.references(db, [walk.id]).map(\.readingID) == [gardens.id, gathering.id])
            _ = try ops.convertSmartReadingToCurated(gathering.id)
            _ = try ops.convertSmartReadingToCurated(gardens.id)
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [gathering.id]) != nil,
                    "premise: the bind keeps the lanes value on the row")
            #expect(try Self.references(db, [walk.id]).isEmpty, "a bound book's kept lanes name nothing")
            #expect(try Self.references(db, [garden.id]) == [
                Reference(readingID: gardens.id, readingName: "gardens", kind: .book, standing: .live,
                          ruleTagIDs: [garden.id], lanes: [], taggingListTagIDs: [], groupByTagID: nil),
            ], "its rule still names its tag; its kept lanes do not")
        }
    }

    /// A malformed rule, lanes value or tagging list names nothing.
    @Test func malformedValuesNameNothing() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let reading = try ops.createReading(name: "broken", kind: .book, querySpec: Self.encoded(.tag(walk.id)))
            try db.write {
                try $0.execute(sql: "UPDATE reading SET query_spec = ?, lanes = ?, auto_tag_ids = ? WHERE id = ?",
                               arguments: ["{\"tag\":", "[{\"rule\":", "[\"\(walk.id)\"", reading.id])
            }
            #expect(try Self.references(db, [walk.id]).isEmpty)
        }
    }
}
