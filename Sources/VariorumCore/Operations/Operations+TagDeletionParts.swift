import Dependencies
import Foundation
import GRDB

// **WHAT HER DELETE OF A TAG WRITES BESIDE THE TAGS, AND ITS UNDO**
// (notes/plans/vx-1323/design.md D-4, D-5). The door reads the plan
// (`Queries.tagDeletionPlan`), shows it, and hands it back; inside the delete's
// one transaction the plan is read again and only what is in BOTH is written,
// so the act never removes more than the confirm listed. A gathering goes to
// the Trash on the delete's own stamp; a lanes value loses its dead lanes; a
// tagging list loses its entry; a stored group-by is cleared. No write ever
// touches a `query_spec`: a rule is removed whole or left byte for byte.
// Identity-level writes on reading rows: no touch, no churn.
extension Operations {
    /// What a tag delete did, for the door to say.
    public struct TagDeletionResult: Equatable, Sendable {
        /// Every tag it tombstoned, parents before children.
        public let tagIDs: [String]
        /// The confirmed plan's entries it carried out — each found again,
        /// still true, inside the delete — and the stopping books both named.
        public let removed: Queries.TagDeletionPlan
    }

    /// What the delete wrote beside the tags, each part with the value it
    /// replaced and the value it left, so the undo puts back only what still
    /// reads as the act left it (design D-5).
    struct TagDeletionParts: Equatable, Sendable {
        /// One reading column the act rewrote.
        struct ColumnWrite: Equatable, Sendable {
            let readingID: String
            let before: String?
            let after: String?
        }

        /// Gatherings sent to the Trash on the delete's stamp.
        var gatherings: [String] = []
        var lanes: [ColumnWrite] = []
        var taggingLists: [ColumnWrite] = []
        var groupBys: [ColumnWrite] = []
        /// The plan entries these writes carried out (the door's answer, and
        /// the redo's confirm once filtered to what an undo put back).
        var acted: Queries.TagDeletionPlan = .empty

        static let none = TagDeletionParts()
    }

    /// One tag deletion's whole result: the tags' pass and the parts beside it.
    struct TagDeletionRecord: Equatable, Sendable {
        let pass: TagDeletionPass
        let parts: TagDeletionParts
    }

    /// What one undo of a tag deletion put back: the tags it revived (path
    /// order) and the plan entries whose writes it reversed.
    struct TagRevival: Equatable, Sendable {
        var tagIDs: [String] = []
        var parts: Queries.TagDeletionPlan = .empty

        static let none = TagRevival()

        var isEmpty: Bool { tagIDs.isEmpty && parts.writesNothing }
    }

    // MARK: - The act's parts (D-4)

    /// Writes what is in both `fresh` (the plan read in this transaction) and
    /// `confirmed` (what the door showed): a gathering by its id; a lane by its
    /// gathering and its exact stored value, as many times as the confirm
    /// lists it; a tagging-list entry and a group-by by their reading and the
    /// subtree tag. Something only one of the two holds is left alone. `now`
    /// is the delete's moment: the gatherings' tombstones carry its stamp, the
    /// same stamp as the tags.
    func writeTagDeletionParts(
        _ db: Database, fresh: Queries.TagDeletionPlan, confirmed: Queries.TagDeletionPlan, now: Date
    ) throws -> TagDeletionParts {
        var parts = TagDeletionParts.none
        let nowStamp = DateFormatter.variorumISO8601.string(from: now)

        // Gatherings to the Trash, through her delete door's own tombstone.
        let confirmedGatherings = Set(confirmed.gatheringsToTrash.map(\.id))
        for facts in fresh.gatheringsToTrash where confirmedGatherings.contains(facts.id) {
            guard var reading = try Reading.fetchOne(db, key: facts.id), reading.deletedAt == nil else { continue }
            try tombstoneReadingRow(db, &reading, now: now)
            parts.gatherings.append(facts.id)
            parts.acted.gatheringsToTrash.append(facts)
        }

        // Lanes, gathering by gathering: each confirmed lane value spends one
        // match, so a lane the confirm listed once goes once.
        var budget: [String: [GatheringLanes.Lane]] = [:]
        for lane in confirmed.lanes { budget[lane.gathering.id, default: []].append(lane.lane) }
        for (gatheringID, planned) in Self.grouped(fresh.lanes, by: \.gathering.id) {
            var remaining = budget[gatheringID] ?? []
            var removing: [Queries.TagDeletionPlan.Lane] = []
            for lane in planned {
                guard let match = remaining.firstIndex(of: lane.lane) else { continue }
                remaining.remove(at: match)
                removing.append(lane)
            }
            guard !removing.isEmpty, let reading = try Reading.fetchOne(db, key: gatheringID) else { continue }
            let stored = GatheringLanes.decode(reading.lanes)
            let gone = Set(removing.map(\.index))
            guard removing.allSatisfy({ $0.index < stored.count && stored[$0.index] == $0.lane }) else { continue }
            let kept = stored.enumerated().filter { !gone.contains($0.offset) }.map(\.element)
            // `setGatheringLanes`' own body: gatherings only, the one encoder.
            let written = try writeGatheringLanes(db, gatheringID, lanes: kept)
            guard written.changed else { continue }
            let after = try String.fetchOne(db, sql: "SELECT lanes FROM reading WHERE id = ?", arguments: [gatheringID])
            parts.lanes.append(.init(readingID: gatheringID, before: written.previous, after: after))
            parts.acted.lanes += removing
        }

        // Tagging lists. A column write that keeps every other stored id
        // exactly as stored — never `writeReadingOutflow`, which re-checks
        // every id it keeps (a stored live tag of another wing refuses there)
        // and takes books only, where this part removes the one entry from
        // any reading and writes nothing else.
        let confirmedEntries = Set(confirmed.taggingListEntries.map { EntryKey($0) })
        for (readingID, entries) in Self.grouped(fresh.taggingListEntries, by: \.reading.id) {
            let taking = entries.filter { confirmedEntries.contains(EntryKey($0)) }
            guard !taking.isEmpty else { continue }
            let before = try String.fetchOne(
                db, sql: "SELECT auto_tag_ids FROM reading WHERE id = ? AND deleted_at IS NULL", arguments: [readingID])
            let stored = Reading.decodeOutflow(before)
            let roots = try Queries.resolveTags(db, ids: stored.filter { !$0.isEmpty })
            let gone = Set(taking.map(\.tagID))
            let after = Reading.encodeOutflow(stored.filter { id in
                guard let root = roots[id]?.liveRootID else { return true }
                return !gone.contains(root)
            })
            guard after != before else { continue }
            try db.execute(
                sql: "UPDATE reading SET auto_tag_ids = ?, updated_at = ? WHERE id = ?",
                arguments: [after, nowStamp, readingID])
            parts.taggingLists.append(.init(readingID: readingID, before: before, after: after))
            parts.acted.taggingListEntries += taking
        }

        // Stored group-bys, cleared.
        let confirmedGroupBys = Set(confirmed.groupBys.map { EntryKey($0) })
        for entry in fresh.groupBys where confirmedGroupBys.contains(EntryKey(entry)) {
            guard let before = try String.fetchOne(
                db, sql: "SELECT grouping_tag_id FROM reading WHERE id = ? AND deleted_at IS NULL",
                arguments: [entry.reading.id])
            else { continue }
            try db.execute(
                sql: "UPDATE reading SET grouping_tag_id = NULL, updated_at = ? WHERE id = ?",
                arguments: [nowStamp, entry.reading.id])
            parts.groupBys.append(.init(readingID: entry.reading.id, before: before, after: nil))
            parts.acted.groupBys.append(entry)
        }

        // Named, never written: what the confirm named and the plan still
        // names.
        let confirmedBooks = Set(confirmed.stoppingBooks.map(\.id))
        parts.acted.stoppingBooks = fresh.stoppingBooks.filter { confirmedBooks.contains($0.id) }
        return parts
    }

