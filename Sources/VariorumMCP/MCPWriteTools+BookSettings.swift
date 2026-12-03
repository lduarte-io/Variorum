import Foundation
import GRDB
import MCP
import VariorumCore

/// **A book's settings and pins on the wire** (`notes/plans/vx-1168-execution-plan.md`).
/// Thin projections of `Operations+MCPBookSettings`, each decided at
/// EDIT by the standing two decisions: the snapshot speaks the refusal and
/// raises the just-in-time ask, then the act's guard re-decides inside its own
/// transaction and spends any once grant there.
///
/// - `set_word_target` — a NOTE's target at edit on the note (`onNote`); a
///   BOOK's word target and note cap at edit on the book (`onBook`). A target
///   and a cap change no decision of the grant rule: they are no fence key and
///   no membership.
/// - `pin_note_in_book` — a book's order: the book AND the note at edit,
///   `move_note_in_book`'s decision and guard. A pin is no membership, so no
///   decision moves.
///
/// A gathering the client can read hears its own sentence on both (neither has
/// a gathering form); anything unreachable answers the one not-shared shape.
extension MCPWriteTools {
    enum BookSettingsJob: Sendable {
        /// `set_word_target`'s note form: the target, or nil to clear it.
        case noteWordTarget(noteID: String, words: Int?)
        /// Its book form: for each column nil leaves it as it is, `.some(nil)`
        /// clears it.
        case bookExtent(bookID: String, words: Int??, maxNotes: Int??)
        case pinNote(bookID: String, noteID: String, pinned: Bool)

        var tool: String {
            switch self {
            case .noteWordTarget, .bookExtent: MCPToolCatalog.setWordTarget.name
            case .pinNote: MCPToolCatalog.pinNoteInBook.name
            }
        }

        /// A target, a cap and a pin are a note's or a book's columns — no
        /// take's text read, rewritten, copied, frozen or tombstoned.
        var flushesHerEditorFirst: Bool { false }
    }

    // MARK: - The wire's own sentences

    static func extentValueWords(_ key: String) -> String {
        "\(key) must be a whole number of 1 or more, or null to clear it."
    }

    static let noteWordsRequiredWords =
        "words is required with note_id: the note's word target, a whole number of 1 or more, or null to clear it."

    static let capOnANoteWords =
        "max_notes is a book's note cap \u{2014} pass book_id for it; a note takes words only."

    static let bookExtentRequiredWords =
        "Pass words, max_notes or both with book_id \u{2014} each a whole number of 1 or more, or null to clear it."

