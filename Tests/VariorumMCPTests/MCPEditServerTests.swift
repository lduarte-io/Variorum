import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// 13n-b U3 — THE EDIT RUNG END TO END, over a real socket driven by the SDK's
// own `Client` (U1's harness). The verification bar's EDIT half: an edit
// grant's `edit_take` lands bracketed by the named commits and a stale read
// refuses; every structural act is one client-named undo entry; a suggest or
// write-new grant PROVABLY cannot reach the edit tools; the in-transaction
// guard re-decides every act (and spends a once grant atomically with it).

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

private let editTools: Set<String> = [
    "edit_take", "divide_block", "merge_blocks", "move_block", "delete_block", "set_block_name",
    // U4 (justified edit, the ritual): the carriage's edit doors.
    "put_back", "set_entry_date",
    // VX-168 U2 (justified edit, the ritual): the deliberate acts — VX-169's
    // commit and VX-174's merge button — are edit's too.
    "save_commit", "choose_take", "adopt_lens",
    // VX-184 U4 (justified edit, the ritual): VX-195's edit parity inside a
    // note — every tool is edit's.
    "edit_comment", "restore_comment",
    "delete_take", "archive_take", "unarchive_take", "set_take_label", "lock_take", "unlock_take",
    "restore_commit", "rename_commit", "rename_note", "delete_lens",
    // VX-184 U5 (justified edit, the ritual): VX-196's edit parity across the
    // library — every tool is edit's.
    "rename_book", "finish_book", "reopen_book", "archive_book", "unarchive_book", "delete_book",
    "remove_note_from_book", "move_note_in_book", "rename_chapter", "delete_chapter", "move_chapter",
    "delete_note", "archive_note", "unarchive_note",
    // VX-1047 / VX-1048 (justified edit, the ritual): the passage acts.
    "extract_block", "move_span_to_take",
    // VX-1049 (justified edit, the ritual): takes made blocks.
    "take_to_block",
]

@Suite("13n-b U3 — the MCP server's edit rung end to end", .serialized)
struct MCPEditServerTests {
    // MARK: - The listing (P-2 on the wire)