    // MARK: - The undo's parts (D-5)

    /// Puts back the parts of `record` that still read as the act left them,
    /// inside the undo's transaction, after the tags: each gathering the act
    /// sent to the Trash that is still dead on its stamp and still one of the
    /// Trash's own rows comes back through `restoreReading`'s own body with no
    /// catch-up (nothing rung, nothing seated); each lanes value, tagging list
    /// and group-by is written back only while the live row still holds
    /// exactly the value the act left. A gathering put back by hand, one gone
    /// for good, a value changed since by her or by sync, and a row in the
    /// Trash are left alone. Returns the plan entries it put back.
    func restoreTagDeletionParts(
        _ db: Database, _ record: TagDeletionRecord, now: Date
    ) throws -> Queries.TagDeletionPlan {
        let parts = record.parts
        guard parts != .none else { return .empty }
        let nowStamp = DateFormatter.variorumISO8601.string(from: now)
        var back = Queries.TagDeletionPlan()

        for id in parts.gatherings {
            guard try String.fetchOne(db, sql: "SELECT deleted_at FROM reading WHERE id = ?", arguments: [id])
                    == record.pass.stamp,
                  try Queries.isTrashRow(db, book: id, now: now)
            else { continue }
            // A same-named reading standing in the wing does not refuse: the
            // name guard is her naming doors', never a recovery's, so the
            // gathering comes back beside it as Put back would bring it.
            try restoreReadingRows(db, id: id, catchingUp: false)
            back.gatheringsToTrash += parts.acted.gatheringsToTrash.filter { $0.id == id }
        }

        func putBack(_ write: TagDeletionParts.ColumnWrite, column: String) throws -> Bool {
            try db.execute(
                sql: """
                    UPDATE reading SET \(column) = ?, updated_at = ?
                     WHERE id = ? AND deleted_at IS NULL AND \(column) IS ?
                    """,
                arguments: [write.before, nowStamp, write.readingID, write.after])
            return db.changesCount > 0
        }
        for write in parts.lanes {
            guard try putBack(write, column: "lanes") else { continue }
            back.lanes += parts.acted.lanes.filter { $0.gathering.id == write.readingID }
        }
        for write in parts.taggingLists {
            guard try putBack(write, column: "auto_tag_ids") else { continue }
            back.taggingListEntries += parts.acted.taggingListEntries.filter { $0.reading.id == write.readingID }
        }
        for write in parts.groupBys {
            guard try putBack(write, column: "grouping_tag_id") else { continue }
            back.groupBys += parts.acted.groupBys.filter { $0.reading.id == write.readingID }
        }
        return back
    }

    /// A tagging-list entry's or a group-by's match key: its reading and the
    /// subtree tag it names.
    private struct EntryKey: Hashable {
        let readingID: String
        let tagID: String

        init(_ entry: Queries.TagDeletionPlan.Entry) {
            readingID = entry.reading.id
            tagID = entry.tagID
        }
    }

    /// `items` grouped by `key`, the groups in first-appearance order, each
    /// group's items in their order.
    private static func grouped<T>(_ items: [T], by key: (T) -> String) -> [(String, [T])] {
        var order: [String] = []
        var groups: [String: [T]] = [:]
        for item in items {
            let k = key(item)
            if groups[k] == nil { order.append(k) }
            groups[k, default: []].append(item)
        }
        return order.map { ($0, groups[$0] ?? []) }
    }
}
