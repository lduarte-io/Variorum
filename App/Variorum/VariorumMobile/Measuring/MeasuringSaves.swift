//
//  MeasuringSaves.swift
//  VariorumMobile
//
//  VM-297 — EACH SAVE: which take, what it was built on, what it writes, why it
//  ran, and how it ended. This file is compiled into the measuring build only
//  (`MEASURING_BUILD`, the phone target's Debug configuration on the measuring
//  branch).
//
//  The note's one save coordinator asks the record for the open visits whose
//  editor holds that very coordinator, so another note's save finds none and a save
//  typed in the takes sheet finds its note's. The coordinator is not told why it is
//  flushed: the pause has a place of its own in the code, a leaving is known to the
//  recorder, and of anything else the record says no more than that it was a door or
//  another caller. (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2 item 10.)
//

#if MEASURING_BUILD

import Foundation

// MARK: - A take's text as a line tells it

/// The one rule for a take's text, wherever a line of the library's side has one. On a short note the text itself, up to
/// `MeasuringText.longestWhole`. On a long note, or past that length, its length, a checksum and the part that differs
/// from the text it is held against.
nonisolated struct MeasuringTold: Equatable, Sendable {
    enum Change: Equatable, Sendable {
        /// There was nothing to hold it against.
        case notHeldAgainstAnother
        case same
        case part(MeasuringPage.Difference)
    }

    let length: Int
    /// The text itself, where the rule tells it whole; else nil, and the two below are told in its place.
    let whole: String?
    let checksum: String?
    let change: Change

    init(_ text: String, against other: String? = nil, onALongNote isLong: Bool) {
        let mine = text as NSString
        length = mine.length
        guard isLong || length > MeasuringText.longestWhole else {
            whole = text
            checksum = nil
            change = .notHeldAgainstAnother
            return
        }
        whole = nil
        checksum = MeasuringPage.checksum(of: mine, in: NSRange(location: 0, length: length))
        guard let other else {
            change = .notHeldAgainstAnother
            return
        }
        if let difference = MeasuringPage.difference(from: other as NSString, to: mine) {
            change = .part(difference)
        } else {
            change = .same
        }
    }

    var words: String {
        if let whole { return whole.debugDescription }
        let itself = "a text \(length) long, checksum \(checksum ?? "none")"
        switch change {
        case .notHeldAgainstAnother: return itself
        case .same: return "\(itself), the same as before"
        case .part(let difference): return "\(itself), changed \(MeasuringWords.told(difference))"
        }
    }
}

// MARK: - Why a save ran

nonisolated enum MeasuringSaveReason: Equatable, Sendable {
    case pause
    case leaving
    case door

    /// `batch`: which of its coordinator's batches the save is in. `pause`: the batch the pause last asked for, nil when
    /// it never ran out. A batch the pause asked for is the pause's, whatever else was then under way.
    static func of(batch: Int, pause: Int?, isLeaving: Bool) -> MeasuringSaveReason {
        if batch == pause { return .pause }
        return isLeaving ? .leaving : .door
    }

    var words: String {
        switch self {
        case .pause: "the pause"
        case .leaving: "the note is being left"
        case .door: "a door or another caller"
        }
    }
}

// MARK: - What the lines hold

nonisolated struct MeasuringSaveAsked: Sendable {
    let number: Int
    let take: String
    /// nil when neither the page nor the fans name the take.
    let block: String?
    /// nil when the caller gave none.
    let expected: MeasuringTold?
    let text: MeasuringTold
    let cost: Int
    let reason: MeasuringSaveReason
    /// The visits whose editors hold this one coordinator, when there is more than one.
    let sharedBy: [Int]
}

nonisolated struct MeasuringSaveEnded: Sendable {
    let number: Int
    let take: String
    /// The app's own sentence for the refusal; nil when it landed.
    let refusal: String?
    let took: UInt64
}

/// One take of a cross-block edit, as it stands where the edit is taken up.
nonisolated struct MeasuringEdge: Sendable {
    let block: String
    let take: String
    let expected: MeasuringTold
    let text: MeasuringTold
    let cost: Int

    var words: String {
        "take \(take) of block \(block) expects \(expected.words) and is to read \(text.words), cost \(cost)"
    }
}

/// A block the library made of a paragraph of the open tail.
nonisolated struct MeasuringMade: Sendable {
    let block: String
    let take: String
    let text: MeasuringTold
}

nonisolated extension MeasuringSaveAsked {
    var words: String {
        var cells = [
            "take \(take) of block \(block ?? "unknown")",
            "expects \(expected?.words ?? "nothing: the caller gave no text")",
            "writes \(text.words)",
            "cost \(cost)",
            "why: \(reason.words)",
        ]
        if sharedBy.count > 1 {
            cells.append("visits \(sharedBy.map(String.init).joined(separator: " and ")) hold this one save coordinator, "
                + "and each has this line")
        }
        return cells.joined(separator: " · ")
    }
}

nonisolated extension MeasuringSaveEnded {
    var words: String {
        let how = refusal.map { "REFUSED: \($0.debugDescription)" } ?? "landed"
        return "\(how) · take \(take) · answered \(MeasuringWords.milliseconds(took)) after the asking"
    }
}

// MARK: - An ask under way

/// One ask of the library that the record follows, from the main actor's line before the runner's turn to its line after.
/// Whoever made the ask holds it until the runner has answered.
@MainActor
final class MeasuringLibraryAsk {
    private let asked: UInt64
    private let clock: () -> UInt64
    private let tell: @MainActor (_ refusal: String?, _ took: UInt64) -> Void

    init(clock: @escaping () -> UInt64, tell: @escaping @MainActor (_ refusal: String?, _ took: UInt64) -> Void) {
        asked = clock()
        self.clock = clock
        self.tell = tell
    }

    func landed() { tell(nil, clock() - asked) }

    /// The refusal in the words the phone's own faces have for it. The error itself goes nowhere: neither into a line nor,
    /// a second time, into the system's log.
    func refused(_ error: any Error) {
        tell(OpsRefusalCopy.words(for: error, roads: .phone) ?? OpsRefusalCopy.unexpectedFailure, clock() - asked)
    }
}

#endif