    @Test func theEditToolsAreListedOnlyToAnEditGrant() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            let grantID = try #require(try h.approve("claude-code", spec(.writeNew, .book, book.id)))
            let writeNew = Set(try await connection.client.listTools().tools.map(\.name))
            #expect(writeNew.isDisjoint(with: editTools), "write new lists no edit door")
            #expect(writeNew.contains("create_section"), "create_section is write new's (R-13nb-11 G-1)")
            try h.operations.revokeMCPGrant(grantID)
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .book, book.id))
            let edit = Set(try await connection.client.listTools().tools.map(\.name))
            #expect(edit.isSuperset(of: editTools))
            #expect(edit.isSuperset(of: ["add_take", "create_note", "read_note"]), "the rungs are cumulative")
            await h.hangUp(connection)
        }
    }

    // MARK: - edit_take: bracketed, stale refuses, one undo

    @Test func editTakeLandsBracketedByTheNamedCommitsAndAStaleReadRefuses() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let note = try h.operations.createPost(title: "ch 1")
            _ = try h.operations.addPostToReading(note.id, to: book.id)
            let seeded = try h.operations.newBlock(in: note.id, text: "Her opening line.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))

            let read = try json(try await call(connection, "read_note", ["note_id": .string(note.id), "with_ids": .bool(true)]))
            let block = try #require((read["blocks"] as? [[String: Any]])?.first)
            let take = try #require((block["takes"] as? [[String: Any]])?.first)
            let takeID = try #require(take["take_id"] as? String)
            let asRead = try #require(take["text"] as? String)

            let edited = try await call(connection, "edit_take", [
                "take_id": .string(takeID), "text": .string("A tighter opening."), "expected_text": .string(asRead),
            ])
            #expect(edited.isError != true, "\(text(edited))")
            let answer = try json(edited)
            #expect(answer["before_commit_id"] is String && answer["after_commit_id"] is String)
            let history = try await h.database.read { db in
                try String.fetchAll(
                    db, sql: "SELECT message FROM commit_point WHERE variant_id = ? ORDER BY created_at DESC, id DESC",
                    arguments: [seeded.variant.id])
            }
            #expect(history == ["after claude-code's edit", "before claude-code's edit"],
                    "Block History reads the cast of writers (R-13n-7)")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) } == "A tighter opening.")
            #expect(h.undoStack.topLabel == "claude-code's edit")
            #expect(h.receipts.value.last?.act == .edit)

            let stale = try await call(connection, "edit_take", [
                "take_id": .string(takeID), "text": .string("Overwrite."), "expected_text": .string(asRead),
            ])
            #expect(stale.isError == true, "the client's read is stale now — refused, nothing written")
            // VX-760 (A JUSTIFIED EDIT, the ritual — the VX-771 run, batch 2):
            // the stale read still refuses on the op's own precondition, but the
            // wire now says what the door can prove from the two texts instead of
            // the raw case (`MCPExpectedTextMismatch`): here they differ from the
            // first character.
            #expect(text(stale).contains("they first differ at character 0 of expected_text"),
                    "the door's fact pattern: \(text(stale))")
            #expect(!text(stale).contains("bufferChangedSinceGesture"), "never the raw case: \(text(stale))")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) } == "A tighter opening.")

            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's edit")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) } == "Her opening line.")
            await h.hangUp(connection)
        }
    }

    // MARK: - VX-197 (VX-336 U8a): edit_take's description says the dedupe

    /// The "before" commit is DEDUPED (`isDirty`, the standing rule every
    /// quiet occasion shares): none when the take's latest commit already
    /// holds the words it replaces, or when the take is blank and was never
    /// committed — then the answer has no before_commit_id. Writing the text a
    /// take already has changes nothing (`changed: false`: no commit, no undo
    /// entry), and an edit's commits stay when it is undone (P-13nb-U3-2). The
    /// mechanics run here, and the description must say each of them — red on
    /// the old words, which promised a "before" commit on every edit (the
    /// class Claude Code caught live on restore_commit in VX-184 U4).
    @Test func editTakesBeforeCommitIsDedupedAndTheDescriptionSaysSo() async throws {
        let words = MCPToolCatalog.editTake.description
        #expect(words.contains("""
            Variorum first commits the words it replaces, named "before <your client name>'s edit" \
            (unless they are already the take's latest commit, or the take is blank and was never \
            committed — then the answer has no before_commit_id), and then the new text, named \
            "after <your client name>'s edit", so the author can always compare and come back; \
            these commits stay even if the edit is undone.
            """), "the dedupe, said: \(words)")
        #expect(words.contains("Writing the text the take already has changes nothing (changed: false)."))
        #expect(!words.contains("Variorum saves a commit named"), "the old every-edit promise is gone")

        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let note = try h.operations.createPost(title: "ch 1")
            _ = try h.operations.addPostToReading(note.id, to: book.id)
            let committed = try h.operations.newBlock(in: note.id, text: "Her committed line.", registeringUndo: false)
            _ = try h.operations.commit(committed.variant.id, message: "her moment")
            let blank = try h.operations.newBlock(in: note.id, text: "", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            func history(_ takeID: String) async throws -> [String] {
                try await h.database.read { db in
                    try String.fetchAll(
                        db, sql: """
                            SELECT COALESCE(message, '') FROM commit_point WHERE variant_id = ?
                            ORDER BY created_at DESC, id DESC
                            """,
                        arguments: [takeID])
                }
            }

            // (1) The words it replaces are already the take's latest commit.
            let one = try await call(connection, "edit_take", [
                "take_id": .string(committed.variant.id), "text": .string("A new line."),
                "expected_text": .string("Her committed line."),
            ])
            #expect(one.isError != true, "\(text(one))")
            let first = try json(one)
            #expect(first["before_commit_id"] == nil && first["after_commit_id"] is String
                    && first["changed"] as? Bool == true, "\(first)")
            #expect(try await history(committed.variant.id) == ["after claude-code's edit", "her moment"],
                    "her commit already holds the replaced words — no before commit")

            // (2) A blank take that was never committed.
            let two = try await call(connection, "edit_take", [
                "take_id": .string(blank.variant.id), "text": .string("Words at last."), "expected_text": .string(""),
            ])
            #expect(two.isError != true, "\(text(two))")
            let second = try json(two)
            #expect(second["before_commit_id"] == nil && second["after_commit_id"] is String, "\(second)")
            #expect(try await history(blank.variant.id) == ["after claude-code's edit"])

            // (3) The text it already has: nothing written, nothing to undo.
            let depth = h.undoStack.depth
            let three = try await call(connection, "edit_take", [
                "take_id": .string(committed.variant.id), "text": .string("A new line."),
                "expected_text": .string("A new line."),
            ])
            #expect(three.isError != true, "\(text(three))")
            let third = try json(three)
            #expect(third["changed"] as? Bool == false && third["before_commit_id"] == nil
                    && third["after_commit_id"] == nil, "\(third)")
            #expect(try await history(committed.variant.id) == ["after claude-code's edit", "her moment"])
            #expect(h.undoStack.depth == depth, "no undo entry for a write that changed nothing")

            // (4) Undone: the text goes back, the commits stay.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's edit")
            #expect(try await h.database.read { db in
                try String.fetchOne(db, sql: "SELECT working_text FROM variant WHERE id = ?",
                                    arguments: [blank.variant.id])
            } == "")
            #expect(try await history(blank.variant.id) == ["after claude-code's edit"], "the commits stay")
            await h.hangUp(connection)
        }
    }

    // MARK: - The structural tools: her doors' acts, one undo each

    @Test func theStructuralToolsAreHerDoorsActsEachOneClientNamedUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let note = try h.operations.createPost(title: "ch 1")
            let other = try h.operations.createPost(title: "ch 2")
            let outside = try h.operations.createPost(title: "not shared")
            for post in [note, other] { _ = try h.operations.addPostToReading(post.id, to: book.id) }
            let first = try h.operations.newBlock(in: note.id, text: "One sentence. Another sentence.", registeringUndo: false)
            let second = try h.operations.newBlock(in: note.id, text: "Closing.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))

            // divide_block — the cut named by its words.
            let ambiguous = try await call(connection, "divide_block", [
                "block_id": .string(first.block.id), "second_half_starts_with": .string("sentence"),
            ])
            #expect(ambiguous.isError == true && text(ambiguous).contains("more than once"))
            let divided = try json(try await call(connection, "divide_block", [
                "block_id": .string(first.block.id), "second_half_starts_with": .string("Another"),
            ]))
            let secondHalf = try #require(divided["second_block_id"] as? String)
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) }
                    == "One sentence.\n\nAnother sentence.\n\nClosing.")
            #expect(h.undoStack.topLabel == "claude-code's divide")

            // merge_blocks — the halves back together, by the rendering join.
            let merged = try json(try await call(connection, "merge_blocks", [
                "first_block_id": .string(first.block.id), "second_block_id": .string(secondHalf),
            ]))
            let mergedID = try #require(merged["block_id"] as? String)
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) }
                    == "One sentence.\nAnother sentence.\n\nClosing.")
            #expect(h.undoStack.topLabel == "claude-code's merge")

            // move_block — within the note, then into another shared note…
            let moved = try await call(connection, "move_block", [
                "block_id": .string(second.block.id), "before_block_id": .string(mergedID),
            ])
            #expect(moved.isError != true, "\(text(moved))")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) }
                    == "Closing.\n\nOne sentence.\nAnother sentence.")
            let across = try await call(connection, "move_block", [
                "block_id": .string(second.block.id), "note_id": .string(other.id), "at": .string("start"),
            ])
            #expect(across.isError != true, "\(text(across))")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: other.id) } == "Closing.")
            #expect(h.undoStack.topLabel == "claude-code's move")
            // …but never into a note the grant does not reach.
            let escaped = try await call(connection, "move_block", [
                "block_id": .string(second.block.id), "note_id": .string(outside.id),
            ])
            #expect(escaped.isError == true && text(escaped).hasPrefix("That note isn't shared with this client"))
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: outside.id) } == "")

            // set_block_name, delete_block.
            let named = try json(try await call(connection, "set_block_name", [
                "block_id": .string(mergedID), "name": .string("the opening"),
            ]))
            #expect(named["name"] as? String == "the opening" && named["changed"] as? Bool == true)
            let deleted = try await call(connection, "delete_block", ["block_id": .string(second.block.id)])
            #expect(deleted.isError != true, "\(text(deleted))")
            #expect(try await h.database.read { try Block.fetchOne($0, key: second.block.id) }?.deletedAt != nil,
                    "a tombstone — the tray catches it")
            #expect(h.undoStack.topLabel == "claude-code's delete")

            // ⌥⌘Z walks the session back one act at a time, newest first.
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's delete")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's block name")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's move")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's move")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's merge")
            #expect(try h.undoStack.undo(with: h.writeOperations) == "claude-code's divide")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) }
                    == "One sentence. Another sentence.\n\nClosing.", "her note, exactly as it was")
            await h.hangUp(connection)
        }
    }

    /// Wings isolate TOTALLY (AppSpec §7's wing table; the sitting record §9):
    /// the only crossings are the explicit wing move/copy doors — so a client
    /// holding edit on a note in EACH of two wings still cannot walk a block
    /// from one library into the other (its block tags would point at the
    /// source wing's vocabulary). Decided inside the act's transaction, with
    /// the grants.
    @Test func moveBlockNeverCarriesABlockIntoAnotherWing() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let away = try h.operations.createWing(name: "work")
            let home = try h.operations.createPost(title: "home note")
            let there = try h.operations.createPost(title: "work note", wingId: away.id)
            let block = try h.operations.newBlock(in: home.id, text: "Stays home.", registeringUndo: false)
            _ = try h.operations.newBlock(in: there.id, text: "Work.", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, home.id))
            _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.edit, .note, there.id))

            let crossed = try await call(connection, "move_block", [
                "block_id": .string(block.block.id), "note_id": .string(there.id),
            ])
            #expect(crossed.isError == true, "a block never crosses a wing through move_block: \(text(crossed))")
            #expect(text(crossed).contains("another wing"))
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: home.id) } == "Stays home.")
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: there.id) } == "Work.")
            #expect(h.undoStack.depth == 0, "nothing landed, nothing to undo")
            await h.hangUp(connection)
        }
    }

    // MARK: - THE PROOF, edit half: suggest and write new cannot reach the edit rung

    /// **A SUGGEST OR WRITE-NEW GRANT PROVABLY CANNOT REACH `edit_take` OR THE
    /// STRUCTURAL TOOLS** (the verification bar, U1/U2's pin discipline): a
    /// client holding each rung below edit on the whole wing calls every edit
    /// tool aimed at her takes and blocks — each refuses at the rung, and
    /// every take, placement, block (its name and default) and commit is
    /// byte-identical after.
    @Test func aSuggestOrWriteNewGrantProvablyCannotReachTheEditRung() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "hers")
            let other = try h.operations.createPost(title: "her other note")
            let one = try h.operations.newBlock(in: note.id, text: "Her first paragraph. Its end.", registeringUndo: false)
            let two = try h.operations.newBlock(in: note.id, text: "Her second.", registeringUndo: false)
            let branch = try h.operations.branchVariant(one.block.id, from: one.variant.id)
            try h.operations.autosave(branch.id, text: "her other take", charDelta: 3)
            // U4: her tray holds a deleted block and a deleted take.
            let gone = try h.operations.newBlock(in: note.id, text: "Deleted.", registeringUndo: false)
            try h.operations.deleteBlock(gone.block.id)
            let deletedTake = try h.operations.branchVariant(two.block.id, from: two.variant.id)
            try h.operations.deleteVariant(deletedTake.id)
            // VX-168 U2 (justified edit, the ritual): a lens of her note, for
            // adopt_lens to aim at — and the snapshot reads the lens rows too
            // (an adoption would mint one and move pointers).
            let lens = try h.operations.createLens(post: note.id, name: "hers")
            _ = try h.operations.setLensChoice(lens: lens.id, block: one.block.id, variant: branch.id)
            // VX-184 U4 (justified edit, the ritual): a comment of hers and a
            // deleted one, for VX-195's comment tools to aim at — and the
            // snapshot reads every comment row and every title too.
            let hersComment = try h.operations.addBlockComment(to: one.block.id, text: "her working note")
            let hersDeleted = try h.operations.addBlockComment(to: two.block.id, text: "her deleted note")
            try h.operations.deleteBlockComment(hersDeleted.id)
            // …and a commit of hers (her take rewritten since), for the commit tools.
            let hersCommit = try h.operations.commit(branch.id, message: "hers")
            try h.operations.autosave(branch.id, text: "her other take, revised", charDelta: 9)
            // VX-184 U5 (justified edit, the ritual): a BOOK of hers holding both
            // notes, with a chapter, for VX-196's library tools to aim at — and
            // the snapshot reads every book, membership and chapter row, and
            // every note's archive and deletion stamps, too.
            let hersBook = try h.operations.createReading(name: "her book", kind: .book)
            for post in [note, other] { _ = try h.operations.addPostToReading(post.id, to: hersBook.id) }
            let hersChapter = try h.operations.createSection(in: hersBook.id, name: "her chapter")
            func snapshot() throws -> [String] {
                try h.database.read { db in
                    try ["variant", "container_block", "block", "commit_point", "lens", "lens_choice", "block_comment",
                         "reading", "reading_post", "reading_section"]
                        .flatMap { table in
                            try Row.fetchAll(db, sql: "SELECT * FROM \(table) ORDER BY id").map(\.description)
                        }
                        + (try String.fetchAll(db, sql: "SELECT COALESCE(entry_date, '-') FROM container ORDER BY id"))
                        + (try String.fetchAll(db, sql: "SELECT COALESCE(title, '-') FROM container ORDER BY id"))
                        + (try Row.fetchAll(db, sql: "SELECT archived_at, deleted_at FROM container ORDER BY id")
                            .map(\.description))
                }
            }
            let before = try snapshot()
            let connection = try await h.connect(as: "claude-code")
            let calls: [(String, [String: Value])] = [
                ("edit_take", ["take_id": .string(one.variant.id), "text": .string("x"),
                               "expected_text": .string("Her first paragraph. Its end.")]),
                ("edit_take", ["take_id": .string(branch.id), "text": .string("x"), "expected_text": .string("her other take")]),
                ("divide_block", ["block_id": .string(one.block.id), "second_half_starts_with": .string("Its end.")]),
                ("merge_blocks", ["first_block_id": .string(one.block.id), "second_block_id": .string(two.block.id)]),
                ("move_block", ["block_id": .string(two.block.id), "before_block_id": .string(one.block.id)]),
                ("move_block", ["block_id": .string(two.block.id), "note_id": .string(other.id)]),
                ("delete_block", ["block_id": .string(two.block.id)]),
                ("set_block_name", ["block_id": .string(one.block.id), "name": .string("renamed")]),
                ("put_back", ["block_id": .string(gone.block.id)]),
                ("put_back", ["take_id": .string(deletedTake.id)]),
                ("set_entry_date", ["note_id": .string(note.id), "entry_date": .string("2019-03-04")]),
                // VX-168 U2 (justified edit, the ritual): the deliberate acts.
                ("save_commit", ["take_id": .string(one.variant.id), "message": .string("x")]),
                ("choose_take", ["take_id": .string(branch.id)]),
                ("adopt_lens", ["lens_id": .string(lens.id)]),
                // VX-184 U4 (justified edit, the ritual): VX-195's tools, each
                // aimed at what is hers.
                ("edit_comment", ["comment_id": .string(hersComment.id), "text": .string("x"),
                                  "expected_text": .string("her working note")]),
                ("restore_comment", ["comment_id": .string(hersDeleted.id)]),
                ("delete_take", ["take_id": .string(branch.id)]),
                ("delete_take", ["take_id": .string(two.variant.id)]),  // her block's LAST take
                ("archive_take", ["take_id": .string(branch.id)]),
                ("unarchive_take", ["take_id": .string(branch.id)]),
                ("set_take_label", ["take_id": .string(branch.id), "label": .string("x")]),
                ("lock_take", ["take_id": .string(branch.id)]),
                ("unlock_take", ["take_id": .string(one.variant.id)]),
                ("restore_commit", ["commit_id": .string(hersCommit.id)]),
                ("rename_commit", ["commit_id": .string(hersCommit.id), "message": .string("x")]),
                ("rename_note", ["note_id": .string(note.id), "title": .string("x")]),
                ("delete_lens", ["lens_id": .string(lens.id)]),
                // VX-184 U5 (justified edit, the ritual): VX-196's tools, each
                // aimed at what is hers.
                ("rename_book", ["book_id": .string(hersBook.id), "name": .string("x")]),
                ("finish_book", ["book_id": .string(hersBook.id)]),
                ("reopen_book", ["book_id": .string(hersBook.id)]),
                ("archive_book", ["book_id": .string(hersBook.id)]),
                ("unarchive_book", ["book_id": .string(hersBook.id)]),
                ("delete_book", ["book_id": .string(hersBook.id)]),
                ("remove_note_from_book", ["book_id": .string(hersBook.id), "note_id": .string(note.id)]),
                ("move_note_in_book", ["book_id": .string(hersBook.id), "note_id": .string(other.id),
                                       "at": .string("start")]),
                ("rename_chapter", ["section_id": .string(hersChapter.id), "name": .string("x")]),
                ("delete_chapter", ["section_id": .string(hersChapter.id)]),
                ("move_chapter", ["section_id": .string(hersChapter.id), "at": .string("end")]),
                ("delete_note", ["note_id": .string(note.id)]),
                ("archive_note", ["note_id": .string(note.id)]),
                ("unarchive_note", ["note_id": .string(other.id)]),
                // VX-1047 / VX-1048 (justified edit, the ritual): the passage
                // acts, aimed at her block and her take.
                ("extract_block", ["block_id": .string(one.block.id), "starts_with": .string("Its end.")]),
                ("move_span_to_take", ["take_id": .string(one.variant.id), "passage": .string("Its end.")]),
                // VX-1049 (justified edit, the ritual): takes made blocks, both
                // forms, aimed at her take and her block.
                ("take_to_block", ["take_id": .string(branch.id)]),
                ("take_to_block", ["block_id": .string(one.block.id)]),
            ]
            #expect(Set(calls.map(\.0)) == editTools, "every edit door was tried")
            _ = try h.approve("claude-code", spec(.suggest, .wing, ""))
            for rung in [MCPGrantRule.Rung.suggest, .writeNew] {
                if rung == .writeNew {
                    _ = try h.operations.grantMCPAccess(try h.client("claude-code").id, spec(.writeNew, .wing, ""))
                }
                let listed = Set(try await connection.client.listTools().tools.map(\.name))
                #expect(listed.isDisjoint(with: editTools), "\(rung): no edit door is even offered")
                for (name, arguments) in calls {
                    let result = try await call(connection, name, arguments)
                    #expect(result.isError == true, "\(name) refuses under \(rung)")
                    #expect(text(result).hasPrefix("This client may only "), "the rung's own refusal: \(text(result))")
                }
            }
            #expect(try snapshot() == before, "every take, placement, block and commit is byte-identical")
            #expect(h.undoStack.depth == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - create_note's either payload (R-13nb-11 G-2 + R-13nb-26 (b))

    @Test func createNoteTakesTheStructuredPayloadAndItsDateAndReadsBackAsWritten() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "old journals", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, book.id))
            let both = try await call(connection, "create_note", [
                "text": .string("x"), "blocks": .array([]), "book_id": .string(book.id),
            ])
            #expect(both.isError == true && text(both).contains("not both"))
            let badDate = try await call(connection, "create_note", [
                "text": .string("x"), "entry_date": .string("2019-02-30"), "book_id": .string(book.id),
            ])
            #expect(badDate.isError == true && text(badDate).contains("yyyy-MM-dd"))

            let created = try await call(connection, "create_note", [
                "title": .string("march 4, 2019"), "entry_date": .string("2019-03-04"), "book_id": .string(book.id),
                "blocks": .array([
                    .object(["text": .string("Woke early.\n\nThe kettle, the window."), "name": .string("morning")]),
                    .object(["text": .string("Went out."),
                             "takes": .array([.object(["text": .string("Fui embora."), "label": .string("pt")])])]),
                ]),
            ])
            #expect(created.isError != true, "\(text(created))")
            let noteID = try #require(try json(created)["note_id"] as? String)
            let read = try json(try await call(connection, "read_note", ["note_id": .string(noteID), "with_ids": .bool(true)]))
            let blocks = try #require(read["blocks"] as? [[String: Any]])
            // VX-184 U3 (A JUSTIFIED EDIT, the ritual — VX-186): a block no longer
            // carries its shown text twice; it names its shown take, whose entry
            // carries the text once (`shownText`). Same assertion, new address.
            #expect(blocks.map(shownText) == ["Woke early.\n\nThe kettle, the window.", "Went out."])
            #expect(blocks.first?["name"] as? String == "morning")
            #expect((blocks.last?["takes"] as? [[String: Any]])?.last?["label"] as? String == "pt")
            #expect(read["entry_date"] as? String == "2019-03-04")
            #expect(h.undoStack.topLabel == "claude-code's note")
            await h.hangUp(connection)
        }
    }

    // MARK: - Format v2 on the wire, both ways (R-13nb-26 (a))

    @Test func theWireSpeaksFormatV2BothWaysThroughTheOneParser() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "letters", kind: .book)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .book, book.id))
            let document = "{v:2} {t:\"to K\"}\n\nDear K,\n\nIt has been a year.\n\n"
                + VariorumDocument.blockMarker + "\n\nYours."
            let imported = try await call(connection, "import_document", [
                "document": .string(document), "book_id": .string(book.id),
            ])
            #expect(imported.isError != true, "\(text(imported))")
            let answer = try json(imported)
            let noteID = try #require(answer["note_id"] as? String)
            #expect((answer["block_ids"] as? [String])?.count == 2, "the multi-paragraph block lands as ONE block")
            let read = try await call(connection, "read_note", ["note_id": .string(noteID)])
            #expect(text(read) == document, "read_note speaks it back byte for byte")
            await h.hangUp(connection)
        }
    }

    // MARK: - ONCE on the edit rung: spent inside the act's own transaction

    @Test func aOnceEditGrantAuthorizesExactlyOneEditCallAndARefusedActNeverSpendsIt() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let note = try h.operations.createPost(title: "graded")
            let seeded = try h.operations.newBlock(in: note.id, text: "my answer", registeringUndo: false)
            let spare = try h.operations.newBlock(in: note.id, text: "spare", registeringUndo: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, note.id, .once))
            // A REFUSED act (a stale read) rolls its spend back with it.
            let stale = try await call(connection, "edit_take", [
                "take_id": .string(seeded.variant.id), "text": .string("B+"), "expected_text": .string("not what it says"),
            ])
            #expect(stale.isError == true)
            let first = try await call(connection, "edit_take", [
                "take_id": .string(seeded.variant.id), "text": .string("B+"), "expected_text": .string("my answer"),
            ])
            #expect(first.isError != true, "the refused call did not spend the grant: \(text(first))")
            let second = try await call(connection, "delete_block", ["block_id": .string(spare.block.id)])
            #expect(second.isError == true, "one write means one write — the once grant is spent")
            #expect(try await h.database.read { try Block.fetchOne($0, key: spare.block.id) }?.deletedAt == nil)
            await h.hangUp(connection)
        }
    }

    // MARK: - THE GUARD closes the decide/act gap (the U2 ladder's F2)

    /// The server's snapshot decision ALLOWED this edit; then — as a sync
    /// apply would — the note was marked Private before the act's
    /// transaction opened. The act re-decides inside its own transaction and
    /// refuses whole: nothing written, no undo entry, the one answer (13n-c
    /// U1, T-2 — it said the Private words before).
    @Test func aFenceLandingAfterTheDecisionIsCaughtInsideTheActsTransaction() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "drafts", kind: .book)
            let note = try h.operations.createPost(title: "ch 1")
            _ = try h.operations.addPostToReading(note.id, to: book.id)
            let seeded = try h.operations.newBlock(in: note.id, text: "hers", registeringUndo: false)
            _ = try h.operations.recordMCPContact(name: "claude-code", version: "1")
            _ = try h.approve("claude-code", spec(.edit, .book, book.id))
            let tools = MCPWriteTools(
                database: h.database, grants: h.operations, executor: SeededExecutor(operations: h.writeOperations))
            let snapshot = try await h.database.read { db in
                MCPGrantAuthority.decide(
                    try MCPGrantAuthority.standing(db, clientName: "claude-code"),
                    note: try Queries.mcpNoteFacts(db, noteID: note.id), rung: .edit, consumes: true)
            }
            #expect(snapshot.isAllowed, "the decision a snapshot made")

            try h.operations.setNotePrivate(note.id, true)  // lands between the two
            let guarded = tools.guardEdit("claude-code") { db in
                [try Queries.mcpContainerOf(take: seeded.variant.id, db)]
            }
            do {
                try h.writeOperations.editTakeUnderInsurance(
                    seeded.variant.id, text: "past the fence", expectedText: "hers", client: "claude-code",
                    undoLabel: "claude-code's edit", guardedBy: guarded)
                Issue.record("the act landed past a fence closed after the decision")
            } catch let refused as MCPWriteTools.Refused {
                // 13n-c U1 (justified edit, the ritual — T-2): a fenced note's
                // refusal is the ONE answer on every road, the guard's included.
                #expect(refused.outcome.text == MCPRefusalCopy.words(.notShared, .note))
            }
            #expect(try await h.database.read { try Queries.renderedText($0, containerID: note.id) } == "hers")
            #expect(try await h.database.read { db in
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM commit_point WHERE variant_id = ?", arguments: [seeded.variant.id])
            } == 0)
            #expect(h.undoStack.depth == 0)
        }
    }
}
