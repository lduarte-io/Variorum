//
//  TagDeletionPlanTests.swift
//  VariorumCoreTests
//
//  VX-1326 (notes/plans/vx-1323/design.md D-3): `Queries.tagDeletionPlan` —
//  what her delete of a tag would remove and whom it would name, read while
//  the tag is still live, "dead" meaning already dead or in the subtree being
//  deleted. One test per row of the design's D-3 table, then the edges: a
//  lane judged by its own rule, a going gathering planned whole, the Trash,
//  an archived gathering (P-1323-D1), an already-dead lane (P-1323-D2), a
//  retired copy, a sub-tag, the rules that still work, a stopping book,
//  Quicknotes, another wing and a dangling one. Exact values throughout.
//  A new read: no old tree answered it, so these are red on old by
//  construction.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1326 D-3 — what her delete of a tag would remove")
struct TagDeletionPlanTests {
    private typealias Plan = Queries.TagDeletionPlan
    private typealias Facts = Queries.TagDeletionPlan.ReadingFacts

    /// A day after the harness clock starts: inside the Trash's window.
    private static let now = Date(timeIntervalSince1970: 1_782_864_000 + 86_400)

    private static func plan(_ db: AppDatabase, _ tagID: String) throws -> Plan {
        try db.read { try Queries.tagDeletionPlan($0, tagID: tagID, now: now) }
    }

    private static func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    private static func facts(_ reading: Reading, archived: Bool = false) -> Facts {
        Facts(id: reading.id, name: reading.name, kind: reading.kind, isArchived: archived)
    }

    // MARK: - The D-3 table, row by row

