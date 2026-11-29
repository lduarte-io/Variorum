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

    // MARK: - A tag's colour (VX-1109)

    /// **SET A TAG'S COLOUR** — a token of the one fixed family (`TagColor`),
    /// or nil for none. Identity-level metadata: no-op guarded (nothing
    /// written when the stored value is already this token — or already none),
    /// no touch, no churn, no undo entry (Settings ▸ Tags' picker puts it back).
    /// A stored token this build does not know reads as none, and setting none
    /// over it clears the column. A colour is per TAG ROW — never its subtree,
    /// never a same-path twin in another wing (each wing's vocabulary is its
    /// own, R-13ia-1).
    public func setTagColor(_ tagID: String, _ color: TagColor?) throws {
        try database.write { db in
            _ = try writeTagColor(db, tagID, color)
        }
    }

    /// `setTagColor`'s row work inside a caller's transaction. Returns the
    /// value it replaced and whether it changed anything.
    @discardableResult
    func writeTagColor(
        _ db: Database, _ tagID: String, _ color: TagColor?
    ) throws -> (previous: String?, changed: Bool) {
        var tag = try liveTag(db, tagID)
        let previous = tag.color
        guard previous != color?.rawValue else { return (previous, false) }
        tag.color = color?.rawValue
        tag.updatedAt = date.now
        try tag.update(db)
        return (previous, true)
    }
}
