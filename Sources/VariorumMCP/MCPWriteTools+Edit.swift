import Foundation
import GRDB
import MCP
import VariorumCore

/// **THE EDIT RUNG's tool projections** (13n-b U3 — R-13n-4's edit rung; the
/// mockup §9's `edit_take · divide_block · merge_blocks · move_block ·
/// delete_block`, plus R-13nb-8's `set_block_name`) and the write-new rung's
/// `create_section` (R-13nb-11 G-1). Thin projections of `Operations+MCPEdits`
/// — her doors' own acts, each one client-named undo entry.
///
/// **THE GUARD — the decide/act gap closed rung-wide (AF-10 (a); the U2
/// ladder's F2):** every act here is decided TWICE. The snapshot decision
/// (`onNote`/`onBlock`/`into`, `spendsAfter: false`) speaks the refusal and
/// raises the just-in-time ask, exactly as the lower rungs do. Then the act
/// runs with a `WriteGuard` that RE-DECIDES through the same pure rule on
/// facts read INSIDE the act's own write transaction — the target's note
/// re-resolved from its block or take, every note the act touches decided —
/// and stamps any once grant it spends right there, atomic with the act (so
/// the edit rung has no crash corner either, P-13nb-U2-8's class). A note
/// fenced, or a block moved, by a sync apply landing between the two can
/// never be written past; the act refuses whole and rolls back.
extension MCPWriteTools {
    enum EditJob: Sendable {
        /// VX-761: either form — the whole text against the whole text read,
        /// or one passage replaced (`Operations.MCPTakeRewrite`).
        case editTake(takeID: String, rewrite: Operations.MCPTakeRewrite)
        case divide(blockID: String, secondHalfStartsWith: String)
        case merge(firstBlockID: String, secondBlockID: String)
        case move(blockID: String, target: MoveTarget)
        case delete(blockID: String)
        case name(blockID: String, name: String?)
        case createSection(bookID: String, name: String)
        /// 13n-c U6 — the per-item note move across wings (`MCPWriteTools+WingMove`).
        case moveToWing(noteID: String, wingID: String)
        /// A passage of a block's shown take made its own block, and a passage
        /// moved out of a take into a new take (`MCPWriteTools+Passages`).
        case extract(blockID: String, edge: PassageEdge)
        case moveSpan(takeID: String, passage: String)
        /// A take, or a block's other takes, made blocks of their own
        /// (`MCPWriteTools+TakeBlocks`).
        case takeToBlock(TakeToBlockSource)

        var tool: String {
            switch self {
            case .editTake: MCPToolCatalog.editTake.name
            case .divide: MCPToolCatalog.divideBlock.name
            case .merge: MCPToolCatalog.mergeBlocks.name
            case .move: MCPToolCatalog.moveBlock.name
            case .delete: MCPToolCatalog.deleteBlock.name
            case .name: MCPToolCatalog.setBlockName.name
            case .createSection: MCPToolCatalog.createSection.name
            case .moveToWing: MCPToolCatalog.moveNoteToWing.name
            case .extract: MCPToolCatalog.extractBlock.name
            case .moveSpan: MCPToolCatalog.moveSpanToTake.name
            case .takeToBlock: MCPToolCatalog.takeToBlock.name
            }
        }

        /// VX-275 (`Job.flushesHerEditorFirst`): the edit rung's text acts.
        var flushesHerEditorFirst: Bool {
            switch self {
            // REWRITE: `expected_text` is checked against the STORED row.
            case .editTake: true
            // STRUCTURE: the cut and the join read the STORED takes; a divide
            // keeps her block's identity as its first half (her old buffer
            // would land there whole), a merge releases her block.
            case .divide, .merge: true
            // TOMBSTONE: her take dies with the block.
            case .delete: true
            // STRUCTURE and REWRITE: the passage is found in the STORED take
            // and cut out of it — an extract keeps her block's identity (her
            // old buffer would land whole over the cut), a span move rewrites
            // her take.
            case .extract, .moveSpan: true
            // COPY and FREEZE: each new block holds a copy of a take's STORED
            // words, and the original is archived (an archived take refuses
            // her flush) — her typing must be in the take before the act.
            case .takeToBlock: true
            // A place, a name, a chapter, a wing: her take's text untouched,
            // her flush lands in the take she typed in.
            case .move, .name, .createSection, .moveToWing: false
            }
        }
    }

