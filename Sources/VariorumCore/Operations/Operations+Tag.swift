import Dependencies
import Foundation
import GRDB

// Hierarchical tags. `path` is the ONE deliberate denormalization in the
// model (parent names copied downward), so the two ops that touch names —
// renameTag and deleteTag — own keeping the subtree coherent, each in one
// transaction. Subtree deletion is an ops-layer loop by design: recursive
// triggers stay off, and each tag row's own trigger tombstones its
// applications.
extension Operations {
    /// `wingID` (13i-d U5 — R-13ia-1: the vocabulary is PER-WING): the wing
    /// the tag is born in. nil = the PARENT's wing for a child, Home for a
    /// root (every existing caller). A child is always born in its parent's
    /// wing; naming a different wing for it refuses (`tagNotFound` — that
    /// parent does not exist in that library). Path uniqueness is per wing
    /// (`uq_tag_path_live` is `(wing_id, path)`), so a path another wing
    /// wears is a legal twin.
    @discardableResult
    public func createTag(
        parent parentID: String? = nil, name: String, wingID: String? = nil
    ) throws -> Tag {
        try database.write { db in
            try insertTag(db, parent: parentID, name: name, wingID: wingID)
        }
    }

    /// `createTag`'s body at db level — shared with the cross-wing doors'
    /// adoption, which mints a destination's missing path chain inside its
    /// own transaction (13i-d U5).
    ///
    /// `color` (VX-1109): the colour a minted tag is born with — nil for every
    /// door of hers (a new tag has none); the cross-wing adoption passes the
    /// same-path source tag's (`adoptPath`).
    func insertTag(
        _ db: Database, parent parentID: String?, name: String, wingID: String?, color: String? = nil
    ) throws -> Tag {
        // VX-357 — the row-level guarantee for every tag mint (`createTag`,
        // `adoptPath`'s chains): U+0000 removed before the guard and the path.
        let name = StoredText.stripped(name)
        guard !name.isEmpty, !name.contains("/") else {
            throw OperationError.invalidTagName(name: name)
        }
        var path = name
        var wing = wingID ?? ""
        if let parentID {
            let parent = try liveTag(db, parentID)
            if let wingID, wingID != parent.wingId {
                throw OperationError.tagNotFound(id: parentID)
            }
            path = parent.path + "/" + name
            wing = parent.wingId
        }
        try requireLiveWing(db, wing)
        try ensureNoLiveTagPath(db, path, wingID: wing)
        let now = date.now
        let tag = Tag(
            id: newID(), ownerId: currentOwnerID(), parentId: parentID,
            name: name, path: path, wingId: wing, color: color, createdAt: now, updatedAt: now)
        try tag.insert(db)
        return tag
    }

    /// Rewrites `name` plus the materialized `path` of the tag AND its whole
    /// live subtree, in one transaction. Bounded by subtree size — fine
    /// locally; under sync it is plain metadata CAS per row (AppSpec §9).
    public func renameTag(_ id: String, newName: String) throws {
        let newName = StoredText.stripped(newName)  // VX-357
        try database.write { db in
            _ = try writeTagRename(db, id, newName: newName)
        }
    }

