import Foundation
import GRDB
import MCP
import VariorumCore

/// **`duplicate_book` — her Duplicate Book… on the wire**
/// (`notes/plans/vx-1168-execution-plan.md`, A-1168-8). A thin
/// projection of `Operations.duplicateReadingForClient` (her body, one
/// transaction, ONE client-named undo entry where her door has none).
///
/// **Reach: READ on the book + WRITE NEW on its wing** (`duplicate_note`'s
/// two-sided decision): the new book is born in the source's wing, so the wing
/// is where it lands — a client holding write new on a book alone hears the
/// wing's refusal and the wing's ask. A gathering the client can read hears
/// its own sentence first; a fenced book is reached by no grant, so it answers
/// the one not-shared shape. The snapshot decides the book, then the wing; the
/// act's guard decides both again on one standing read inside its own
/// transaction and spends the once grants of both sides there as one.
///
/// **Plain:** her shallow duplicate whole — every member rides, hidden ones
/// included; nothing is copied, so each note keeps its own fence. **With
/// copies:** a member is copied only where `duplicate_note` would
/// copy it — readable to this client, decided on the act's own standing, and
/// not fenced; every other member is left out of the new book, neither copied
/// nor pointed at. The copies' tags ride as her deep duplicate's do: rows,
/// never an applying act, so no book hears a copy.
///
/// **No write widens reach.** The new book carries no grant; a plain
/// duplicate points at notes whose fences are their own, and a duplicate with
/// copies copies only what this client could already read, into the wing it
/// already writes in.
///
/// **The answer** names only what this client can read, beside
/// `beyond_reach` — whose sentence on a duplicate with copies says, whether or
/// not anything stayed out, that notes beyond reach were not copied, so the
/// answer is the same in a store with a hidden member as in one without. HER
/// side says exactly what happened: the receipt and the Activity line count
/// the members left out (`MCPDuplicateBookActivity`). P1: the decisions ∝ one
/// book and one wing; the act and its answer ∝ the book's members.
extension MCPWriteTools {
    /// The answer's list cap (the door's 200 — `bookMoveListCap`'s precedent).
    static let duplicateBookListCap = 200

