import Foundation
import GRDB
import MCP
import VariorumCore

/// **`divide_block`'s two forms** (R-1166-3) — her divide sheet's presets and
/// its per-take placement, a thin projection of `Operations.divideBlock(_:
/// arranging:…)`, decided twice as every edit-rung act is
/// (`MCPWriteTools+Edit`'s header):
///
/// - **the shown take cut**: `second_half_starts_with` locates the cut in the
///   block's shown take, and `takes` says where its other takes go — `top` (the
///   default: a call without `takes` is the call it always was), `bottom`, or
///   `both`;
/// - **each take placed** (`cuts`): an entry cuts its take where ITS quoted
///   words begin, or sends it whole to one block; a take not named stays with
///   the original block.
///
/// Every `second_half_starts_with` counts by ONE rule, the tool's own
/// (`cutOccurrence`, P-1166-8). The texts are measured inside the call's serial
/// body after the decision and after her pending typing has landed, read in one
/// snapshot with the block's fan, and the act re-checks that fan inside its own
/// transaction (`measuredFan`). The cut falls exactly where the words begin —
/// no snapping (P-1166-3).
extension MCPWriteTools {
    enum DividePreset: String, Sendable, Equatable {
        case top, bottom, both
    }

    /// One `cuts` entry: a take, cut where its quoted words begin, or sent
    /// whole to one block.
    struct DivideEntry: Sendable, Equatable {
        enum Placement: Sendable, Hashable {
            case cut(String)
            case wholeOnFirst
            case wholeOnSecond
        }

        let takeID: String
        let placement: Placement
    }

    enum DivideForm: Sendable, Equatable {
        case shown(secondHalfStartsWith: String, takes: DividePreset)
        case perTake([DivideEntry])
    }

    // MARK: - The words (one family; drafted for her wording pass)

    static let divideMixedFormWords =
        "Pass cuts, or second_half_starts_with (with takes), not both: second_half_starts_with cuts the block's "
        + "shown take; cuts places each take you name."
    static let divideTakesWords = "takes must be \"top\", \"bottom\" or \"both\"."
    static let divideNoEntriesWords =
        "cuts needs at least one entry: {take_id, second_half_starts_with} or {take_id, whole_on}."

    static func divideCapWords(_ count: Int) -> String {
        "cuts holds at most \(listCap) entries (this call named \(count))."
    }

    static func divideEntryShapeWords(_ path: String) -> String {
        "\(path) must be an object: {take_id, second_half_starts_with} or {take_id, whole_on}."
    }

    static func divideEntryBothWords(_ path: String) -> String {
        "\(path) gives both second_half_starts_with and whole_on — an entry either cuts its take or sends it whole."
    }

    static func divideEntryNeitherWords(_ path: String) -> String {
        "\(path) needs second_half_starts_with (where its take is cut) or whole_on (\"first\" or \"second\": the "
            + "block it goes to whole)."
    }

    static func divideWholeOnWords(_ path: String) -> String { "\(path).whole_on must be \"first\" or \"second\"." }

    static func divideBlankLocatorWords(_ path: String) -> String {
        "\(path).second_half_starts_with can't be blank: the words the second block begins with, quoted as they "
            + "stand in the take."
    }

    static func divideTwiceWords(_ path: String, _ earlier: String) -> String {
        "\(path).take_id names the same take as \(earlier) — each take goes in one entry."
    }

    static func divideOneSideWords(_ side: String) -> String {
        "Every entry in cuts sends its take whole to the \(side) block, so the other block would have no take — "
            + "cut at least one take (second_half_starts_with), or send one whole to the other block."
    }

    static func divideNotATakeWords(_ path: String) -> String {
        "\(path).take_id isn't one of this block's takes — each entry names one of its takes, as read_note with "
            + "with_ids: true lists them. Nothing was written."
    }

    static func divideEmptyTakeWords(_ path: String) -> String {
        "\(path) names an empty take — it has no words to send to either block. Leave it out: a take not named "
            + "stays with the original block. Nothing was written."
    }

    static func divideEntryNowhereWords(_ path: String) -> String {
        "\(path).second_half_starts_with isn't in that take's text (read_note with with_ids: true gives it). "
            + "Nothing was written."
    }

    static func divideEntrySeveralWords(_ path: String) -> String {
        "\(path).second_half_starts_with appears more than once in that take's text — give more of it. "
            + "Nothing was written."
    }

