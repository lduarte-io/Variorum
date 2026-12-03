import Foundation
import GRDB
import MCP
import VariorumCore

/// **`merge_blocks`'s two forms** (R-1166-3) — her merge sheet's presets and
/// its hand pairing, a thin projection of `Operations.mergeBlocks(_:_:
/// arranging:…)`, decided twice as every edit-rung act is
/// (`MCPWriteTools+Edit`'s header):
///
/// - **the presets** (`takes`): `all` (the default: a call without `takes` is
///   the call it always was) or `shown`;
/// - **each take named**: every entry in `pairings` joins one take of each
///   block with its own join; every id in `carry_take_ids` rides whole.
///
/// The SECOND block's note is decided first, on every form, by the act's
/// guard's own rule and words: nothing about a block the client cannot reach is
/// read or composed, so hidden and missing answer alike (R-825; VX-1179). A
/// named take is judged by membership in its named block's live active fan
/// alone, so a take anywhere else reads exactly as an id naming nothing. The
/// act's guard decides both notes again inside the act's own transaction and
/// re-checks the measured fans and shown takes.
extension MCPWriteTools {
    enum MergePreset: String, Sendable, Equatable {
        case all, shown
    }

    /// One `pairings` entry: a take of the first block joined to a take of
    /// the second.
    struct MergeEntry: Sendable, Equatable {
        let firstTakeID: String
        let secondTakeID: String
        let join: MergeJoin
    }

    enum MergeForm: Sendable, Equatable {
        case preset(MergePreset)
        case byHand(pairings: [MergeEntry], carries: [String])
    }

    // MARK: - The words (one family; drafted for her wording pass)

    static let mergeItselfWords = "A block can't merge with itself."
    static let mergeMixedFormWords =
        "Pass takes, or pairings and carry_take_ids, not both: takes says which takes come along; pairings and "
        + "carry_take_ids name each one."
    static let mergeTakesWords = "takes must be \"all\" or \"shown\"."
    static let mergeNothingNamedWords =
        "Name at least one take: each entry in pairings ({first_take_id, second_take_id}) joins a take of each "
        + "block, and carry_take_ids rides takes whole — the merged block needs one."

    static func mergeCapWords(_ argument: String, _ count: Int) -> String {
        "\(argument) holds at most \(listCap) entries (this call named \(count))."
    }

    static func mergeEntryShapeWords(_ path: String) -> String {
        "\(path) must be an object: {first_take_id, second_take_id, join}."
    }

    static func mergeJoinWords(_ path: String) -> String {
        "\(path).join must be \"newline\", \"space\" or \"none\"."
    }

    static func mergeTwiceWords(_ path: String, _ earlier: String) -> String {
        "\(path) names the same take as \(earlier) — a take goes in one pairing or one carry."
    }

    /// `side`: "the first block's", "the second block's", "the two blocks'".
    static func mergeNotATakeWords(_ path: String, _ side: String) -> String {
        "\(path) isn't one of \(side) takes — read_note with with_ids: true lists each block's takes. "
            + "Nothing was written."
    }

    // MARK: - Arguments (parsed BEFORE the executor)

    /// Every form refusal is said here, before any decision. A call naming no
    /// take and no preset is the call it always was.
    func parseMerge(_ args: [String: Value]) throws -> EditJob {
        let first = try requiredString(args, "first_block_id")
        let second = try requiredString(args, "second_block_id")
        guard first != second else { throw ArgumentFailure(message: Self.mergeItselfWords) }
        let byHand = [args["pairings"], args["carry_take_ids"]].contains { $0 != nil && $0 != .null }
        guard byHand else {
            let preset: MergePreset
            if let takes = try optionalString(args, "takes") {
                guard let parsed = MergePreset(rawValue: takes) else {
                    throw ArgumentFailure(message: Self.mergeTakesWords)
                }
                preset = parsed
            } else {
                preset = .all
            }
            return .merge(firstBlockID: first, secondBlockID: second, form: .preset(preset))
        }
        if let takes = args["takes"], takes != .null { throw ArgumentFailure(message: Self.mergeMixedFormWords) }
        var items: [Value] = []
        if let pairings = args["pairings"], pairings != .null {
            guard let array = pairings.arrayValue else { throw ArgumentFailure(message: "pairings must be an array.") }
            items = array
        }
        let carries = try stringArray(args, "carry_take_ids") ?? []
        guard !items.isEmpty || !carries.isEmpty else { throw ArgumentFailure(message: Self.mergeNothingNamedWords) }
        guard items.count <= Self.listCap else {
            throw ArgumentFailure(message: Self.mergeCapWords("pairings", items.count))
        }
        guard carries.count <= Self.listCap else {
            throw ArgumentFailure(message: Self.mergeCapWords("carry_take_ids", carries.count))
        }
        var entries: [MergeEntry] = []
        var named: [String: String] = [:]
        func name(_ id: String, at path: String) throws {
            if let earlier = named[id] { throw ArgumentFailure(message: Self.mergeTwiceWords(path, earlier)) }
            named[id] = path
        }
        for (index, item) in items.enumerated() {
            let path = "pairings[\(index)]"
            let entry = try Self.mergeEntry(item, path: path)
            try name(entry.firstTakeID, at: "\(path).first_take_id")
            try name(entry.secondTakeID, at: "\(path).second_take_id")
            entries.append(entry)
        }
        for (index, id) in carries.enumerated() { try name(id, at: "carry_take_ids[\(index)]") }
        return .merge(firstBlockID: first, secondBlockID: second, form: .byHand(pairings: entries, carries: carries))
    }