    /// A gathering the client can read, named on `duplicate_book`.
    static func gatheringDuplicateWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That"
        return "\(named) is a gathering \u{2014} it shows the notes its rule matches and holds none of its own, "
            + "so it isn't duplicated: create_gathering with its rule makes another."
    }

    /// Her op's `ownedBookDuplicatesDeep`, said for the wire's argument.
    static let ownedBookDuplicateWords =
        "This book owns its notes, so a duplicate has to carry copies of them \u{2014} call duplicate_book again "
        + "with with_copies: true."

    /// The fixed sentence every duplicate with copies answers.
    static let beyondReachNotCopiedWords = "Notes beyond your reach, if any, were not copied."

    // MARK: - The parse

    func parseDuplicateBook(_ args: [String: Value]) throws -> Job {
        let bookID = try requiredString(args, "book_id")
        let name = try requiredText(args, "name")
        var withCopies = false
        if let value = args["with_copies"], value != .null {
            guard let bool = value.boolValue else { throw ArgumentFailure(message: "with_copies must be true or false.") }
            withCopies = bool
        }
        return .duplicateBook(bookID: bookID, name: name, withCopies: withCopies)
    }

    // MARK: - The serial body

    func performDuplicateBook(
        bookID: String, name: String, withCopies: Bool, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        if let gathering = try readableGathering(bookID, clientName: clientName) {
            try log(clientName, job.tool, "book", bookID, gathering, allowed: false)
            return .failure(Refused(outcome: Outcome(text: Self.gatheringDuplicateWords(gathering), isError: true)))
        }
        let (standing, facts, bookName) = try database.read { db in
            let facts = try Queries.mcpBookFacts(db, readingID: bookID)
            return (try MCPGrantAuthority.standing(db, clientName: clientName), facts,
                    facts == nil ? nil : try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar))
        }
        let onBook = MCPGrantAuthority.decide(standing, book: facts, rung: .read, consumes: true)
        guard onBook.isAllowed, let facts else {
            try log(clientName, job.tool, "book", bookID, bookName, allowed: false)
            let ask = facts.map { MCPAsk(clientName: clientName, scopeKind: .book, scopeID: bookID,
                                         title: bookName ?? "", rung: .read, fence: $0.fence) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(onBook, .book, standing: standing, ask: ask)))
        }
        let wingID = facts.wingID
        let wingName = try database.read { db in
            try Queries.mcpScopeTitle(db, kind: .wing, id: wingID, calendar: calendar)
        }
        let onWing = MCPGrantAuthority.decideWing(standing, wingID: wingID, rung: .writeNew, consumes: true)
        guard onWing.isAllowed else {
            try log(clientName, job.tool, "wing", wingID, wingName, allowed: false)
            let ask = wingName.map { MCPAsk(clientName: clientName, scopeKind: .wing, scopeID: wingID,
                                            title: $0, rung: .writeNew, fence: nil) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(onWing, .wing, standing: standing, ask: ask)))
        }
        let act: Operations.MCPWriteAct = withCopies ? .bookDuplicateWithCopies : .bookDuplicate
        let authorized = MCPAuthorizedStanding()
        var leftOutLineFailure: MCPActivityLogFailure?
        // A landed act is logged on the SOURCE book (the id the client sent);
        // its receipt is keyed on the NEW book, so the line logs its own title.
        let result = try land(job, clientName: clientName, kind: "book", id: bookID, title: bookName,
                              logsReceiptTitle: false) {
            let made: Operations.MCPBookDuplicate
            do {
                made = try ops.duplicateReadingForClient(
                    bookID, name: name, deep: withCopies,
                    keeping: withCopies ? Self.copyable(authorized) : nil,
                    namesCountedBy: Self.readableBooks(authorized), undoLabel: act.undoLabel(client: clientName),
                    guardedBy: guardDuplicateBook(clientName, bookID: bookID, authorized: authorized))
            } catch OperationError.ownedBookDuplicatesDeep {
                throw Refused(outcome: Outcome(text: Self.ownedBookDuplicateWords, isError: true))
            }
            let book = made.duplicate.reading
            let reach = Self.readReach(authorized.value ?? standing)
            var answer: [String: Any] = [
                "book_id": book.id, "source_book_id": bookID, "name": book.name, "wing_id": wingID,
                "with_copies": withCopies,
                Self.beyondReachKey: withCopies ? Self.beyondReachNotCopiedWords : Self.beyondReachNotesListedWords,
            ]
            let (listed, copies) = try database.read { db in
                (try made.memberIDs.filter { try reach(db, .note($0)) },
                 try made.duplicate.copied.filter { try reach(db, .note($0.copyID)) })
            }
            if withCopies {
                answer["copies"] = copies.prefix(Self.duplicateBookListCap).map {
                    ["note_id": $0.copyID, "source_note_id": $0.originalID]
                }
                answer["copy_count"] = copies.count
                // HER Activity's own line for this act: the new book, and how
                // many members stayed out. Written on every duplicate with
                // copies, so the log's shape never depends on what the client
                // cannot reach; `list_my_activity` never lists it. The act has
                // landed, so a failure writing it is hers to hear, never the
                // client's (VX-775, below).
                do {
                    try log(clientName, MCPDuplicateBookActivity.copiesAct(leftOut: made.leftOut), "book", book.id,
                            book.name, allowed: true)
                } catch {
                    leftOutLineFailure = MCPActivityLogFailure(
                        clientName: clientName, tool: job.tool, unrecorded: 1, storeWords: MCPStoreFailure(error)?.detail)
                }
            } else {
                answer["note_ids"] = Array(listed.prefix(Self.duplicateBookListCap))
                answer["note_count"] = listed.count
            }
            return (answer, MCPWriteReceipt(
                clientName: clientName, act: act, targetID: book.id, targetTitle: book.name, detail: bookName,
                count: withCopies ? made.leftOut : 1, show: .book(bookID: book.id, sectionID: nil)))
        }
        // VX-775: a failed line of hers rides the landed call's one failure
        // signal, as `land`'s own does — ONE act unrecorded whichever of its two
        // lines failed (`land`'s failure, when its line failed too, stands).
        guard case .success(let landed) = result, landed.activityLogFailure == nil, let leftOutLineFailure else {
            return result
        }
        return .success(Landed(answer: landed.answer, receipts: landed.receipts, activityLogFailure: leftOutLineFailure))
    }

    /// The act's guard: the book at READ and its wing at WRITE NEW, decided
    /// again on ONE standing read inside the act's transaction; that standing
    /// is kept for the member filter (decided before the once grants it
    /// authorized are spent), then the once grants of both sides are stamped
    /// as one union. A refusal rolls the whole transaction back.
    func guardDuplicateBook(
        _ clientName: String, bookID: String, authorized: MCPAuthorizedStanding
    ) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let facts = try Queries.mcpBookFacts(db, readingID: bookID)
            let onBook = MCPGrantAuthority.decide(standing, book: facts, rung: .read, consumes: true)
            guard case .allow(let bookGrant, let spendBook) = onBook, let facts else {
                throw Self.refused(onBook, .book)
            }
            let onWing = MCPGrantAuthority.decideWing(standing, wingID: facts.wingID, rung: .writeNew, consumes: true)
            guard case .allow(let wingGrant, let spendWing) = onWing else { throw Self.refused(onWing, .wing) }
            authorized.value = standing
            let spend = Set([spendBook ? bookGrant : nil, spendWing ? wingGrant : nil].compactMap { $0 })
            for grantID in spend.sorted() { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }

    /// `rename_book`'s name predicate (VX-259, VX-816 — a reading counts only
    /// while this client can READ it), decided on the standing the act's guard
    /// authorized, so a reading the client reads through a once grant the act
    /// spent still counts.
    static func readableBooks(_ authorized: MCPAuthorizedStanding) -> Operations.BookNameReach {
        { db, readingID in
            guard let standing = authorized.value else { return true }
            return MCPGrantAuthority.decide(
                standing, reading: try MCPGrantAuthority.readPlace(db, readingID: readingID)
            ).isAllowed
        }
    }

    /// The member rule with copies — `duplicate_note`'s: a member is copied only
    /// where this client can READ it on the act's own standing (never
    /// consuming) and it is not fenced (a copy would shed the fence).
    static func copyable(_ authorized: MCPAuthorizedStanding) -> Operations.DuplicateMemberFilter {
        { db, postID in
            guard let standing = authorized.value else { return false }
            let facts = try Queries.mcpNoteFacts(db, noteID: postID)
            return MCPGrantAuthority.decide(standing, note: facts, rung: .read, consumes: false).isAllowed
                && facts?.fence == nil
        }
    }
}

