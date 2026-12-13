import Dependencies
import Foundation
import GRDB

// LANES IN A GATHERING (VX-1037) and A TAG'S COLOUR (VX-1109) — the writes.
// The design record `notes/plans/vx-1036-organizing-inside-a-book.md` §4b
// L-1…L-10, §4d, §4f; the run plan `notes/plans/vx-1085-execution-plan.md`
// batch 3. The pure rules are `Domain/GatheringLanes` (+ its move planner);
// the reads are `Queries`'. Zero `Sync/`: every write is an ordinary row
// through this layer (S1) — `reading.lanes` server-wins whole, `tag.color`
// server-wins, both CAS metadata (batch 2's event).
extension Operations {
    // MARK: - Making and changing lanes (L-8)

    /// **SET A GATHERING'S LANES** — the whole ordered list at once (L-2's one
    /// column: the later edit wins whole). `nil` or `[]` clears them (the
    /// column's absence — `GatheringLanes.encode` never writes `"[]"`). A lane's
    /// name keeps her words (U+0000 removed — VX-357; an all-blank name is no
    /// name). Lanes are a GATHERING's only (R-1036-4): a book refuses
    /// `wrongReadingKind`. Identity-level metadata: no-op guarded on the
    /// canonical bytes (nothing written, no outbox row), no touch, no churn,
    /// NO undo entry — her door is the rule editor Save's class (the Lanes
    /// section's rows are hers to put back); the wire wraps the db-level body
    /// below with a client-named entry (the `move_note_to_wing` precedent).
    /// Lanes are display and order only: setting them seats, bells, tags and
    /// untags NOTHING ("removing a lane never untags" — L-8).
    public func setGatheringLanes(_ readingID: String, lanes: [GatheringLanes.Lane]?) throws {
        try database.write { db in
            _ = try writeGatheringLanes(db, readingID, lanes: lanes)
        }
    }

    /// `setGatheringLanes`' row work inside a caller's transaction. Returns the
    /// value it replaced and whether it changed anything (the wire's undo
    /// restores that exact value; a no-op registers nothing).
    @discardableResult
    func writeGatheringLanes(
        _ db: Database, _ readingID: String, lanes: [GatheringLanes.Lane]?
    ) throws -> (previous: String?, changed: Bool) {
        var reading = try liveReading(db, readingID)
        guard reading.kind == .gathering else {
            throw OperationError.wrongReadingKind(id: readingID, expected: .gathering)
        }
        let normalized = (lanes ?? []).map { lane -> GatheringLanes.Lane in
            let name = lane.name.map(StoredText.stripped)
            let blank = name?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
            return GatheringLanes.Lane(name: blank ? nil : name, rule: lane.rule)
        }
        let encoded = try GatheringLanes.encode(normalized)
        let previous = reading.lanes
        guard previous != encoded else { return (previous, false) }
        reading.lanes = encoded
        reading.updatedAt = date.now
        try reading.update(db)
        return (previous, true)
    }

    // MARK: - Moving a note between lanes (L-6, §4d, R-1036-31/-32/-41)

    /// What a lane move did — the receipt's facts ("Moved to Tuesday — added
    /// #tuesday, removed #monday." — L-6) and the plan's ids.
    public struct LaneMove: Equatable, Sendable {
        /// The plan as written (`nil` when the note already filed there and
        /// nothing was written).
        public let plan: GatheringLanes.MovePlan?
        /// The destination's name (`Queries.gatheringLanes`' — "unfiled" is the
        /// face's word for the trailing group, so nil there) — the lane the note
        /// now files under, or already did (`alreadyThere`).
        public let laneName: String?
        /// The tags put on and taken off, as paths, in the order written (the
        /// R-1036-32 tags she allowed among the taken-off).
        public let addedPaths: [String]
        public let removedPaths: [String]

        /// True when the note already filed there: nothing was written and no
        /// undo entry registered (a door that did nothing says so — AppSpec §12).
        public var alreadyThere: Bool { plan == nil }
    }

    /// The undo entry's words — "Undo Move to Lane" / "Redo Move to Lane".
    public static let moveToLaneUndoLabel = "Move to Lane"

