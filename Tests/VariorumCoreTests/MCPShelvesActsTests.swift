import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// THE BOOKCASE'S FURNITURE on the wire — the acts (`notes/plans/vx-1168-execution-plan.md`):
// `renameWingForClient`, each her undo-less door's body behind the caller's
// guard. Exact state transitions: the guard first; her op's refusals; the
// no-op (nothing written, no entry); ONE client-named entry whose halves are
// compare-and-set — quiet and retired over a change of hers since. Who may act
// is the server's per-call rule (`MCPShelvesServerTests`). Her own doors'
// suites run unmodified as the extracted bodies' parity proof
// (`WingOperationsTests`).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1168 — the Bookcase's furniture on the wire: the acts")
struct MCPShelvesActsTests {
    private let client = "claude-code"

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack), stack, db)
        }
    }

    private func label(_ act: Operations.MCPWriteAct) -> String { act.undoLabel(client: client) }

    private func row(_ db: AppDatabase, _ table: String, _ id: String) throws -> Row? {
        try db.read { try Row.fetchOne($0, sql: "SELECT * FROM \(table) WHERE id = ?", arguments: [id]) }
    }

    private func wingName(_ db: AppDatabase, _ id: String) throws -> String? {
        try db.read { try String.fetchOne($0, sql: "SELECT name FROM wing WHERE id = ?", arguments: [id]) }
    }

    private func outbox(_ db: AppDatabase) throws -> Int {
        try db.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0 }
    }

    // MARK: - A wing's name

    @Test func aWingRenameLandsThroughHerBodyWithOneEntryThatRoundTrips() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let result = try ops.renameWingForClient(wing.id, to: "  Workshop \u{0}", undoLabel: label(.wingRename))
            #expect(result == .init(wingID: wing.id, name: "Workshop", changed: true), "her body's trim and strip")
            #expect(try wingName(db, wing.id) == "Workshop")
            #expect(stack.depth == 1 && stack.topLabel == "claude-code's wing rename", "ONE client-named entry")
            #expect(try stack.undo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Studio")
            #expect(try stack.redo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Workshop")
        }
    }

    @Test func theSameNameWritesNothingAndRegistersNothing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let before = try row(db, "wing", wing.id)
            let queued = try outbox(db)
            for asked in ["Studio", " Studio ", "Studio\u{0}"] {
                let result = try ops.renameWingForClient(wing.id, to: asked, undoLabel: label(.wingRename))
                #expect(result == .init(wingID: wing.id, name: "Studio", changed: false), "\(asked)")
            }
            #expect(try row(db, "wing", wing.id) == before, "not even updated_at moves")
            #expect(try outbox(db) == queued && stack.depth == 0)
        }
    }

    /// Duplicate names are legal at her op (the schema has no natural key),
    /// so the act checks none — another wing's name, and Home's, land.
    @Test func aDuplicateNameLandsAsAtHerOp() throws {
        try withUndo { ops, _, db in
            let one = try ops.createWing(name: "Studio")
            let two = try ops.createWing(name: "Attic")
            #expect(try ops.renameWingForClient(two.id, to: "Studio", undoLabel: label(.wingRename)).changed)
            #expect(try ops.renameWingForClient(one.id, to: "Home", undoLabel: label(.wingRename)).changed)
            #expect(try wingName(db, two.id) == "Studio" && wingName(db, one.id) == "Home")
        }
    }

    @Test func homeADeadWingAndABlankNameRefuseInHerOpsWords() throws {
        try withUndo { ops, stack, db in
            #expect(throws: OperationError.wingNotFound(id: "")) {
                try ops.renameWingForClient("", to: "Lobby", undoLabel: label(.wingRename))
            }
            #expect(throws: OperationError.wingNotFound(id: "no-such-wing")) {
                try ops.renameWingForClient("no-such-wing", to: "Lobby", undoLabel: label(.wingRename))
            }
            let gone = try ops.createWing(name: "Gone")
            try ops.deleteWing(gone.id)
            #expect(throws: OperationError.wingNotFound(id: gone.id)) {
                try ops.renameWingForClient(gone.id, to: "Back", undoLabel: label(.wingRename))
            }
            let wing = try ops.createWing(name: "Studio")
            let before = try row(db, "wing", wing.id)
            for blank in ["", "   ", "\u{0}"] {
                #expect(throws: OperationError.invalidWingName(name: blank)) {
                    try ops.renameWingForClient(wing.id, to: blank, undoLabel: label(.wingRename))
                }
            }
            #expect(try row(db, "wing", wing.id) == before && stack.depth == 0)
        }
    }

    @Test func theRenameUndoIsQuietOverHerRenameSinceAndOverAGoneWing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            _ = try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename))
            try ops.renameWing(wing.id, to: "Hers")
            let quiet = try #require(try stack.undoReporting(with: ops))
            #expect(!quiet.changed && stack.depth == 0 && stack.redoDepth == 0, "quiet, retired")
            #expect(try wingName(db, wing.id) == "Hers", "her rename stands")

            // The redo, likewise, writes only over the name its undo left.
            _ = try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename))
            #expect(try stack.undo(with: ops) == label(.wingRename))
            #expect(try wingName(db, wing.id) == "Hers")
            try ops.renameWing(wing.id, to: "Hers again")
            let quietRedo = try #require(try stack.redoReporting(with: ops))
            #expect(try !quietRedo.changed && wingName(db, wing.id) == "Hers again")

            let gone = try ops.createWing(name: "Gone")
            _ = try ops.renameWingForClient(gone.id, to: "Going", undoLabel: label(.wingRename))
            try ops.deleteWing(gone.id)
            let dead = try #require(try stack.undoReporting(with: ops))
            #expect(!dead.changed && stack.depth == 0, "a wing gone since is quiet")
            #expect(try wingName(db, gone.id) == "Going", "the dead row is not rewritten")
        }
    }

    // MARK: - The guard

    @Test func everyActRunsItsGuardFirstAndARefusalWritesNothing() throws {
        try withUndo { ops, stack, db in
            let wing = try ops.createWing(name: "Studio")
            let refuse: Operations.WriteGuard = { _ in throw GuardRefused() }
            let wingRow = try row(db, "wing", wing.id)
            #expect(throws: GuardRefused()) {
                try ops.renameWingForClient(wing.id, to: "Workshop", undoLabel: label(.wingRename), guardedBy: refuse)
            }
            // The guard speaks before her body's own refusals too.
            #expect(throws: GuardRefused()) {
                try ops.renameWingForClient("", to: "Lobby", undoLabel: label(.wingRename), guardedBy: refuse)
            }
            #expect(try row(db, "wing", wing.id) == wingRow && stack.depth == 0)
        }
    }
}
