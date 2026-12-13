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
        // A live tag other than the root resolves to itself, so only rows
        // filed under the root or under a dead tag can be members (and the
        // subject's own row, whatever it is filed under).
        let local = try Row.fetchAll(
            db,
            sql: """
                SELECT a.id, a.tag_id FROM \(table) a JOIN tag t ON t.id = a.tag_id
                WHERE a.\(targetColumn) = ? AND a.deleted_at IS NULL
                  AND (a.tag_id = ? OR a.id = ? OR t.deleted_at IS NOT NULL)
                """,
            arguments: [targetID, rootID, subjectID]
        ).map { (id: $0["id"] as String, tagID: $0["tag_id"] as String) }
        let resolutions = try Queries.resolveTags(
            db, ids: local.map(\.tagID).filter { $0 != rootID })
        let members = local.filter {
            $0.id == subjectID || $0.tagID == rootID || resolutions[$0.tagID]?.liveRootID == rootID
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

    /// True for a `tag` row a fold RETIRED: dead, with a fold pointer.
    static func carriesFoldPointer(_ row: SyncRow) -> Bool {
        guard row.table == "tag", row.isTombstoned else { return false }
        if case .text = row.columns["folded_into"] { return true }
        return false
    }

    /// **W2** (design §5) — an arriving LIVE application whose tag is DEAD
    /// here, filed as an application of what the tag resolves to:
    /// - a live root: by the one dedupe rule — re-pointed to the root when it
    ///   survives, else tombstoned keeping its own `tag_id`; enqueued.
    /// - a deleted root with a live tag standing at the root's
    ///   `(wing_id, path)`: re-pointed to that live tag by name, through the
    ///   one dedupe rule (design D-6 — her delete-then-remake, and a fold made
    ///   before the pointer existed; PROVISIONAL P-1186-B1b-1).
    /// - a deleted root otherwise: re-filed to the root, so the orphan check
    ///   that follows gives it the root's own stamp (it joins the delete's
    ///   cascade, which the delete's undo finds by `tag_id` and stamp).
    /// - unresolved (a loop, or past the hop bound): left exactly as it is —
    ///   nothing moved, nothing stamped (design F3).
    /// A tag this store does not hold is a straggler, untouched.
    func fileArrivingApplicationUnderDeadTag(
        _ db: Database, _ row: SyncRow, touched: inout TouchedRows
    ) throws -> SyncRow {
        let targetColumn = Self.applicationTargetColumn(row.table)
        guard case .text(let tagID) = row.columns["tag_id"],
              case .text(let targetID) = row.columns[targetColumn],
              try Bool.fetchOne(
                  db, sql: "SELECT EXISTS (SELECT 1 FROM tag WHERE id = ? AND deleted_at IS NOT NULL)",
                  arguments: [tagID]) ?? false
        else { return row }
        let rootID: String
        switch try Queries.resolveTag(db, id: tagID) {
        case .unresolved:
            return row
        case .live(let live):
            rootID = live
        case .deleted(let deleted):
            guard let root = try Row.fetchOne(
                db, sql: "SELECT path, wing_id FROM tag WHERE id = ?", arguments: [deleted])
            else { return row }
            // 13i-a (R-13ia-1): same-(wing, path) is the §7 identity.
            if let byName = try String.fetchOne(
                db,
                sql: """
                    SELECT id FROM tag
                    WHERE path = ? AND wing_id = ? AND deleted_at IS NULL AND id <> ?
                    ORDER BY id LIMIT 1
                    """,
                arguments: [root["path"] as String, root["wing_id"] as String, deleted]) {
                rootID = byName
            } else {
                var refiled = row
                if deleted != tagID {
                    refiled.columns["tag_id"] = .text(deleted)
                    try enqueueExplicitly(db, table: row.table, rowID: row.rowID)
                    touched.inlineRepairs += 1
                }
                return refiled
            }
        }
        var resolved = row
        let stamp = nowStamp()
        if try fileUnderRoot(
            db, table: row.table, targetID: targetID, rootID: rootID,
            subjectID: row.rowID, stamp: stamp, touched: &touched) {
            resolved.columns["tag_id"] = .text(rootID)
        } else {
            resolved.columns["deleted_at"] = .text(stamp)
        }
        try enqueueExplicitly(db, table: row.table, rowID: row.rowID)
        touched.inlineRepairs += 1
        return resolved
    }

    /// **THE SETTLE** (design §5) — the one function that moves anything off
    /// a dead tag. For each dead tag T among `tagIDs`, resolved to its root R:
    /// - R live: each live application under T moves to R by the one dedupe
    ///   rule; each live tag whose `parent_id` is T is re-parented to R
    ///   (`parent_id` only — a stale path is the rename class); and, with
    ///   `colour`, the class's colour rules run.
    /// - R deleted: each live application under T is RE-FILED to R and
    ///   stamped dead with R's own `deleted_at` — it joins the delete's
    ///   cascade, which the delete's undo finds by `tag_id` and stamp. Sub-tags
    ///   are left as they are.
    /// - unresolved: nothing moved, nothing stamped (design F3).
    /// Idempotent; every write enqueued explicitly; no write touches a tag's
    /// `updated_at`, so two devices settling the same rows write the same
    /// bytes. Cost ∝ the tags asked and what is filed under them.
    func settleFoldedTags(
        _ db: Database, _ tagIDs: some Sequence<String>, colour: Bool, touched: inout TouchedRows
    ) throws {
        var colourRoots: Set<String> = []
        for tagID in Set(tagIDs).sorted() {
            guard try Bool.fetchOne(
                db, sql: "SELECT EXISTS (SELECT 1 FROM tag WHERE id = ? AND deleted_at IS NOT NULL)",
                arguments: [tagID]) ?? false
            else { continue }
            switch try Queries.resolveTag(db, id: tagID) {
            case .unresolved:
                continue
            case .live(let rootID):
                let stamp = nowStamp()
                for table in ["post_tag", "block_tag"] {
                    let targetColumn = Self.applicationTargetColumn(table)
                    let applications = try Row.fetchAll(
                        db,
                        sql: "SELECT id, \(targetColumn) AS target FROM \(table) WHERE tag_id = ? AND deleted_at IS NULL",
                        arguments: [tagID])
                    for application in applications {
                        _ = try fileUnderRoot(
                            db, table: table, targetID: application["target"], rootID: rootID,
                            subjectID: application["id"], stamp: stamp, touched: &touched)
                    }
                }
                let children = try String.fetchAll(
                    db, sql: "SELECT id FROM tag WHERE parent_id = ? AND deleted_at IS NULL",
                    arguments: [tagID])
                for child in children {
                    try db.execute(sql: "UPDATE tag SET parent_id = ? WHERE id = ?", arguments: [rootID, child])
                    try enqueueExplicitly(db, table: "tag", rowID: child)
                    touched.inlineRepairs += 1
                }
                colourRoots.insert(rootID)
            case .deleted(let rootID):
                guard let rootStamp = try String.fetchOne(
                    db, sql: "SELECT deleted_at FROM tag WHERE id = ?", arguments: [rootID])
                else { continue }
                for table in ["post_tag", "block_tag"] {
                    let applications = try String.fetchAll(
                        db, sql: "SELECT id FROM \(table) WHERE tag_id = ? AND deleted_at IS NULL",
                        arguments: [tagID])
                    for application in applications {
                        try db.execute(
                            sql: "UPDATE \(table) SET tag_id = ?, deleted_at = ? WHERE id = ?",
                            arguments: [rootID, rootStamp, application])
                        try enqueueExplicitly(db, table: table, rowID: application)
                        touched.inlineRepairs += 1
                    }
                }
            }
        }
        if colour {
            for rootID in colourRoots.sorted() {
                try settleClassColour(db, rootID: rootID, touched: &touched)
            }
        }
    }

    /// The colour rules of one live root's class (design §5, "The colour";
    /// R-1151-3's carry, made order-independent). The class's RETIRED members
    /// — every dead row whose fold chain reaches `rootID` — are taken in K's
    /// order (`tagKeeperOutranks`):
    /// - rule 1 (carry): the root's colour NULL and a member's not ⇒ the root
    ///   takes the member's stored value byte for byte (never parsed); the
    ///   root enqueued.
    /// - rule 2 (spent): the root's colour and a member's both set, and the
    ///   root NOT in the outbox (its colour is the server's) ⇒ the member's
    ///   colour becomes NULL; the member enqueued.
    /// State-driven, so a colour that reaches a retired copy late — a reject
    /// merge, the overlay's ride, a device that coloured its copy before it
    /// learned of the fold — is carried in any order; spending the member is
    /// what makes a carry happen once, and waiting for a clean root keeps a
    /// carry that a concurrent edit of the root rejects free to run again.
    /// A member B1 retired provisionally is neither carried nor spent until
    /// its own arriving row has landed: that row says whether it was folded
    /// (its colour then carried like any member's) or deleted (a new tag
    /// takes nothing of a deleted one's colour).
    /// No write touches `updated_at`.
    func settleClassColour(_ db: Database, rootID: String, touched: inout TouchedRows) throws {
        guard let root = try Row.fetchOne(
            db, sql: "SELECT color FROM tag WHERE id = ? AND deleted_at IS NULL", arguments: [rootID])
        else { return }
        var rootColour: String? = root["color"]
        var members: [(rank: TagRank, colour: String?)] = []
        var frontier = [rootID]
        var seen: Set<String> = [rootID]
        while let next = frontier.popLast() {
            let rows = try Row.fetchAll(
                db,
                sql: "SELECT id, created_at, color FROM tag WHERE folded_into = ? AND deleted_at IS NOT NULL",
                arguments: [next])
            for row in rows {
                let id: String = row["id"]
                guard seen.insert(id).inserted else { continue }
                frontier.append(id)
                if touched.provisionalTagIDs.contains(id), !touched.landedTagIDs.contains(id) { continue }
                members.append((TagRank(id: id, createdAt: row["created_at"]), row["color"]))
            }
        }
        for member in members.sorted(by: { Self.tagKeeperOutranks($0.rank, $1.rank) }) {
            guard let colour = member.colour else { continue }
            if rootColour == nil {
                try db.execute(sql: "UPDATE tag SET color = ? WHERE id = ?", arguments: [colour, rootID])
                try enqueueExplicitly(db, table: "tag", rowID: rootID)
                touched.inlineRepairs += 1
                rootColour = colour
            } else if try !isEnqueued(db, table: "tag", rowID: rootID) {
                try db.execute(sql: "UPDATE tag SET color = NULL WHERE id = ?", arguments: [member.rank.id])
                try enqueueExplicitly(db, table: "tag", rowID: member.rank.id)
                touched.inlineRepairs += 1
            }
        }
    }

    /// **B2 — a loop is broken by rank** (design §8). Pointers K wrote run
    /// from a later-ranked copy to an earlier one and cannot loop; a pointer
    /// the heal wrote against K's order can, when it meets a K-ordered fold of
    /// the same pair. For each retirement the batch landed or a fold in it
    /// wrote, the chain from its target is walked; when it returns to that
    /// row, the member K ranks first is made live again (`deleted_at` and
    /// `folded_into` NULL) — unless a live tag already stands at its
    /// `(wing_id, path)`, in which case its pointer is set to that live tag,
    /// so the live-unique index never refuses the repair. Every member joins
    /// the settle that follows. No write touches `updated_at`, so every device
    /// that meets the loop writes the same bytes; each write enqueued
    /// explicitly. Runs before the settle. Cost ∝ those retirements' chains.
    func breakFoldLoops(_ db: Database, touched: inout TouchedRows) throws {
        for retired in touched.landedTagIDs.union(touched.foldedTagIDs).sorted() {
            var members: [TagRank] = []
            var seen: Set<String> = []
            var next: String? = retired
            var closes = false
            while let id = next, seen.count <= Queries.tagFoldHopBound, seen.insert(id).inserted {
                guard let row = try Row.fetchOne(
                    db, sql: "SELECT created_at, folded_into FROM tag WHERE id = ? AND deleted_at IS NOT NULL",
                    arguments: [id]),
                    let pointer: String = row["folded_into"]
                else { break }
                members.append(TagRank(id: id, createdAt: row["created_at"]))
                if pointer == retired {
                    closes = true
                    break
                }
                next = pointer
            }
            guard closes, let first = members.min(by: { Self.tagKeeperOutranks($0, $1) }),
                  let place = try Row.fetchOne(
                      db, sql: "SELECT wing_id, path FROM tag WHERE id = ?", arguments: [first.id])
            else { continue }
            if let live = try String.fetchOne(
                db,
                sql: "SELECT id FROM tag WHERE wing_id = ? AND path = ? AND deleted_at IS NULL",
                arguments: [place["wing_id"] as String, place["path"] as String]) {
                try db.execute(sql: "UPDATE tag SET folded_into = ? WHERE id = ?", arguments: [live, first.id])
            } else {
                try db.execute(
                    sql: "UPDATE tag SET deleted_at = NULL, folded_into = NULL WHERE id = ?", arguments: [first.id])
            }
            try enqueueExplicitly(db, table: "tag", rowID: first.id)
            touched.inlineRepairs += 1
            touched.foldedTagIDs.formUnion(members.map(\.id))
        }
    }

    /// The settle's post-batch occasions (design §5), all ∝ the batch: every
    /// `tag` row the batch landed or merged and every copy a fold in it
    /// retired — each with every row whose fold chain reaches it (a live
    /// root's members, a deleted root's members) — and the parent of every
    /// live tag the batch landed under a dead tag. Runs FIRST among the
    /// post-batch repairs, so the Journal keeper, the wing mend, the
    /// sample-library dedupe and the furniture fold read settled rows.
    func settleBatchTags(_ db: Database, touched: inout TouchedRows) throws {
        var asked = touched.landedTagIDs.union(touched.foldedTagIDs)
        guard !asked.isEmpty else { return }
        for landed in touched.landedTagIDs.sorted() {
            if let parent = try String.fetchOne(
                db,
                sql: """
                    SELECT p.id FROM tag c JOIN tag p ON p.id = c.parent_id
                    WHERE c.id = ? AND c.deleted_at IS NULL AND p.deleted_at IS NOT NULL
                    """,
                arguments: [landed]) {
                asked.insert(parent)
            }
        }
        var frontier = Array(asked)
        while let next = frontier.popLast() {
            let members = try String.fetchAll(
                db, sql: "SELECT id FROM tag WHERE folded_into = ?", arguments: [next])
            for member in members where asked.insert(member).inserted {
                frontier.append(member)
            }
        }
        try settleFoldedTags(db, asked, colour: true, touched: &touched)
    }

    /// **THE PUSH'S PRE-PASS** (design §5, the settle's third occasion):
    /// before a drain iteration builds its batch, every live application and
    /// live sub-tag in the OUTBOX that is filed under a RETIRED tag has that
    /// tag settled. It is the one occasion for rows a LOCAL act revived under
    /// a copy a fold retired meanwhile — a note or block put back, a restore,
    /// an undone untag — which no batch lands. Until the device's next round
    /// the note reads as not wearing that tag (the recorded window). One read
    /// ∝ the outbox; a write only when it finds such a row.
    func settleOutboxFiledUnderRetiredTags() async throws {
        let retired = try await database.read { db in try Self.retiredTagsTheOutboxFilesUnder(db) }
        guard !retired.isEmpty else { return }
        try await applyingRemoteWithDeferredFKs { db in
            var touched = TouchedRows()
            try self.settleFoldedTags(db, retired, colour: false, touched: &touched)
        }
    }

    /// The retired tags the outbox's live applications and live sub-tags are
    /// filed under.
    static func retiredTagsTheOutboxFilesUnder(_ db: Database) throws -> [String] {
        try String.fetchAll(
            db,
            sql: """
                SELECT a.tag_id FROM sync_outbox o
                JOIN post_tag a ON o.table_name = 'post_tag' AND a.id = o.row_id
                JOIN tag t ON t.id = a.tag_id
                WHERE a.deleted_at IS NULL AND t.deleted_at IS NOT NULL AND t.folded_into IS NOT NULL
                UNION
                SELECT a.tag_id FROM sync_outbox o
                JOIN block_tag a ON o.table_name = 'block_tag' AND a.id = o.row_id
                JOIN tag t ON t.id = a.tag_id
                WHERE a.deleted_at IS NULL AND t.deleted_at IS NOT NULL AND t.folded_into IS NOT NULL
                UNION
                SELECT c.parent_id FROM sync_outbox o
                JOIN tag c ON o.table_name = 'tag' AND c.id = o.row_id
                JOIN tag t ON t.id = c.parent_id
                WHERE c.deleted_at IS NULL AND t.deleted_at IS NOT NULL AND t.folded_into IS NOT NULL
                """)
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
