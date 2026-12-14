import Foundation
import GRDB
import MCP
import VariorumCore

/// **A GATHERING'S LANES ON THE WIRE** (VX-1079; R-1085-6 for the move's ask).
/// Lanes are the ordered, rule-made groups a gathering's notes fall into — a
/// note files under the FIRST lane whose rule it matches (R-1036-6), the later
/// ones its "also" (L-5), none ⇒ unfiled (L-9). They PARTITION what the
/// gathering shows: never what it assembles (its rule stays the author's —
/// `set_book_rule`'s gathering sentence, untouched) and never what a grant
/// reaches (a gathering grant reaches its assembly, lanes or not).
///
/// - **`create_gathering`'s `lanes`** — birth configuration at WRITE NEW on the
///   wing (`create_book`'s `order` precedent), through the same adoption as the
///   rule (`Operations.createGatheringForClient`).
/// - **`set_gathering_lanes`** — the lanes replaced WHOLE (L-2's one column) at
///   EDIT on the gathering's place (`set_book_order`'s class: its own grant or
///   its wing's), ONE client-named undo wrapping her undo-less door
///   (`Operations.setGatheringLanesForClient`).
/// - **`move_note_to_lane`** — her drag's ONE act (`moveNoteToLaneForClient`):
///   EDIT on the note (it puts tags on and takes them off), the gathering
///   READABLE (the place it moves within). R-1085-6: where her ask would fire
///   (the destination leaves out a tag the note wears), the wire REFUSES naming
///   the tag, and `allow_removing` — the tag paths the client agrees may come
///   off — proceeds.
///
/// A gathering's id rides `book_id`, as on every tool that takes one (W-3). A
/// lane is addressed by `lane_index` — its place in lane order, 0 first, as
/// `list_notes` and `list_books` answer it (W-4).
extension MCPWriteTools {
    /// **How many lanes one write may name** — the wire's list cap
    /// (P-1085-B6-3: every list a call carries is capped at 200; her door has no
    /// cap, and each lane is one predicate per assembled note — ∝ the page).
    static var laneCap: Int { listCap }

    /// **The lanes argument** — an ordered array, each lane EITHER a tag's PATH
    /// (a one-tag lane, named by its tag — the quick path's lane, L-8) OR an
    /// object `{"rule": …, "name": …}` (`rule` in `set_book_rule`'s grammar
    /// and its ONE parser, `MCPBookFacts.decodeRule` — a legacy term refused;
    /// `name` optional, her words for a longer rule's lane). `[]` is no lanes.
    /// Tag payloads stay PATHS here; the act resolves them in the wing. For an
    /// act that takes no deleted tag's term (`create_gathering`): any refuses.
    func parseLanes(_ value: Value?, required: Bool) throws -> [GatheringLanes.Lane]? {
        var deletedTags: [Operations.MCPDeletedTagTerm] = []
        let lanes = try parseLanes(value, required: required, deletedTags: &deletedTags)
        if let first = deletedTags.first {
            throw ArgumentFailure(message: MCPBookFacts.deletedTagNotHeldWords(first.place))
        }
        return lanes
    }

    /// `parseLanes`, listing each deleted tag's term sent back (P-1323-D6) in
    /// lane order, each lane's in the order its rule names its tags — the
    /// order the act's mapping meets their dead terms (`set_gathering_lanes`).
    func parseLanes(
        _ value: Value?, required: Bool, deletedTags: inout [Operations.MCPDeletedTagTerm]
    ) throws -> [GatheringLanes.Lane]? {
        guard let value, value != .null else {
            if required { throw ArgumentFailure(message: Self.lanesRequiredWords) }
            return nil
        }
        guard let items = value.arrayValue else { throw ArgumentFailure(message: Self.lanesShapeWords) }
        guard items.count <= Self.laneCap else {
            throw ArgumentFailure(message: "lanes names \(items.count) lanes — at most \(Self.laneCap) a call.")
        }
        var lanes: [GatheringLanes.Lane] = []
        for (index, item) in items.enumerated() {
            let at = "lanes[\(index)]"
            if let raw = item.stringValue {
                lanes.append(GatheringLanes.Lane(rule: .tag(try Self.lanePath(raw, at: at))))
                continue
            }
            guard let object = item.objectValue else { throw ArgumentFailure(message: Self.laneItemWords(at)) }
            guard let rule = object["rule"], rule != .null else {
                throw ArgumentFailure(message: "\(at).rule is required: the lane's rule, as set_book_rule writes one.")
            }
            var name: String?
            if let named = object["name"], named != .null {
                guard let string = named.stringValue else { throw ArgumentFailure(message: "\(at).name must be a string.") }
                name = string
            }
            lanes.append(GatheringLanes.Lane(
                name: name, rule: try MCPBookFacts.decodeRule(rule, at: "\(at).rule", deletedTags: &deletedTags)))
        }
        return lanes
    }

