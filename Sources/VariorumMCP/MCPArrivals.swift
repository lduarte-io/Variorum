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
/// **A cause that speaks of ANOTHER book is said only when a book this client can
/// read explains it** (R-825): "another book owns it" on a note whose owner is
/// beyond reach would tell the client that a book it cannot see holds a claim on
/// the note — the fact A-809-4 keeps unsaid in `add_note_to_book`'s refusal. Such a
/// row then carries no `why` (A-1169-9), the bytes a row older than the stamp has. What
/// the absence can still tell a client — on a row that began waiting since, that a book
/// beyond its reach may be the reason, never which — is
/// `notes/mcp-invisibility-residuals.md`'s entry 7. The rulings:
/// `notes/plans/vx-1169-execution-plan.md`.
enum MCPArrivals {
    /// The row's `why`, nil when there is none to give. `readsBook` is the one rule's
    /// answer for a book, never spending. ∝ the note's memberships, and only for a
    /// cause that speaks of another book.
    static func why(
        _ db: Database, _ arrival: Queries.BookArrival, bookID: String, readsBook: (String) throws -> Bool
    ) throws -> [String: Any]? {
        guard let provenance = arrival.provenance, let kind = provenance.knownKind else { return nil }
        if let claim = anotherBook(kind) {
            let explained = try Queries.noteMemberships(db, postID: arrival.postID, excluding: bookID).contains {
                try (claim == .holds || $0.owned) && readsBook($0.book.id)
            }
            guard explained else { return nil }
        }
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
        if kind == .catchup, let after = provenance.after { why["after"] = after }
        return why
    }

    /// What a cause says of a book other than the one it waits at.
    private enum AnotherBook { case owns, holds }

    private static func anotherBook(_ kind: ArrivalProvenance.Kind) -> AnotherBook? {
        switch kind {
        case .ownedElsewhere, .journalFiling: .owns
        case .wingMend: .holds
        case .proposed, .ruleEdit, .backfill, .catchup, .tagged, .starred: nil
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
