import Dependencies
import Foundation
import GRDB
import Testing

@testable import VariorumCore

// VX-1050 (the VX-1085 run, batch 6) — `rename_tag`'s act
// (`Operations.renameTagForClient`): her Settings ▸ Tags rename (`writeTagRename`,
// the tag and its subtree's paths in its wing) behind the caller's guard in ONE
// transaction, with ONE client-named entry compare-and-set on the name; her
// door's `renameTag` byte-unchanged (the body moved whole). Who may act is the
// wire's (`MCPRenameTagServerTests`). Features: no red-on-old owed (the act did
// not exist on the wire).

private struct GuardRefused: Error, Equatable {}

@Suite("VX-1050 — rename_tag's act: the tag and its subtree, one entry")
struct MCPTagRenameActsTests {
    private let label = Operations.MCPWriteAct.tagRename.undoLabel(client: "claude-code")

    private func withUndo<T>(_ body: (Operations, UndoStack, AppDatabase) throws -> T) throws -> T {
        try withOperations { _, db in
            let stack = UndoStack()
            return try body(Operations(undoStack: stack).heardAsWireClient(), stack, db)
        }
    }

    private func paths(_ db: AppDatabase) throws -> [String] {
        try db.read { try String.fetchAll($0, sql: "SELECT path FROM tag WHERE deleted_at IS NULL ORDER BY path") }
    }

    /// The tag and its subtree renamed under ONE client-named entry; undo puts
    /// the old name (and so every path under it) back, redo the new; a wearer
    /// keeps its application row — the tag is one row however many wear it.
    @Test func theTagAndItsSubtreeAreRenamedUnderOneEntry() throws {
        try withUndo { ops, stack, db in
            let percy = try ops.createTag(name: "percy")
            let child = try ops.createTag(parent: percy.id, name: "pt-en")
            let note = try ops.createPost(title: "n")
            let worn = try ops.applyTag(child.id, toPost: note.id).id
            stack.removeAll()
            let done = try ops.renameTagForClient(percy.id, to: "pierce", undoLabel: label)
            #expect(done == .init(tagID: percy.id, fromPath: "percy", toPath: "pierce", changed: true))
            #expect(try paths(db) == ["pierce", "pierce/pt-en"])
            #expect(stack.depth == 1 && stack.topLabel == label)
            #expect(try stack.undo(with: ops) == label)
            #expect(try paths(db) == ["percy", "percy/pt-en"])
            #expect(try stack.redo(with: ops) == label)
            #expect(try paths(db) == ["pierce", "pierce/pt-en"])
            let live = try db.read {
                try Bool.fetchOne($0, sql: "SELECT deleted_at IS NULL FROM post_tag WHERE id = ?", arguments: [worn])
            }
            #expect(live == true, "the wearer's application untouched")
        }
    }

    /// The same name writes nothing and registers nothing; U+0000 is removed
    /// before the write (her body's rule), so a name of the same letters plus
    /// a null is the same name.
    @Test func theSameNameIsANoOp() throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "idea")
            stack.removeAll()
            let same = try ops.renameTagForClient(tag.id, to: "id\u{0}ea", undoLabel: label)
            #expect(!same.changed && same.toPath == "idea" && stack.depth == 0)
        }
    }

    /// COMPARE-AND-SET: her own rename since is hers — the undo is quiet and
    /// retires the entry; a live twin that took the old path since refuses
    /// the undo and KEEPS the entry (resolvable).
    @Test func herRenameSinceIsQuietAndATwinKeepsTheEntry() throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "draft")
            stack.removeAll()
            _ = try ops.renameTagForClient(tag.id, to: "drafts", undoLabel: label)
            try ops.renameTag(tag.id, newName: "sketches")
            #expect(try stack.undoReporting(with: ops)?.changed == false && stack.depth == 0)
            #expect(try paths(db) == ["sketches"])

            let other = try ops.createTag(name: "notes")
            _ = try ops.renameTagForClient(other.id, to: "jottings", undoLabel: label)
            _ = try ops.createTag(name: "notes")  // a twin takes the old path
            #expect(throws: OperationError.duplicateTagPath(path: "notes")) { try stack.undo(with: ops) }
            #expect(stack.depth == 1, "kept — rename the twin, then undo")
        }
    }

    /// The guard runs FIRST: refused, nothing is written; her body's refusals
    /// stand (a name holding "/", a live twin's path).
    @Test func theGuardRunsFirstAndHerRefusalsStand() throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "a")
            _ = try ops.createTag(name: "b")
            stack.removeAll()
            #expect(throws: GuardRefused.self) {
                try ops.renameTagForClient(tag.id, to: "c", undoLabel: label) { _ in throw GuardRefused() }
            }
            #expect(throws: OperationError.invalidTagName(name: "c/d")) {
                try ops.renameTagForClient(tag.id, to: "c/d", undoLabel: label)
            }
            #expect(throws: OperationError.duplicateTagPath(path: "b")) {
                try ops.renameTagForClient(tag.id, to: "b", undoLabel: label)
            }
            #expect(try paths(db) == ["a", "b"] && stack.depth == 0)
        }
    }

    /// Ladder round 1, Fa-F3 — the act resolves its PATH inside its own
    /// transaction. The guard runs first inside it, so a stub guard that
    /// renames the tag stands in, deterministically, for her rename landing
    /// between the wire's read and the act: the asked path then names no tag,
    /// the act refuses `MCPTagPathMissing` and renames nothing of its own (the
    /// transaction rolls back whole). A path her hand has since given to a NEW
    /// tag is that tag's — the path is what the client consented to.
    /// RED by behavioural revert (the path resolved before the guard — the
    /// wire's old read-then-act order): the act renames the moved row.
    @Test func theActResolvesItsPathInsideItsTransaction() throws {
        try withUndo { ops, stack, db in
            let tag = try ops.createTag(name: "a")
            stack.removeAll()
            do {
                _ = try ops.renameTagForClient(atPath: "a", inWing: "", to: "b", undoLabel: label) { db in
                    _ = try ops.writeTagRename(db, tag.id, newName: "c")  // her rename, landed first
                }
                Issue.record("the act renamed a tag that no longer held the path it was asked for")
            } catch let missing as Operations.MCPTagPathMissing {
                #expect(missing.path == "a")
            }
            #expect(try paths(db) == ["a"] && stack.depth == 0, "nothing of the act's written, no entry")

            // The path's tag at act time: deleted and re-made, the new one is renamed.
            try ops.deleteTag(tag.id, removing: .empty)
            let again = try ops.createTag(name: "a")
            stack.removeAll()
            let renamed = try ops.renameTagForClient(atPath: "a", inWing: "", to: "b", undoLabel: label)
            #expect(renamed.tagID == again.id && renamed.fromPath == "a" && renamed.toPath == "b")
            #expect(stack.depth == 1 && stack.topLabel == label)
        }
    }
}