    /// A tag's path as a lane or an allowance names it (a leading `#`
    /// tolerated, `remove_tag`'s parse); a path naming no tag refuses.
    static func lanePath(_ raw: String, at: String) throws -> String {
        let path = TagPath.segments(raw.hasPrefix("#") ? String(raw.dropFirst()) : raw).joined(separator: "/")
        guard !path.isEmpty else {
            throw ArgumentFailure(message: "\(at) must be a tag path \u{2014} names joined by /, e.g. \"week/monday\".")
        }
        return path
    }

    // The parse sentences (QUESTIONS #288).
    static let lanesRequiredWords =
        "lanes is required: the whole ordered list of lanes ([] removes every lane)."
    static let lanesShapeWords =
        "lanes must be an array: each lane a tag's path (e.g. \"week/monday\") or {\"rule\": …, \"name\": …}."
    static func laneItemWords(_ at: String) -> String {
        "\(at) must be a tag's path (e.g. \"week/monday\") or {\"rule\": …, \"name\": …}."
    }

    // MARK: - set_gathering_lanes

    func parseSetGatheringLanes(_ args: [String: Value]) throws -> Job {
        let bookID = try requiredString(args, "book_id")
        var deletedTags: [Operations.MCPDeletedTagTerm] = []
        let lanes = try parseLanes(args["lanes"], required: true, deletedTags: &deletedTags) ?? []
        return .setGatheringLanes(bookID: bookID, lanes: lanes, deletedTags: deletedTags)
    }

    func performSetGatheringLanes(
        bookID: String, lanes: [GatheringLanes.Lane], deletedTags: [Operations.MCPDeletedTagTerm], job: Job,
        ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        try onGathering(bookID, rung: .edit, job: job, clientName: clientName) { name in
            let result = try ops.setGatheringLanesForClient(
                bookID, lanes: lanes, deletedTags: deletedTags,
                undoLabel: Operations.MCPWriteAct.gatheringLanes.undoLabel(client: clientName),
                guardedBy: guardGathering(clientName, .edit, bookID))
            // The lanes the act WROTE, named and pathed
            // inside its transaction — never a second read after it.
            var answer: [String: Any] = [
                "book_id": bookID, "changed": result.changed,
                "lanes": MCPBookFacts.lanes(result.lanes, headings: result.headings, names: result.tagNames),
            ]
            if result.mintedTags > 0 { answer["minted_tags"] = result.mintedTags }
            return (answer,
                    result.changed
                        ? MCPWriteReceipt(clientName: clientName, act: .gatheringLanes, targetID: bookID,
                                          targetTitle: name, show: .book(bookID: bookID, sectionID: nil))
                        : nil)
        }
    }

    // MARK: - move_note_to_lane

    func parseMoveNoteToLane(_ args: [String: Value]) throws -> Job {
        let bookID = try requiredString(args, "book_id")
        let noteID = try requiredString(args, "note_id")
        let index: Int?
        if let value = args["lane_index"], value != .null {
            if let int = value.intValue {
                index = int
            } else if case .double(let double) = value, double.rounded() == double {
                index = Int(double)
            } else {
                throw ArgumentFailure(message: "lane_index must be an integer: the lane's place, 0 first.")
            }
        } else {
            index = nil
        }
        var unfiled = false
        if let value = args["unfiled"], value != .null {
            guard value.boolValue == true else {
                throw ArgumentFailure(message: "unfiled must be true \u{2014} or pass lane_index instead.")
            }
            unfiled = true
        }
        let destination: GatheringLanes.Destination
        switch (index, unfiled) {
        case (let index?, false):
            guard index >= 0 else { throw ArgumentFailure(message: "lane_index must be 0 or more (0 is the first lane).") }
            destination = .lane(index)
        case (nil, true): destination = .unfiled
        case (.some, true): throw ArgumentFailure(message: "Pass lane_index or unfiled, not both.")
        case (nil, false):
            throw ArgumentFailure(message: "Pass lane_index (the lane's place, 0 first) or unfiled: true.")
        }
        let allowing = try (stringArray(args, "allow_removing") ?? []).enumerated().map { index, raw in
            try Self.lanePath(raw, at: "allow_removing[\(index)]")
        }
        return .moveNoteToLane(bookID: bookID, noteID: noteID, to: destination, allowRemoving: allowing)
    }