    /// `renameTag`'s row work inside a caller's transaction (VX-1050 — the
    /// VX-1085 run, batch 6: the MCP door's `rename_tag` runs it under its
    /// guard and registers its own client-named entry, `Operations+MCPTagRename`).
    /// The whole body moved, nothing in it did; `newName` arrives stripped of
    /// U+0000 (VX-357 — the caller's). Returns the tag as it stood before the
    /// act and after it (the same row when the name already was `newName`:
    /// nothing written).
    @discardableResult
    func writeTagRename(_ db: Database, _ id: String, newName: String) throws -> (before: Tag, after: Tag) {
        guard !newName.isEmpty, !newName.contains("/") else {
            throw OperationError.invalidTagName(name: newName)
        }
        var tag = try liveTag(db, id)
        let before = tag
        guard tag.name != newName else { return (before, before) }
        // path always ends with the tag's own name (path = parent path
        // + "/" + name), so the rename swaps just that suffix.
        let oldPath = tag.path
        let newPath = String(oldPath.dropLast(tag.name.count)) + newName
        try ensureNoLiveTagPath(db, newPath, wingID: tag.wingId, excluding: id)

        let now = date.now
        tag.name = newName
        tag.path = newPath
        tag.updatedAt = now
        try tag.update(db)

        // Descendants: swap the old prefix for the new one. SQLite's
        // substr counts Unicode code points, so lengths are measured in
        // unicodeScalars, not Swift graphemes. 13i-d U5 (F-U5-2): the
        // subtree is the TAG's WING's — another wing's same-path tags are
        // another library's vocabulary (R-13ia-1) and stay as they are.
        let oldPrefix = oldPath + "/"
        try db.execute(
            sql: """
                UPDATE tag SET path = ? || substr(path, ?), updated_at = ?
                WHERE deleted_at IS NULL AND wing_id = ? AND substr(path, 1, ?) = ?
                """,
            arguments: [
                newPath,
                oldPath.unicodeScalars.count + 1,
                DateFormatter.variorumISO8601.string(from: now),
                tag.wingId,
                oldPrefix.unicodeScalars.count,
                oldPrefix,
            ])
        return (before, tag)
    }

    /// Tombstones the tag and its entire live subtree (ops-layer loop; the
    /// per-tag trigger tombstones each tag's applications) — and, beside the
    /// tags, what the door CONFIRMED (notes/plans/vx-1323/design.md D-4).
    ///
    /// `confirmed` is the plan the door showed (`Queries.tagDeletionPlan`).
    /// Inside the one transaction the plan is read again and only what is in
    /// BOTH is written, on the delete's one stamp (`writeTagDeletionParts`):
    /// a gathering whose rule can never match again to the Trash, a dead lane
    /// out of a gathering that stays, a tagging-list entry, a stored group-by.
    /// Something that died after the confirm was drawn stays, a leftover that
    /// reads honestly; something the confirm listed that is gone is skipped.
    /// Every caller says what it confirms: with `.empty` the plan is not read
    /// and the delete is the tags alone. Answers what it did.
    ///
    /// **ONE structural-undo entry, "Delete Tag"** (VX-247):
    /// the inverse revives the subtree's tag rows AND their applications dead
    /// on the delete's EXACT stamp, then the parts that still read as the act
    /// left them; the redo re-applies exactly what the undo revived and
    /// records its own stamp for the next undo; a half that finds nothing of
    /// its partner's result is QUIET and retires the entry (VX-246 U2). The
    /// registration lives HERE, so every door into the act — Settings ▸ Tags'
    /// trash and its context row on the Mac, the phone's tag manager — rides
    /// the one road (no AI road deletes a tag). Put back after the session is
    /// VX-238.
    @discardableResult
    public func deleteTag(
        _ id: String, removing confirmed: Queries.TagDeletionPlan
    ) throws -> TagDeletionResult {
        let record = try database.write { db in
            let tag = try liveTag(db, id)
            return try writeTagDeletion(db, roots: [tag], confirmed: confirmed, now: date.now)
        }
        registerTagDeletionEntry(record, label: Self.deleteTagUndoLabel)
        return TagDeletionResult(tagIDs: record.pass.tagIDs, removed: record.parts.acted)
    }

    /// **The delete's one body** — her delete and its redo: the plan read
    /// again over the roots' live subtrees and the parts in both it and
    /// `confirmed` written (only when something is confirmed), then each
    /// root's subtree tombstoned, all on `now`'s one stamp. A root already
    /// taken by an earlier root's subtree is skipped.
    func writeTagDeletion(
        _ db: Database, roots: [Tag], confirmed: Queries.TagDeletionPlan, now: Date
    ) throws -> TagDeletionRecord {
        let stamp = DateFormatter.variorumISO8601.string(from: now)
        var parts = TagDeletionParts.none
        if !confirmed.writesNothing || !confirmed.stoppingBooks.isEmpty {
            let fresh = try Queries.tagDeletionPlan(db, rootIDs: roots.map(\.id), now: now)
            parts = try writeTagDeletionParts(db, fresh: fresh, confirmed: confirmed, now: now)
        }
        var tagIDs: [String] = []
        for root in roots {
            guard try Tag.fetchOne(db, key: root.id)?.deletedAt == nil else { continue }
            tagIDs += try tombstoneTagSubtree(db, root, stamp: stamp).tagIDs
        }
        return TagDeletionRecord(pass: TagDeletionPass(tagIDs: tagIDs, stamp: stamp), parts: parts)
    }

