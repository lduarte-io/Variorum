//
//  MobileTagDeleteDoorTests.swift
//  VariorumMobileTests
//
//  VX-1326 (R-1186-7: the phone's delete does what the Mac's does, through
//  the shared code, its confirm in shorter words): Manage Tags' Delete…
//  reads the same ask the Mac's doors read (`TagDeletion.ask`), the confirm
//  draws the shorter words from it (`TagDeletion.shortConsequence`), and
//  Delete hands the act the same plan. Pinned through `MobileTagsModel`
//  against a real in-memory store: the ask and its words; the plan shown is
//  the plan passed (what died after the ask stays); a tag gone since its row
//  drew presents nothing and says why; a tag nothing names reads the two-arm
//  sentence alone;
//  the one "Delete Tag" entry puts all of it back.
//
//  RED ON OLD: the model had no ask (`deleteAsk(for:)`, `delete(_:)` over an
//  ask are new) and its delete passed no plan, so nothing beside the tags was
//  written; the behavioural revert is `delete(_ ask:)` handing the act
//  `.empty`.
//

import Foundation
import GRDB
import Testing
import VariorumCore

@testable import VariorumMobile

/// walk (with walk/fast) and garden; "walks" (a gathering on walk: goes),
/// "outdoors" (lanes gardens · walk · either: the walk lane goes), "notebook"
/// (a book tagging new notes garden and walk: walk leaves), "walk book" (a
/// book collecting walk alone: stops, never written).
private struct PhoneTagWorld {
    let walk: VariorumCore.Tag, garden: VariorumCore.Tag
    let walks: Reading, outdoors: Reading, notebook: Reading, walkBook: Reading

    static func lanes(_ walk: VariorumCore.Tag, _ garden: VariorumCore.Tag) -> [GatheringLanes.Lane] {
        [
            .init(name: "gardens", rule: .tag(garden.id)),
            .init(rule: .tag(walk.id)),
            .init(name: "either", rule: .or([.tag(walk.id), .tag(garden.id)])),
        ]
    }

    static func make(_ ops: Operations) throws -> PhoneTagWorld {
        let walk = try ops.createTag(name: "walk")
        _ = try ops.createTag(parent: walk.id, name: "fast")
        let garden = try ops.createTag(name: "garden")
        let walks = try ops.createReading(
            name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
        let outdoors = try ops.createReading(
            name: "outdoors", kind: .gathering, querySpec: try RuleGrammar.encode(.star), lanes: lanes(walk, garden))
        let notebook = try ops.createReading(name: "notebook", kind: .book, autoTagIDs: [garden.id, walk.id])
        let walkBook = try ops.createReading(
            name: "walk book", kind: .book, querySpec: try RuleGrammar.encode(.tag(walk.id)))
        return PhoneTagWorld(
            walk: walk, garden: garden, walks: walks, outdoors: outdoors, notebook: notebook, walkBook: walkBook)
    }
}

@MainActor
@Suite("VX-1326 — the phone's tag delete reads the plan, says it shorter and passes it")
struct MobileTagDeleteDoorTests {
    private static func column(_ db: AppDatabase, _ column: String, _ readingID: String) async throws -> String? {
        try await db.read { db in
            try String.fetchOne(db, sql: "SELECT \(column) FROM reading WHERE id = ?", arguments: [readingID])
        }
    }

    @Test func theAskReadsThePlanAndTheConfirmSaysItInShorterWords() async throws {
        try await withEditorWorld { session, _ in
            let w = try PhoneTagWorld.make(session.operations)
            let model = MobileTagsModel(session: session)

            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            #expect(ask.name == "walk" && ask.subtreeCount == 1)
            #expect(ask.plan.gatheringsToTrash.map(\.name) == ["walks"])
            #expect(ask.plan.lanes.map(\.heading) == ["walk"])
            #expect(ask.plan.taggingListEntries.map(\.reading.name) == ["notebook"])
            #expect(ask.plan.stoppingBooks.map(\.name) == ["walk book"])
            #expect(TagDeletion.shortConsequence(ask)
                    == "Deleting \u{201C}walk\u{201D} also deletes its 1 sub-tag \u{2014} every note wearing any of "
                    + "them loses those tags. Also removes a lane. The gathering \u{201C}walks\u{201D} goes to the "
                    + "Trash for 30 days. \u{201C}notebook\u{201D} stops tagging new notes with them. The book "
                    + "\u{201C}walk book\u{201D} stops collecting. One Undo Delete Tag puts all of it back while "
                    + "the app stays open.")
            #expect(!TagDeletion.shortConsequence(ask).contains("Mac"), "the consequence, never a platform")
            #expect(model.lastError == nil)
        }
    }