    /// Row 1: a live gathering whose rule can never match again goes to the
    /// Trash.
    @Test func aGatheringThatCanNeverMatchGoes() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let only = try ops.createReading(name: "walks", kind: .gathering, querySpec: Self.spec(.tag(walk.id)))
            let both = try ops.createReading(
                name: "garden walks", kind: .gathering, querySpec: Self.spec(.and([.tag(garden.id), .tag(walk.id)])))
            #expect(try Self.plan(db, walk.id) == Plan(gatheringsToTrash: [Self.facts(both), Self.facts(only)]))
        }
    }

    /// Row 2: a lane, in a gathering that stays, whose own rule can never
    /// match again — removed; the other lanes are not planned.
    @Test func aDeadLaneInAGatheringThatStays() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            let gathering = try ops.createReading(
                name: "outdoors", kind: .gathering, querySpec: Self.spec(.star),
                lanes: [
                    .init(name: "gardens", rule: .tag(garden.id)),
                    .init(rule: .tag(walk.id)),
                    .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
                    .init(name: "both", rule: .and([.tag(walk.id), .tag(garden.id)])),
                ])
            #expect(try Self.plan(db, walk.id) == Plan(lanes: [
                .init(gathering: Self.facts(gathering), index: 1, heading: "walk", lane: .init(rule: .tag(walk.id))),
                .init(gathering: Self.facts(gathering), index: 3, heading: "both",
                      lane: .init(name: "both", rule: .and([.tag(walk.id), .tag(garden.id)]))),
            ]))
        }
    }

    /// Row 3: a reading's tagging list — the entry, each list in its stored
    /// order (a sub-tag's entry too).
    @Test func aTaggingListEntry() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let fast = try ops.createTag(parent: walk.id, name: "fast")
            let garden = try ops.createTag(name: "garden")
            let book = try ops.createReading(name: "notebook", kind: .book, autoTagIDs: [garden.id, fast.id, walk.id])
            #expect(try Self.plan(db, walk.id) == Plan(taggingListEntries: [
                .init(reading: Self.facts(book), tagID: fast.id),
                .init(reading: Self.facts(book), tagID: walk.id),
            ]))
        }
    }

    /// Row 4: a reading's stored group-by — cleared.
    @Test func aStoredGroupBy() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let book = try ops.createReading(name: "grouped", kind: .book, groupingTagId: walk.id)
            #expect(try Self.plan(db, walk.id) == Plan(groupBys: [.init(reading: Self.facts(book), tagID: walk.id)]))
        }
    }

    /// Row 5: a live book whose collecting rule can never match again is
    /// named, and nothing is planned on it.
    @Test func aStoppingBookIsNamedAndNothingIsPlannedOnIt() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let book = try ops.createReading(name: "walk book", kind: .book, querySpec: Self.spec(.tag(walk.id)))
            let plan = try Self.plan(db, walk.id)
            #expect(plan == Plan(stoppingBooks: [Self.facts(book)]))
            #expect(plan.writesNothing)
        }
    }

    /// Row 6: a rule or a lane that still works is planned for nothing —
    /// `not walk` (every note) and `garden or walk` among them.
    @Test func aRuleOrALaneThatStillWorksIsPlannedForNothing() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            for (name, rule) in [
                ("not walk", RuleTerm.not(.tag(walk.id))),
                ("garden or walk", .or([.tag(garden.id), .tag(walk.id)])),
                ("garden and not walk", .and([.tag(garden.id), .not(.tag(walk.id))])),
                ("walk or star", .or([.tag(walk.id), .star])),
            ] {
                _ = try ops.createReading(name: name, kind: .gathering, querySpec: Self.spec(rule), lanes: [
                    .init(name: name, rule: rule),
                ])
                _ = try ops.createReading(name: "book " + name, kind: .book, querySpec: Self.spec(rule))
            }
            #expect(try Self.plan(db, walk.id) == .empty)
        }
    }

    /// Row 7: anything in the Trash is planned for nothing.
    @Test func nothingInTheTrashIsPlanned() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let binned = try ops.createReading(
                name: "binned", kind: .gathering, querySpec: Self.spec(.tag(walk.id)),
                lanes: [.init(rule: .tag(walk.id))])
            let listed = try ops.createReading(
                name: "listed", kind: .book, groupingTagId: walk.id, querySpec: Self.spec(.tag(walk.id)),
                autoTagIDs: [walk.id])
            _ = try ops.deleteReading(binned.id)
            _ = try ops.deleteReading(listed.id)
            #expect(try db.read { try Queries.tagReferences($0, tagIDs: [walk.id], now: Self.now) }.count == 2,
                    "premise: both are named from the Trash")
            #expect(try Self.plan(db, walk.id) == .empty)
        }
    }

    // MARK: - The edges

    /// Readings are judged one by one, and a lane by its OWN rule, never the
    /// gathering's and its own together: `walk or not garden` in a gathering
    /// of `garden or walk` could never match together, yet alone it can.
    @Test func aLaneIsJudgedByItsOwnRule() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let garden = try ops.createTag(name: "garden")
            _ = try ops.createReading(
                name: "g", kind: .gathering, querySpec: Self.spec(.or([.tag(garden.id), .tag(walk.id)])),
                lanes: [.init(name: "odd", rule: .or([.tag(walk.id), .not(.tag(garden.id))]))])
            #expect(try Self.plan(db, walk.id) == .empty)
        }
    }

    /// A gathering that goes is planned whole: its dead lanes, its tagging
    /// list and its group-by stay on its row, so Put back returns it as it
    /// was.
    @Test func aGatheringThatGoesIsPlannedWhole() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, groupingTagId: walk.id, querySpec: Self.spec(.tag(walk.id)),
                lanes: [.init(name: "a", rule: .tag(walk.id)), .init(name: "b", rule: .star)])
            try db.write {
                try $0.execute(sql: "UPDATE reading SET auto_tag_ids = ? WHERE id = ?",
                               arguments: [Reading.encodeOutflow([walk.id]), gathering.id])
            }
            #expect(try Self.plan(db, walk.id) == Plan(gatheringsToTrash: [Self.facts(gathering)]))
        }
    }

    /// P-1323-D1: an archived gathering goes like a live one, marked; an
    /// archived book's list entry is marked too.
    @Test func anArchivedGatheringGoesAndIsMarked() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(name: "old walks", kind: .gathering, querySpec: Self.spec(.tag(walk.id)))
            try ops.archiveReading(gathering.id)
            let book = try ops.createReading(name: "old book", kind: .book, autoTagIDs: [walk.id])
            try ops.archiveReading(book.id)
            #expect(try Self.plan(db, walk.id) == Plan(
                gatheringsToTrash: [Self.facts(gathering, archived: true)],
                taggingListEntries: [.init(reading: Self.facts(book, archived: true), tagID: walk.id)]))
        }
    }

    /// P-1323-D2: a lane or gathering that was already dead goes too, when it
    /// names the tag she is deleting; one that names only the earlier dead
    /// tag is not this delete's.
    @Test func anAlreadyDeadLaneNamingTheTagGoes() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let hike = try ops.createTag(name: "hike")
            let gathering = try ops.createReading(
                name: "trails", kind: .gathering, querySpec: Self.spec(.star),
                lanes: [
                    .init(name: "walk and hike", rule: .and([.tag(walk.id), .tag(hike.id)])),
                    .init(name: "hike only", rule: .tag(hike.id)),
                ])
            let dead = try ops.createReading(
                name: "dead already", kind: .gathering, querySpec: Self.spec(.and([.tag(walk.id), .tag(hike.id)])))
            try ops.deleteTag(hike.id, removing: .empty)
            #expect(try Self.plan(db, walk.id) == Plan(
                gatheringsToTrash: [Self.facts(dead)],
                lanes: [.init(gathering: Self.facts(gathering), index: 0, heading: "walk and hike",
                              lane: .init(name: "walk and hike", rule: .and([.tag(walk.id), .tag(hike.id)])))]))
        }
    }

    /// A book whose rule had ALREADY stopped (an earlier delete took its
    /// other tag) is not named as stopping now: this delete changes nothing
    /// for it. A book this delete stops is named; its tagging-list entry is
    /// planned either way (P-1323-L1-2).
    @Test func aBookThatHadAlreadyStoppedIsNotNamedAgain() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let hike = try ops.createTag(name: "hike")
            let stopped = try ops.createReading(
                name: "stopped already", kind: .book, querySpec: Self.spec(.and([.tag(walk.id), .tag(hike.id)])))
            try db.write {
                try $0.execute(sql: "UPDATE reading SET auto_tag_ids = ? WHERE id = ?",
                               arguments: [Reading.encodeOutflow([walk.id]), stopped.id])
            }
            let stopsNow = try ops.createReading(
                name: "walk book", kind: .book, querySpec: Self.spec(.tag(walk.id)))
            try ops.deleteTag(hike.id, removing: .empty)
            #expect(try Self.plan(db, walk.id) == Plan(
                taggingListEntries: [.init(reading: Self.facts(stopped), tagID: walk.id)],
                stoppingBooks: [Self.facts(stopsNow)]))
        }
    }

    /// A rule naming a copy a sync fold retired, whose survivor is in the
    /// subtree, counts as naming the survivor; the tagging list names the
    /// survivor once.
    @Test func aRetiredCopyCountsAsItsSurvivor() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            try db.write {
                try $0.execute(sql: """
                    INSERT INTO tag (id, name, path, wing_id, created_at, updated_at, deleted_at, folded_into)
                    VALUES ('walk-copy', 'walk', 'walk', '', '2026-06-01T00:00:00.000Z',
                            '2026-06-01T00:00:00.000Z', '2026-06-02T00:00:00.000Z', ?)
                    """, arguments: [walk.id])
            }
            let gathering = try ops.createReading(
                name: "via the copy", kind: .gathering, querySpec: Self.spec(.tag("walk-copy")))
            let book = try ops.createReading(name: "listed", kind: .book)
            try db.write {
                try $0.execute(sql: "UPDATE reading SET auto_tag_ids = ? WHERE id = ?",
                               arguments: [Reading.encodeOutflow(["walk-copy", walk.id]), book.id])
            }
            #expect(try Self.plan(db, walk.id) == Plan(
                gatheringsToTrash: [Self.facts(gathering)],
                taggingListEntries: [.init(reading: Self.facts(book), tagID: walk.id)]))
        }
    }

    /// A rule naming a sub-tag counts when its parent is deleted (the subtree
    /// goes with it); deleting the sub-tag alone leaves the parent's rule be.
    @Test func aSubTagCountsWhenItsParentIsDeleted() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let fast = try ops.createTag(parent: walk.id, name: "fast")
            let fastWalks = try ops.createReading(name: "fast walks", kind: .gathering, querySpec: Self.spec(.tag(fast.id)))
            _ = try ops.createReading(name: "all walks", kind: .gathering, querySpec: Self.spec(.tag(walk.id)))
            #expect(try Self.plan(db, walk.id).gatheringsToTrash.map(\.name) == ["all walks", "fast walks"])
            #expect(try Self.plan(db, fast.id) == Plan(gatheringsToTrash: [Self.facts(fastWalks)]),
                    "the parent's rule still matches the parent's own notes")
        }
    }

    /// A stopping book's other places are planned as their own rows say: its
    /// tagging-list entry goes, its rule is only named (P-1323-B2-3).
    @Test func aStoppingBooksListEntryIsPlanned() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            let book = try ops.createReading(
                name: "walk book", kind: .book, querySpec: Self.spec(.tag(walk.id)), autoTagIDs: [walk.id])
            #expect(try Self.plan(db, walk.id) == Plan(
                taggingListEntries: [.init(reading: Self.facts(book), tagID: walk.id)],
                stoppingBooks: [Self.facts(book)]))
        }
    }

    /// The Quicknotes gathering gets nothing special: its tag deleted, it
    /// goes like any gathering whose rule can never match.
    @Test func quicknotesGetsNothingSpecial() throws {
        try withOperations { ops, db in
            let quicknotes = try #require(try ops.ensureQuicknotesBook())
            let tag = try #require(try db.fetchString("SELECT id FROM tag WHERE path = 'quicknote'"))
            let reading = try #require(try db.read { try Reading.fetchOne($0, key: quicknotes) })
            #expect(try Self.plan(db, tag) == Plan(gatheringsToTrash: [Self.facts(reading)]))
        }
    }

    /// Another wing's readings are untouched — its own same-path tag and a
    /// reading there holding this wing's id alike; a reading whose wing
    /// pointer dangles is Home's.
    @Test func anotherWingIsUntouchedADanglingWingIsHomes() throws {
        try withOperations { ops, db in
            let far = try ops.createWing(name: "Far")
            let walk = try ops.createTag(name: "walk")
            let farWalk = try ops.createTag(name: "walk", wingID: far.id)
            _ = try ops.createReading(name: "far walks", kind: .gathering, querySpec: Self.spec(.tag(farWalk.id)), wingId: far.id)
            let crossing = try ops.createReading(
                name: "crossing", kind: .gathering, querySpec: Self.spec(.tag(farWalk.id)), wingId: far.id)
            let stray = try ops.createReading(name: "stray", kind: .gathering, querySpec: Self.spec(.tag(farWalk.id)))
            try db.write {
                try $0.execute(sql: "UPDATE reading SET query_spec = ? WHERE id = ?",
                               arguments: [try Self.spec(.tag(walk.id)), crossing.id])
                try $0.execute(sql: "UPDATE reading SET query_spec = ?, wing_id = 'a-gone-wing' WHERE id = ?",
                               arguments: [try Self.spec(.tag(walk.id)), stray.id])
            }
            let strayNow = try #require(try db.read { try Reading.fetchOne($0, key: stray.id) })
            #expect(try Self.plan(db, walk.id) == Plan(gatheringsToTrash: [Self.facts(strayNow)]))
            #expect(try Self.plan(db, farWalk.id).gatheringsToTrash.map(\.name) == ["far walks"])
        }
    }

    /// A tag that is not live plans nothing.
    @Test func aDeadTagPlansNothing() throws {
        try withOperations { ops, db in
            let walk = try ops.createTag(name: "walk")
            _ = try ops.createReading(name: "walks", kind: .gathering, querySpec: Self.spec(.tag(walk.id)))
            try ops.deleteTag(walk.id, removing: .empty)
            #expect(try Self.plan(db, walk.id) == .empty)
            #expect(try Self.plan(db, "nowhere") == .empty)
        }
    }
}
