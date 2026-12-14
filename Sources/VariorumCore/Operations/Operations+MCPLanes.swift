import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's LANES (VX-1079 — the VX-1085 run, batch 6; R-1036-16: "the
// wire is in the wave"; R-1085-6 for the move's ask). Like every act the door
// takes, ORDINARY OPERATIONS: her own lane bodies (`writeGatheringLanes`,
// `moveNoteToLaneRows` — `Operations+Lanes`), run inside ONE transaction behind
// the caller's `WriteGuard`, plus the one thing every MCP write carries
// (P-13nb-U2-4): a structural-undo entry NAMED FOR THE CLIENT.
//
// - **The lanes, replaced whole** (`set_gathering_lanes`): her door — the
//   gathering settings sheet's Lanes section — is undo-less (the rule editor
//   Save's class), so the MCP road wraps it (`move_note_to_wing`'s and the
//   star's precedent) with ONE entry whose halves are COMPARE-AND-SET on the
//   stored value: each writes only while the gathering is a live gathering
//   still reading what its partner left, and is QUIET otherwise (VX-276: a
//   change of hers since is hers; the entry retires). Tag PATHS resolve in the
//   gathering's wing as the rule road resolves them (`resolveTagPath` — a live
//   same-path tag adopted, a missing chain minted); a minted tag stays as
//   vocabulary across the undo (13n-a's, `set_book_rule`'s).
// - **One note moved between lanes** (`move_note_to_lane`): her drag's ONE act
//   — the four steps through the one application road, step 4's belt — with
//   its ONE entry registered under the client's name (`registerLaneMoveEntry`,
//   R-1036-41: "a lane move is one undo step"). R-1036-32's ask is R-1085-6's
//   REFUSAL here: the tags the destination leaves out are allowed only by PATH
//   (the client's explicit, auditable acknowledgment), resolved in the
//   gathering's wing inside the act, and a move needing any other refuses
//   naming every one (`MCPLaneMoveRemovesTags`) — nothing written.
//
// These ops decide nothing about clients — who may act is the server's
// per-call rule (`MCPWriteTools+Lanes`).
extension Operations {
    // MARK: - The lanes, replaced whole

    /// What `setGatheringLanesForClient` did.
    public struct MCPGatheringLanes: Equatable, Sendable {
        public let readingID: String
        /// The lanes as they stand after the act (ids resolved), lane order.
        public let lanes: [GatheringLanes.Lane]
        /// False when the stored lanes already were exactly these: nothing was
        /// written, no undo entry (VX-362's `apply_tag` shape).
        public let changed: Bool
        /// Tags the act minted because a lane's path named none (adopt-or-mint).
        public let mintedTags: Int
        /// Each lane's heading (`Queries.gatheringLaneNames`) and what every
        /// rule tag names — its live path, or the path a deleted tag had
        /// (`Queries.storedTagNames`) — read INSIDE the act's transaction: the
        /// wire's answer is built from what the act wrote, never a second read
        /// (the VX-252 posture).
        public let headings: [String]
        public let tagNames: [String: StoredTagName]
    }