    /// The plan shown is the plan passed: a gathering made on the tag after
    /// the confirm came up is not in it, so the act leaves it.
    @Test func theConfirmHandsTheActThePlanItShowed() async throws {
        try await withEditorWorld { session, db in
            let ops = session.operations
            let w = try PhoneTagWorld.make(ops)
            let model = MobileTagsModel(session: session)
            let ask = try #require(await model.deleteAsk(for: w.walk.id))
            let late = try ops.createReading(
                name: "late", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(w.walk.id)))
            let bookRule = try await Self.column(db, "query_spec", w.walkBook.id)

            await model.delete(ask)

            #expect(model.lastError == nil)
            #expect(model.tags.map(\.path) == ["garden"], "the subtree is gone from the list")
            #expect(try await Self.column(db, "deleted_at", w.walks.id) != nil, "the listed gathering went")
            #expect(try await Self.column(db, "deleted_at", late.id) == nil, "the late one was not shown: it stays")
            #expect(GatheringLanes.decode(try await Self.column(db, "lanes", w.outdoors.id)) == [
                .init(name: "gardens", rule: .tag(w.garden.id)),
                .init(name: "either", rule: .or([.tag(w.walk.id), .tag(w.garden.id)])),
            ])
            #expect(Reading.decodeOutflow(try await Self.column(db, "auto_tag_ids", w.notebook.id)) == [w.garden.id])
            #expect(try await Self.column(db, "query_spec", w.walkBook.id) == bookRule, "a rule is never written")
            #expect(session.undoStack.topLabel == Operations.deleteTagUndoLabel)

            // The one entry puts all of it back (the note ⋯ sheet's undo row
            // runs this stack).
            let stack = session.undoStack
            _ = try await session.runner.run { ops in try stack.undoReporting(with: ops) }
            #expect(try await Self.column(db, "deleted_at", w.walks.id) == nil)
            #expect(GatheringLanes.decode(try await Self.column(db, "lanes", w.outdoors.id))
                    == PhoneTagWorld.lanes(w.walk, w.garden))
            #expect(Reading.decodeOutflow(try await Self.column(db, "auto_tag_ids", w.notebook.id))
                    == [w.garden.id, w.walk.id])
        }
    }

    /// A tag gone since its row drew: the ask refuses on the one line and no
    /// confirm comes up.
    @Test func aTagGoneSinceItsRowDrewPresentsNothing() async throws {
        try await withEditorWorld { session, _ in
            let ops = session.operations
            let idle = try ops.createTag(name: "idle")
            let model = MobileTagsModel(session: session)
            await model.refresh()
            try ops.deleteTag(idle.id, removing: .empty)

            #expect(await model.deleteAsk(for: idle.id) == nil)
            #expect(model.lastError == "That tag no longer exists.")
            #expect(model.tags.isEmpty, "the list re-reads")
        }
    }

    /// A tag nothing names: the shorter words are the two-arm sentence alone,
    /// exactly.
    @Test func aTagNothingNamesReadsAsToday() async throws {
        try await withEditorWorld { session, db in
            let idle = try session.operations.createTag(name: "idle")
            let model = MobileTagsModel(session: session)
            let ask = try #require(await model.deleteAsk(for: idle.id))
            #expect(ask.plan == .empty)
            #expect(TagDeletion.shortConsequence(ask)
                    == MobileTagsModel.deleteConsequence(name: "idle", subtreeCount: 0))
            await model.delete(ask)
            #expect(try await db.read { try Queries.allTags($0) }.isEmpty)
            #expect(model.lastError == nil)
        }
    }
}