    static func divideEntryBeginsWords(_ path: String) -> String {
        "\(path).second_half_starts_with begins the take — a cut needs words before it. To send the whole take "
            + "to the second block, use whole_on: \"second\". Nothing was written."
    }

    // MARK: - Arguments (parsed BEFORE the executor)

    /// Every form refusal is said here, before any decision. A call with
    /// neither form is the shown-take form missing its words, and answers as
    /// that call always did.
    func parseDivide(_ args: [String: Value]) throws -> EditJob {
        let blockID = try requiredString(args, "block_id")
        guard let cuts = args["cuts"], cuts != .null else {
            let anchor = try requiredText(args, "second_half_starts_with")
            let preset: DividePreset
            if let takes = try optionalString(args, "takes") {
                guard let parsed = DividePreset(rawValue: takes) else {
                    throw ArgumentFailure(message: Self.divideTakesWords)
                }
                preset = parsed
            } else {
                preset = .top
            }
            return .divide(blockID: blockID, form: .shown(secondHalfStartsWith: anchor, takes: preset))
        }
        let mixed = [args["second_half_starts_with"], args["takes"]].contains { $0 != nil && $0 != .null }
        guard !mixed else { throw ArgumentFailure(message: Self.divideMixedFormWords) }
        guard let items = cuts.arrayValue else { throw ArgumentFailure(message: "cuts must be an array.") }
        guard !items.isEmpty else { throw ArgumentFailure(message: Self.divideNoEntriesWords) }
        guard items.count <= Self.listCap else { throw ArgumentFailure(message: Self.divideCapWords(items.count)) }
        var entries: [DivideEntry] = []
        var named: [String: String] = [:]
        for (index, item) in items.enumerated() {
            let path = "cuts[\(index)]"
            let entry = try Self.divideEntry(item, path: path)
            if let earlier = named[entry.takeID] {
                throw ArgumentFailure(message: Self.divideTwiceWords(path, earlier))
            }
            named[entry.takeID] = path
            entries.append(entry)
        }
        let placements = Set(entries.map(\.placement))
        if placements == [.wholeOnFirst] { throw ArgumentFailure(message: Self.divideOneSideWords("first")) }
        if placements == [.wholeOnSecond] { throw ArgumentFailure(message: Self.divideOneSideWords("second")) }
        return .divide(blockID: blockID, form: .perTake(entries))
    }