    /// `edit_take`'s one refusal of a blank text (VX-168 U3, P-VX171-2 —
    /// PROVISIONAL words, P-VX168-U3-2): says the road that IS open.
    static let editTakeBlankRefusal =
        "edit_take never empties a take. For a blank take, use add_take with an empty text."

    /// VX-761 — the call door's words for edit_take's two forms (PROVISIONAL
    /// P-771-10): one form, never both; a half form; an empty passage; none.
    static let editTakeOneFormWords =
        "Pass text with expected_text (the take's whole new text) or old_str with new_str (one passage of it), not both."
    static let editTakeNoFormWords =
        "Pass text with expected_text (the take's whole new text), or old_str with new_str (one passage of it)."
    static let editTakeNewStrWords =
        "new_str is required with old_str: the passage's replacement (\"\" removes it)."
    static let editTakeOldStrWords =
        "old_str is required with new_str: the exact passage to replace, as it stands in the take."
    static let editTakeEmptyOldStrWords =
        "old_str can't be empty: it is the exact passage to replace, as it stands in the take."

    /// VX-761 — the replace form's refusals, said through the one chain
    /// (`MCPWireRefusalCopy.words`): the count named, or the blank sentence.
    static func replacementWords(_ refusal: Operations.MCPTakeReplacementRefusal) -> String {
        switch refusal {
        case .occurrences(0):
            return "old_str doesn't occur in the take's current text (0 times) — it must match the stored "
                + "text exactly, byte for byte (read_note with with_ids: true gives it). Nothing was written."
        case .occurrences(let count):
            return "old_str occurs \(count) times in the take's current text — it must occur exactly once, so "
                + "give more of the text around it. Nothing was written."
        case .wouldEmptyTake:
            return editTakeBlankRefusal
        }
    }

    /// Where `move_block` puts the block.
    enum MoveTarget: Sendable, Equatable {
        case after(blockID: String)
        case before(blockID: String)
        case note(id: String, atStart: Bool)
    }

    // MARK: - Arguments (parsed BEFORE the executor)