    /// One entry's shape, in its path's words.
    private static func mergeEntry(_ item: Value, path: String) throws -> MergeEntry {
        guard let object = item.objectValue else { throw ArgumentFailure(message: mergeEntryShapeWords(path)) }
        func string(_ key: String) throws -> String? {
            guard let value = object[key], value != .null else { return nil }
            guard let string = value.stringValue else {
                throw ArgumentFailure(message: "\(path).\(key) must be a string.")
            }
            return string
        }
        guard let first = try string("first_take_id"), !first.isEmpty else {
            throw ArgumentFailure(message: "\(path).first_take_id is required.")
        }
        guard let second = try string("second_take_id"), !second.isEmpty else {
            throw ArgumentFailure(message: "\(path).second_take_id is required.")
        }
        let join: MergeJoin
        switch try string("join") {
        case nil, "newline": join = .newline
        case "space": join = .space
        case "none": join = .nothing
        default: throw ArgumentFailure(message: mergeJoinWords(path))
        }
        return MergeEntry(firstTakeID: first, secondTakeID: second, join: join)
    }

    // MARK: - The serial body

    func performMerge(
        firstBlockID first: String, secondBlockID second: String, form: MergeForm, job: Job, ops: Operations,
        clientName: String
    ) throws -> Result<Landed, Refused> {
        try onBlock(first, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
            // The second block's note first, on every form, by the guard's own
            // rule and words — before anything about it is read or composed,
            // so a block beyond reach and one naming nothing answer alike.
            let decision = try database.read { db in try Self.decideSecondBlock(db, second, clientName: clientName) }
            guard decision.isAllowed else { throw Self.refused(decision, .note) }
            let guardian = guardEdit(clientName) { db in
                [try Queries.mcpContainerOf(block: first, db), try Queries.mcpContainerOf(block: second, db)]
            }
            let label = Operations.MCPWriteAct.merge.undoLabel(client: clientName)
            let result: Operations.MCPMergeResult
            var answer: [String: Any]
            switch form {
            case .preset(.all):
                result = try ops.mergeBlocks(first, second, undoLabel: label, guardedBy: guardian)
                answer = ["carried": result.carried]
            case .preset(.shown):
                let measure = try database.read { db in try Self.mergeMeasure(db, first, second) }
                result = try ops.mergeBlocks(
                    first, second, arranging: .shownOnly, measured: measure, undoLabel: label, guardedBy: guardian)
                answer = ["paired": result.paired, "carried": result.carried, "stayed_behind": result.stayedBehind]
            case .byHand(let entries, let carries):
                let measure = try database.read { db in try Self.mergeMeasure(db, first, second) }
                let pairings = try Self.mergePairings(entries, carries: carries, measure: measure)
                result = try ops.mergeBlocks(
                    first, second, arranging: .byHand(pairings: pairings, carries: carries), measured: measure,
                    undoLabel: label, guardedBy: guardian)
                answer = ["paired": result.paired, "carried": result.carried, "stayed_behind": result.stayedBehind]
            }
            answer["note_id"] = noteID
            answer["block_id"] = result.blockID
            return (answer, MCPWriteReceipt(
                clientName: clientName, act: .merge, targetID: noteID, targetTitle: title,
                show: .note(noteID: noteID, blockID: result.blockID, select: nil)))
        }
    }

    /// The second block's note at the edit rung, as the act's guard decides
    /// it (`guardEdit`): a block placed in no live note decides on no note.
    /// Never consumed here — the guard spends inside the act's transaction.
    static func decideSecondBlock(_ db: Database, _ second: String, clientName: String) throws -> MCPGrantRule.Decision {
        MCPGrantAuthority.decide(
            try MCPGrantAuthority.standing(db, clientName: clientName),
            note: try Queries.mcpNoteFacts(db, noteID: try Queries.mcpContainerOf(block: second, db) ?? ""),
            rung: .edit, consumes: true)
    }

    /// Both blocks' live active fans and the take each shows, as one read.
    static func mergeMeasure(_ db: Database, _ first: String, _ second: String) throws -> Operations.MCPMergeMeasure {
        Operations.MCPMergeMeasure(
            firstFan: try Queries.liveActiveFan(db, blockID: first),
            secondFan: try Queries.liveActiveFan(db, blockID: second),
            firstShownID: try Queries.shownTake(db, blockID: first)?.id,
            secondShownID: try Queries.shownTake(db, blockID: second)?.id)
    }

    /// Each named take judged by membership in its named block's live active
    /// fan alone (a carry's, either block's) — every refusal here a fact of
    /// two blocks the client was just allowed, in its entry's words.
    static func mergePairings(
        _ entries: [MergeEntry], carries: [String], measure: Operations.MCPMergeMeasure
    ) throws -> [Operations.MergePairing] {
        let firstTakes = Set(measure.firstFan.map(\.id)), secondTakes = Set(measure.secondFan.map(\.id))
        for (index, entry) in entries.enumerated() {
            guard firstTakes.contains(entry.firstTakeID) else {
                throw ArgumentFailure(message: mergeNotATakeWords("pairings[\(index)].first_take_id", "the first block's"))
            }
            guard secondTakes.contains(entry.secondTakeID) else {
                throw ArgumentFailure(message: mergeNotATakeWords(
                    "pairings[\(index)].second_take_id", "the second block's"))
            }
        }
        for (index, id) in carries.enumerated() where !firstTakes.contains(id) && !secondTakes.contains(id) {
            throw ArgumentFailure(message: mergeNotATakeWords("carry_take_ids[\(index)]", "the two blocks'"))
        }
        return entries.map { .init(firstVariantID: $0.firstTakeID, secondVariantID: $0.secondTakeID, join: $0.join) }
    }
}