    /// One entry's shape, in its path's words.
    private static func divideEntry(_ item: Value, path: String) throws -> DivideEntry {
        guard let object = item.objectValue else { throw ArgumentFailure(message: divideEntryShapeWords(path)) }
        func string(_ key: String) throws -> String? {
            guard let value = object[key], value != .null else { return nil }
            guard let string = value.stringValue else {
                throw ArgumentFailure(message: "\(path).\(key) must be a string.")
            }
            return string
        }
        guard let takeID = try string("take_id"), !takeID.isEmpty else {
            throw ArgumentFailure(message: "\(path).take_id is required.")
        }
        switch (try string("second_half_starts_with"), try string("whole_on")) {
        case (.some, .some):
            throw ArgumentFailure(message: divideEntryBothWords(path))
        case (nil, nil):
            throw ArgumentFailure(message: divideEntryNeitherWords(path))
        case (let anchor?, nil):
            guard !anchor.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw ArgumentFailure(message: divideBlankLocatorWords(path))
            }
            return DivideEntry(takeID: takeID, placement: .cut(anchor))
        case (nil, let side?):
            switch side {
            case "first": return DivideEntry(takeID: takeID, placement: .wholeOnFirst)
            case "second": return DivideEntry(takeID: takeID, placement: .wholeOnSecond)
            default: throw ArgumentFailure(message: divideWholeOnWords(path))
            }
        }
    }

    // MARK: - The serial body

    func performDivide(
        blockID: String, form: DivideForm, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        try onBlock(blockID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { noteID, title in
            // The shown take and the fan, measured in ONE snapshot: every
            // offset below is read in a text here, and the act re-checks this
            // fan inside its own transaction.
            let measured = try database.read { db in
                (try Queries.shownTake(db, blockID: blockID), try Queries.liveActiveFan(db, blockID: blockID))
            }
            guard let shown = measured.0 else {
                throw Refused(outcome: Outcome(text: MCPRefusalCopy.words(.notShared, .note), isError: true))
            }
            let fan = measured.1
            let guardian = guardEdit(clientName) { db in [try Queries.mcpContainerOf(block: blockID, db)] }
            let label = Operations.MCPWriteAct.divide.undoLabel(client: clientName)
            let result: Operations.MCPDivideResult
            var answer: [String: Any]
            switch form {
            case .shown(let anchor, let preset):
                let cut = try Self.cut(in: shown.workingText, before: anchor)
                let others: Operations.MCPDivideArrangement.OtherTakes = switch preset {
                case .top: .onTop
                case .bottom: .below
                case .both: .copiedToBoth
                }
                do {
                    result = try ops.divideBlock(
                        blockID, arranging: .shown(cut: cut, others: others), measuredFan: fan,
                        shownTakeID: shown.id, expectedText: shown.workingText, undoLabel: label,
                        guardedBy: guardian)
                } catch let error as OperationError {
                    guard case .invalidCut(let takeID, _) = error, takeID == shown.id,
                          let words = Self.invalidCutWords(at: cut, in: shown.workingText)
                    else { throw error }
                    throw ArgumentFailure(message: words)
                }
                answer = [:]
                switch preset {
                case .top:
                    answer["kept_on_top"] = result.keptOnTop
                    answer["stayed_behind"] = result.stayedBehind
                case .bottom:
                    answer["kept_below"] = result.keptBelow
                    answer["stayed_behind"] = result.stayedBehind
                case .both:
                    answer["copied_to_both"] = result.copiedToBoth
                }
            case .perTake(let entries):
                let placements = try Self.dividePlacements(entries, fan: fan)
                result = try ops.divideBlock(
                    blockID, arranging: .perTake(placements), measuredFan: fan,
                    shownTakeID: shown.id, expectedText: shown.workingText, undoLabel: label, guardedBy: guardian)
                answer = ["cut": result.cut, "whole_on_first": result.wholeOnFirst,
                          "whole_on_second": result.wholeOnSecond, "stayed_behind": result.stayedBehind]
            }
            answer["note_id"] = noteID
            answer["first_block_id"] = result.firstBlockID
            answer["second_block_id"] = result.secondBlockID
            return (answer, MCPWriteReceipt(
                clientName: clientName, act: .divide, targetID: noteID, targetTitle: title,
                show: .note(noteID: noteID, blockID: result.firstBlockID, select: nil)))
        }
    }

    /// Each entry's placement, measured in its take's text: the take must be
    /// one of the block's live active takes (judged by that membership alone,
    /// so a take anywhere else reads exactly as an id naming nothing), hold
    /// words, and — for a cut — hold its quoted words once, on a character's
    /// edge, with words before them. Every refusal here is a fact of the
    /// block the client was just allowed, in its entry's words.
    static func dividePlacements(
        _ entries: [DivideEntry], fan: [Variant]
    ) throws -> [String: Operations.MCPDivideArrangement.TakeCut] {
        let texts = Dictionary(fan.map { ($0.id, $0.workingText) }, uniquingKeysWith: { first, _ in first })
        var placements: [String: Operations.MCPDivideArrangement.TakeCut] = [:]
        for (index, entry) in entries.enumerated() {
            let path = "cuts[\(index)]"
            guard let text = texts[entry.takeID] else { throw ArgumentFailure(message: divideNotATakeWords(path)) }
            guard !text.isEmpty else { throw ArgumentFailure(message: divideEmptyTakeWords(path)) }
            switch entry.placement {
            case .wholeOnFirst:
                placements[entry.takeID] = .wholeOnFirst
            case .wholeOnSecond:
                placements[entry.takeID] = .wholeOnSecond
            case .cut(let anchor):
                switch cutOccurrence(of: anchor, in: text) {
                case .nowhere:
                    throw ArgumentFailure(message: divideEntryNowhereWords(path))
                case .several:
                    throw ArgumentFailure(message: divideEntrySeveralWords(path))
                case .once(let offset):
                    guard let index = BoundarySnapping.graphemeIndex(atUTF16: offset, in: text) else {
                        throw ArgumentFailure(message: insideACharacterWords(
                            "\(path).second_half_starts_with", edge: "begins"))
                    }
                    guard !text[..<index].allSatisfy(\.isWhitespace) else {
                        throw ArgumentFailure(message: divideEntryBeginsWords(path))
                    }
                    placements[entry.takeID] = .at(offset)
                }
            }
        }
        return placements
    }
}