    /// The undo entry's words — "Undo Delete Tag" / "Redo Delete Tag", the
    /// act's own verb (`.deleteTag`'s "Delete Tag…", without the ellipsis).
    public static let deleteTagUndoLabel = "Delete Tag"

    /// **VX-840 (the VX-828 run, batch E) — DELETE THE CHECKED UNUSED TAGS,
    /// ONE ACT.** Settings ▸ Tags' sweep door: her ask, *"delete every tag
    /// that's not on a note currently"*. The fork's ruling (the run record,
    /// "Batch E — THE FORK'S RULING"; PROVISIONAL P-828-4):
    ///
    /// - **ONE write, ONE stamp, ONE undo entry, "Delete Unused Tags".** Each
    ///   subtree goes through `deleteTag`'s own row body (`tombstoneTagSubtree`
    ///   — the subtree rule, the per-tag cascade trigger), the passes join
    ///   into one `TagDeletionPass`, and the entry is VX-247's unchanged — its
    ///   inverse walks a pass in path order (parents first, each revived path
    ///   rebuilt from its live parent), so a pass over several roots needs no
    ///   new undo code; its redo re-deletes exactly what the undo revived (the
    ///   single delete's own redo: a tag applied between the undo and the
    ///   redo goes again with its application — accepted at the ruling).
    /// - **Confirmed ∩ still-qualifying, subtree-aware (batch D's rule carried
    ///   to subtrees), decided INSIDE the write** — a check made before it is
    ///   a snapshot. Walking the confirmed ids in path order, a tag's subtree
    ///   is taken only when the tag is still live, still unused by both halves
    ///   of `Queries.unusedTags`' rule — nothing names a tag of its subtree
    ///   (`Queries.NamedTagSubtrees`, read once over the confirmed tags'
    ///   wings) and nothing wears one (`Queries.tagSubtreeIsWorn`,
    ///   `.library(countingTrashRevivable: true)`) — and every live tag under
    ///   it NOW was confirmed (a child minted since the sheet opened keeps its
    ///   ancestors: the act never deletes more than the sheet showed). A tag
    ///   that fails goes no further; its confirmed children are asked on their
    ///   own.
    /// - **Nothing left ⇒ nothing written** — no row, no outbox entry, no undo
    ///   entry; the answer is empty and the door speaks the refusal.
    ///
    /// Returns every tag id it tombstoned, path order (the receipt's count).
    @discardableResult
    public func deleteUnusedTags(_ confirmedIDs: [String]) throws -> [String] {
        let confirmed = Set(confirmedIDs)
        guard !confirmed.isEmpty else { return [] }
        let pass = try database.write { db -> TagDeletionPass? in
            let marks = databaseQuestionMarks(count: confirmed.count)
            let candidates = try Tag.fetchAll(
                db,
                sql: "SELECT * FROM tag WHERE deleted_at IS NULL AND id IN (\(marks)) ORDER BY path, id",
                arguments: StatementArguments(confirmed.sorted()))
            guard !candidates.isEmpty else { return nil }
            let now = date.now
            let stamp = DateFormatter.variorumISO8601.string(from: now)
            // Every live tag of the candidates' stored wings: each candidate's
            // whole subtree is among them (`tagSubtree`'s rule).
            let wings = Array(Set(candidates.map(\.wingId))).sorted()
            let vocabulary = try Tag.fetchAll(
                db,
                sql: """
                    SELECT * FROM tag WHERE deleted_at IS NULL
                       AND wing_id IN (\(databaseQuestionMarks(count: wings.count)))
                    """,
                arguments: StatementArguments(wings))
            let named = try Queries.NamedTagSubtrees(db, tags: vocabulary, now: now)
            var taken: [String] = []
            var takenSet: Set<String> = []
            for tag in candidates where !takenSet.contains(tag.id) {
                guard !named.holds(tag) else { continue }
                guard try !Queries.tagSubtreeIsWorn(
                    db, tagID: tag.id, scope: .library(countingTrashRevivable: true))
                else { continue }
                let subtree = try Queries.tagSubtree(db, rootID: tag.id).map(\.id)
                guard confirmed.isSuperset(of: subtree) else { continue }
                let ids = try tombstoneTagSubtree(db, tag, stamp: stamp).tagIDs
                taken += ids
                takenSet.formUnion(ids)
            }
            return taken.isEmpty ? nil : TagDeletionPass(tagIDs: taken, stamp: stamp)
        }
        guard let pass else { return [] }
        // Nothing names an unused tag, so the sweep writes no parts beside it.
        registerTagDeletionEntry(TagDeletionRecord(pass: pass, parts: .none), label: Self.deleteUnusedTagsUndoLabel)
        return pass.tagIDs
    }

