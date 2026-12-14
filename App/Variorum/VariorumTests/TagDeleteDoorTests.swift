//
//  TagDeleteDoorTests.swift
//  VariorumTests (Mac)
//
//  VX-1326 — Settings ▸ Tags' two delete doors (the row's trash and its
//  context row) read the ask when she presses one — the tag, its sub-tags and
//  the plan of what goes with it (`TagDeletion.ask`, notes/plans/vx-1323/
//  design.md D-3) — the one confirm draws its words from that value, and its
//  Delete hands the act that value's plan, never a fresh read (D-4). Pinned
//  through the pane's model against a real in-memory store: the ask is the
//  plan as read; the plan shown is the plan passed (what died after the ask
//  stays); an ask that is never confirmed writes nothing; a tag gone since
//  its row drew presents nothing and says why; a tag nothing names reads the
//  two-arm sentence and deletes the tag alone; one ⌥⌘Z puts all of it back;
//  and what the pane says
//  afterwards is what the act did, from its own answer.
//
//  RED ON OLD: the model had no ask (`deleteAsk(for:)`, `delete(_:)` are new)
//  and its delete passed no plan, so nothing beside the tags was written. The
//  behavioural reverts: `delete(_:)` handing the act
//  `.empty` (every "goes" expectation fails) and handing it a fresh read
//  (`theConfirmHandsTheActThePlanItShowed`'s late gathering goes).
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore

@testable import Variorum

@MainActor
private func withDoorWorld<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1326))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// walk (with walk/fast) and garden; a note wearing walk;
///   · "walks" — a gathering on walk alone (goes to the Trash);
///   · "outdoors" — a starred gathering with lanes gardens · walk · either
///     (walk or garden): the walk lane goes;
///   · "notebook" — a book tagging its new notes garden and walk (walk leaves);
///   · "walk book" — a book collecting walk alone (stops: named, never written);
///   · "keeps" — a gathering on garden or walk (still works: not named).
private struct TagDoorWorld {
    let walk: VariorumCore.Tag, fast: VariorumCore.Tag, garden: VariorumCore.Tag
    let walks: Reading, outdoors: Reading, notebook: Reading, walkBook: Reading, keeps: Reading

    static func outdoorsLanes(_ walk: VariorumCore.Tag, _ garden: VariorumCore.Tag) -> [GatheringLanes.Lane] {
        [
            .init(name: "gardens", rule: .tag(garden.id)),
            .init(rule: .tag(walk.id)),
            .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
        ]
    }

    static func make(_ ops: Operations) throws -> TagDoorWorld {
        let walk = try ops.createTag(name: "walk")
        let fast = try ops.createTag(parent: walk.id, name: "fast")
        let garden = try ops.createTag(name: "garden")
        let note = try ops.createPost(title: "a walk")
        _ = try ops.applyTag(walk.id, toPost: note.id)
        let walks = try ops.createReading(
            name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
        let outdoors = try ops.createReading(
            name: "outdoors", kind: .gathering, querySpec: try RuleGrammar.encode(.star),
            lanes: outdoorsLanes(walk, garden))
        let notebook = try ops.createReading(name: "notebook", kind: .book, autoTagIDs: [garden.id, walk.id])
        let walkBook = try ops.createReading(
            name: "walk book", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk.id)))
        let keeps = try ops.createReading(
            name: "keeps", kind: .gathering,
            querySpec: try RuleGrammar.encode(.or([.tag(garden.id), .tag(walk.id)])))
        return TagDoorWorld(
            walk: walk, fast: fast, garden: garden,
            walks: walks, outdoors: outdoors, notebook: notebook, walkBook: walkBook, keeps: keeps)
    }
}

@MainActor
@Suite("VX-1326 — Settings ▸ Tags' delete doors read the plan, show it and pass it", .serialized)
struct TagDeleteDoorTests {
    private static func column(_ db: AppDatabase, _ column: String, _ readingID: String) async throws -> String? {
        try await db.read { db in
            try String.fetchOne(db, sql: "SELECT \(column) FROM reading WHERE id = ?", arguments: [readingID])
        }
    }

    /// Every row the delete could touch, flattened to text (rows are not
    /// Sendable), and the outbox's size.
    private static func snapshot(_ db: AppDatabase) async throws -> [String] {
        try await db.read { db in
            try String.fetchAll(db, sql: """
                SELECT 'reading|' || id || '|' || IFNULL(deleted_at, '') || '|' || IFNULL(archived_at, '')
                       || '|' || IFNULL(lanes, '') || '|' || IFNULL(auto_tag_ids, '') || '|'
                       || IFNULL(query_spec, '') || '|' || IFNULL(grouping_tag_id, '') || '|' || updated_at
                  FROM reading
                UNION ALL
                SELECT 'tag|' || id || '|' || IFNULL(deleted_at, '') || '|' || path || '|' || updated_at FROM tag
                UNION ALL
                SELECT 'post_tag|' || id || '|' || IFNULL(deleted_at, '') FROM post_tag
                UNION ALL
                SELECT 'outbox|' || COUNT(*) FROM sync_outbox
                ORDER BY 1
                """)
        }
    }