    /// A readable GATHERING named on `set_word_target` (her ops refuse a
    /// gathering's extent value; a gathering has neither).
    static func gatheringExtentWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That"
        return "\(named) is a gathering \u{2014} it shows the notes its rule matches and holds none of its own, "
            + "so it has no word target and no note cap."
    }

    // MARK: - Arguments (parsed BEFORE the executor)

    func parseBookSettings(_ name: String, _ args: [String: Value]) throws -> BookSettingsJob? {
        switch name {
        case MCPToolCatalog.setWordTarget.name:
            let words = try extentValue(args, "words")
            let cap = try extentValue(args, "max_notes")
            switch (try optionalString(args, "note_id"), try optionalString(args, "book_id")) {
            case (let noteID?, nil):
                guard cap == nil else { throw ArgumentFailure(message: Self.capOnANoteWords) }
                guard case .some(let target) = words else { throw ArgumentFailure(message: Self.noteWordsRequiredWords) }
                return .noteWordTarget(noteID: noteID, words: target)
            case (nil, let bookID?):
                guard words != nil || cap != nil else { throw ArgumentFailure(message: Self.bookExtentRequiredWords) }
                return .bookExtent(bookID: bookID, words: words, maxNotes: cap)
            case (.some, .some): throw ArgumentFailure(message: "Pass note_id or book_id, not both.")
            case (nil, nil): throw ArgumentFailure(message: "Pass note_id (a note) or book_id (a book).")
            }
        case MCPToolCatalog.pinNoteInBook.name:
            var pinned = true
            if let value = args["pinned"], value != .null {
                guard let flag = value.boolValue else { throw ArgumentFailure(message: "pinned must be true or false.") }
                pinned = flag
            }
            return .pinNote(
                bookID: try requiredString(args, "book_id"), noteID: try requiredString(args, "note_id"), pinned: pinned)
        default:
            return nil
        }
    }

    /// An extent argument: absent (nil — leave the column), null (`.some(nil)`
    /// — clear it), or a whole number of 1 or more. A value below the floor
    /// refuses here, before any decision; a whole-valued double is taken (the
    /// `lane_index` parse's tolerance).
    private func extentValue(_ args: [String: Value], _ key: String) throws -> Int?? {
        guard let value = args[key] else { return .none }
        if value == .null { return .some(nil) }
        var number = value.intValue
        if number == nil, case .double(let double) = value, double.rounded() == double, abs(double) < 1e15 {
            number = Int(double)
        }
        guard let number, number >= 1 else { throw ArgumentFailure(message: Self.extentValueWords(key)) }
        return .some(number)
    }

    // MARK: - The serial body

    func performBookSettings(
        _ settings: BookSettingsJob, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let label = { (act: Operations.MCPWriteAct) in act.undoLabel(client: clientName) }
        switch settings {
        case .noteWordTarget(let noteID, let words):
            return try onNote(noteID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { title in
                let result = try ops.setNoteWordTargetForClient(
                    noteID, wordTarget: words, undoLabel: label(.noteWordTarget),
                    guardedBy: guardEdit(clientName) { _ in [noteID] })
                return (["note_id": noteID, "word_target": Self.nullable(result.wordTarget), "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: .noteWordTarget, targetID: noteID,
                                              targetTitle: title, detail: result.wordTarget.map(String.init),
                                              show: .note(noteID: noteID, blockID: nil, select: nil))
                            : nil)
            }

        case .bookExtent(let bookID, let words, let cap):
            if let gathering = try readableGathering(bookID, clientName: clientName) {
                try log(clientName, job.tool, "book", bookID, gathering, allowed: false)
                return .failure(Refused(outcome: Outcome(text: Self.gatheringExtentWords(gathering), isError: true)))
            }
            return try onBook(bookID, rung: .edit, job: job, clientName: clientName, spendsAfter: false) { name in
                let result = try ops.setBookExtentForClient(
                    bookID, wordTarget: words, maxNotes: cap, undoLabel: label(.bookExtent),
                    guardedBy: guardBooks(clientName, .edit) { _ in [bookID] })
                return (["book_id": bookID, "word_target": Self.nullable(result.wordTarget),
                         "max_notes": Self.nullable(result.maxNotes), "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: .bookExtent, targetID: bookID,
                                              targetTitle: name, show: .book(bookID: bookID, sectionID: nil))
                            : nil)
            }

        case .pinNote(let bookID, let noteID, let pinned):
            if let gathering = try readableGathering(bookID, clientName: clientName) {
                try log(clientName, job.tool, "book", bookID, gathering, allowed: false)
                return .failure(Refused(outcome: Outcome(text: Self.gatheringWords(gathering), isError: true)))
            }
            return try noteIntoBook(noteID, bookID, job: job, clientName: clientName, rung: .edit,
                                    spendsAfter: false, logsOnBook: true) { title, bookName in
                let act: Operations.MCPWriteAct = pinned ? .pin : .unpin
                let result: Operations.MCPMembershipPin
                do {
                    result = try ops.setMembershipPinnedForClient(
                        noteID, in: bookID, pinned: pinned, undoLabel: label(act),
                        guardedBy: guardBookAndNote(clientName, bookID: bookID, noteID: noteID, rung: .edit))
                } catch OperationError.postNotInReading {
                    throw Refused(outcome: Outcome(text: Self.notInBookWords, isError: true))
                }
                // The receipt is keyed on the BOOK (a pin is its order, as a
                // move in it is), its detail the note.
                return (["note_id": noteID, "book_id": bookID, "pinned": pinned, "changed": result.changed],
                        result.changed
                            ? MCPWriteReceipt(clientName: clientName, act: act, targetID: bookID,
                                              targetTitle: bookName, detail: title,
                                              show: .book(bookID: bookID, sectionID: nil))
                            : nil)
            }
        }
    }

    /// A stored value or JSON null, as the answers spell "none".
    private static func nullable(_ value: Int?) -> Any {
        value.map { $0 as Any } ?? NSNull()
    }
}

/// **The receipt details a book's settings carry** — one spelling, written by
/// the wire and read by her receipt line (`MCPReceiptCopy`).
public enum MCPBookSettingDetail {
    /// The journal setting: which way the trait went, and whether the act also
    /// sorted the book by entry date, newest first.
    public static let journalOn = "on"
    public static let journalOnSorted = "on, sorted"
    public static let journalOff = "off"
    /// The hide-owned setting: hidden or shown (no detail: as the app does).
    public static let hidesOwned = "hide"
    public static let showsOwned = "show"
}
