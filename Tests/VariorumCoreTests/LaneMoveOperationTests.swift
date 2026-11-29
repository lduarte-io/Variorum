import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1037 — `Operations.moveNoteToLane`, exact state transitions: the four
// steps written (each pinned on the rows), the application road heard by a
// living book (and a wire client's act belling where membership fences),
// R-1036-32's ask both ways, step 4's belt rolling the act back, the
// refusals, and the ONE "Move to Lane" entry's exact-row undo and redo.
@Suite("Lanes — moveNoteToLane (VX-1037, R-1036-31/-32/-41)")
struct LaneMoveOperationTests {
    struct World {
        let gathering: Reading
        let tags: [String: VariorumCore.Tag]
        func id(_ path: String) -> String { tags[path]!.id }
    }

    /// `#week`, lanes monday … friday (optionally overridden).
    private func world(_ ops: Operations, lanes: ((World) -> [GatheringLanes.Lane])? = nil) throws -> World {
        var tags: [String: VariorumCore.Tag] = [:]
        for path in ["week", "monday", "tuesday", "wednesday", "thursday", "friday", "variorum", "todo", "done"] {
            tags[path] = try ops.createTag(name: path)
        }
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tags["week"]!.id)))
        let w = World(gathering: gathering, tags: tags)
        let laneList = lanes?(w)
            ?? ["monday", "tuesday", "wednesday", "thursday", "friday"].map { .init(rule: .tag(w.id($0))) }
        try ops.setGatheringLanes(gathering.id, lanes: laneList)
        return w
    }

    private func note(_ ops: Operations, _ w: World, _ paths: [String]) throws -> String {
        let post = try ops.createPost(title: "a note")
        for path in paths { try ops.applyTag(w.id(path), toPost: post.id) }
        return post.id
    }

    /// Every application row of the note: id → live.
    private func applications(_ db: AppDatabase, _ postID: String) throws -> [String: Bool] {
        try db.read {
            Dictionary(uniqueKeysWithValues: try Row.fetchAll(
                $0, sql: "SELECT id, deleted_at IS NULL AS live FROM post_tag WHERE post_id = ?",
                arguments: [postID]).map { ($0["id"] as String, $0["live"] as Bool) })
        }
    }

    private func liveTagPaths(_ db: AppDatabase, _ postID: String) throws -> [String] {
        try db.read {
            try String.fetchAll($0, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL ORDER BY t.path
                """, arguments: [postID])
        }
    }

    private func lane(_ db: AppDatabase, _ w: World, _ postID: String) throws -> Int? {
        try db.read { try Queries.assembleReading($0, readingID: w.gathering.id) }
            .first { $0.postID == postID }?.laneIndex
    }

    // MARK: - The four steps, on the rows

    /// HER EXAMPLE end to end: #monday on (a new row, through the road),
    /// #tuesday off (its row tombstoned), #variorum and #todo untouched, the
    /// note now under monday; ONE "Move to Lane" entry; nothing else written.
    @Test func herExampleWritesTheFourStepsAndOneEntry() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            let n = try note(ops, w, ["week", "variorum", "todo", "tuesday"])
            stack.removeAll()
            #expect(try lane(db, w, n) == 1)
            let gatheringBefore = try db.snapshotRow("reading", w.gathering.id, excluding: [])
            let before = try applications(db, n)

            let move = try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(0))
            #expect(move.addedPaths == ["monday"] && move.removedPaths == ["tuesday"] && move.laneName == "monday")
            #expect(try liveTagPaths(db, n) == ["monday", "todo", "variorum", "week"])
            let after = try applications(db, n)
            #expect(Set(after.keys).subtracting(before.keys).count == 1, "one new application row — #monday")
            #expect(before.filter { $0.value && after[$0.key] == false }.count == 1, "one row tombstoned — #tuesday")
            #expect(try lane(db, w, n) == 0)
            #expect(try db.snapshotRow("reading", w.gathering.id, excluding: []) == gatheringBefore,
                    "the gathering's row is untouched — nothing is stored per note")
            #expect(stack.depth == 1 && stack.topLabel == "Move to Lane")
        }
    }

    // MARK: - Undo and redo: exact rows

    @Test func undoRestoresTheExactApplicationsAndRedoReappliesThem() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            let n = try note(ops, w, ["week", "variorum", "tuesday"])
            stack.removeAll()
            let before = try applications(db, n)
            try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(3))
            let moved = try applications(db, n)

            #expect(try stack.undoReporting(with: ops) == UndoStack.Outcome(label: "Move to Lane", changed: true))
            let undone = try applications(db, n)
            #expect(undone.filter { before[$0.key] != nil } == before,
                    "every pre-move row back to its liveness — the same ids, #tuesday revived, not re-minted")
            #expect(undone.filter { before[$0.key] == nil }.values.allSatisfy { !$0 }, "#thursday's row dead")
            #expect(try lane(db, w, n) == 1)
            #expect(stack.depth == 0 && stack.redoDepth == 1)

            #expect(try stack.redoReporting(with: ops) == UndoStack.Outcome(label: "Move to Lane", changed: true))
            #expect(try applications(db, n) == moved, "the same rows, ids included, as after the move")
            #expect(try lane(db, w, n) == 3)
            _ = try stack.undo(with: ops)
            #expect(try applications(db, n).filter { before[$0.key] != nil } == before)
        }
    }

    @Test func anUndoOverHerOwnRetaggingIsQuietAndRetiresTheEntry() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            let n = try note(ops, w, ["week", "tuesday"])
            stack.removeAll()
            try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(0))
            // By hand since: #monday off, #tuesday on (a fresh row of hers).
            try ops.removeTag(w.id("monday"), fromPost: n)
            try ops.applyTag(w.id("tuesday"), toPost: n)
            let hers = try applications(db, n)
            #expect(try stack.undoReporting(with: ops) == UndoStack.Outcome(label: "Move to Lane", changed: false))
            #expect(try applications(db, n) == hers, "her own rows stand — no twin revived over them")
            #expect(stack.depth == 0 && stack.redoDepth == 0, "a quiet undo retires its entry")
        }
    }

    // MARK: - The application road: living books hear the move

    @Test func aLivingBookThatCollectsTheAddedTagHearsTheMove() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let n = try note(ops, w, ["week", "tuesday"])
            let mondays = try ops.createReading(
                name: "mondays", kind: .book, querySpec: try RuleGrammar.encode(.tag(w.id("monday"))))
            try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(0))
            #expect(try db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [mondays.id, n]) == "member", "the move's tag seats it, exactly as when she tags (L-6(d))")
        }
    }

    @Test func aWireClientsMoveBellsWhereMembershipFencesTheNote() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let n = try note(ops, w, ["week", "tuesday"])
            let mondays = try ops.createReading(
                name: "mondays", kind: .book, querySpec: try RuleGrammar.encode(.tag(w.id("monday"))))
            _ = try ops.setBookPrivate(mondays.id, true)
            try ops.heardAsWireClient(named: "a client").moveNoteToLane(n, in: w.gathering.id, to: .lane(0))
            #expect(try db.fetchString(
                "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                [mondays.id, n]) == "arrival", "an AI's applying act never seats where membership fences (A-809-11)")
        }
    }

    // MARK: - R-1036-32: the ask, both ways

    @Test func aMoveThatTakesOffALeftOutTagAsksFirstAndGoesThroughOnYes() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops) { w in
                [.init(rule: .tag(w.id("monday"))),
                 .init(rule: .and([.tag(w.id("tuesday")), .not(.tag(w.id("done")))]))]
            }
            let n = try note(ops, w, ["week", "monday", "done"])
            stack.removeAll()
            let before = try applications(db, n)
            #expect(throws: OperationError.laneMoveRemovesTags(postID: n, readingID: w.gathering.id, tagIDs: [w.id("done")])) {
                try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(1))
            }
            #expect(try applications(db, n) == before && stack.depth == 0, "on no, nothing changes")

            let move = try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(1), allowRemoving: [w.id("done")])
            #expect(move.addedPaths == ["tuesday"] && Set(move.removedPaths) == ["monday", "done"])
            #expect(try liveTagPaths(db, n) == ["tuesday", "week"])
            #expect(try lane(db, w, n) == 1)
            #expect(stack.depth == 1)
            _ = try stack.undo(with: ops)
            #expect(try applications(db, n).filter { before[$0.key] != nil } == before, "one undo puts #done back too")
        }
    }

    // MARK: - Step 4's belt and the refusals: nothing written

    @Test func aMoveTheNoteWouldStillFileAheadOfRefusesAndWritesNothing() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            let n = try note(ops, w, ["week", "monday", "thursday"])
            stack.removeAll()
            let before = try applications(db, n)
            #expect(throws: OperationError.laneMoveRefused(
                postID: n, readingID: w.gathering.id, blocker: .filesElsewhere(lane: "thursday"))) {
                try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(4))
            }
            #expect(try applications(db, n) == before && stack.depth == 0)
        }
    }

    @Test func theRefusals() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let w = try world(ops)
            let n = try note(ops, w, ["week", "monday"])
            let outsider = try note(ops, w, ["monday"])
            stack.removeAll()

            let already = try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(0))
            #expect(already.alreadyThere && stack.depth == 0, "already there: nothing written, no entry")
            #expect(throws: OperationError.laneMoveRefused(postID: outsider, readingID: w.gathering.id, blocker: .notInGathering)) {
                try ops.moveNoteToLane(outsider, in: w.gathering.id, to: .lane(1))
            }
            #expect(throws: OperationError.laneMoveRefused(postID: n, readingID: w.gathering.id, blocker: .noSuchLane)) {
                try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(7))
            }
            let book = try ops.createReading(name: "a book", kind: .book)
            #expect(throws: OperationError.wrongReadingKind(id: book.id, expected: .gathering)) {
                try ops.moveNoteToLane(n, in: book.id, to: .lane(0))
            }
            try ops.archiveReading(w.gathering.id)
            #expect(throws: OperationError.laneMoveRefused(postID: n, readingID: w.gathering.id, blocker: .archived)) {
                try ops.moveNoteToLane(n, in: w.gathering.id, to: .lane(1))
            }
            #expect(stack.depth == 0)
            _ = db
        }
    }

    @Test func theFacesReadTheSameOutcomeTheOpActsOn() throws {
        try withOperations { ops, db in
            let w = try world(ops)
            let n = try note(ops, w, ["week", "monday", "thursday"])
            let ask = { (to: GatheringLanes.Destination) in
                try db.read { try Queries.laneMoveOutcome($0, readingID: w.gathering.id, postID: n, to: to) }
            }
            #expect(try ask(.lane(4)) == .blocked(.filesElsewhere(lane: "thursday")), "the friday drop stays dark")
            guard case .plan(let plan)? = try ask(.lane(1)) else { Issue.record("tuesday lights"); return }
            #expect(plan.add == [w.id("tuesday")] && plan.remove == [w.id("monday")])
            #expect(try ask(.lane(0)) == .alreadyThere)
            #expect(try db.read { try Queries.laneMoveOutcome($0, readingID: "nope", postID: n, to: .lane(0)) } == nil)
        }
    }
}