    /// The sweep's undo entry's words — "Undo Delete Unused Tags" / "Redo
    /// Delete Unused Tags", the door's own verb (`.deleteUnusedTags`).
    public static let deleteUnusedTagsUndoLabel = "Delete Unused Tags"

    /// What ONE tombstone pass over a tag subtree wrote (VX-247): the tag rows
    /// it tombstoned, parents before children (path order), and the stamp —
    /// the same stamp the cascade trigger gave each row's applications.
    struct TagDeletionPass: Equatable, Sendable {
        let tagIDs: [String]
        let stamp: String
    }

    /// The delete's row work: the tag and every LIVE tag under its CURRENT
    /// path in its own wing (13i-d U5, F-U5-2 — another wing's same-path tags
    /// are another library's vocabulary), tombstoned on one stamp; each
    /// row's trigger tombstones its live applications on that stamp.
    private func tombstoneTagSubtree(
        _ db: Database, _ tag: Tag, stamp nowStamp: String
    ) throws -> TagDeletionPass {
        let prefix = tag.path + "/"
        let subtree = """
            deleted_at IS NULL
              AND (id = ? OR (wing_id = ? AND substr(path, 1, ?) = ?))
            """
        let subtreeArguments: StatementArguments = [
            tag.id, tag.wingId, prefix.unicodeScalars.count, prefix,
        ]
        let ids = try String.fetchAll(
            db, sql: "SELECT id FROM tag WHERE \(subtree) ORDER BY path, id",
            arguments: subtreeArguments)
        try db.execute(
            sql: "UPDATE tag SET deleted_at = ?, updated_at = ? WHERE \(subtree)",
            arguments: [nowStamp, nowStamp] + subtreeArguments)
        return TagDeletionPass(tagIDs: ids, stamp: nowStamp)
    }

    /// ONE entry over the delete (VX-247): each half hands its partner
    /// exactly what it changed — the inverse the rows it revived, the redo
    /// the rows it tombstoned and their stamp — so a half never runs over a
    /// part its partner did not move (VX-246 U2's parts record). VX-840: the
    /// label is the act's (a single delete's "Delete Tag", the sweep's
    /// "Delete Unused Tags"); the machinery is one.
    private func registerTagDeletionEntry(_ first: TagDeletionRecord, label: String) {
        let lastDeletion = LockIsolated(first)
        let lastRevival = LockIsolated(TagRevival.none)
        undoStack?.register(
            label: label,
            inverse: { ops in
                let revived = try ops.undoTagDeletion(lastDeletion.value)
                guard !revived.isEmpty else { return false }
                lastRevival.setValue(revived)
                return true
            },
            redo: { ops in
                guard let again = try ops.redoTagDeletion(lastRevival.value) else { return false }
                lastDeletion.setValue(again)
                return true
            })
    }

    /// **The INVERSE of a tag delete, whole** (notes/plans/vx-1323/design.md
    /// D-5) — ONE transaction, all or nothing: the tags and their
    /// applications (`reviveTagRows`), then the parts beside them that still
    /// read as the act left them (`restoreTagDeletionParts`). A refusal of the
    /// tags (`duplicateTagPath`) rolls back everything, so nothing comes back
    /// and the entry stays for retry. Returns what it put back; empty is the
    /// QUIET answer.
    func undoTagDeletion(_ record: TagDeletionRecord) throws -> TagRevival {
        try database.write { db in
            let now = date.now
            let tagIDs = try reviveTagRows(
                db, record.pass, nowStamp: DateFormatter.variorumISO8601.string(from: now))
            let parts = try restoreTagDeletionParts(db, record, now: now)
            return TagRevival(tagIDs: tagIDs, parts: parts)
        }
    }