    func performMoveNoteToLane(
        bookID: String, noteID: String, to destination: GatheringLanes.Destination, allowRemoving: [String],
        job: Job, ops: Operations, clientName: String
    ) throws -> Result<Landed, Refused> {
        let (standing, gathering, book, name, noteFacts, title) = try database.read { db in
            let gathering = try Queries.mcpGatheringFacts(db, readingID: bookID)
            let book = gathering == nil ? try Queries.mcpBookFacts(db, readingID: bookID) : nil
            let noteFacts = try Queries.mcpNoteFacts(db, noteID: noteID)
            return (try MCPGrantAuthority.standing(db, clientName: clientName), gathering, book,
                    gathering == nil && book == nil
                        ? nil : try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar),
                    noteFacts,
                    noteFacts == nil ? nil : try Queries.mcpScopeTitle(db, kind: .note, id: noteID, calendar: calendar))
        }
        // The PLACE first: the gathering readable (never spending — the move is
        // the note's act); a BOOK the client can read hears that lanes are a
        // gathering's; anything else unreachable is the one shape.
        if let refused = try refusedPlace(
            bookID, standing: standing, gathering: gathering, book: book, name: name, rung: .read, job: job,
            clientName: clientName) {
            return .failure(refused)
        }
        let onNote = MCPGrantAuthority.decide(standing, note: noteFacts, rung: .edit, consumes: true)
        guard case .allow = onNote else {
            try log(clientName, job.tool, "note", noteID, title, allowed: false)
            let ask = noteFacts.map { MCPAsk(clientName: clientName, scopeKind: .note, scopeID: noteID,
                                             title: title ?? "", rung: .edit, fence: $0.fence) }
            return .failure(Refused(outcome: MCPAsking(onAsk: hooks.onAsk)
                .refusal(onNote, .note, standing: standing, ask: ask)))
        }
        return try land(job, clientName: clientName, kind: "note", id: noteID, title: title, spending: []) {
            let move: Operations.LaneMove
            do {
                move = try ops.moveNoteToLaneForClient(
                    noteID, in: bookID, to: destination, allowRemovingPaths: allowRemoving,
                    undoLabel: Operations.MCPWriteAct.laneMove.undoLabel(client: clientName),
                    guardedBy: guardLaneMove(clientName, gatheringID: bookID, noteID: noteID))
            } catch let removes as Operations.MCPLaneMoveRemovesTags {
                throw Refused(outcome: Outcome(text: Self.removesTagsWords(removes), isError: true))
            }
            // The lane the ACT knows — a landed
            // move's belt proved the note files at the destination, and
            // `alreadyThere` means it already did — never a re-assembly of the
            // whole gathering after the commit.
            let laneIndex: Int? = if case .lane(let index) = destination { index } else { nil }
            let answer: [String: Any] = [
                "note_id": noteID, "book_id": bookID, "changed": !move.alreadyThere,
                "lane_index": laneIndex.map { $0 as Any } ?? NSNull(),
                "lane": laneIndex == nil ? NSNull() : (move.laneName.map { $0 as Any } ?? NSNull()),
                "added_tags": move.addedPaths, "removed_tags": move.removedPaths,
            ]
            return (answer,
                    move.alreadyThere
                        ? nil
                        : MCPWriteReceipt(clientName: clientName, act: .laneMove, targetID: noteID, targetTitle: title,
                                          detail: move.laneName, show: .book(bookID: bookID, sectionID: nil)))
        }
    }

    /// **R-1085-6's refusal, said** — the tags the destination leaves out, each
    /// by its path, and the acknowledgment that proceeds (her Mac ask reads
    /// "Moving to thursday takes #done off.").
    static func removesTagsWords(_ removes: Operations.MCPLaneMoveRemovesTags) -> String {
        let tags = removes.tagPaths.map { "#\($0)" }
        let named = tags.count == 1 ? tags[0] : tags.dropLast().joined(separator: ", ") + " and " + (tags.last ?? "")
        let lane = removes.laneName ?? "unfiled"
        let them = tags.count == 1 ? "it" : "them"
        let list = removes.tagPaths.map { "\"\($0)\"" }.joined(separator: ", ")
        return "Not moved \u{2014} moving it to \(lane) takes \(named) off (\(lane) leaves \(them) out). "
            + "To move it and take \(them) off, call again with allow_removing: [\(list)]."
    }

    /// The move's guard — re-decided INSIDE its transaction: the gathering
    /// readable (never spending), the note at EDIT (a once grant spent here,
    /// atomic with the act). A reading no longer a live gathering, or a note no
    /// longer reachable, is the one shape.
    func guardLaneMove(_ clientName: String, gatheringID: String, noteID: String) -> Operations.WriteGuard {
        { db in
            let standing = try MCPGrantAuthority.standing(db, clientName: clientName)
            let place = MCPGrantAuthority.decide(
                standing, gathering: try Queries.mcpGatheringFacts(db, readingID: gatheringID), rung: .read,
                consumes: false)
            guard place.isAllowed else { throw Self.refused(place, .book) }
            let decision = MCPGrantAuthority.decide(
                standing, note: try Queries.mcpNoteFacts(db, noteID: noteID), rung: .edit, consumes: true)
            guard case .allow(let grantID, let consumesOnce) = decision else { throw Self.refused(decision, .note) }
            if consumesOnce, let grantID { try grants.consumeMCPOnceGrant(db, grantID) }
        }
    }

    // MARK: - The gathering place

    /// **A GATHERING's act, decided on its place at `rung`** (the snapshot — the
    /// refusal and the ask; the act's guard re-decides and spends, so nothing is
    /// spent here). `onBook`'s mirror: a BOOK the client can read hears that
    /// lanes are a gathering's (`notAGatheringWords`); anything else unreachable
    /// is the one not-shared shape (the client sent `book_id`).
    func onGathering(
        _ bookID: String, rung: MCPGrantRule.Rung, job: Job, clientName: String,
        _ act: (_ name: String?) throws -> Act
    ) throws -> Result<Landed, Refused> {
        let (standing, gathering, book, name) = try database.read { db in
            let gathering = try Queries.mcpGatheringFacts(db, readingID: bookID)
            let book = gathering == nil ? try Queries.mcpBookFacts(db, readingID: bookID) : nil
            return (try MCPGrantAuthority.standing(db, clientName: clientName), gathering, book,
                    gathering == nil && book == nil
                        ? nil : try Queries.mcpScopeTitle(db, kind: .book, id: bookID, calendar: calendar))
        }
        if let refused = try refusedPlace(
            bookID, standing: standing, gathering: gathering, book: book, name: name, rung: rung, job: job,
            clientName: clientName) {
            return .failure(refused)
        }
        return try land(job, clientName: clientName, kind: "gathering", id: bookID, title: name, spending: []) {
            try act(name)
        }
    }

    /// The place's refusal, or nil when the gathering is reachable at `rung`.
    /// Logged on the id the client sent (`list_my_activity` never tells a hidden
    /// gathering from a missing id); the ask raised on the gathering where it
    /// exists.
    private func refusedPlace(
        _ bookID: String, standing: MCPGrantAuthority.Standing, gathering: MCPGrantRule.BookFacts?,
        book: MCPGrantRule.BookFacts?, name: String?, rung: MCPGrantRule.Rung, job: Job, clientName: String
    ) throws -> Refused? {
        if gathering == nil, let book, MCPGrantAuthority.decide(standing, book: book, rung: .read).isAllowed {
            try log(clientName, job.tool, "book", bookID, name, allowed: false)
            return Refused(outcome: Outcome(text: Self.notAGatheringWords(name), isError: true))
        }
        let decision = MCPGrantAuthority.decide(standing, gathering: gathering, rung: rung, consumes: false)
        guard case .allow = decision else {
            try log(clientName, job.tool, "book", bookID, name, allowed: false)
            let ask = gathering.map { MCPAsk(clientName: clientName, scopeKind: .gathering, scopeID: bookID,
                                             title: name ?? "", rung: rung, fence: $0.fence) }
            return Refused(outcome: MCPAsking(onAsk: hooks.onAsk).refusal(decision, .book, standing: standing, ask: ask))
        }
        return nil
    }

    /// A readable BOOK named on a lanes act (`gatheringWords`' mirror, the
    /// wire's register).
    static func notAGatheringWords(_ name: String?) -> String {
        let named = name.map { "\u{201C}\($0)\u{201D}" } ?? "That"
        return "\(named) is a book \u{2014} lanes belong to gatherings, and a book groups its notes in chapters "
            + "(create_section makes one; file_note_in_chapter files a note in it)."
    }
}