    func parseEdit(_ name: String, _ args: [String: Value]) throws -> EditJob? {
        switch name {
        case MCPToolCatalog.editTake.name:
            // VX-761 (PROVISIONAL P-771-10): two forms, never both — said at the
            // parse, before any decision (nothing read, written, asked, spent
            // or logged). The whole form's own sentences below are unchanged.
            let wholeForm = args["text"].map { $0 != .null } == true || args["expected_text"].map { $0 != .null } == true
            let oldStr = try optionalString(args, "old_str")
            let newStr = try optionalString(args, "new_str")
            switch (wholeForm, oldStr != nil || newStr != nil) {
            case (true, true):
                throw ArgumentFailure(message: Self.editTakeOneFormWords)
            case (false, false):
                throw ArgumentFailure(message: Self.editTakeNoFormWords)
            case (false, true):
                guard let oldStr else { throw ArgumentFailure(message: Self.editTakeOldStrWords) }
                guard let newStr else { throw ArgumentFailure(message: Self.editTakeNewStrWords) }
                guard !oldStr.isEmpty else { throw ArgumentFailure(message: Self.editTakeEmptyOldStrWords) }
                return .editTake(
                    takeID: try requiredString(args, "take_id"), rewrite: .replacing(old: oldStr, new: newStr))
            case (true, false):
                break
            }
            guard let text = try optionalString(args, "text") else {
                throw ArgumentFailure(message: "text is required (the take's whole new text).")
            }
            // VX-168 U3 (P-VX171-2, QUESTIONS #211): clearing a take is not
            // this door's act — blanking a block in a lens is a BLANK TAKE
            // (`add_take` with an empty text, R-VX171-2), never an edit that
            // empties her text. The provisional's "stays refused" had no
            // standing refusal under it (the probe pin landed the clear and
            // both brackets on the pre-unit tree); this line makes it true.
            // Whitespace alone is blank too (PROVISIONAL P-VX168-U3-2).
            // VX-774 (the VX-771 run, batch 3): blank AS IT WOULD BE STORED —
            // the op removes every U+0000 (VX-357, `StoredText.stripped`), so a
            // text of only null characters is the empty take, refused here
            // exactly as the replace form's stripped result is (`wouldEmptyTake`).
            guard !StoredText.stripped(text).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ArgumentFailure(message: Self.editTakeBlankRefusal)
            }
            guard let expected = try optionalString(args, "expected_text") else {
                throw ArgumentFailure(message: "expected_text is required: the take's text exactly as you read it.")
            }
            return .editTake(
                takeID: try requiredString(args, "take_id"), rewrite: .whole(text: text, expectedText: expected))
        case MCPToolCatalog.divideBlock.name:
            return .divide(
                blockID: try requiredString(args, "block_id"),
                secondHalfStartsWith: try requiredText(args, "second_half_starts_with"))
        case MCPToolCatalog.mergeBlocks.name:
            let first = try requiredString(args, "first_block_id")
            let second = try requiredString(args, "second_block_id")
            guard first != second else { throw ArgumentFailure(message: "A block can't merge with itself.") }
            return .merge(firstBlockID: first, secondBlockID: second)
        case MCPToolCatalog.moveBlock.name:
            let blockID = try requiredString(args, "block_id")
            let after = try optionalString(args, "after_block_id")
            let before = try optionalString(args, "before_block_id")
            let note = try optionalString(args, "note_id")
            let at = try optionalString(args, "at")
            let target: MoveTarget
            switch (after, before, note) {
            case (let anchor?, nil, nil): target = .after(blockID: anchor)
            case (nil, let anchor?, nil): target = .before(blockID: anchor)
            case (nil, nil, let note?):
                guard at == nil || at == "start" || at == "end" else {
                    throw ArgumentFailure(message: "at must be \"start\" or \"end\".")
                }
                target = .note(id: note, atStart: at == "start")
            default:
                throw ArgumentFailure(message: "Pass exactly one of after_block_id, before_block_id or note_id.")
            }
            if at != nil, note == nil {
                throw ArgumentFailure(message: "at goes with note_id.")
            }
            if case .after(let anchor) = target, anchor == blockID {
                throw ArgumentFailure(message: "A block can't move next to itself.")
            }
            if case .before(let anchor) = target, anchor == blockID {
                throw ArgumentFailure(message: "A block can't move next to itself.")
            }
            return .move(blockID: blockID, target: target)
        case MCPToolCatalog.deleteBlock.name:
            return .delete(blockID: try requiredString(args, "block_id"))
        case MCPToolCatalog.setBlockName.name:
            return .name(blockID: try requiredString(args, "block_id"), name: try optionalString(args, "name"))
        case MCPToolCatalog.createSection.name:
            return .createSection(bookID: try requiredString(args, "book_id"), name: try requiredText(args, "name"))
        case MCPToolCatalog.moveNoteToWing.name:
            // "" is Home — present but empty is the one legal empty id.
            guard let wingID = try optionalString(args, "wing_id") else {
                throw ArgumentFailure(message: "wing_id is required (\"\" is Home).")
            }
            return .moveToWing(noteID: try requiredString(args, "note_id"), wingID: wingID)
        case MCPToolCatalog.extractBlock.name:
            return try parseExtract(args)
        case MCPToolCatalog.moveSpanToTake.name:
            return try parseSpanMove(args)
        case MCPToolCatalog.takeToBlock.name:
            return try parseTakeToBlock(args)
        default:
            return nil
        }
    }

    // MARK: - The serial body

    func performEdit(_ edit: EditJob, job: Job, ops: Operations, clientName: String) throws -> Result<Landed, Refused> {
        let label = { (act: Operations.MCPWriteAct) in act.undoLabel(client: clientName) }
        switch edit {
        case .editTake(let takeID, let rewrite):
            let noteID = try database.read { try Queries.mcpContainerOf(take: takeID, $0) } ?? ""
            return try onNote(noteID, rung: .edit, job: job, clientName: clientName,
                              logged: ("take", takeID), spendsAfter: false) { title in
                let edit: Operations.MCPTakeEdit
                do {
                    // VX-761: either form is the ONE act — the replace form's
                    // passage is resolved inside the act's own transaction.
                    edit = try ops.editTakeUnderInsurance(
                        takeID, rewrite: rewrite, client: clientName,
                        undoLabel: label(.edit),
                        guardedBy: guardEdit(clientName) { db in [try Queries.mcpContainerOf(take: takeID, db)] })
                } catch OperationError.bufferChangedSinceGesture(let refusedID) where refusedID == takeID {
                    // VX-760: say what the two texts prove — in front of the
                    // chain's table sentence, which stands where the door can
                    // prove nothing.
                    if case .whole(_, let expected) = rewrite, let mismatch = try expectedTextMismatch(
                        takeID: takeID, noteID: noteID, sent: expected, clientName: clientName) {
                        throw mismatch
                    }
                    throw OperationError.bufferChangedSinceGesture(variantID: refusedID)
                }
                // VX-254 (D-254-2): the digest of the take's text as it now
                // stands — the new text, or (`changed: false`, nothing
                // written) the text it already held.
                var answer: [String: Any] = [
                    "take_id": takeID, "block_id": edit.take.blockId, "note_id": noteID, "changed": edit.changed,
                    "sha256": MCPTextDigest.sha256(edit.take.workingText),
                ]
                if let before = edit.before { answer["before_commit_id"] = before.id }
                if let after = edit.after { answer["after_commit_id"] = after.id }
                // VX-358 (MB-5): a no-op whose text is spelled otherwise says
                // so — absent otherwise, every other answer byte-unchanged.
                if edit.spellingDiffers { answer[MCPTextDigest.spellingDiffersKey] = true }
                return (answer, edit.changed
                        ? MCPWriteReceipt(clientName: clientName, act: .edit, targetID: noteID, targetTitle: title,
                                          show: .note(noteID: noteID, blockID: edit.take.blockId, select: nil))
                        : nil)
            }

        case .divide(let blockID, let anchor):
            return try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                guard let shown = try database.read({ try Queries.shownTake($0, blockID: blockID) }) else {
                    throw Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, .note), isError: true))
                }
                let cut = try Self.cut(in: shown.workingText, before: anchor)
                let result: Operations.MCPDivideResult
                do {
                    result = try ops.divideBlock(
                        blockID, cut: cut, shownTakeID: shown.id, expectedText: shown.workingText,
                        undoLabel: label(.divide), guardedBy: guardEdit(clientName) { db in
                            [try Queries.mcpContainerOf(block: blockID, db)]
                        })
                } catch let error as OperationError {
                    guard case .invalidCut(let takeID, _) = error, takeID == shown.id,
                          let words = Self.invalidCutWords(at: cut, in: shown.workingText)
                    else { throw error }
                    throw ArgumentFailure(message: words)
                }
                return ([
                    "note_id": noteID, "first_block_id": result.firstBlockID,
                    "second_block_id": result.secondBlockID, "kept_on_top": result.keptOnTop,
                    "stayed_behind": result.stayedBehind,
                ], MCPWriteReceipt(clientName: clientName, act: .divide, targetID: noteID, targetTitle: title,
                                   show: .note(noteID: noteID, blockID: result.firstBlockID, select: nil)))
            }

        case .merge(let first, let second):
            return try onBlock(first, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                let result = try ops.mergeBlocks(
                    first, second, undoLabel: label(.merge), guardedBy: guardEdit(clientName) { db in
                        [try Queries.mcpContainerOf(block: first, db), try Queries.mcpContainerOf(block: second, db)]
                    })
                return (["note_id": noteID, "block_id": result.blockID, "carried": result.carried],
                        MCPWriteReceipt(clientName: clientName, act: .merge, targetID: noteID, targetTitle: title,
                                        show: .note(noteID: noteID, blockID: result.blockID, select: nil)))
            }

        case .move(let blockID, let target):
            return try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                // The destination, read now and RE-read inside the act's
                // transaction by the guard (an anchor block moved since
                // re-decides on where it is now).
                let destinationOf: (Database) throws -> String? = { db in
                    switch target {
                    case .after(let anchor), .before(let anchor): try Queries.mcpContainerOf(block: anchor, db)
                    case .note(let id, _): id
                    }
                }
                guard let destination = try database.read(destinationOf) else {
                    throw Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, .note), isError: true))
                }
                let insert: Operations.InsertPosition = switch target {
                case .after(let anchor): .after(anchor)
                case .before(let anchor): .before(anchor)
                case .note(_, let atStart): atStart ? .start : .end
                }
                let decided = guardEdit(clientName) { db in
                    [try Queries.mcpContainerOf(block: blockID, db), try destinationOf(db)]
                }
                // Wings isolate TOTALLY (the sitting record §9): the only
                // crossings are the explicit wing move/copy doors, never a
                // block walking between libraries here (its block tags would
                // name the source wing's vocabulary). PROVISIONAL P-13nb-U3-5.
                let checks: Operations.WriteGuard = { db in
                    try decided(db)
                    let ends = [try Queries.mcpContainerOf(block: blockID, db), try destinationOf(db)]
                        .compactMap { $0 }
                    let wings = try Queries.mcpNoteFacts(db, noteIDs: ends)
                    if Set(ends.map { wings[$0]?.wingID }).count > 1 {
                        throw Refused(outcome: Outcome(text: Self.otherWingWords, isError: true))
                    }
                }
                try ops.registeringUndo(as: label(.move)) {
                    if destination == noteID {
                        try ops.reorder(blockID, to: insert, guardedBy: checks)
                    } else {
                        try ops.moveBlock(blockID, to: destination, at: insert, guardedBy: checks)
                    }
                }
                return (["block_id": blockID, "note_id": destination, "from_note_id": noteID],
                        MCPWriteReceipt(clientName: clientName, act: .move, targetID: noteID, targetTitle: title,
                                        show: .note(noteID: destination, blockID: blockID, select: nil)))
            }

        case .delete(let blockID):
            return try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                try ops.registeringUndo(as: label(.delete)) {
                    try ops.deleteBlock(blockID, guardedBy: guardEdit(clientName) { db in
                        [try Queries.mcpContainerOf(block: blockID, db)]
                    })
                }
                return (["block_id": blockID, "note_id": noteID, "deleted": true],
                        MCPWriteReceipt(clientName: clientName, act: .delete, targetID: noteID, targetTitle: title,
                                        show: .note(noteID: noteID, blockID: nil, select: nil)))
            }

        case .name(let blockID, let name):
            return try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
                let changed = try ops.setBlockName(
                    blockID, name: name, undoLabel: label(.blockName), guardedBy: guardEdit(clientName) { db in
                        [try Queries.mcpContainerOf(block: blockID, db)]
                    })
                let current = try database.read { db in
                    try String.fetchOne(db, sql: "SELECT name FROM block WHERE id = ?", arguments: [blockID])
                }
                return (["block_id": blockID, "note_id": noteID, "name": current ?? NSNull(), "changed": changed],
                        changed
                        ? MCPWriteReceipt(clientName: clientName, act: .blockName, targetID: noteID,
                                          targetTitle: title, detail: current,
                                          show: .note(noteID: noteID, blockID: blockID, select: nil))
                        : nil)
            }

        case .createSection(let bookID, let name):
            return try into(.book(bookID), job: job, clientName: clientName, spendsAfter: false) { _ in
                let section = try ops.createSection(
                    in: bookID, name: name, undoLabel: label(.chapter), guardedBy: guardBook(clientName, bookID))
                return (["section_id": section.id, "book_id": bookID, "name": section.name],
                        MCPWriteReceipt(clientName: clientName, act: .chapter, targetID: bookID,
                                        targetTitle: nil, detail: section.name,
                                        show: .book(bookID: bookID, sectionID: section.id)))
            }

        case .moveToWing(let noteID, let wingID):
            return try performWingMove(noteID: noteID, wingID: wingID, job: job, ops: ops, clientName: clientName)
        case .extract(let blockID, let edge):
            return try performExtract(blockID: blockID, edge: edge, job: job, ops: ops, clientName: clientName)
        case .moveSpan(let takeID, let passage):
            return try performSpanMove(takeID: takeID, passage: passage, job: job, ops: ops, clientName: clientName)
        case .takeToBlock(let source):
            return try performTakeToBlock(source, job: job, ops: ops, clientName: clientName)
        }
    }

    // MARK: - THE GUARDS (decided again, inside the act's transaction)

    /// Every note the act touches, re-resolved on the act's own rows and
    /// decided at EDIT through the pure rule; any once grant the decisions
    /// spend is stamped here, atomic with the act. A note that is gone, or
    /// a block or take that lives in none, answers the one `notShared`.
    func guardEdit(
        _ clientName: String, notes: @escaping (Database) throws -> [String?]
    ) -> Operations.WriteGuard {
        guardNotes(clientName, rung: .edit, notes: notes)
    }

    /// `guardEdit` at any rung (13n-b U4: `save_version` is write new — the
    /// same seam, carried to the new acts of this unit).
    func guardNotes(
        _ clientName: String, rung: MCPGrantRule.Rung, notes: @escaping (Database) throws -> [String?]
    ) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            var spend = Set<String>()
            for noteID in try notes(db) {
                let facts = try Queries.mcpNoteFacts(db, noteID: noteID ?? "")
                let decision = MCPGrantAuthority.decide(standing, note: facts, rung: rung, consumes: true)
                guard case .allow(let grantID, let consumesOnce) = decision else {
                    throw Self.refused(decision, .note)
                }
                if consumesOnce, let grantID { spend.insert(grantID) }
            }
            for grantID in spend.sorted() { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }

    /// A write-new act in a BOOK (`create_section`), decided again inside the
    /// act's transaction (the same seam, applied to the one new write-new act
    /// of this unit — the U2 ops keep their recorded shape, P-13nb-U2-8).
    /// VX-813 (A-809-17): `rung` — write new by default; `set_book_rule` with
    /// an `order` re-decides at EDIT.
    func guardBook(
        _ clientName: String, _ bookID: String, rung: MCPGrantRule.Rung = .writeNew
    ) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let decision = MCPGrantAuthority.decide(
                standing, book: try Queries.mcpBookFacts(db, readingID: bookID), rung: rung, consumes: true)
            guard case .allow(let grantID, let consumesOnce) = decision else { throw Self.refused(decision, .book) }
            if consumesOnce, let grantID { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }

    /// **VX-760 — what the door can PROVE about a refused `expected_text`**
    /// (PROVISIONAL P-771-9): read in ONE snapshot, right after the act's
    /// transaction rolled back (still inside the session's one serial body),
    /// the take's text as stored now — only while the take still lives in the
    /// note the act decided on and this client still reaches that note at
    /// EDIT (decided through the pure rule, never consuming: a refused act
    /// spends nothing). Nil — the op's own refusal then speaks through the
    /// chain — when any of that fails, or when the stored text now reads as
    /// the client sent it (then it truly changed while the act was landing).
    /// The facts are two lengths and where the texts first differ — what
    /// `divide_block`'s anchor already tells the same reach (AF-10 (c)).
    func expectedTextMismatch(
        takeID: String, noteID: String, sent: String, clientName: String
    ) throws -> MCPExpectedTextMismatch? {
        try database.read { db in
            guard try Queries.mcpContainerOf(take: takeID, db) == noteID,
                  let stored = try String.fetchOne(
                      db, sql: "SELECT working_text FROM variant WHERE id = ?", arguments: [takeID])
            else { return nil }
            let decision = MCPGrantAuthority.decide(
                try MCPGrantAuthority.standing(db, clientName: clientName),
                note: try Queries.mcpNoteFacts(db, noteID: noteID), rung: .edit, consumes: true)
            guard decision.isAllowed else { return nil }
            return MCPExpectedTextMismatch.diagnose(sent: sent, stored: stored)
        }
    }

    /// `move_block` toward a note in another wing (P-13nb-U3-5).
    static let otherWingWords =
        "That note is in another wing — each wing is a separate library, so a block can't move between them."

    static func refused(_ decision: MCPGrantRule.Decision, _ target: MCPRefusalCopy.Target) -> Refused {
        let reason = MCPRefusalCopy.reason(of: decision) ?? .notShared
        return Refused(outcome: Outcome(text: MCPRefusalCopy.words(reason, target), isError: true))
    }

    // MARK: - The cut, addressed by text (AF-10 (c))

    /// Where `second_half_starts_with` stands in a take's text.
    enum CutOccurrence: Equatable {
        case nowhere
        /// The one occurrence's UTF-16 offset.
        case once(Int)
        case several
    }

    /// **`divide_block`'s ONE counting rule for `second_half_starts_with`**,
    /// read by the top-level locator and by every `cuts` entry's: Foundation's
    /// literal search, stepping one character past each match, so an
    /// occurrence beginning inside a character already matched is not counted
    /// again. Every call that landed before the per-take form lands the same
    /// (P-1166-8 records the byte rule the passage tools count by).
    static func cutOccurrence(of anchor: String, in text: String) -> CutOccurrence {
        var found: [Range<String.Index>] = []
        var from = text.startIndex
        while from < text.endIndex, found.count < 2,
              let range = text.range(of: anchor, options: .literal, range: from..<text.endIndex) {
            found.append(range)
            from = text.index(after: range.lowerBound)
        }
        guard let first = found.first else { return .nowhere }
        return found.count == 1 ? .once(first.lowerBound.utf16Offset(in: text)) : .several
    }

    static let divideBeginsThereWords = "The block already begins there — a divide needs text before the cut."

    /// The UTF-16 offset where `anchor` begins in the block's shown take — it
    /// must occur EXACTLY ONCE (an LLM names the words, never counts the
    /// units), and not at the very start (a divide needs text on both sides).
    static func cut(in text: String, before anchor: String) throws -> Int {
        switch cutOccurrence(of: anchor, in: text) {
        case .nowhere:
            throw ArgumentFailure(message:
                "second_half_starts_with isn't in the block's shown take (read_note with with_ids: true gives its text).")
        case .several:
            throw ArgumentFailure(message:
                "second_half_starts_with appears more than once in the block's shown take — give more of it.")
        case .once(let offset):
            guard offset > 0 else { throw ArgumentFailure(message: divideBeginsThereWords) }
            return offset
        }
    }

    /// **What the operation's `invalidCut` on the shown take stands for on
    /// the wire**, said in words true of it (her table's sentence speaks of a
    /// snapping the wire never does): the quoted words begin inside a
    /// character (P-1166-6), or only spaces and line breaks stand before them
    /// (P-1166-7). Read only once the operation refused, so its earlier
    /// refusals (a seal, a locked take) keep their place. Nil when neither
    /// holds: the operation's own refusal speaks.
    static func invalidCutWords(at cut: Int, in text: String) -> String? {
        guard let index = BoundarySnapping.graphemeIndex(atUTF16: cut, in: text) else {
            return insideACharacterWords("second_half_starts_with", edge: "begins")
        }
        return text[..<index].allSatisfy(\.isWhitespace) ? divideBeginsThereWords : nil
    }
}