    /// **MOVE A NOTE TO A LANE** — ONE act, ONE transaction (§4d's four steps
    /// as R-1036-31 confirmed them; the planner `GatheringLanes.planMove` is
    /// the one authority, re-asked here through `Queries.laneMoveOutcome`):
    /// ON go the destination's tags, each through the ONE application road
    /// (`insertPostTag`) so every living book that collects one hears it — a
    /// seat or a bell, exactly as when she tags (L-6(d)); the value's
    /// `intakeActor` rides with it, so a wire client's act bells where
    /// membership fences the note (`heardAsWireClient` — A-809-11) with no
    /// second road; OFF come the source lane's tags (an un-tag is a non-event,
    /// as ever); nothing else is touched; and the assembly's own predicate then
    /// asks where the note files — not the destination ⇒ the whole act rolls
    /// back (`laneMoveRefused(.filesElsewhere)`).
    ///
    /// **R-1036-32 / R-1085-6:** a destination that leaves out tags the note
    /// wears refuses `laneMoveRemovesTags` naming them, UNLESS `allowRemoving`
    /// covers every one — then they come off in the same act. Her Mac confirm
    /// asks and re-calls with them; the wire's `allow_removing` is the same
    /// parameter. Refusals: `wrongReadingKind` (a book — lanes are a
    /// gathering's), `readingNotFound` / `containerNotFound`, and
    /// `laneMoveRefused` with the planner's blocker (archived — PROVISIONAL,
    /// the brief's; a star lane — PROVISIONAL; a destination tagging cannot
    /// meet; step 4's belt). A note already filed there writes nothing.
    ///
    /// **ONE ⌥⌘Z entry, "Move to Lane"** (R-1036-41: "a lane move is one undo
    /// step"), restoring the EXACT applications with an exact-row redo. Plain
    /// tag applications otherwise stay OUTSIDE structural undo (AppSpec §9 —
    /// "Excluded: … tag applications"); this entry is the stated exception, the
    /// `deleteTag` precedent (one act, many application rows, one undo).
    @discardableResult
    public func moveNoteToLane(
        _ postID: String, in readingID: String, to destination: GatheringLanes.Destination,
        allowRemoving: Set<String> = []
    ) throws -> LaneMove {
        let (move, rows) = try database.write { db in
            try moveNoteToLaneRows(
                db, postID, in: readingID, to: destination, allowRemoving: allowRemoving)
        }
        if let rows { registerLaneMoveEntry(rows, label: Self.moveToLaneUndoLabel) }
        return move
    }

    /// The application rows one half of a lane move left in its state (VX-246
    /// U2's parts record): `added` live, `removed` dead on `stamp` after the
    /// act or its redo; after its undo, `added` dead on `stamp`, `removed`
    /// live again. A half acts only on the parts its partner changed.
    struct LaneMoveRows: Sendable {
        let readingID: String
        let postID: String
        var added: [String]
        var removed: [String]
        var stamp: String
    }