/// The standing an act's guard decided on, kept before any once grant it spends
/// for what reads it after the guard: `duplicate_book`'s member filter and name
/// predicate in the same transaction, and the restores' answers.
final class MCPAuthorizedStanding: @unchecked Sendable {
    private let lock = NSLock()
    private var standing: MCPGrantAuthority.Standing?

    var value: MCPGrantAuthority.Standing? {
        get { lock.withLock { standing } }
        set { lock.withLock { standing = newValue } }
    }
}

/// **HER Activity's line for a duplicate with copies** — its own row, written
/// beside the act's own on every duplicate with copies: the new book, and in
/// the act's name how many of the source's members were left out. Never a
/// catalog tool's name, so `list_my_activity` never lists it (the client's
/// answer stays a function of its reach); the Mac's `MCPPaneCopy` words it.
public enum MCPDuplicateBookActivity {
    /// The row's act: the prefix, then `:N` when N members were left out.
    public static let copiesActPrefix = "duplicate_book_copies"

    public static func copiesAct(leftOut: Int) -> String {
        leftOut > 0 ? "\(copiesActPrefix):\(leftOut)" : copiesActPrefix
    }

    /// How many members the row says were left out; nil for any other act.
    public static func leftOut(inAct act: String) -> Int? {
        if act == copiesActPrefix { return 0 }
        guard act.hasPrefix(copiesActPrefix + ":"),
              let count = Int(act.dropFirst(copiesActPrefix.count + 1)), count > 0
        else { return nil }
        return count
    }
}