    /// **`set_gathering_lanes`'s act — her Lanes section's write, whole** (L-2:
    /// one column, the later write wins whole; `[]` clears). The caller's guard
    /// FIRST inside the act's own transaction (the server's decision re-made on
    /// the act's own facts, any once grant stamped there — AF-10 (a)); a reading
    /// that is not a live GATHERING refuses before any tag is minted
    /// (`wrongReadingKind` — lanes are a gathering's, R-1036-4); then each lane's
    /// tag PATHS resolve in the gathering's wing (`resolveTagPath` — adopted, or
    /// minted), and her body writes the canonical value (`writeGatheringLanes`:
    /// names kept, U+0000 removed, a blank name none; no-op guarded on the
    /// bytes). A deleted tag's term sent back (`deletedTags`, each standing in
    /// its lane's rule as the dead term `""`, in lane order) is kept as its
    /// stored id only where the STORED lanes hold it as a dead term; anything
    /// else refuses `MCPDeletedTagNotHeld`, the whole act rolled back
    /// (P-1323-D6). Lanes seat, bell, tag and untag NOTHING (L-8). ONE entry,
    /// `undoLabel`, compare-and-set both ways (the file's header).
    @discardableResult
    public func setGatheringLanesForClient(
        _ readingID: String, lanes: [GatheringLanes.Lane], deletedTags: [MCPDeletedTagTerm] = [],
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPGatheringLanes {
        let landed: (before: String?, after: String?, result: MCPGatheringLanes) = try database.write { db in
            try guardian?(db)
            let reading = try liveReading(db, readingID)
            guard reading.kind == .gathering else {
                throw OperationError.wrongReadingKind(id: readingID, expected: .gathering)
            }
            var adoption = TagAdoption(wing: try Queries.wingIsLive(db, id: reading.wingId) ? reading.wingId : "")
            let takeBack = try DeletedTagTakeBack(
                db, deletedTags, stored: GatheringLanes.decode(reading.lanes).map(\.rule))
            let resolved = try resolveLaneTagPaths(db, lanes, takeBack: takeBack, &adoption)
            let write = try writeGatheringLanes(db, readingID, lanes: resolved)
            let after = try liveReading(db, readingID).lanes
            let stored = GatheringLanes.decode(after)
            return (write.previous, after, MCPGatheringLanes(
                readingID: readingID, lanes: stored, changed: write.changed,
                mintedTags: adoption.minted, headings: try Queries.gatheringLaneNames(db, stored),
                tagNames: try Queries.storedTagNames(db, ids: stored.flatMap { RuleGrammar.tagIDs(of: $0.rule) })))
        }
        guard landed.result.changed else { return landed.result }
        let before = landed.before, after = landed.after
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayGatheringLanes(readingID, from: after, to: before) },
            redo: { try $0.replayGatheringLanes(readingID, from: before, to: after) })
        return landed.result
    }

    /// Each lane with its TAG payloads (PATHS, as the wire names tags) resolved
    /// to ids in the adoption's wing — `set_book_rule`'s and `create_gathering`'s
    /// one resolution (`resolveTagPath`, here through `resolveWireRule`),
    /// never a second; a dead term `""` takes the next sent-back deleted term
    /// (`takeBack`). Names ride as given.
    func resolveLaneTagPaths(
        _ db: Database, _ lanes: [GatheringLanes.Lane], takeBack: DeletedTagTakeBack? = nil,
        _ adoption: inout TagAdoption
    ) throws -> [GatheringLanes.Lane] {
        try lanes.map { lane in
            GatheringLanes.Lane(name: lane.name, rule: try resolveWireRule(db, lane.rule, takeBack: takeBack, &adoption))
        }
    }

    /// Both halves of the lanes entry, COMPARE-AND-SET: `to` is written only
    /// while the reading is a live GATHERING still reading `from` — quiet
    /// otherwise (her own Lanes edit since is hers; a bind since made it a book,
    /// whose kept value no wire half ever writes).
    @discardableResult
    func replayGatheringLanes(_ readingID: String, from: String?, to lanes: String?) throws -> Bool {
        try database.write { db in
            guard var reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
                  reading.kind == .gathering, reading.lanes == from
            else { return false }
            reading.lanes = lanes
            reading.updatedAt = date.now
            try reading.update(db)
            return true
        }
    }

    // MARK: - One note moved between lanes

    /// **R-1085-6's refusal** — the move would take off tags the destination
    /// leaves out (R-1036-32's ask, unasked): every such tag by its PATH, and the
    /// destination's name (nil: the unfiled group). Nothing was written. The
    /// wire says it, naming the tags and the acknowledgment that proceeds.
    public struct MCPLaneMoveRemovesTags: Error, Equatable, Sendable {
        public let laneName: String?
        public let tagPaths: [String]
    }

    /// **`move_note_to_lane`'s act — her drag's** (`moveNoteToLaneRows`, the ONE
    /// body: the planner re-asked, the destination's tags on through the one
    /// application road — the value's `intakeActor` rides, so a wire client's
    /// act BELLS where membership fences the note, A-809-11 — the source's off
    /// on one stamp, step 4's belt). The caller's guard FIRST inside the act's
    /// own transaction. `allowRemovingPaths` is R-1085-6's acknowledgment: each
    /// path resolves to a live tag of the gathering's wing (a path naming none
    /// allows nothing); a move that would take off a tag it does not name
    /// refuses `MCPLaneMoveRemovesTags`, nothing written. A note already filed
    /// there writes nothing and registers nothing (`alreadyThere`). Otherwise
    /// ONE entry, `undoLabel`, exact-row both ways (`registerLaneMoveEntry`).
    @discardableResult
    public func moveNoteToLaneForClient(
        _ postID: String, in readingID: String, to destination: GatheringLanes.Destination,
        allowRemovingPaths: [String], undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> LaneMove {
        let (move, rows): (LaneMove, LaneMoveRows?) = try database.write { db in
            try guardian?(db)
            let reading = try liveReading(db, readingID)
            let wing = try Queries.wingIsLive(db, id: reading.wingId) ? reading.wingId : ""
            var allowed = Set<String>()
            for path in allowRemovingPaths {
                let segments = TagPath.segments(path.hasPrefix("#") ? String(path.dropFirst()) : path)
                guard !segments.isEmpty, let id = try String.fetchOne(
                    db, sql: "SELECT id FROM tag WHERE path = ? AND wing_id = ? AND deleted_at IS NULL",
                    arguments: [segments.joined(separator: "/"), wing])
                else { continue }
                allowed.insert(id)
            }
            do {
                return try moveNoteToLaneRows(db, postID, in: readingID, to: destination, allowRemoving: allowed)
            } catch OperationError.laneMoveRemovesTags(_, _, let tagIDs) {
                // Thrown BEFORE any write (the body checks the allowance first),
                // so the paths read here are the store's as the act found it.
                let paths = try tagIDs.map { try Tag.fetchOne(db, key: $0)?.path ?? $0 }
                let lanes = GatheringLanes.decode(reading.lanes)
                let names = try Queries.gatheringLaneNames(db, lanes)
                let name: String? = switch destination {
                case .lane(let index): names.indices.contains(index) ? names[index] : nil
                case .unfiled: nil
                }
                throw MCPLaneMoveRemovesTags(laneName: name, tagPaths: paths)
            }
        }
        if let rows { registerLaneMoveEntry(rows, label: undoLabel) }
        return move
    }
}