    /// **The RE-APPLY** — the delete again, through its one body
    /// (`writeTagDeletion`), over exactly the tags the undo revived that
    /// still stand (so a child she made under one since goes with it, as a
    /// take branched since an undo goes with a re-deleted block — the
    /// cascade's precedent; the next undo brings it back on this stamp), with
    /// the parts the undo put back as its confirm, on ONE fresh stamp — so a
    /// redo never removes anything its undo did not return. Nil when every
    /// revived tag is already gone (QUIET).
    func redoTagDeletion(_ revival: TagRevival) throws -> TagDeletionRecord? {
        try database.write { db in
            let now = date.now
            var roots: [Tag] = []
            for id in revival.tagIDs {
                guard let tag = try Tag.fetchOne(db, key: id), tag.deletedAt == nil else { continue }
                roots.append(tag)
            }
            guard !roots.isEmpty else { return nil }
            let record = try writeTagDeletion(db, roots: roots, confirmed: revival.parts, now: now)
            return record.pass.tagIDs.isEmpty ? nil : record
        }
    }

    /// **The tags' half of a tag delete's inverse** (VX-247), in a transaction
    /// of its own — the entry's whole inverse is `undoTagDeletion`, which runs
    /// the same body (`reviveTagRows`) and then the parts. Revives, parents
    /// first, each tag the pass tombstoned that is STILL dead on the pass's
    /// stamp, with its applications dead on that same stamp — exact-row flips,
    /// never a fresh row, and no applying act (an exact-row revival seats
    /// nothing; the memberships intake seated when she tagged never left).
    /// Returns the tags it revived, path order; empty is the QUIET answer.
    ///
    /// Divergence is left alone quietly (the standing bucket): a tag alive
    /// again, or dead on another stamp, is not this act's result; one whose
    /// parent no longer stands, or whose wing is gone, stays dead (there is
    /// no road to bring those back, so a refusal would wedge the stack) —
    /// and so does everything under it. **A live tag holding the same path
    /// in the wing REFUSES** (`duplicateTagPath` — resolvable: rename that
    /// tag, then undo again): it is hers, made since, and the path is unique.
    /// An application revives only onto a live note or block, and never
    /// beside a live twin of itself (`uq_post_tag_live` / `uq_block_tag_live`).
    ///
    /// **The path is REBUILT, never revived as stored** (ladder r1 F-2):
    /// `path` is the ONE deliberate denormalization and `renameTag` rewrites
    /// only LIVE descendants, so a parent renamed while this tag lay dead left
    /// its stored path stale — reviving it as stored put `life/goals` under
    /// `home`, broke subtree matching (gatherings, tag listings and search walk
    /// paths) and let a later delete of `home` miss it. Each revived tag takes
    /// its LIVE parent's CURRENT path plus its own name (a root, its name), and
    /// the live-unique check reads that rebuilt path. The pass is walked in its
    /// delete-time path order — coherent when the pass was written, so parents
    /// come first and each child reads its revived parent's rebuilt path.
    ///
    /// **A tag sync retired since is not this act's result** (the fold's
    /// pointer, `folded_into` — notes/plans/vx-1323/design.md D-5): it lives
    /// on as its survivor and is never revived. A revived tag whose stored
    /// parent is a copy sync retired takes its parent through the resolver
    /// (`Queries.resolveTag`) — the survivor's path, and the survivor as its
    /// parent, as the fold's own settle re-parents a live child.
    func revertTagDeletion(_ pass: TagDeletionPass) throws -> [String] {
        try database.write { db in
            try reviveTagRows(db, pass, nowStamp: DateFormatter.variorumISO8601.string(from: date.now))
        }
    }

