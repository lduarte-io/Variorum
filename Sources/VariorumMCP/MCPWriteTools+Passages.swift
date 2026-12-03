import Foundation
import GRDB
import MCP
import VariorumCore

/// **THE PASSAGE ACTS at the edit rung** — `extract_block` (her Extract) and
/// `move_span_to_take` (her "Move into a New Take"): thin projections of
/// `Operations.extractBlock` and `Operations.moveSpanToNewTakeForClient`,
/// decided twice as every edit-rung act is (`MCPWriteTools+Edit`'s header).
///
/// **A passage is addressed by quoted words, never by offsets.** The words
/// must occur exactly once in the take's stored text, matched byte for byte
/// (`UniqueReplacement.locate` — `edit_take`'s replace-form rule). They are
/// measured inside the call's serial body, after her pending typing has
/// landed and after the decision allowed the note (so no refusal here ever
/// reads text the client cannot reach), and the act re-checks the measured
/// text inside its own transaction: a text that moved refuses, never a cut in
/// a place nobody chose. The cut falls exactly at the words' edge — no
/// snapping (P-1166-3).
///
/// Every span the operation would refuse is said here first, in the wire's
/// words and by the operation's own predicate (`BoundarySnapping`), so the
/// operation's `spanNotExtractable` never reaches the wire.
extension MCPWriteTools {
    /// Where `extract_block`'s passage is named: from these words to the
    /// take's END (`starts_with`), or from its START through these words
    /// (`ends_with`).
    enum PassageEdge: Sendable, Equatable {
        case startsWith(String)
        case endsWith(String)

        var argument: String {
            switch self {
            case .startsWith: "starts_with"
            case .endsWith: "ends_with"
            }
        }

        var words: String {
            switch self {
            case .startsWith(let words), .endsWith(let words): words
            }
        }
    }

    // MARK: - The words (one family; drafted for her wording pass)

    static let extractBothFormsWords =
        "Pass starts_with or ends_with, not both: the passage runs from starts_with to the end of the take, "
        + "or from its start through ends_with."
    static let extractNoFormWords =
        "Pass starts_with (the passage runs from these words to the end of the block's shown take) or "
        + "ends_with (from the take's start through these words)."
    static let passageRequiredWords = "passage is required: the exact words to move, as they stand in the take."

    static func emptyLocatorWords(_ argument: String) -> String {
        "\(argument) can't be empty: it is words quoted exactly as they stand in the take."
    }

    /// The quoted words found nowhere, or more than once — the count named,
    /// `edit_take`'s replace-form register.
    static func locatorCountWords(_ argument: String, occurrences: Int, in place: String) -> String {
        if occurrences == 0 {
            return "\(argument) doesn't occur in \(place) (0 times) — it must match the stored text exactly, "
                + "byte for byte (read_note with with_ids: true gives it). Nothing was written."
        }
        return "\(argument) occurs \(occurrences) times in \(place) — it must occur exactly once, so give more "
            + "of the words around it. Nothing was written."
    }

    /// The quoted words' edge falls inside one character (a byte-exact match
    /// may begin or end inside a cluster: a letter and its accent, an emoji
    /// sequence).
    static func insideACharacterWords(_ argument: String, edge: String) -> String {
        "\(argument) \(edge) inside a character (a letter and its accent, an emoji) — quote whole characters. "
            + "Nothing was written."
    }

    static func blankPassageWords(_ edge: PassageEdge) -> String {
        let passage = switch edge {
        case .startsWith: "The passage from starts_with to the end of the take"
        case .endsWith: "The passage from the take's start through ends_with"
        }
        return passage + " holds no words — only spaces or line breaks. Nothing was written."
    }

    static let extractWholeTakeWords =
        "That passage is all of the take's words, so nothing would stay in this block — move_block moves a "
        + "whole block. Nothing was written."

    /// P-1166-2: `edit_take`'s blank sentence, adapted — the road that IS open.
    static let spanMoveBlankWords =
        "move_span_to_take never leaves a take blank, and that passage is all of its words. For a new take "
        + "holding the whole text, use add_take."

    // MARK: - Arguments (parsed BEFORE the executor)

    func parseExtract(_ args: [String: Value]) throws -> EditJob {
        let edge: PassageEdge
        switch (try optionalString(args, "starts_with"), try optionalString(args, "ends_with")) {
        case (.some, .some):
            throw ArgumentFailure(message: Self.extractBothFormsWords)
        case (nil, nil):
            throw ArgumentFailure(message: Self.extractNoFormWords)
        case (let words?, nil):
            edge = .startsWith(words)
        case (nil, let words?):
            edge = .endsWith(words)
        }
        guard !edge.words.isEmpty else { throw ArgumentFailure(message: Self.emptyLocatorWords(edge.argument)) }
        return .extract(blockID: try requiredString(args, "block_id"), edge: edge)
    }

    func parseSpanMove(_ args: [String: Value]) throws -> EditJob {
        guard let passage = try optionalString(args, "passage") else {
            throw ArgumentFailure(message: Self.passageRequiredWords)
        }
        guard !passage.isEmpty else { throw ArgumentFailure(message: Self.emptyLocatorWords("passage")) }
        return .moveSpan(takeID: try requiredString(args, "take_id"), passage: passage)
    }

    // MARK: - The serial bodies

