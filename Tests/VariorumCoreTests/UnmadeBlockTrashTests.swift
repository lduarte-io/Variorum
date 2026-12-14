import Foundation
import GRDB
import Testing
@testable import VariorumCore

// A block a structural act made, taken back by ⌥⌘Z while untouched, vanishes:
// no tray row and no Trash row (OperationContracts, "Structural undo and
// redo"). ORACLE: the Trash's own block arm (`Queries.trash`, kinds [.block]) —
// what the Trash listing, its search, the empty-block sweep and Empty Trash all
// read — and the note's tray (`Queries.trayBlocks`). A mint she changed since
// still goes to the tray, and so is a Trash row like any deleted block.

private func trashBlockIDs(_ db: AppDatabase) throws -> [String] {
    try db.read { try Queries.trash($0, now: harnessNow, kinds: [.block]).map(\.id) }
}

private func trayBlockIDs(_ db: AppDatabase, _ postID: String) throws -> [String] {
    try db.read { try Queries.trayBlocks($0, postID: postID, now: harnessNow).map(\.blockID) }
}

@Suite("An undone mint is not a Trash row")
struct UnmadeBlockTrashTests {
    /// The rows Move Take's undo leaves, and what the Trash says of them.
    @Test func undoingMoveTakeLeavesNoTrashRowForTheUntouchedBlockItMade() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            let two = try ops.branchVariant(a.block.id, from: a.variant.id)
            try ops.autosave(two.id, text: "Two.", charDelta: 0)
            let moved = try ops.takeToBlockBelow(a.block.id, variantID: two.id)
            #expect(try stack.undo(with: ops) == "Move Take into a Block")

            // The rows: a tombstone that remembers no note, its placement,
            // take and lineage edge dead on its own stamp, the note live.
            let stamp = try #require(try db.deletedAt("block", moved.block.id))
            #expect(try db.fetchString(
                "SELECT last_container_id FROM block WHERE id = ?", [moved.block.id]) == nil)
            #expect(try db.deletedAt("container_block", moved.placement.id) == stamp)
            #expect(try db.deletedAt("variant", moved.variant.id) == stamp)
            #expect(try db.deletedAt("edge", moved.edge.id) == stamp)
            #expect(try db.deletedAt("container", post.id) == nil)
            // What the surfaces say of it.
            #expect(try trayBlockIDs(db, post.id).isEmpty)
            #expect(try !trashBlockIDs(db).contains(moved.block.id), "an untouched un-made block is no Trash row")
        }
    }

    /// The same for the whole-fan form, every block it made.
    @Test func undoingTurnTakesIntoBlocksLeavesNoTrashRows() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            for text in ["Two.", "Three."] {
                let take = try ops.newBlankVariant(a.block.id)
                try ops.autosave(take.id, text: text, charDelta: 0)
            }
            let run = try ops.takesToBlocks(a.block.id)
            _ = try stack.undo(with: ops)
            let made = run.converted.map(\.block.id)
            #expect(made.count == 2)
            #expect(try made.allSatisfy { try db.deletedAt("block", $0) != nil })
            #expect(try trashBlockIDs(db).filter(made.contains).isEmpty)
        }
    }

    /// Not Move Take's alone: New Block's and a divide's undo leave the same
    /// shape — the one inverse, `revertStructural`.
    @Test func everyStructuralUndoOfAnUntouchedMintLeavesNoTrashRow() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let fresh = try ops.newBlock(in: post.id, text: "Fresh.")
            _ = try stack.undo(with: ops)
            let source = try ops.seedBlock(in: post.id, text: "First half. Second half.")
            let divided = try ops.divide(source.block.id, cut: ("First half. " as NSString).length)
            _ = try stack.undo(with: ops)
            #expect(try db.deletedAt("block", fresh.block.id) != nil)
            #expect(try db.deletedAt("block", divided.block.id) != nil)
            #expect(try !trashBlockIDs(db).contains(fresh.block.id), "New Block's undo")
            #expect(try !trashBlockIDs(db).contains(divided.block.id), "a divide's undo")
        }
    }

    /// The GUARD (green on both sides by design): a mint she changed since goes
    /// to the note's tray on the undo, and a block she deleted is a Trash row.
    @Test func aMintChangedSinceStillGoesToTheTrayAndADeletedBlockStillLists() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let post = try ops.createPost()
            let a = try ops.seedBlock(in: post.id, text: "One.")
            let two = try ops.branchVariant(a.block.id, from: a.variant.id)
            try ops.autosave(two.id, text: "Two.", charDelta: 0)
            let moved = try ops.takeToBlockBelow(a.block.id, variantID: two.id)
            try ops.autosave(moved.variant.id, text: "Two, rewritten.", charDelta: 0)
            _ = try stack.undo(with: ops)
            #expect(try db.fetchString(
                "SELECT last_container_id FROM block WHERE id = ?", [moved.block.id]) == post.id)
            #expect(try trayBlockIDs(db, post.id) == [moved.block.id])
            #expect(try trashBlockIDs(db).contains(moved.block.id))

            let doomed = try ops.seedBlock(in: post.id, text: "Doomed.")
            try ops.deleteBlock(doomed.block.id)
            #expect(try trashBlockIDs(db).contains(doomed.block.id))
        }
    }
}
