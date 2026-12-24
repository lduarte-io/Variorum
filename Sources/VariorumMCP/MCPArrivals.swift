import Foundation
import GRDB
import VariorumCore

/// **WHY A WAITING NOTE WAITS, on the wire** — `list_arrivals`' `why`: what her
/// review's row says (`ArrivalProvenance`), in the stored words. A row with no
/// readable cause (one older than the stamp, or a malformed value) has none, and
/// neither has one whose cause this build does not know (A-1169-10): `kind` is an
/// open string, a later version's word may speak of a book beyond reach, and her own
/// row says nothing for it either.
///
/// **A cause that speaks of ANOTHER book is said only while a book this client can
/// read explains it** (R-825, A-1169-9): said of a note whose other book is beyond
/// reach, it would tell the client that a book it cannot see has the note — the fact
/// A-809-4 keeps unsaid in `add_note_to_book`'s refusal. Such a row then carries no
/// `why`, the bytes a row older than the stamp has. What the absence can still tell a
/// client — on a row that began waiting since, that a book beyond its reach may be the
/// reason, never which — is `notes/mcp-invisibility-residuals.md`'s entry 7. The rulings:
/// `notes/plans/vx-1169-execution-plan.md`.
enum MCPArrivals {
    /// The row's `why`, nil when there is none to give. `readsBook` is the one rule's
    /// answer for a book, never spending. ∝ the note's memberships, and only for a
    /// cause that speaks of another book.
    static func why(
        _ db: Database, _ arrival: Queries.BookArrival, bookID: String, readsBook: (String) throws -> Bool
    ) throws -> [String: Any]? {
        guard let provenance = arrival.provenance, let kind = provenance.knownKind,
              try isExplained(db, kind, postID: arrival.postID, bookID: bookID, readsBook: readsBook)
        else { return nil }
        var why: [String: Any] = ["kind": kind.rawValue]
        if let client = provenance.client, !client.isEmpty { why["client"] = client }
        if let reason = provenance.reason, !reason.isEmpty { why["reason"] = reason }
        // A tagged cause's tag by its path now, else the path it had (`bookArrivals`
        // resolves both, for that cause alone); one no row names is left out.
        if let path = arrival.tagPath {
            why["tag"] = path
        } else if let path = arrival.deletedTagPath {
            why["tag"] = path
            why["tag_deleted"] = true
        }
        // Which resume, where this build knows the word: an open string, as `kind` is.
        if kind == .catchup, let after = provenance.after.flatMap(ArrivalProvenance.CatchUpCause.init(rawValue:)) {
            why["after"] = after.rawValue
        }
        return why
    }

    /// Whether this client may hear the cause: always, but for the three that speak of
    /// another book.
    ///
    /// Ownership (`owned_elsewhere`, `journal_filing`) keeps a note out of a book in two
    /// ways: another book owns the note, or the book asked about owns its notes and the
    /// note stands in another. That is the ownership consult's one table, so it is asked
    /// again over the readable books alone, as `add_note_to_book`'s refusal asks it
    /// (`ownershipRefusalWithinReach`). `wing_mend` says the note lives with another book
    /// now: a readable one must hold it.
    private static func isExplained(
        _ db: Database, _ kind: ArrivalProvenance.Kind, postID: String, bookID: String,
        readsBook: (String) throws -> Bool
    ) throws -> Bool {
        func readable() throws -> [Queries.NoteMembership] {
            try Queries.noteMemberships(db, postID: postID, excluding: bookID).filter { try readsBook($0.book.id) }
        }
        switch kind {
        case .proposed, .ruleEdit, .backfill, .catchup, .tagged, .starred:
            return true
        case .wingMend:
            return try !readable().isEmpty
        case .ownedElsewhere, .journalFiling:
            let others = try readable()
            return OwnershipDecision.verdict(
                targetOwned: try Queries.reading(db, id: bookID)?.owned ?? false,
                note: .init(memberedElsewhere: !others.isEmpty, ownedElsewhere: others.contains { $0.owned })) != .add
        }
    }
}

extension MCPReadTools {
    /// A gathering the client can READ, asked what waits at its Arrivals: it holds no
    /// notes of its own, so nothing ever does (one beyond reach is the one not-shared
    /// shape).
    static func gatheringArrivalsWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That"
        return "\(named) is a gathering \u{2014} it shows the notes its rule matches and holds none of its own, "
            + "so it has no Arrivals: ask about a book instead."
    }
}