    /// `moveNoteToLane`'s row work inside a caller's transaction — the wire
    /// batch runs this beside its grant check and registers its own
    /// client-named entry through `registerLaneMoveEntry`. Returns the answer
    /// and the rows the entry restores (nil when nothing was written).
    func moveNoteToLaneRows(
        _ db: Database, _ postID: String, in readingID: String,
        to destination: GatheringLanes.Destination, allowRemoving: Set<String>
    ) throws -> (LaneMove, LaneMoveRows?) {
        let reading = try liveReading(db, readingID)
        guard reading.kind == .gathering else {
            throw OperationError.wrongReadingKind(id: readingID, expected: .gathering)
        }
        let post = try livePost(db, postID)
        let plan: GatheringLanes.MovePlan
        switch try Queries.laneMoveOutcome(db, reading: reading, post: post, to: destination) {
        case .alreadyThere:
            // The lane it already files under, named (the wire answers it from
            // the act — ladder round 1, O-F6 / Fa-F4).
            let name = try destination.laneIndex.map { index -> String in
                let names = try Queries.gatheringLaneNames(db, GatheringLanes.decode(reading.lanes))
                return names.indices.contains(index) ? names[index] : ""
            }
            return (LaneMove(plan: nil, laneName: name, addedPaths: [], removedPaths: []), nil)
        case .blocked(let blocker):
            throw OperationError.laneMoveRefused(postID: postID, readingID: readingID, blocker: blocker)
        case .plan(let p):
            plan = p
        }
        guard Set(plan.requiresRemoving).isSubset(of: allowRemoving) else {
            throw OperationError.laneMoveRemovesTags(
                postID: postID, readingID: readingID, tagIDs: plan.requiresRemoving)
        }

        let now = date.now
        let stamp = DateFormatter.variorumISO8601.string(from: now)
        var added: [String] = [], removed: [String] = []
        var addedPaths: [String] = [], removedPaths: [String] = []
        for tagID in plan.add {
            let tag = try liveTag(db, tagID)
            guard try liveApplication(db, table: "post_tag", tagID: tagID,
                                      targetColumn: "post_id", targetID: postID) == nil
            else { continue }
            added.append(try insertPostTag(db, tagID: tagID, postID: postID, now: now).id)
            addedPaths.append(tag.path)
        }
        for tagID in plan.remove + plan.requiresRemoving {
            guard let application = try liveApplication(
                db, table: "post_tag", tagID: tagID, targetColumn: "post_id", targetID: postID)
            else { continue }
            try db.execute(sql: "UPDATE post_tag SET deleted_at = ? WHERE id = ?", arguments: [stamp, application])
            removed.append(application)
            // Fa-F6 (ladder round 1): the receipt names only paths that exist —
            // never "removed #" (an application's tag row always does; total).
            if let path = try Tag.fetchOne(db, key: tagID)?.path { removedPaths.append(path) }
        }

        // Step 4's belt, by the store's own predicate: where the note files now.
        let lanes = try Queries.storedLanes(db, reading.lanes)
        var stars = Queries.StarContext()
        let starred = try stars.ids(db, for: .or(lanes.map(\.rule)))
        let filed = GatheringLanes.assignment(matches: try lanes.map {
            try matchesRule(db, postID: postID, term: $0.rule, wingID: reading.wingId, starredNoteIDs: starred)
        })
        let names = try Queries.gatheringLaneNames(db, lanes)
        guard try Queries.noteIsInGathering(db, reading: reading, postID: postID) else {
            throw OperationError.laneMoveRefused(postID: postID, readingID: readingID, blocker: .leavesGathering)
        }
        guard filed.lane == destination.laneIndex else {
            throw OperationError.laneMoveRefused(
                postID: postID, readingID: readingID, blocker: .filesElsewhere(lane: filed.lane.map { names[$0] }))
        }
        let move = LaneMove(
            plan: plan, laneName: destination.laneIndex.map { names[$0] },
            addedPaths: addedPaths, removedPaths: removedPaths)
        let rows = added.isEmpty && removed.isEmpty
            ? nil : LaneMoveRows(readingID: readingID, postID: postID, added: added, removed: removed, stamp: stamp)
        return (move, rows)
    }

    /// ONE entry over a lane move: each half hands its partner exactly the
    /// rows it changed (the `deleteTag` entry's box), and a half that finds
    /// none of its partner's result still standing is QUIET and retires the
    /// entry (VX-246 U2). `label` is the act's ("Move to Lane"; the wire's
    /// names its client).
    func registerLaneMoveEntry(_ first: LaneMoveRows, label: String) {
        let applied = LockIsolated(first)
        let reverted = LockIsolated<LaneMoveRows?>(nil)
        undoStack?.register(
            label: label,
            inverse: { ops in
                guard let undone = try ops.revertLaneMove(applied.value) else { return false }
                reverted.setValue(undone)
                return true
            },
            redo: { ops in
                guard let undone = reverted.value, let redone = try ops.reapplyLaneMove(undone) else { return false }
                applied.setValue(redone)
                return true
            })
    }

    /// **The INVERSE** — exact-row flips, never a fresh row: each application
    /// the move put on that is still live is tombstoned on one fresh stamp;
    /// each it took off that is still dead on the move's stamp comes back,
    /// onto a live note, never beside a live twin (`uq_post_tag_live` — a tag
    /// she put back by hand since is hers). An exact-row revival is no applying
    /// act: it seats nothing, and a seat or bell the move's tags rang in a
    /// living book stands (the `deleteTag` inverse's letter — intake never
    /// evicts). Returns what it changed, or nil (quiet).
    func revertLaneMove(_ rows: LaneMoveRows) throws -> LaneMoveRows? {
        try database.write { db in
            try flipLaneMoveRows(
                db, rows, tombstoning: rows.added, reviving: rows.removed, revivingFrom: rows.stamp
            ).map { LaneMoveRows(readingID: rows.readingID, postID: rows.postID,
                                 added: $0.tombstoned, removed: $0.revived, stamp: $0.stamp) }
        }
    }