    func performExtract(
        blockID: String, edge: PassageEdge, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
            guard let shown = try database.read({ try Queries.shownTake($0, blockID: blockID) }) else {
                throw Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, .note), isError: true))
            }
            let span = try Self.extractSpan(edge, in: shown.workingText)
            let result = try ops.extractBlock(
                blockID, span: span, shownTakeID: shown.id, expectedText: shown.workingText,
                undoLabel: Operations.MCPWriteAct.extract.undoLabel(client: clientName),
                guardedBy: guardEdit(clientName) { db in [try Queries.mcpContainerOf(block: blockID, db)] })
            return ([
                "note_id": noteID, "block_id": blockID, "new_block_id": result.blockID, "new_take_id": result.takeID,
                "placed": result.placedBefore ? "before" : "after",
                "other_takes_untouched": result.otherTakesUntouched,
            ], MCPWriteReceipt(clientName: clientName, act: .extract, targetID: noteID, targetTitle: title,
                               show: .note(noteID: noteID, blockID: result.blockID, select: nil)))
        }
    }

    func performSpanMove(
        takeID: String, passage: String, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let noteID = try database.read { try Queries.mcpContainerOf(take: takeID, $0) } ?? ""
        return try onNote(noteID, rung: .edit, job: job, clientName: clientName,
                          logged: ("take", takeID), spendsAfter: false) { title in
            guard let stored = try database.read({ db in
                try String.fetchOne(
                    db, sql: "SELECT working_text FROM variant WHERE id = ? AND deleted_at IS NULL", arguments: [takeID])
            }) else {
                throw Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, .note), isError: true))
            }
            let span = try Self.passageSpan(passage, in: stored)
            let moved = try ops.moveSpanToNewTakeForClient(
                takeID, span: span, expectedText: stored,
                undoLabel: Operations.MCPWriteAct.spanMove.undoLabel(client: clientName),
                guardedBy: guardEdit(clientName) { db in [try Queries.mcpContainerOf(take: takeID, db)] })
            // Both takes' digests as stored now (`MCPTextDigest`); the
            // savepoint's id only when one was written (absent otherwise — the
            // take's latest commit already held its words).
            var answer: [String: Any] = [
                "note_id": noteID, "block_id": moved.source.blockId, "take_id": takeID,
                "sha256": MCPTextDigest.sha256(moved.source.workingText),
                "new_take_id": moved.take.id, "new_take_sha256": MCPTextDigest.sha256(moved.take.workingText),
            ]
            if let savepoint = moved.insuranceSavepoint { answer["savepoint_commit_id"] = savepoint.id }
            return (answer,
                    MCPWriteReceipt(clientName: clientName, act: .spanMove, targetID: noteID, targetTitle: title,
                                    show: .takes(noteID: noteID, blockID: moved.source.blockId)))
        }
    }

    // MARK: - The passage, located in the measured text

    /// `extract_block`'s span: from the quoted words' start to the take's end
    /// (`starts_with`), or from the take's start through the words' end
    /// (`ends_with`) — refused in words wherever `extract` would refuse it
    /// (`BoundarySnapping.extractableSpan`: an edge inside a character, a
    /// passage of only whitespace, or nothing but whitespace left behind),
    /// in that order.
    static func extractSpan(_ edge: PassageEdge, in text: String) throws -> Range<Int> {
        let found: Range<Int>
        switch UniqueReplacement.locate(edge.words, in: text) {
        case .found(let range):
            found = range
        case .notUnique(let occurrences):
            throw ArgumentFailure(message: locatorCountWords(
                edge.argument, occurrences: occurrences, in: "the block's shown take"))
        }
        let span: Range<Int> = switch edge {
        case .startsWith: found.lowerBound..<text.utf16.count
        case .endsWith: 0..<found.upperBound
        }
        guard let indices = BoundarySnapping.graphemeRange(span, in: text) else {
            let side = if case .startsWith = edge { "begins" } else { "ends" }
            throw ArgumentFailure(message: insideACharacterWords(edge.argument, edge: side))
        }
        guard text[indices].contains(where: { !$0.isWhitespace }) else {
            throw ArgumentFailure(message: blankPassageWords(edge))
        }
        let left = switch edge {
        case .startsWith: text[..<indices.lowerBound]
        case .endsWith: text[indices.upperBound...]
        }
        guard left.contains(where: { !$0.isWhitespace }) else {
            throw ArgumentFailure(message: extractWholeTakeWords)
        }
        return span
    }

    /// `move_span_to_take`'s span: the quoted words exactly, whole characters
    /// at both edges (`moveSpanToNewTake`'s own check, said in words), and a
    /// remainder that is not blank as stored (P-1166-2 — `edit_take`'s test).
    static func passageSpan(_ passage: String, in text: String) throws -> Range<Int> {
        switch UniqueReplacement.locate(passage, in: text) {
        case .notUnique(let occurrences):
            throw ArgumentFailure(message: locatorCountWords(
                "passage", occurrences: occurrences, in: "the take's current text"))
        case .found(let span):
            guard BoundarySnapping.graphemeRange(span, in: text) != nil else {
                throw ArgumentFailure(message: insideACharacterWords("passage", edge: "begins or ends"))
            }
            let remainder = (text as NSString).replacingCharacters(in: NSRange(span), with: "")
            guard !remainder.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ArgumentFailure(message: spanMoveBlankWords)
            }
            return span
        }
    }
}
