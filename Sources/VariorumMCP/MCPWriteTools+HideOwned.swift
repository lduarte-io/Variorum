import Foundation
import GRDB
import MCP
import VariorumCore

/// **`set_hide_owned` — a gathering's Show or Hide Owned Notes, decided on the
/// gathering's whole WING at EDIT** (`notes/plans/vx-1168-execution-plan.md`).
///
/// A gathering grant reaches the notes the gathering assembles, and its
/// assembly composes the owned-elsewhere exclusion while hide-owned is on
/// (`Queries.gatheringMembership`). A client holding only the gathering's own
/// grant could therefore turn hiding off and reach notes it could not reach
/// before. Its WING at edit already reaches every unfenced note in the wing,
/// so a flip there widens nothing: the wing is the decision, never the
/// gathering's own grant.
///
/// The arms, in order:
/// - not a gathering: a BOOK the client can read hears that the setting is a
///   gathering's; anything else is the one not-shared shape, with no ask.
/// - a gathering the client cannot READ: the one not-shared shape, with no ask
///   (a hidden gathering reads as a missing id).
/// - a gathering it can read whose wing it does not hold at edit: one sentence
///   saying why, her ask raised at edit on the WING (`rename_tag`'s way).
/// - the wing at edit: her body (`Operations.setReadingHideOwnedForClient`),
///   the act's guard re-deciding the gathering's CURRENT wing inside its
///   transaction and spending a once wing grant there.
///
/// Every row logs the id the client sent, never the resolved wing, so
/// `list_my_activity` reads hidden and missing alike: a refusal before the act
/// logs it as a `book`; a refusal inside the act (through `land`'s catch) and a
/// landed row log it as the `gathering` — reached only after this call has
/// found the gathering readable.
extension MCPWriteTools {
    /// `hide_owned`: a key the call must carry — true, false or null (null
    /// follows the author's default). Never defaulted.
    func hideOwnedValue(_ args: [String: Value]) throws -> Bool? {
        guard let value = args["hide_owned"] else { throw ArgumentFailure(message: Self.hideOwnedRequiredWords) }
        if value == .null { return nil }
        guard let hide = value.boolValue else {
            throw ArgumentFailure(message: "hide_owned must be true, false or null.")
        }
        return hide
    }

    // MARK: - The sentences (the door's register; plain apostrophes)

    static let hideOwnedRequiredWords =
        "hide_owned is required: true hides notes an owned book holds, false shows them, null follows the "
        + "author's default."

    /// A readable BOOK named on `set_hide_owned`.
    static func hideOwnedOnABookWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That"
        return "\(named) is a book \u{2014} it always shows the notes it holds, so it has no hide-owned setting: "
            + "that is a gathering's."
    }

    /// A readable GATHERING whose wing the client does not hold at edit.
    static func hideOwnedNeedsTheWingWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That gathering"
        return "\(named) shows or hides notes an owned book holds only at edit on its whole wing: a grant on a "
            + "gathering reaches the notes it shows, so changing this under the gathering's own grant would "
            + "widen what that grant reaches."
    }

    // MARK: - The act

    func performHideOwned(
        bookID: String, hide: Bool?, job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let (standing, gathering, book, name, wingName) = try database.read { db in
            let gathering = try Queries.mcpGatheringFacts(db, readingID: bookID)
            let book = gathering == nil ? try Queries.mcpBookFacts(db, readingID: bookID) : nil
            return (try MCPGrantAuthority.standing(db, clientName: clientName), gathering, book,
                    gathering == nil && book == nil
                        ? nil : try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar),
                    try gathering.flatMap { try Queries.mcpScopeTitle(db, kind: .wing, id: $0.wingID, calendar: calendar) })
        }
        let refuse = { (words: String) -> Result<Landed, Refused> in
            .failure(Refused(outcome: Outcome(text: words, isError: true)))
        }
        guard let gathering else {
            try log(clientName, job.tool, "book", bookID, name, allowed: false)
            let read = MCPGrantAuthority.decide(standing, book: book, rung: .read)
            if read.isAllowed { return refuse(Self.hideOwnedOnABookWords(name)) }
            return .failure(Refused(outcome: MCPAsking(onAsk: nil).refusal(read, .book, standing: standing, ask: nil)))
        }
        let read = MCPGrantAuthority.decide(standing, gathering: gathering)
        guard read.isAllowed else {
            try log(clientName, job.tool, "book", bookID, name, allowed: false)
            return .failure(Refused(outcome: MCPAsking(onAsk: nil).refusal(read, .book, standing: standing, ask: nil)))
        }
        let onWing = MCPGrantAuthority.decideWing(standing, wingID: gathering.wingID, rung: .edit, consumes: true)
        guard case .allow = onWing else {
            try log(clientName, job.tool, "book", bookID, name, allowed: false)
            // AF-6's posture: the asked sentence rides a reason the client
            // already knows — here the sentence before it.
            var asked = false
            if case .ask = onWing, standing.state == .approved, let onAsk = hooks.onAsk, let wingName {
                onAsk(MCPAsk(clientName: clientName, scopeKind: .wing, scopeID: gathering.wingID, title: wingName,
                             rung: .edit, fence: nil))
                asked = true
            }
            return refuse(Self.hideOwnedNeedsTheWingWords(name) + (asked ? " " + MCPRefusalCopy.askedSentence : ""))
        }
        return try land(job, clientName: clientName, kind: "gathering", id: bookID, title: name, spending: []) {
            let result = try ops.setReadingHideOwnedForClient(
                bookID, hideOwned: hide, undoLabel: Operations.MCPWriteAct.hideOwned.undoLabel(client: clientName),
                guardedBy: guardHideOwned(clientName, gatheringID: bookID, name: name))
            let detail = result.hideOwned.map { $0 ? MCPBookSettingDetail.hidesOwned : MCPBookSettingDetail.showsOwned }
            return (["book_id": bookID, "hide_owned": result.hideOwned.map { $0 as Any } ?? NSNull(),
                     "changed": result.changed],
                    result.changed
                        ? MCPWriteReceipt(clientName: clientName, act: .hideOwned, targetID: bookID, targetTitle: name,
                                          detail: detail, show: .book(bookID: bookID, sectionID: nil))
                        : nil)
        }
    }

    /// The act's guard — the gathering re-resolved on its own row inside the
    /// transaction (readable, so a fenced, deleted or bound one is the one
    /// shape), then ITS CURRENT WING decided at EDIT; a once wing grant spent
    /// here, atomic with the act.
    func guardHideOwned(_ clientName: String, gatheringID: String, name: String?) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let facts = try Queries.mcpGatheringFacts(db, readingID: gatheringID)
            let read = MCPGrantAuthority.decide(standing, gathering: facts)
            guard let facts, read.isAllowed else { throw Self.refused(read, .book) }
            let decision = MCPGrantAuthority.decideWing(standing, wingID: facts.wingID, rung: .edit, consumes: true)
            guard case .allow(let grantID, let consumesOnce) = decision else {
                throw Refused(outcome: Outcome(text: Self.hideOwnedNeedsTheWingWords(name), isError: true))
            }
            if consumesOnce, let grantID { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }
}