    /// **The RE-APPLY** — the undo's mirror over exactly the rows the undo
    /// changed: the put-on applications it tombstoned come back (still dead on
    /// its stamp, no live twin, a live note), the taken-off ones it revived go
    /// again on one fresh stamp. Exact-row, so ids survive (AppSpec §9).
    func reapplyLaneMove(_ undone: LaneMoveRows) throws -> LaneMoveRows? {
        try database.write { db in
            try flipLaneMoveRows(
                db, undone, tombstoning: undone.removed, reviving: undone.added, revivingFrom: undone.stamp
            ).map { LaneMoveRows(readingID: undone.readingID, postID: undone.postID,
                                 added: $0.revived, removed: $0.tombstoned, stamp: $0.stamp) }
        }
    }

    /// The two halves' one body: tombstone the still-live `tombstoning` rows on
    /// a fresh stamp; revive the `reviving` rows still dead on `revivingFrom`.
    private func flipLaneMoveRows(
        _ db: Database, _ rows: LaneMoveRows, tombstoning: [String], reviving: [String], revivingFrom: String
    ) throws -> (tombstoned: [String], revived: [String], stamp: String)? {
        let stamp = DateFormatter.variorumISO8601.string(from: date.now)
        var tombstoned: [String] = [], revived: [String] = []
        for id in tombstoning {
            guard let application = try PostTag.fetchOne(db, key: id), application.deletedAt == nil else { continue }
            try db.execute(sql: "UPDATE post_tag SET deleted_at = ? WHERE id = ?", arguments: [stamp, id])
            tombstoned.append(id)
        }
        for id in reviving {
            guard let application = try PostTag.fetchOne(db, key: id),
                  let dead = application.deletedAt,
                  DateFormatter.variorumISO8601.string(from: dead) == revivingFrom,
                  try Container.fetchOne(db, key: application.postId)?.deletedAt == nil,
                  try Tag.fetchOne(db, key: application.tagId)?.deletedAt == nil,
                  try liveApplication(db, table: "post_tag", tagID: application.tagId,
                                      targetColumn: "post_id", targetID: application.postId) == nil
            else { continue }
            try db.execute(sql: "UPDATE post_tag SET deleted_at = NULL WHERE id = ?", arguments: [id])
            revived.append(id)
        }
        guard !tombstoned.isEmpty || !revived.isEmpty else { return nil }
        return (tombstoned, revived, stamp)
    }

    // MARK: - A tag's colour (VX-1109)

    /// **SET A TAG'S COLOUR** — one of the twelve defaults or a custom colour
    /// (`TagColorChoice`, stored in its canonical form), or nil for none.
    /// Identity-level metadata: no-op guarded on the canonical stored string
    /// (nothing written when the row already holds it — or already none), no
    /// touch, no churn, no undo entry (Settings ▸ Tags' picker puts it back).
    /// A custom value outside 24 bits refuses `invalidTint` before anything is
    /// written (the door validates first and speaks). A stored value this
    /// build cannot read counts as none, and setting none over it clears the
    /// column. A colour is per TAG ROW — never its subtree, never a same-path
    /// twin in another wing (each wing's vocabulary is its own, R-13ia-1).
    public func setTagColor(_ tagID: String, _ color: TagColorChoice?) throws {
        if let color, !color.isColour {
            throw OperationError.invalidTint(value: color.stored)
        }
        try database.write { db in
            _ = try writeTagColor(db, tagID, color)
        }
    }

    /// `setTagColor`'s row work inside a caller's transaction. Returns the
    /// value it replaced and whether it changed anything.
    @discardableResult
    func writeTagColor(
        _ db: Database, _ tagID: String, _ color: TagColorChoice?
    ) throws -> (previous: String?, changed: Bool) {
        var tag = try liveTag(db, tagID)
        let previous = tag.color
        guard previous != color?.stored else { return (previous, false) }
        tag.color = color?.stored
        tag.updatedAt = date.now
        try tag.update(db)
        return (previous, true)
    }
}