    /// `revertTagDeletion`'s body inside the caller's transaction (the whole
    /// inverse runs it first, then the parts).
    func reviveTagRows(_ db: Database, _ pass: TagDeletionPass, nowStamp: String) throws -> [String] {
        var revived: [String] = []
        guard !pass.tagIDs.isEmpty else { return revived }
        let marks = Array(repeating: "?", count: pass.tagIDs.count).joined(separator: ",")
        let dead = try Tag.fetchAll(
            db,
            sql: """
                SELECT * FROM tag
                 WHERE id IN (\(marks)) AND deleted_at = ? AND folded_into IS NULL
                 ORDER BY path, id
                """,
            arguments: StatementArguments(pass.tagIDs + [pass.stamp]))
        for tag in dead {
            var path = tag.name
            var parentID = tag.parentId
            if let storedParent = tag.parentId {
                guard case .live(let rootID) = try Queries.resolveTag(db, id: storedParent),
                      let parent = try Tag.fetchOne(db, key: rootID)
                else { continue }
                path = parent.path + "/" + tag.name
                parentID = rootID
            }
            let wingStands = try tag.wingId.isEmpty || Queries.wingIsLive(db, id: tag.wingId)
            guard wingStands else { continue }
            try ensureNoLiveTagPath(db, path, wingID: tag.wingId, excluding: tag.id)
            try db.execute(
                sql: "UPDATE tag SET deleted_at = NULL, path = ?, parent_id = ?, updated_at = ? WHERE id = ?",
                arguments: [path, parentID, nowStamp, tag.id])
            try db.execute(
                sql: Self.revivePostTagApplicationsSQL, arguments: [tag.id, pass.stamp])
            try db.execute(
                sql: Self.reviveBlockTagApplicationsSQL, arguments: [tag.id, pass.stamp])
            revived.append(tag.id)
        }
        return revived
    }

    /// The inverse's application revivals — one tag's `post_tag` rows dead on
    /// the pass's stamp, onto a live note, never beside a live twin. Arguments:
    /// `[tagID, stamp]`. A constant so the plan pin reads the shipped statement.
    ///
    /// **P1 (ladder r1 F-1):** the live-target guard is a CORRELATED `EXISTS`
    /// that seeks the one note by its key. The first form — `post_id IN (SELECT
    /// id FROM container WHERE deleted_at IS NULL)` — is a list subquery SQLite
    /// materialises by scanning the whole table, once per revived tag: an undo
    /// that cost the size of the store. Same rows either way.
    static let revivePostTagApplicationsSQL = """
        UPDATE post_tag SET deleted_at = NULL
        WHERE tag_id = ? AND deleted_at = ?
          AND EXISTS (SELECT 1 FROM container c
                       WHERE c.id = post_tag.post_id AND c.deleted_at IS NULL)
          AND NOT EXISTS (SELECT 1 FROM post_tag twin
                           WHERE twin.tag_id = post_tag.tag_id
                             AND twin.post_id = post_tag.post_id
                             AND twin.deleted_at IS NULL)
        """

    /// `revivePostTagApplicationsSQL`'s block twin: onto a live block, seeked
    /// by its key (the block table is the store's largest but one).
    static let reviveBlockTagApplicationsSQL = """
        UPDATE block_tag SET deleted_at = NULL
        WHERE tag_id = ? AND deleted_at = ?
          AND EXISTS (SELECT 1 FROM block b
                       WHERE b.id = block_tag.block_id AND b.deleted_at IS NULL)
          AND NOT EXISTS (SELECT 1 FROM block_tag twin
                           WHERE twin.tag_id = block_tag.tag_id
                             AND twin.block_id = block_tag.block_id
                             AND twin.deleted_at IS NULL)
        """

    // MARK: - Application

    /// Applying a tag to a note is an APPLYING ACT (13i-b U1): it fires
    /// intake on every living book whose rule hears the tag, in this same
    /// transaction (`insertPostTag` — the one application road). Removing a
    /// tag is a non-event: it never evicts a member (§19, ratified §24).
    @discardableResult
    public func applyTag(_ tagID: String, toPost postID: String) throws -> PostTag {
        try database.write { db in
            let tag = try liveTag(db, tagID)
            let post = try livePost(db, postID)
            // 13i-d U5 (F-U5-2): a tag of ANOTHER wing does not exist in this
            // note's library (§9; the outflow check's own answer). Compared
            // as surfaces READ the wings — a dangling pointer is Home's.
            guard try sameEffectiveWing(db, tag.wingId, post.wingId) else {
                throw OperationError.tagNotFound(id: tagID)
            }
            guard try liveApplication(db, table: "post_tag", tagID: tagID,
                                      targetColumn: "post_id", targetID: postID) == nil
            else { throw OperationError.alreadyTagged(tagID: tagID, targetID: postID) }
            return try insertPostTag(db, tagID: tagID, postID: postID, now: date.now)
        }
    }

