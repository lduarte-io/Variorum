import Foundation
import GRDB

/// The tag fold's write side (SyncSpec §7, `tag.path`;
/// notes/plans/vx-1186/design.md §4–§5). Two devices that each made a tag at
/// one `(wing_id, path)` before they met hold two live rows; the fold keeps
/// one (`tagKeeperOutranks`) and retires the other. Everything that moves an
/// application off a copy the fold retired goes through the one dedupe rule
/// here, so every device that meets the same rows keeps the same one.
extension SyncEngine {
    /// The target column of an application table.
    static func applicationTargetColumn(_ table: String) -> String {
        table == "post_tag" ? "post_id" : "block_id"
    }

    /// **THE ONE DEDUPE RULE** (design §4). Of the live applications of one
    /// fold class on one target — every live row of `table` on `targetID`
    /// whose tag resolves to the live root `rootID`, plus `subjectID` (a row
    /// about to land, or a local row being moved onto the root) — the
    /// SMALLEST id survives and is the one filed under the root; every other
    /// is tombstoned on `stamp`, keeping its own `tag_id`. The fold, an
    /// application's arrival and the pure-duplicate repair all call this, so
    /// two devices that meet the same rows in different orders keep the same
    /// row: a rule per site would keep the keeper's row on one device and the
    /// smaller id on another, and both rows die.
    ///
    /// Writes every LOCAL row it decides (the subject's local row included,
    /// when one is live), each enqueued explicitly; non-survivors are
    /// tombstoned before the survivor is filed under the root, so the
    /// live-unique index never sees two live rows of one pair. Returns
    /// whether the subject survives — a caller landing an arriving row writes
    /// that row itself. Cost ∝ the target's live applications.
    func fileUnderRoot(
        _ db: Database, table: String, targetID: String, rootID: String,
        subjectID: String, stamp: String, touched: inout TouchedRows
    ) throws -> Bool {
        let targetColumn = Self.applicationTargetColumn(table)
        let local = try Row.fetchAll(
            db,
            sql: "SELECT id, tag_id FROM \(table) WHERE \(targetColumn) = ? AND deleted_at IS NULL",
            arguments: [targetID]
        ).map { (id: $0["id"] as String, tagID: $0["tag_id"] as String) }
        let resolutions = try Queries.resolveTags(db, ids: local.map(\.tagID))
        let members = local.filter {
            $0.id == subjectID || resolutions[$0.tagID]?.liveRootID == rootID
        }
        let survivor = (members.map(\.id) + [subjectID]).min()!
        for member in members where member.id != survivor {
            try db.execute(
                sql: "UPDATE \(table) SET deleted_at = ? WHERE id = ?",
                arguments: [stamp, member.id])
            try enqueueExplicitly(db, table: table, rowID: member.id)
            touched.inlineRepairs += 1
        }
        if let kept = members.first(where: { $0.id == survivor }), kept.tagID != rootID {
            try db.execute(
                sql: "UPDATE \(table) SET tag_id = ? WHERE id = ?", arguments: [rootID, kept.id])
            try enqueueExplicitly(db, table: table, rowID: kept.id)
            touched.inlineRepairs += 1
        }
        return survivor == subjectID
    }

    /// An arriving LIVE application whose tag is live here: the pure-duplicate
    /// repair, through the one dedupe rule — any other live application of
    /// the tag's class on the same target is a duplicate of it.
    func fileArrivingApplicationUnderLiveTag(
        _ db: Database, _ row: SyncRow, touched: inout TouchedRows
    ) throws -> SyncRow {
        let targetColumn = Self.applicationTargetColumn(row.table)
        guard case .text(let tagID) = row.columns["tag_id"],
              case .text(let targetID) = row.columns[targetColumn],
              try Bool.fetchOne(
                  db, sql: "SELECT EXISTS (SELECT 1 FROM tag WHERE id = ? AND deleted_at IS NULL)",
                  arguments: [tagID]) ?? false
        else { return row }
        var resolved = row
        let stamp = nowStamp()
        if try !fileUnderRoot(
            db, table: row.table, targetID: targetID, rootID: tagID,
            subjectID: row.rowID, stamp: stamp, touched: &touched) {
            resolved.columns["deleted_at"] = .text(stamp)
            try enqueueExplicitly(db, table: row.table, rowID: row.rowID)
            touched.inlineRepairs += 1
        }
        return resolved
    }
}
