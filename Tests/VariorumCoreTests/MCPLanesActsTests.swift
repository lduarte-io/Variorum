import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// VX-1079 (the VX-1085 run, batch 6) — the lane acts' CLIENT-NAMED wraps
// (`Operations+MCPLanes`) and `create_gathering`'s birth lanes: her bodies
// (`writeGatheringLanes`, `moveNoteToLaneRows`) behind the caller's guard in ONE
// transaction, tag PATHS resolved in the gathering's wing (adopt-or-mint, one
// adoption), ONE entry named for the client — compare-and-set on the stored
// lanes, exact-row for the move — and R-1085-6's refusal by path. Who may act
// is the wire's (`MCPLanesServerTests`). Features: no red-on-old owed (the acts
// did not exist on the wire).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1079 — the lane acts on the wire's road: one entry, the client's name")
struct MCPLanesActsTests {
    private let lanesLabel = Operations.MCPWriteAct.gatheringLanes.undoLabel(client: "claude-code")
    private let moveLabel = Operations.MCPWriteAct.laneMove.undoLabel(client: "claude-code")

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack).heardAsWireClient(), stack, db)
        }
    }

    private func storedLanes(_ db: AppDatabase, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT lanes FROM reading WHERE id = ?", arguments: [id]) }
    }

    private func tagID(_ db: AppDatabase, _ path: String) throws -> String? {
        try db.read {
            try String.fetchOne($0, sql: "SELECT id FROM tag WHERE path = ? AND deleted_at IS NULL", arguments: [path])
        }
    }

    private func worn(_ db: AppDatabase, _ postID: String) throws -> [String] {
        try db.read {
            try String.fetchAll($0, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL ORDER BY t.path
                """, arguments: [postID])
        }
    }

    // MARK: - The lanes, replaced whole

    /// The lanes land whole — an existing tag adopted, a missing chain minted
    /// once — under ONE client-named entry; undo puts the old value back, redo
    /// the new, each byte for byte.
    @Test func theLanesLandWholeWithPathsResolvedUnderOneEntry() throws {
        try withUndo { ops, stack, db in
            let week = try ops.createTag(name: "week")
            let monday = try ops.createTag(name: "monday")
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            stack.removeAll()
            let done = try ops.setGatheringLanesForClient(
                gathering.id,
                lanes: [.init(rule: .tag("monday")), .init(name: "Later", rule: .tag("later/soon"))],
                undoLabel: lanesLabel)
            let soon = try #require(try tagID(db, "later/soon"))
            #expect(done.changed && done.mintedTags == 2, "later and later/soon minted, monday adopted")
            #expect(done.lanes == [.init(rule: .tag(monday.id)), .init(name: "Later", rule: .tag(soon))])
            let after = try storedLanes(db, gathering.id)
            #expect(after == (try GatheringLanes.encode(done.lanes)), "the canonical bytes")
            #expect(stack.depth == 1 && stack.topLabel == lanesLabel)
            #expect(try stack.undo(with: ops) == lanesLabel)
            #expect(try storedLanes(db, gathering.id) == nil, "laneless again")
            #expect(try tagID(db, "later/soon") == soon, "a minted tag stays as vocabulary")
            #expect(try stack.redo(with: ops) == lanesLabel)
            #expect(try storedLanes(db, gathering.id) == after)
        }
    }

    /// The same lanes again write nothing and register nothing; `[]` clears.
    @Test func theSameLanesAreANoOpAndAnEmptyListClears() throws {
        try withUndo { ops, stack, db in
            let week = try ops.createTag(name: "week")
            _ = try ops.createTag(name: "monday")
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            _ = try ops.setGatheringLanesForClient(gathering.id, lanes: [.init(rule: .tag("monday"))], undoLabel: lanesLabel)
            stack.removeAll()
            let again = try ops.setGatheringLanesForClient(
                gathering.id, lanes: [.init(rule: .tag("monday"))], undoLabel: lanesLabel)
            #expect(!again.changed && again.mintedTags == 0 && stack.depth == 0)
            let cleared = try ops.setGatheringLanesForClient(gathering.id, lanes: [], undoLabel: lanesLabel)
            #expect(cleared.changed && cleared.lanes.isEmpty && stack.depth == 1)
            #expect(try storedLanes(db, gathering.id) == nil, "no lanes is the column's absence")
        }
    }

    /// COMPARE-AND-SET: her own Lanes edit since the act is hers — the undo is
    /// quiet and retires the entry, writing nothing over her.
    @Test func herEditSinceMakesTheUndoQuiet() throws {
        try withUndo { ops, stack, db in
            let week = try ops.createTag(name: "week")
            let monday = try ops.createTag(name: "monday")
            let tuesday = try ops.createTag(name: "tuesday")
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            stack.removeAll()
            _ = try ops.setGatheringLanesForClient(gathering.id, lanes: [.init(rule: .tag("monday"))], undoLabel: lanesLabel)
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(tuesday.id)), .init(rule: .tag(monday.id))])
            let hers = try storedLanes(db, gathering.id)
            let outcome = try stack.undoReporting(with: ops)
            #expect(outcome?.changed == false && stack.depth == 0 && stack.redoDepth == 0)
            #expect(try storedLanes(db, gathering.id) == hers, "her lanes stand")
        }
    }

    /// The guard runs FIRST: refused, nothing is written or minted. A BOOK
    /// refuses `wrongReadingKind` before any tag is minted (lanes are a
    /// gathering's — R-1036-4).
    @Test func theGuardRunsFirstAndABookRefusesBeforeMinting() throws {
        try withUndo { ops, stack, db in
            let week = try ops.createTag(name: "week")
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(week.id)))
            let book = try ops.createReading(name: "b", kind: .book)
            stack.removeAll()
            #expect(throws: GuardRefused.self) {
                try ops.setGatheringLanesForClient(
                    gathering.id, lanes: [.init(rule: .tag("fresh"))], undoLabel: lanesLabel) { _ in throw GuardRefused() }
            }
            #expect(throws: OperationError.wrongReadingKind(id: book.id, expected: .gathering)) {
                try ops.setGatheringLanesForClient(book.id, lanes: [.init(rule: .tag("fresh"))], undoLabel: lanesLabel)
            }
            #expect(try tagID(db, "fresh") == nil && stack.depth == 0)
            #expect(try storedLanes(db, gathering.id) == nil)
        }
    }

    // MARK: - create_gathering's birth lanes

    /// A gathering born WITH lanes: the rule's and the lanes' paths through ONE
    /// adoption (a tag both name minted once); the one undo takes the gathering
    /// with its lanes on it; no lanes is byte-identical to before.
    @Test func aGatheringIsBornWithItsLanesThroughOneAdoption() throws {
        try withUndo { ops, stack, db in
            let label = Operations.MCPWriteAct.gathering.undoLabel(client: "claude-code")
            let mint = try ops.createGatheringForClient(
                named: "week", inWing: "", rule: .or([.tag("week/monday"), .tag("week/tuesday")]),
                lanes: [.init(rule: .tag("week/monday")), .init(rule: .tag("week/tuesday"))], undoLabel: label)
            let monday = try #require(try tagID(db, "week/monday"))
            let tuesday = try #require(try tagID(db, "week/tuesday"))
            #expect(mint.mintedTags == 3, "week, week/monday, week/tuesday — each once")
            #expect(GatheringLanes.decode(mint.gathering.lanes) == [.init(rule: .tag(monday)), .init(rule: .tag(tuesday))])
            #expect(try storedLanes(db, mint.gathering.id) == mint.gathering.lanes)
            #expect(stack.depth == 1)
            _ = try stack.undo(with: ops)
            let dead = try db.read {
                try Bool.fetchOne($0, sql: "SELECT deleted_at IS NOT NULL FROM reading WHERE id = ?",
                                  arguments: [mint.gathering.id])
            }
            #expect(dead == true)
            let plain = try ops.createGatheringForClient(
                named: "plain", inWing: "", rule: .tag("week"), lanes: [], undoLabel: label)
            #expect(plain.gathering.lanes == nil && plain.mintedTags == 0)
        }
    }

    // MARK: - One note moved between lanes

    private func week(_ ops: Operations) throws -> (gathering: Reading, tags: [String: String]) {
        var tags: [String: String] = [:]
        for path in ["week", "monday", "tuesday", "thursday", "done"] { tags[path] = try ops.createTag(name: path).id }
        let gathering = try ops.createReading(
            name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tags["week"]!)))
        try ops.setGatheringLanes(gathering.id, lanes: [
            .init(rule: .tag(tags["monday"]!)), .init(rule: .tag(tags["tuesday"]!)),
            .init(rule: .and([.tag(tags["thursday"]!), .not(.tag(tags["done"]!))])),
        ])
        return (gathering, tags)
    }

    /// Her drag's act under the client's name: one entry, exact rows both ways.
    @Test func aMoveLandsUnderOneClientNamedEntry() throws {
        try withUndo { ops, stack, db in
            let (gathering, tags) = try week(ops)
            let note = try ops.createPost(title: "n")
            for path in ["week", "tuesday"] { _ = try ops.applyTag(tags[path]!, toPost: note.id) }
            stack.removeAll()
            let move = try ops.moveNoteToLaneForClient(
                note.id, in: gathering.id, to: .lane(0), allowRemovingPaths: [], undoLabel: moveLabel)
            #expect(move.addedPaths == ["monday"] && move.removedPaths == ["tuesday"] && move.laneName == "monday")
            #expect(stack.depth == 1 && stack.topLabel == moveLabel)
            #expect(try stack.undo(with: ops) == moveLabel)
            #expect(try worn(db, note.id) == ["tuesday", "week"])
            #expect(try stack.redo(with: ops) == moveLabel)
            #expect(try worn(db, note.id) == ["monday", "week"])
            let already = try ops.moveNoteToLaneForClient(
                note.id, in: gathering.id, to: .lane(0), allowRemovingPaths: [], undoLabel: moveLabel)
            #expect(already.alreadyThere && stack.depth == 1, "already there: nothing written, no entry")
            // Ladder round 1, O-F6 / Fa-F4: already there names the lane it
            // files under, so the wire answers from the act.
            #expect(already.laneName == "monday")
        }
    }

    /// R-1085-6: a destination that leaves out a tag the note wears refuses
    /// NAMING it by path (and the lane), nothing written; the acknowledgment
    /// BY PATH proceeds in the same act — a path that names no tag allows
    /// nothing.
    @Test func theRemovesTagsRefusalNamesThePathsAndThePathAllowsIt() throws {
        try withUndo { ops, stack, db in
            let (gathering, tags) = try week(ops)
            let note = try ops.createPost(title: "n")
            for path in ["week", "monday", "done"] { _ = try ops.applyTag(tags[path]!, toPost: note.id) }
            stack.removeAll()
            #expect(throws: Operations.MCPLaneMoveRemovesTags(laneName: "thursday", tagPaths: ["done"])) {
                try ops.moveNoteToLaneForClient(
                    note.id, in: gathering.id, to: .lane(2), allowRemovingPaths: ["nothing-here"], undoLabel: moveLabel)
            }
            #expect(try worn(db, note.id) == ["done", "monday", "week"] && stack.depth == 0, "nothing written")
            let move = try ops.moveNoteToLaneForClient(
                note.id, in: gathering.id, to: .lane(2), allowRemovingPaths: ["#done"], undoLabel: moveLabel)
            #expect(move.laneName == "thursday" && Set(move.removedPaths) == ["monday", "done"])
            #expect(try worn(db, note.id) == ["thursday", "week"] && stack.depth == 1)
            _ = try stack.undo(with: ops)
            #expect(try worn(db, note.id) == ["done", "monday", "week"], "one undo puts #done back too")
        }
    }

    /// The guard runs FIRST: refused, nothing is written.
    @Test func theMovesGuardRunsFirst() throws {
        try withUndo { ops, stack, db in
            let (gathering, tags) = try week(ops)
            let note = try ops.createPost(title: "n")
            for path in ["week", "tuesday"] { _ = try ops.applyTag(tags[path]!, toPost: note.id) }
            stack.removeAll()
            #expect(throws: GuardRefused.self) {
                try ops.moveNoteToLaneForClient(
                    note.id, in: gathering.id, to: .lane(0), allowRemovingPaths: [], undoLabel: moveLabel
                ) { _ in throw GuardRefused() }
            }
            #expect(try worn(db, note.id) == ["tuesday", "week"] && stack.depth == 0)
        }
    }
}