    /// The ask is the tag, its sub-tags and the plan, read together; the
    /// confirm's words are drawn from it.
    @Test func theAskReadsTheTagAndThePlanTogether() async throws {
        try await withDoorWorld { session, db in
            let w = try TagDoorWorld.make(session.operations)
            let model = TagsViewModel(session: session)

            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            #expect(ask.tagID == w.walk.id && ask.name == "walk" && ask.subtreeCount == 1)
            let now = session.now, walkID = w.walk.id
            let read = try await db.read { try Queries.tagDeletionPlan($0, tagID: walkID, now: now) }
            #expect(ask.plan == read, "the plan as the store holds it")
            #expect(ask.plan.gatheringsToTrash.map(\.name) == ["walks"])
            #expect(ask.plan.lanes.map(\.heading) == ["walk"] && ask.plan.lanes.map(\.gathering.name) == ["outdoors"])
            #expect(ask.plan.taggingListEntries.map(\.reading.name) == ["notebook"])
            #expect(ask.plan.stoppingBooks.map(\.name) == ["walk book"])
            #expect(model.lastError == nil)

            #expect(TagDeletion.consequence(ask) == """
                Deleting \u{201C}walk\u{201D} also deletes its 1 sub-tag \u{2014} every note wearing any of them \
                loses those tags.

                It also removes the lane \u{201C}walk\u{201D} from \u{201C}outdoors\u{201D}.
                The gathering \u{201C}walks\u{201D} goes to the Trash for 30 days.
                Notes written in \u{201C}notebook\u{201D} will no longer be tagged with them.
                The book \u{201C}walk book\u{201D} keeps its notes and stops collecting new ones.

                One Undo Delete Tag puts all of it back while the app stays open.
                """)
        }
    }

    /// **The plan shown is the plan passed.** A gathering and a lane that
    /// would die with the tag but were made AFTER the confirm was drawn are
    /// not in the ask's plan, so the act leaves them — they stay, leftovers
    /// that read honestly; everything the confirm listed goes.
    @Test func theConfirmHandsTheActThePlanItShowed() async throws {
        try await withDoorWorld { session, db in
            let ops = session.operations
            let w = try TagDoorWorld.make(ops)
            let model = TagsViewModel(session: session)
            let ask = try #require(await model.deleteAsk(for: w.walk.id))

            // Between the confirm and the press: a new gathering on walk, and a
            // new lane on walk in "outdoors".
            let late = try ops.createReading(
                name: "late", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(w.walk.id)))
            let lateLane = GatheringLanes.Lane(name: "late walk", rule: .tag(w.walk.id))
            try ops.setGatheringLanes(
                w.outdoors.id, lanes: TagDoorWorld.outdoorsLanes(w.walk, w.garden) + [lateLane])

            let done = try #require(await model.delete(ask))
            #expect(done.removed == ask.plan, "everything the confirm listed still held, and went")
            let walkID = w.walk.id
            let stamp = try await db.read {
                try String.fetchOne($0, sql: "SELECT deleted_at FROM tag WHERE id = ?", arguments: [walkID])
            }
            #expect(stamp != nil)
            #expect(try await Self.column(db, "deleted_at", w.walks.id) == stamp, "the listed gathering went")
            #expect(try await Self.column(db, "deleted_at", late.id) == nil, "the late gathering was not shown, so it stays")
            #expect(GatheringLanes.decode(try await Self.column(db, "lanes", w.outdoors.id)) == [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "either", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
                lateLane,
            ], "the listed lane went; the late lane stays")
            #expect(Reading.decodeOutflow(try await Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id])
            #expect(model.lastError == nil)
        }
    }

    /// An ask whose confirm is cancelled writes nothing: the confirm's Cancel
    /// calls nothing on the model, and the ask itself is a read — every row,
    /// the outbox and the undo stack are as they were, and the tag lives.
    @Test func anAskThatIsNeverConfirmedWritesNothing() async throws {
        try await withDoorWorld { session, db in
            let w = try TagDoorWorld.make(session.operations)
            session.undoStack.removeAll()
            let model = TagsViewModel(session: session)
            let before = try await Self.snapshot(db)

            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            #expect(!ask.plan.writesNothing, "premise: the plan would write")

            #expect(try await Self.snapshot(db) == before, "the ask wrote nothing")
            #expect(session.undoStack.depth == 0)
            let again = try #require(await model.deleteAsk(for: w.walk.id))
            #expect(again.plan == ask.plan, "a second ask reads the same store")
            #expect(try await Self.snapshot(db) == before)
        }
    }

    /// A tag gone since its row drew: the ask refuses in the pane's words and
    /// presents nothing.
    @Test func aTagGoneSinceItsRowDrewPresentsNothing() async throws {
        try await withDoorWorld { session, _ in
            let ops = session.operations
            let idle = try ops.createTag(name: "idle")
            let model = TagsViewModel(session: session)
            try ops.deleteTag(idle.id, removing: .empty)

            #expect(await model.deleteAsk(for: idle.id) == nil)
            #expect(model.lastError == "That tag no longer exists.")
        }
    }

    /// A tag nothing names: the ask's plan is empty, the confirm reads the
    /// two-arm sentence alone, and the delete is the tag alone, one "Delete
    /// Tag".
    @Test func aTagNothingNamesReadsAndDeletesAsToday() async throws {
        try await withDoorWorld { session, db in
            let ops = session.operations
            let idle = try ops.createTag(name: "idle")
            session.undoStack.removeAll()
            let model = TagsViewModel(session: session)

            let ask = try #require(await model.deleteAsk(for: idle.id))
            #expect(ask.plan == .empty && ask.subtreeCount == 0)
            #expect(TagDeletion.consequence(ask) == TagDeletion.consequence(name: "idle", subtreeCount: 0))
            #expect(TagDeletion.consequence(ask)
                    == "Deleting \u{201C}idle\u{201D} takes it off every note that wears it. "
                    + "You can undo this with Undo Delete Tag.")

            let done = try #require(await model.delete(ask))
            #expect(done.tagIDs == [idle.id] && done.removed == .empty)
            #expect(try await db.read { try Queries.allTags($0) }.isEmpty)
            #expect(session.undoStack.topLabel == Operations.deleteTagUndoLabel)
        }
    }

    /// **What the pane says afterwards** comes from the act's own answer:
    /// what it removed beside the tags, with the road back.
    @Test func thePaneSaysWhatTheActDid() async throws {
        try await withDoorWorld { session, _ in
            let w = try TagDoorWorld.make(session.operations)
            let model = TagsViewModel(session: session)
            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            let done = await model.delete(ask)
            #expect(TagManagerPane.deleteLine(ask, done: done) == .receipt(
                "Deleted \u{201C}walk\u{201D}, its 1 sub-tag and a lane. The gathering \u{201C}walks\u{201D} is in "
                + "the Trash. New notes in \u{201C}notebook\u{201D} are no longer tagged with them. "
                + "\u{2325}\u{2318}Z puts it all back."))
            #expect(TagManagerPane.deleteLine(ask, done: nil) == nil, "a refused act: the model's line speaks")
        }
    }

    /// **Where the act did less than the confirm listed, the line says what
    /// was done.** Between the confirm and the press she sends the gathering
    /// to the Trash herself and takes the tag off the book's list by hand:
    /// the act removes only the lane, and the line names only the lane.
    @Test func thePaneNeverSaysWhatTheConfirmListedButTheActDidNotDo() async throws {
        try await withDoorWorld { session, _ in
            let ops = session.operations
            let w = try TagDoorWorld.make(ops)
            let model = TagsViewModel(session: session)
            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            #expect(ask.plan.gatheringsToTrash.count == 1 && ask.plan.taggingListEntries.count == 1, "premise")

            _ = try ops.deleteReading(w.walks.id)
            try ops.setReadingOutflow(w.notebook.id, tagIDs: [w.garden.id])

            let done = try #require(await model.delete(ask))
            #expect(done.removed.gatheringsToTrash.isEmpty && done.removed.taggingListEntries.isEmpty)
            #expect(done.removed.lanes.count == 1)
            #expect(TagManagerPane.deleteLine(ask, done: done) == .receipt(
                "Deleted \u{201C}walk\u{201D}, its 1 sub-tag and a lane. \u{2325}\u{2318}Z puts it all back."))
        }
    }

    /// A tag nothing names: the pane says nothing after its delete, as for
    /// any delete of a tag alone.
    @Test func aDeleteOfTheTagAloneSaysNothing() async throws {
        try await withDoorWorld { session, _ in
            let idle = try session.operations.createTag(name: "idle")
            let model = TagsViewModel(session: session)
            let ask = try #require(await model.deleteAsk(for: idle.id))
            let done = await model.delete(ask)
            #expect(done != nil)
            #expect(TagManagerPane.deleteLine(ask, done: done) == nil)
        }
    }

    /// One "Undo Delete Tag" puts all of it back: the tags, the gathering,
    /// the lane, the tagging-list entry.
    @Test func oneUndoPutsAllOfItBack() async throws {
        try await withDoorWorld { session, db in
            let w = try TagDoorWorld.make(session.operations)
            session.undoStack.removeAll()
            let model = TagsViewModel(session: session)
            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            _ = try #require(await model.delete(ask))
            #expect(session.undoStack.depth == 1)

            let stack = session.undoStack
            let outcome = try await session.runner.run { ops in try stack.undoReporting(with: ops) }
            #expect(outcome == UndoStack.Outcome(label: "Delete Tag", changed: true))
            #expect(try await db.read { try Queries.allTags($0) }.map(\.path) == ["garden", "walk", "walk/fast"])
            #expect(try await Self.column(db, "deleted_at", w.walks.id) == nil)
            #expect(GatheringLanes.decode(try await Self.column(db, "lanes", w.outdoors.id))
                    == TagDoorWorld.outdoorsLanes(w.walk, w.garden))
            #expect(Reading.decodeOutflow(try await Self.column(db, "auto_tag_ids", w.notebook.id))
                    == [w.garden.id, w.walk.id])
        }
    }
}