    public func removeTag(_ tagID: String, fromPost postID: String) throws {
        try database.write { db in _ = try removePostTagApplication(db, tagID: tagID, postID: postID) }
    }

    /// `removeTag(_:fromPost:)`'s row body inside the caller's transaction
    /// (VX-184 U3 — extracted byte-for-byte so the MCP door's `remove_tag`
    /// takes HER road): the live application tombstoned — a NON-EVENT for
    /// intake (no living book hears an un-tag; §19) — or `tagNotApplied`.
    /// Returns the application's id (the door's undo restores that exact row).
    func removePostTagApplication(_ db: Database, tagID: String, postID: String) throws -> String {
        guard let id = try liveApplication(db, table: "post_tag", tagID: tagID,
                                           targetColumn: "post_id", targetID: postID)
        else { throw OperationError.tagNotApplied(tagID: tagID, targetID: postID) }
        try db.execute(
            sql: "UPDATE post_tag SET deleted_at = ? WHERE id = ?",
            arguments: [DateFormatter.variorumISO8601.string(from: date.now), id])
        return id
    }

    @discardableResult
    public func applyTag(_ tagID: String, toBlock blockID: String) throws -> BlockTag {
        try database.write { db in
            _ = try liveTag(db, tagID)
            _ = try liveBlock(db, blockID)
            guard try liveApplication(db, table: "block_tag", tagID: tagID,
                                      targetColumn: "block_id", targetID: blockID) == nil
            else { throw OperationError.alreadyTagged(tagID: tagID, targetID: blockID) }
            let application = BlockTag(id: newID(), tagId: tagID, blockId: blockID, createdAt: date.now)
            try application.insert(db)
            return application
        }
    }

    public func removeTag(_ tagID: String, fromBlock blockID: String) throws {
        try database.write { db in
            guard let id = try liveApplication(db, table: "block_tag", tagID: tagID,
                                               targetColumn: "block_id", targetID: blockID)
            else { throw OperationError.tagNotApplied(tagID: tagID, targetID: blockID) }
            try db.execute(
                sql: "UPDATE block_tag SET deleted_at = ? WHERE id = ?",
                arguments: [DateFormatter.variorumISO8601.string(from: date.now), id])
        }
    }

    // MARK: - Internals

    /// Uniqueness is `(wing_id, path)` over live rows (R-13ia-1 — 13i-d U5
    /// F-U5-2: this probe was store-wide, so a path another wing wore refused
    /// a legal twin).
    private func ensureNoLiveTagPath(
        _ db: Database, _ path: String, wingID: String, excluding excludedID: String? = nil
    ) throws {
        let existing = try Int.fetchOne(
            db,
            sql: """
                SELECT COUNT(*) FROM tag
                WHERE path = ? AND wing_id = ? AND deleted_at IS NULL AND id <> ?
                """,
            arguments: [path, wingID, excludedID ?? ""]) ?? 0
        if existing > 0 {
            throw OperationError.duplicateTagPath(path: path)
        }
    }

    /// Do two stored wing pointers name the same library as surfaces READ
    /// them (a dangling pointer reads as Home — `Queries.sameEffectiveWing`)?
    func sameEffectiveWing(_ db: Database, _ a: String, _ b: String) throws -> Bool {
        try Queries.sameEffectiveWing(db, a, b)
    }

    func liveApplication(
        _ db: Database, table: String, tagID: String, targetColumn: String, targetID: String
    ) throws -> String? {
        try String.fetchOne(
            db,
            sql: "SELECT id FROM \(table) WHERE tag_id = ? AND \(targetColumn) = ? AND deleted_at IS NULL",
            arguments: [tagID, targetID])
    }
}
