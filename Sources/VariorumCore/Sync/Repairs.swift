import Foundation
import GRDB

/// What a batch touched — the scope of the post-apply repair pass, so repair
/// cost is proportional to batch size, never corpus size (P1).
struct TouchedRows {
    /// Blocks whose variant rows changed in this batch (applied variant rows
    /// + rescue variants) — the I10 / dangling-default / dangling-chosen
    /// candidates.
    var blocksWithVariantChanges: Set<String> = []
    /// Applied block rows.
    var blockIDs: Set<String> = []
    /// Applied container_block rows.
    var placementIDs: Set<String> = []
    /// Cascade parents (container/block/reading/tag) whose applied row
    /// transitioned live→dead in THIS batch: their local cascade fired with
    /// the outbox triggers muted, so the victims must be enqueued explicitly
    /// (the orphan repair, direction 1).
    var tombstonedParents: [(table: String, rowID: String, stamp: String)] = []
    /// Rows arriving in this batch already tombstoned — their tombstones are
    /// server-known, so direction 1 need not re-push them.
    var arrivingDeadIDs: [String: Set<String>] = [:]
    /// Applied `reading` rows — a firing occasion of the Journal keeper, the
    /// sample-library dedupe, the seeded-furniture fold and OWNED
    /// exclusivity (each repair's own guard names its other occasions).
    var readingIDs: Set<String> = []
    /// Applied `container` rows — the seeded-furniture fold's note/pool
    /// occasion (17y B-DEDUPE): a reserved-titled container landing is the
    /// moment its grain can first have two copies to judge.
    var containerIDs: Set<String> = []
    /// True when the batch touched the daily-book designation setting —
    /// the Journal keeper's second (belt) firing occasion.
    var dailyDesignationTouched = false
    /// True for the PULL path's apply — a changefeed batch, or the
    /// empty-window re-fire — and false for a push chunk's reject-merges.
    /// The sample-library dedupe fires ONLY under a pull (the ladder's
    /// R2-1): only a pull can land the rows an in-flight copy is missing,
    /// so a push-path pass can only ever classify on a picture no pull has
    /// completed — and production's round is pull → push, so the push half
    /// ran the deferred pass at the first chunk of the SAME round, with
    /// nothing new landed, and retired the copy the pull had just deferred
    /// on. The Journal keeper is untouched by this flag: its evidence is
    /// the reading row itself.
    var isPullBatch = false
    /// Tag ids named by `post_tag` rows applied in this batch — the
    /// dedupe's EVIDENCE occasion (R2-1/R2-6): a reserved-path application
    /// landing is exactly the moment a tag-leg deferral was waiting for,
    /// so the pass re-examines the copy at that apply and at no other.
    var appliedPostTagTagIDs: Set<String> = []
    /// Inline (write-time) repair count, for reporting.
    var inlineRepairs = 0
    // ——— 13i-a (the wings/shelves/books event) ———
    /// Post ids named by applied `reading_post` rows — the OWNED-exclusivity
    /// repair's firing scope (a membership landing is the only act that can
    /// create the violation from the membership side).
    var membershipPostIDs: Set<String> = []
    /// Applied `shelf` rows — the Welcome-keeper repair's firing scope.
    var shelfIDs: Set<String> = []
    // ——— the cross-wing mend's three occasions (VX-435 built them for the
    // daily Journal; VX-857 — the VX-808 run — generalized them to every
    // book: `BookWingMend.swift`) ———
    /// (a) Post ids named by `reading_post` rows that LANDED as a live MEMBER
    /// — as they arrived, or as an inline repair resolved them (a dedupe's
    /// promotion; the keeper's direction-2 re-point). An ARRIVAL landing is
    /// never an occasion (A-808-3).
    var liveMemberLandingPosts: Set<String> = []
    /// (b) Live `reading` rows that landed with a wing pointer different
    /// from the local row's — or with no local row at all — by reading id →
    /// the wing the LOCAL row stood in before the landing (nil = absent).
    var readingWingLandings: [String: String?] = [:]
    /// (c) Posts whose Journal memberships direction 1 (inline) handed to the
    /// keeper this batch.
    var journalKeeperMovedPostIDs: Set<String> = []
    // ——— the tag fold's settle (notes/plans/vx-1186/design.md §5) ———
    /// `tag` rows this batch landed or merged — the settle's first occasion.
    var landedTagIDs: Set<String> = []
    /// Copies a fold in this batch retired — settled at once and again
    /// post-batch.
    var foldedTagIDs: Set<String> = []
    /// B1: the `tag` ids the pull downloaded TOMBSTONED anywhere in its batch
    /// — the part past a stall included — each with its arriving
    /// `sync_version`. Empty on a push chunk's pass.
    var arrivingDeadTagVersions: [String: Int] = [:]
    /// Rivals B1 retired PROVISIONALLY in this transaction. Until a rival's
    /// own arriving row lands (`landedTagIDs`), it is no colour source and
    /// no colour target, and its own row's merge treats it as the live row
    /// it was (W5's ride): that row decides its colour.
    var provisionalTagIDs: Set<String> = []
}

/// Apply-time repairs (SyncSpec §7): concurrent offline writes can produce
/// two *live* rows that violate a live-unique index when they meet. The dumb
/// server accepted both; the client resolves them at apply time, and
/// **every repair write enqueues its outbox row explicitly**
/// (the triggers are muted inside apply — a forgotten enqueue means silent
/// divergence).
///
/// Two layers:
/// - **write-time** (`writeResolvedRow`): collisions with a live-unique
///   index are resolved before the incoming row lands — the index would
///   reject the write itself, so a post-pass could never see the state;
/// - **post-batch** (`runPostApplyRepairs`): cross-row rules no index
///   enforces — I10 resurrection, dangling `chosen_variant_id`, dead
///   `default_variant_id` — checked over exactly the rows the batch touched.
extension SyncEngine {
    // MARK: - Write-time: live-unique collisions

    /// Lands an incoming (or merged) row, first resolving any live-unique
    /// collision per its table's SyncSpec §7 rule. Tombstoned incoming rows
    /// can't collide with a live-row partial index and land verbatim.
    ///
    /// Returns the row as it actually LANDED — the incoming row, or the
    /// inline repairs' resolution of it. `merge` compares THAT against the
    /// server row to decide whether local intent survived (the ladder's F1:
    /// comparing its own pre-repair copy instead cleared the outbox entry an
    /// inline repair had just enqueued, so the repair never pushed).
    @discardableResult
    func writeResolvedRow(
        _ db: Database, _ row: SyncRow, serverSeq: Int64, touched: inout TouchedRows
    ) throws -> SyncRow {
        var resolved = row
        var foldedCopy: String?
        if !row.isTombstoned {
            switch row.table {
            case "container_block":
                resolved = try repairPlacementCollision(db, row, serverSeq: serverSeq, touched: &touched)
            case "tag":
                resolved = try repairTagPathCollision(db, row, touched: &touched, retired: &foldedCopy)
            case "edge":
                resolved = try repairDuplicateCollision(
                    db, row, naturalKey: ["source_block_id", "target_block_id", "type"],
                    touched: &touched)
            case "reading_post":
                resolved = try repairDuplicateCollision(
                    db, row, naturalKey: ["reading_id", "post_id"], touched: &touched)
            case "post_tag", "block_tag":
                // The pure-duplicate repair for applications is the one
                // dedupe rule (`fileUnderRoot`), whose class reaches rows
                // filed under a copy a fold retired.
                resolved = try fileArrivingApplicationUnderLiveTag(db, row, touched: &touched)
            case "canvas_layout":
                // Phase 11 (A1): two devices positioning the same card
                // offline mint two live rows for one (container, block) —
                // pure duplicate, keep the smaller id (the surviving row's
                // x/y then converges by ordinary metadata CAS).
                resolved = try repairDuplicateCollision(
                    db, row, naturalKey: ["container_id", "block_id"], touched: &touched)
            case "lens_choice":
                // Phase 11 (A1): same class for a lens's per-block pick.
                resolved = try repairDuplicateCollision(
                    db, row, naturalKey: ["lens_id", "block_id"], touched: &touched)
            case "purge_intent":
                // Phase 13j (v1_14): two devices asking to purge the same
                // row is not a conflict — the act is idempotent by nature.
                // Pure duplicate on (table_name, row_id): keep the smaller
                // id, tombstone the other (the memo's §5a repair rule).
                resolved = try repairDuplicateCollision(
                    db, row, naturalKey: ["table_name", "row_id"], touched: &touched)
            default:
                break
            }
        }
        // The Journal keeper's arrival-order independence, direction 2
        // (the ladder's F1): a live membership or chapter arriving under a
        // DEAD daily-Journal loser while a live keeper exists is the
        // keeper's, not the cascade's — it re-points (or dedupes) exactly
        // as the repair would have, instead of joining the loser's cascade
        // below. Runs BEFORE the orphan check so the re-pointed row is no
        // orphan; the post-side dead check still applies after it.
        if !resolved.isTombstoned, ["reading_post", "reading_section"].contains(resolved.table) {
            resolved = try repointJournalChildUnderDeadLoser(db, resolved, touched: &touched)
        }
        // W2 — an application arriving under a DEAD tag (design §5): the
        // tag is resolved through its fold class and the row is filed as an
        // application of what it resolved to — under a live root by the one
        // dedupe rule; under a deleted root, re-filed to that root so the
        // orphan check below gives it the root's stamp (or, where a live tag
        // stands at the root's path, re-pointed to it by name); unresolved,
        // left exactly as it is. A fold's applications arrive after the
        // retirement (registry order puts `tag` first), so this is what
        // carries them whichever row a device meets first. Runs BEFORE the
        // orphan check; the post/block-side dead-parent check still applies.
        if !resolved.isTombstoned, ["post_tag", "block_tag"].contains(resolved.table) {
            resolved = try fileArrivingApplicationUnderDeadTag(db, resolved, touched: &touched)
        }
        // Orphan repair, direction 2: a live child arriving under a
        // locally-dead parent joins the parent's cascade — same stamp, so
        // every device converges byte-identically, and `restoreContainer`/
        // `restoreBlock` still recognize it as a cascade victim.
        if !resolved.isTombstoned,
           let orphanStamp = try deadParentStamp(db, row: resolved) {
            resolved.columns["deleted_at"] = .text(orphanStamp)
            try enqueueExplicitly(db, table: resolved.table, rowID: resolved.rowID)
            touched.inlineRepairs += 1
        }
        // Orphan repair, direction 1 (detection): a cascade parent
        // transitioning live→dead right now fires the local cascade with
        // the triggers muted — its victims are collected post-batch. A tag
        // landing RETIRED (it carries a fold pointer) cascades nothing, so it
        // has no victims; skipped by its pointer, never by the absence of
        // rows on its stamp (W3).
        if resolved.isTombstoned,
           ["container", "block", "reading", "tag", "lens"].contains(resolved.table),
           !Self.carriesFoldPointer(resolved),
           case .text(let stamp) = resolved.columns["deleted_at"] {
            let wasLive = try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS (SELECT 1 FROM \(resolved.table) WHERE id = ? AND deleted_at IS NULL)",
                arguments: [resolved.rowID]) ?? false
            if wasLive {
                touched.tombstonedParents.append((resolved.table, resolved.rowID, stamp))
            }
        }
        // The Journal keeper's arrival-order independence, direction 1 (the
        // ladder's F1): a daily-Journal LOSER landing dead while a live
        // keeper stands hands its live local memberships and chapters to
        // the keeper BEFORE the tombstone lands. Two shapes, one rule:
        //  - the loser is LIVE here (this device holds its entries — the
        //    loser's own device, or any device that pulled them): the (still
        //    active) cascade would otherwise kill them, and this device
        //    would push N membership tombstones that then WIN the merge
        //    against the repairer's re-points travelling in a later push
        //    chunk — the finding's whole-Journal-structure loss;
        //  - the loser is ABSENT here and arrives already dead (a fresh
        //    store, a third device: the feed is state-based, so the loser's
        //    only row is its tombstone, at a seq AFTER its memberships'):
        //    an INSERT fires no cascade, and the memberships applied earlier
        //    in the batch would dangle live under a dead book until the
        //    repairer's re-points land — which they never do if that device
        //    is gone.
        //    THIS LEG RELIES ON THE DRAIN ORDER: the
        //    keeper's `reading` insert reaches `server_seq` BEFORE the
        //    loser's tombstone only because the push sorts `reading`'s rows
        //    by ascending id (`SyncEngine.precedesInDrain`) and the keeper
        //    is the smaller id by the repair's definition — so the fresh
        //    store applies the keeper first and `journalKeeperBesideRetiring`
        //    finds it standing when the tombstone lands. Stated here and at
        //    the comparator, and pinned by `TheDrainOrderTests`.
        // With no keeper in sight this is an ordinary delete: the cascade
        // takes its victims exactly as ever.
        // (The RUN B row-15 defense leg's kill-time evidence hook stood
        // here until VX-669 removed the defense whole — her 2026-10-28
        // ruling: a deliberate cross-device delete of a sample copy is
        // never second-guessed; the crossing race's cost is a visible,
        // recoverable trip to the Trash. The record:
        // notes/plans/fixes/vx-678-trash-purge-resurrection.md.)
        if resolved.isTombstoned, resolved.table == "reading",
           let keeperID = try journalKeeperBesideRetiring(db, arriving: resolved) {
            let handed = try moveJournalChildren(
                db, from: resolved.rowID, to: keeperID, stamp: nowStamp())
            touched.inlineRepairs += handed.repairs
            // VX-435: the mend's occasion (c) — the posts now the keeper's.
            touched.journalKeeperMovedPostIDs.formUnion(handed.posts)
            // …and the DESIGNATION follows the children (the ladder's
            // R2-4): between this tombstone's chunk and the repairer's
            // `setting` chunk, a designation still naming the loser read
            // as "no designation" (the read is liveness-filtered), and
            // ⌘J / the phone's capture (and, until 2026-09-04, the
            // bridge) MINTED a third
            // mint-shape Journal — a Trash row and a dangling pin she never
            // caused, retired by the next batch.
            touched.inlineRepairs += try convergeDailyDesignation(
                db, to: keeperID, retiring: resolved.rowID)
        }
        // VX-436 — the ruling's AMENDMENT 7 (the mixed-fleet residue): a
        // LIVE arriving `reading` row wearing the deleted-Journal mark — an
        // OLDER build's Trash restore, which has no normalization — DEMOTES
        // to the journal TRAIT. Demote-only, NEVER re-designate (a
        // conditional re-designation could meet a same-batch Journal and hand
        // the pair to the keeper — a backfill by another door). Only the
        // profile moves (the row's own `updated_at` kept), so every device's
        // demotion is byte-identical; idempotent (a demoted row wears no
        // mark); enqueued explicitly (apply mode).
        if resolved.table == "reading", !resolved.isTombstoned,
           resolved.columns["profile"] == .text(Queries.dailyJournalDeletedProfile) {
            resolved.columns["profile"] = .text(Queries.journalTraitProfile)
            try enqueueExplicitly(db, table: resolved.table, rowID: resolved.rowID)
            touched.inlineRepairs += 1
        }
        // VX-857 — the general mend's occasion (a): a `reading_post` row
        // landing as a live MEMBER, as it arrived or as the inline repairs
        // above resolved it (an incoming member a dedupe retired beside a
        // rival it promoted still names a pair that now has a live member).
        // Over-inclusion is cheap and safe — the mend's per-note evaluation
        // is a pure function of the rows — while an ARRIVAL alone never
        // enters the scope (A-808-3).
        if resolved.table == "reading_post",
           Self.landsAsLiveMember(row) || Self.landsAsLiveMember(resolved),
           case .text(let postID) = resolved.columns["post_id"] {
            touched.liveMemberLandingPosts.insert(postID)
        }
        // VX-435 — the cross-wing mend's occasion (b): a live `reading`
        // landing whose wing pointer differs from the local row's (or that
        // is new here) is recorded with the wing it stood in BEFORE — read
        // now, against the pre-apply local row.
        if resolved.table == "reading", !resolved.isTombstoned {
            let prior = try String.fetchOne(
                db, sql: "SELECT wing_id FROM reading WHERE id = ?", arguments: [resolved.rowID])
            var arriving = ""
            if case .text(let wing) = resolved.columns["wing_id"] { arriving = wing }
            if prior != arriving {
                touched.readingWingLandings[resolved.rowID] = .some(prior)
            }
        }
        try resolved.apply(db)
        noteApplied(resolved, touched: &touched)
        // W1's third step: the copy a fold just retired is settled at once —
        // its applications, its sub-tags and the class's colour — now that
        // both rows stand here, before any later row of the batch can
        // overwrite the retired copy's colour (its own server row, retired
        // elsewhere, lands whole over it). The post-batch pass settles it
        // again. The colour rules may write the landed row's own colour (a
        // carry onto it, or its spent colour), so what landed is the row as
        // it now stands — a merge comparing it with the server's must see it.
        if let foldedCopy {
            touched.foldedTagIDs.insert(foldedCopy)
            try settleFoldedTags(db, [foldedCopy], colour: true, touched: &touched)
            let stored: SyncValue = try String.fetchOne(
                db, sql: "SELECT color FROM tag WHERE id = ?", arguments: [resolved.rowID]
            ).map { .text($0) } ?? .null
            if (resolved.columns["color"] ?? .null) != stored { resolved.columns["color"] = stored }
        }
        return resolved
    }

    // MARK: - The Journal keeper's arrival-order legs (the ladder's F1)

    /// The live keeper a dead-landing daily-Journal reading's children move
    /// to, or nil when the reading is not the daily mint's shape, is already
    /// dead here (nothing live to move), or no other candidate stands — then
    /// the tombstone is an ordinary delete.
    ///
    /// The shape is satisfied by EITHER the local row (when one exists and
    /// is live) OR the arriving row's own columns (the ladder's R2-2).
    /// The arriving tombstone is the REPAIRER's verdict: it retired a book
    /// it saw wearing the daily mint's shape. A loser she RENAMED here
    /// before that tombstone landed is not mint-shape locally — and
    /// reading the local row alone turned the repair's verdict into an
    /// ordinary delete: the cascade killed her N memberships, the victim
    /// sweep pushed N tombstones at the merge-stamped version, they were
    /// accepted, and the Journal emptied on both devices — F1's loss by
    /// another door. The local leg still stands on its own for the mirror
    /// case (an arriving tombstone whose columns she renamed elsewhere).
    /// The keeper is the smallest OTHER candidate: the repair only ever
    /// retires larger ids, so this is the same choice every device makes.
    private func journalKeeperBesideRetiring(
        _ db: Database, arriving row: SyncRow
    ) throws -> String? {
        // VX-436 BELT (c) — the ruled option A: a tombstone wearing the
        // DELETED-JOURNAL mark is HER delete, never the keeper's retirement
        // (which keeps wearing 'daily'), so it is an ordinary delete — its
        // cascade takes its children and nothing is handed to a re-mint (the
        // no-backfill law). Read FIRST, before the local leg, so a local row
        // still wearing the marker cannot turn her delete into a hand-over.
        if Self.isDeletedJournalTombstone(row) { return nil }
        var isMintShape = false
        if let local = try Reading.fetchOne(db, key: row.rowID) {
            guard local.deletedAt == nil else { return nil }
            isMintShape = Queries.isDailyJournalMintShape(local)
        }
        if !isMintShape,
           case .text(let kindText) = row.columns["kind"],
           let kind = ReadingKind(rawValue: kindText),
           case .text(let name) = row.columns["name"] {
            var profile: String?
            if case .text(let text) = row.columns["profile"] { profile = text }
            isMintShape = Queries.isDailyJournalMintShape(kind: kind, profile: profile, name: name)
        }
        guard isMintShape else { return nil }
        return try Queries.dailyJournalBookCandidates(db).first { $0 != row.rowID }
    }

    /// A live `reading_post` / `reading_section` arriving under a DEAD
    /// daily-Journal reading while a live keeper stands: re-point it to the
    /// keeper — a membership whose post the keeper already holds tombstones
    /// as a pure duplicate instead (`uq_reading_post_live`, the tag.path
    /// application rule) — and enqueue it explicitly. Byte-identical to
    /// what `moveJournalChildren` writes on the device that ran the repair,
    /// so the two devices' rows meet as equals under CAS.
    private func repointJournalChildUnderDeadLoser(
        _ db: Database, _ row: SyncRow, touched: inout TouchedRows
    ) throws -> SyncRow {
        guard case .text(let readingID) = row.columns["reading_id"],
              let parent = try Reading.fetchOne(db, key: readingID), parent.deletedAt != nil,
              Queries.isDailyJournalMintShape(parent),
              let keeperID = try Queries.dailyJournalBookCandidates(db).first
        else { return row }
        var resolved = row
        if row.table == "reading_post", case .text(let postID) = row.columns["post_id"],
           try keeperHoldsPost(db, keeperID: keeperID, postID: postID, excluding: row.rowID) {
            resolved.columns["deleted_at"] = .text(nowStamp())
        } else {
            resolved.columns["reading_id"] = .text(keeperID)
        }
        try enqueueExplicitly(db, table: row.table, rowID: row.rowID)
        touched.inlineRepairs += 1
        return resolved
    }

    private func keeperHoldsPost(
        _ db: Database, keeperID: String, postID: String, excluding membershipID: String
    ) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: """
                SELECT EXISTS (SELECT 1 FROM reading_post
                WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL AND id <> ?)
                """,
            arguments: [keeperID, postID, membershipID]) ?? false
    }

    /// Moves a daily-Journal loser's live chapters and memberships to the
    /// keeper, enqueuing every write (SyncSpec §7). Chapters move whole —
    /// duplicate names and interleaved positions are both legal, so nothing
    /// is lost and membership `section_id` pointers stay meaningful. A
    /// membership whose post the keeper already holds is a pure duplicate
    /// and tombstones (`uq_reading_post_live`). Shared by the post-batch
    /// repair and direction 1 above so the two roads cannot drift.
    private func moveJournalChildren(
        _ db: Database, from loserID: String, to keeperID: String, stamp: String
    ) throws -> (repairs: Int, posts: Set<String>) {
        var repairs = 0
        var posts: Set<String> = []
        let sections = try String.fetchAll(
            db,
            sql: "SELECT id FROM reading_section WHERE reading_id = ? AND deleted_at IS NULL",
            arguments: [loserID])
        for sectionID in sections {
            try db.execute(
                sql: "UPDATE reading_section SET reading_id = ?, updated_at = ? WHERE id = ?",
                arguments: [keeperID, stamp, sectionID])
            try enqueueExplicitly(db, table: "reading_section", rowID: sectionID)
            repairs += 1
        }
        let memberships = try Row.fetchAll(
            db,
            sql: "SELECT id, post_id FROM reading_post WHERE reading_id = ? AND deleted_at IS NULL",
            arguments: [loserID])
        for membership in memberships {
            let membershipID: String = membership["id"]
            posts.insert(membership["post_id"])
            if try keeperHoldsPost(
                db, keeperID: keeperID, postID: membership["post_id"], excluding: membershipID) {
                try db.execute(
                    sql: "UPDATE reading_post SET deleted_at = ? WHERE id = ?",
                    arguments: [stamp, membershipID])
            } else {
                try db.execute(
                    sql: "UPDATE reading_post SET reading_id = ? WHERE id = ?",
                    arguments: [keeperID, membershipID])
            }
            try enqueueExplicitly(db, table: "reading_post", rowID: membershipID)
            repairs += 1
        }
        return (repairs, posts)
    }

    /// The nearest locally-dead cascade parent's stamp for a live incoming
    /// row, or nil. Missing parents are stragglers, not orphans (SyncSpec
    /// §5 tolerance); `commit_point`/`setting` have no tombstones and the
    /// top-level tables have no cascade parent (a live unplaced block is a
    /// LEGAL state — released to lineage).
    private func deadParentStamp(_ db: Database, row: SyncRow) throws -> String? {
        let parents: [(column: String, table: String)]
        switch row.table {
        case "container_block": parents = [("container_id", "container"), ("block_id", "block")]
        case "variant": parents = [("block_id", "block")]
        case "reading_post": parents = [("reading_id", "reading"), ("post_id", "container")]
        case "post_tag": parents = [("tag_id", "tag"), ("post_id", "container")]
        case "block_tag": parents = [("tag_id", "tag"), ("block_id", "block")]
        case "reference": parents = [("container_id", "container")]
        case "edge": parents = [("source_block_id", "block"), ("target_block_id", "block")]
        case "canvas_layout": parents = [("container_id", "container"), ("block_id", "block")]
        case "lens": parents = [("container_id", "container")]
        // A lens_choice's variant parent is deliberately absent: a dead
        // variant is the read-time fall-through class, never a cascade.
        case "lens_choice": parents = [("lens_id", "lens"), ("block_id", "block")]
        // Phase 13 (A1): comments cascade with their block; sections with
        // their reading. reading_post's SECTION parent is deliberately
        // absent — a dead section is the dangles-as-unsectioned read-time
        // class, never a cascade.
        case "block_comment": parents = [("block_id", "block")]
        case "reading_section": parents = [("reading_id", "reading")]
        default: return nil
        }
        for parent in parents {
            guard case .text(let parentID) = row.columns[parent.column] else { continue }
            // A tag a fold RETIRED (it carries a pointer) cascades nothing:
            // W2 has already filed an application under its root, and one it
            // could not resolve (a loop) stays as it is (design F3).
            let retiredTagsCascadeNothing = parent.table == "tag" ? " AND folded_into IS NULL" : ""
            if let stamp = try String.fetchOne(
                db,
                sql: """
                    SELECT deleted_at FROM \(parent.table)
                    WHERE id = ? AND deleted_at IS NOT NULL\(retiredTagsCascadeNothing)
                    """,
                arguments: [parentID]) {
                return stamp
            }
        }
        return nil
    }

    private func noteApplied(_ row: SyncRow, touched: inout TouchedRows) {
        switch row.table {
        case "block":
            touched.blockIDs.insert(row.rowID)
        case "variant":
            if case .text(let blockID) = row.columns["block_id"] {
                touched.blocksWithVariantChanges.insert(blockID)
            }
        case "container_block":
            touched.placementIDs.insert(row.rowID)
        case "container":
            touched.containerIDs.insert(row.rowID)
        case "reading":
            touched.readingIDs.insert(row.rowID)
        case "setting" where row.rowID == "daily_journal_book":
            touched.dailyDesignationTouched = true
        case "tag":
            touched.landedTagIDs.insert(row.rowID)
        case "post_tag":
            if case .text(let tagID) = row.columns["tag_id"] {
                touched.appliedPostTagTagIDs.insert(tagID)
            }
        // 13i-a: the two new repairs' firing scopes.
        case "reading_post":
            if case .text(let postID) = row.columns["post_id"] {
                touched.membershipPostIDs.insert(postID)
            }
        case "shelf":
            touched.shelfIDs.insert(row.rowID)
        default:
            break
        }
    }

    /// I2's place/place race — two devices each placing the same unplaced
    /// block (a move rewrites the block's one placement row, so two moves
    /// meet as metadata, never as two placements): two live placements for
    /// one block. The one with the **higher server_seq wins** (later intent;
    /// a row the server never accepted ranks 0); the loser is tombstoned
    /// locally and the repair pushes. Seq-ranked, so NOT guaranteed to agree
    /// across devices: each ranks by its own `sync_row_seq` knowledge, and
    /// two devices that know different seqs for the same rows can stand
    /// different winners (VX-969).
    private func repairPlacementCollision(
        _ db: Database, _ row: SyncRow, serverSeq: Int64, touched: inout TouchedRows
    ) throws -> SyncRow {
        guard case .text(let blockID) = row.columns["block_id"] else { return row }
        let rivals = try Row.fetchAll(
            db,
            sql: """
                SELECT id FROM container_block
                WHERE block_id = ? AND deleted_at IS NULL AND id <> ?
                """,
            arguments: [blockID, row.rowID])
        guard !rivals.isEmpty else { return row }

        var resolved = row
        let stamp = nowStamp()
        for rival in rivals {
            let rivalID: String = rival["id"]
            let rivalSeq = try knownSeq(db, table: "container_block", rowID: rivalID)
            // Seqs never tie within one account (each is granted once); a
            // tie is possible only at 0 vs 0, which cannot happen here (the
            // incoming row has a real seq) — the id tiebreak is a belt.
            let incomingWins = serverSeq != rivalSeq ? serverSeq > rivalSeq : row.rowID > rivalID
            if incomingWins {
                try db.execute(
                    sql: "UPDATE container_block SET deleted_at = ?, updated_at = ? WHERE id = ?",
                    arguments: [stamp, stamp, rivalID])
                try enqueueExplicitly(db, table: "container_block", rowID: rivalID)
                touched.placementIDs.insert(rivalID)
                touched.inlineRepairs += 1
            } else {
                resolved.columns["deleted_at"] = .text(stamp)
                resolved.columns["updated_at"] = .text(stamp)
                try enqueueExplicitly(db, table: "container_block", rowID: resolved.rowID)
                touched.inlineRepairs += 1
                break  // the incoming row is dead; nothing further collides
            }
        }
        return resolved
    }

    /// **W1 — the fold** (`tag.path` duplicate creation; design §5). An
    /// incoming live tag meets a live local rival at its `(wing_id, path)`:
    /// the copy K ranks first keeps (`tagKeeperOutranks` — the
    /// earlier-created, ties to the smaller id), and the other is written
    /// RETIRED in one write — `deleted_at`, `updated_at` and `folded_into` =
    /// the keeper — so the cascade trigger takes nothing with it. A local
    /// duplicate is retired in place and enqueued; an incoming one lands
    /// retired, enqueued. `retired` names the copy, which `writeResolvedRow`
    /// settles once both rows stand (its applications move by the one dedupe
    /// rule, its sub-tags re-parent).
    private func repairTagPathCollision(
        _ db: Database, _ row: SyncRow, touched: inout TouchedRows, retired: inout String?
    ) throws -> SyncRow {
        guard case .text(let path) = row.columns["path"] else { return row }
        // 13i-a (R-13ia-1): the vocabulary is PER-WING — the collision is
        // (wing_id, path); identical paths in two wings are legal twins.
        // An absent wing column (a pre-window mirror row) reads as '' (Home).
        let wingID: String = if case .text(let wing) = row.columns["wing_id"] { wing } else { "" }
        guard let rival = try Row.fetchOne(
            db,
            sql: """
                SELECT id, created_at FROM tag
                WHERE path = ? AND wing_id = ? AND deleted_at IS NULL AND id <> ?
                """,
            arguments: [path, wingID, row.rowID])
        else { return row }
        let rivalID: String = rival["id"]

        var resolved = row
        let stamp = nowStamp()
        // B1 (SyncSpec §7): the batch already says the rival is dead — its
        // tombstone is in this download at a version above the local row's,
        // so the local row will meet it, now or after a stall, and it is
        // never skipped as this device's own echo. The fold does not rank:
        // the incoming row lands live and the rival is written retired into
        // it with NO outbox row, the one repair write deliberately not
        // enqueued. (K could otherwise keep the rival, retiring the path's
        // only live tag into one about to arrive dead: a fold made by an
        // earlier build kept the smaller id.)
        // The state is provisional: the rival's own arriving row overwrites
        // it, in this transaction or after a stall, with one exception past a
        // stall. When that row is this device's own earlier delete of a tag
        // it has since put back, the tag is still queued, so the retirement
        // stands as a change made since and is uploaded.
        // No colour rule runs for the rival until its own row lands: arriving
        // retired, the settle carries its colour (her unpushed colour riding
        // it, W5); arriving as her delete, the incoming tag is new and takes
        // none of it.
        if let arriving = touched.arrivingDeadTagVersions[rivalID],
           let localVersion = try Int.fetchOne(
               db, sql: "SELECT sync_version FROM tag WHERE id = ?", arguments: [rivalID]),
           arriving > localVersion {
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = ? WHERE id = ?",
                arguments: [stamp, stamp, row.rowID, rivalID])
            retired = rivalID
            touched.provisionalTagIDs.insert(rivalID)
            touched.inlineRepairs += 1
            return resolved
        }
        let incomingKeeps = Self.tagKeeperOutranks(
            TagRank(row), TagRank(id: rivalID, createdAt: rival["created_at"]))
        let (keeperID, duplicateID) = incomingKeeps ? (row.rowID, rivalID) : (rivalID, row.rowID)
        if keeperID == row.rowID {
            try db.execute(
                sql: "UPDATE tag SET deleted_at = ?, updated_at = ?, folded_into = ? WHERE id = ?",
                arguments: [stamp, stamp, keeperID, duplicateID])
            try enqueueExplicitly(db, table: "tag", rowID: duplicateID)
        } else {
            resolved.columns["deleted_at"] = .text(stamp)
            resolved.columns["updated_at"] = .text(stamp)
            resolved.columns["folded_into"] = .text(keeperID)
            try enqueueExplicitly(db, table: "tag", rowID: resolved.rowID)
        }
        retired = duplicateID
        touched.inlineRepairs += 1
        return resolved
    }

    /// Pure duplicates (`edge` triple, `reading_post` pair, and the furniture
    /// pairs): keep the smaller `id`, tombstone the other — the application
    /// pairs take the one dedupe rule instead (`fileUnderRoot`). For
    /// undirected `version_of` edges the operations layer stores the pair
    /// canonically as (min, max), so a REVERSED pair is the same
    /// relationship and counts as a duplicate (SyncSpec §7, review #8).
    private func repairDuplicateCollision(
        _ db: Database, _ row: SyncRow, naturalKey: [String], touched: inout TouchedRows
    ) throws -> SyncRow {
        let keyValues = naturalKey.map { row.columns[$0] ?? .null }
        guard keyValues.allSatisfy({ if case .text = $0 { return true } else { return false } })
        else { return row }

        var matchClauses = [naturalKey.map { "\($0) = ?" }.joined(separator: " AND ")]
        var arguments = keyValues.map(\.databaseValue)
        if row.table == "edge", case .text("version_of") = row.columns["type"] {
            matchClauses.append("(source_block_id = ? AND target_block_id = ? AND type = 'version_of')")
            arguments += [
                row.columns["target_block_id"]!.databaseValue,
                row.columns["source_block_id"]!.databaseValue,
            ]
        }
        guard let rivalID = try String.fetchOne(
            db,
            sql: """
                SELECT id FROM \(row.table)
                WHERE (\(matchClauses.joined(separator: " OR "))) AND deleted_at IS NULL AND id <> ?
                ORDER BY id LIMIT 1
                """,
            arguments: StatementArguments(arguments + [row.rowID.databaseValue]))
        else { return row }

        var resolved = row
        let stamp = nowStamp()
        if row.rowID < rivalID {
            // 13i-a (R1, sitting record §4): before the rival retires, the
            // kept reading_post row's STATUS resolves to 'member' when
            // EITHER side was one — a seating outranks the bell, whichever
            // id sorts smaller. (Only the two rows THIS collision holds are
            // consulted — an anciently-removed membership never promotes.)
            if row.table == "reading_post",
               case .text("arrival") = row.columns["status"],
               try Bool.fetchOne(
                   db,
                   sql: "SELECT status = 'member' FROM reading_post WHERE id = ?",
                   arguments: [rivalID]) ?? false {
                resolved.columns["status"] = .text("member")
                // Ladder R1 B-1: the PROMOTION is a repair write on the
                // KEPT row — it must push, or asymmetric rounds leave the
                // mirror (and the un-met device) holding 'arrival' forever
                // (§7's forgotten-enqueue divergence, exactly).
                try enqueueExplicitly(db, table: row.table, rowID: resolved.rowID)
            }
            try db.execute(
                sql: "UPDATE \(row.table) SET deleted_at = ? WHERE id = ?",
                arguments: [stamp, rivalID])
            try enqueueExplicitly(db, table: row.table, rowID: rivalID)
        } else {
            if row.table == "reading_post",
               case .text("member") = row.columns["status"] {
                // The incoming member retires; the kept rival, if a bell,
                // is promoted in place (same rule, other keep-shape).
                try db.execute(
                    sql: """
                        UPDATE reading_post SET status = 'member'
                        WHERE id = ? AND status = 'arrival'
                        """,
                    arguments: [rivalID])
                if db.changesCount > 0 {
                    try enqueueExplicitly(db, table: "reading_post", rowID: rivalID)
                }
            }
            resolved.columns["deleted_at"] = .text(stamp)
            try enqueueExplicitly(db, table: row.table, rowID: resolved.rowID)
        }
        touched.inlineRepairs += 1
        return resolved
    }

    // MARK: - Post-batch: cross-row rules

    /// Runs after every row of the batch has landed, inside the same apply
    /// transaction, scoped to the touched rows. Order matters: I10
    /// resurrection first (it can re-legitimize a chosen pointer and mint
    /// the variant a default reassignment needs), then dangling chosen, then
    /// dead defaults.
    @discardableResult
    func runPostApplyRepairs(_ db: Database, touched: TouchedRows) throws -> Int {
        var repairs = 0
        // The tag fold's settle runs FIRST (design §5): every repair below
        // that reads applications or tags — the wing mend's adoption, the
        // sample-library dedupe's engagement read, the furniture fold's
        // rule judgement — must see nothing still filed under a retired copy.
        var settling = touched
        try settleBatchTags(db, touched: &settling)
        repairs += settling.inlineRepairs - touched.inlineRepairs
        let candidateBlocks = touched.blocksWithVariantChanges.union(touched.blockIDs).sorted()

        // Orphan repair, direction 1: a parent tombstone applied in this
        // batch fired the LOCAL cascade with the outbox triggers muted. Any
        // victim whose tombstone the batch itself is not delivering is a
        // local-only original (rows this device created and pushed after the
        // deleting device last saw the parent) — enqueue it explicitly or
        // the other devices never learn it died. Victims are identified by
        // the cascade's own contract: deleted_at == the parent's exact stamp.
        for parent in touched.tombstonedParents {
            repairs += try enqueueSuppressedCascadeVictims(
                db, parent: parent, arrivingDead: touched.arrivingDeadIDs)
        }

        // I10 double-tombstone race: a live block left with zero live active
        // variants. Resurrect the tombstoned variant with the highest
        // server_seq, status active, label 'rescued' (resurrection over
        // block-deletion: both devices wanted the block alive with SOME
        // text; SyncSpec §7). Seq-ranked, so two devices whose
        // `sync_row_seq` knowledge differs can rescue different variants
        // (VX-969).
        for blockID in candidateBlocks {
            let blockLive = try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS (SELECT 1 FROM block WHERE id = ? AND deleted_at IS NULL)",
                arguments: [blockID]) ?? false
            guard blockLive else { continue }
            let hasLiveActive = try Bool.fetchOne(
                db,
                sql: """
                    SELECT EXISTS (SELECT 1 FROM variant
                    WHERE block_id = ? AND deleted_at IS NULL AND status = 'active')
                    """,
                arguments: [blockID]) ?? false
            guard !hasLiveActive else { continue }

            let stamp = nowStamp()
            if let tombstoned = try String.fetchOne(
                db,
                sql: """
                    SELECT v.id FROM variant v
                    LEFT JOIN sync_row_seq s ON s.table_name = 'variant' AND s.row_id = v.id
                    WHERE v.block_id = ? AND v.deleted_at IS NOT NULL
                    ORDER BY COALESCE(s.server_seq, 0) DESC, v.id DESC LIMIT 1
                    """,
                arguments: [blockID]) {
                try db.execute(
                    sql: """
                        UPDATE variant SET deleted_at = NULL, status = 'active',
                          label = 'rescued', updated_at = ? WHERE id = ?
                        """,
                    arguments: [stamp, tombstoned])
                try enqueueExplicitly(db, table: "variant", rowID: tombstoned)
                repairs += 1
            } else if let archived = try String.fetchOne(
                db,
                sql: """
                    SELECT v.id FROM variant v
                    LEFT JOIN sync_row_seq s ON s.table_name = 'variant' AND s.row_id = v.id
                    WHERE v.block_id = ? AND v.deleted_at IS NULL AND v.status = 'archived'
                    ORDER BY COALESCE(s.server_seq, 0) DESC, v.id DESC LIMIT 1
                    """,
                arguments: [blockID]) {
                // The archive/archive race (each device archived a different
                // last-active variant) — the same I10 hole by another door,
                // the same doctrine: rescue, never a dead block (SyncSpec §7).
                // Seq-ranked like the arm above (VX-969).
                try db.execute(
                    sql: "UPDATE variant SET status = 'active', label = 'rescued', updated_at = ? WHERE id = ?",
                    arguments: [stamp, archived])
                try enqueueExplicitly(db, table: "variant", rowID: archived)
                repairs += 1
            }
            // else: no variant rows at all — a cross-batch straggler; the
            // read side renders a gap (SyncSpec §5) and a later batch
            // completes the block.
        }

        // Dangling chosen_variant_id → NULL (read-time fallback already
        // renders the default; the repair makes the converged state explicit
        // and pushes). Scoped precisely: only a pointer at a variant row
        // that EXISTS and is TOMBSTONED is dangling — a missing variant row
        // is a straggler the next batch may legitimize, and an archived
        // chosen is a legal domain state the fallback covers. Both legs are
        // indexed lookups (the PK; uq_cblock_ownership on live block_id) so
        // the pass stays batch-proportional (Phase 5 review — the previous
        // chosen_variant_id leg had no index and scanned live placements).
        // A chosen pointer parked on a FOREIGN block's placement is outside
        // this scope by design: the operations layer forbids minting one and
        // the read side gaps it (Operations.renderedVariant's same-block
        // guard).
        let placementScope = try Row.fetchAll(
            db,
            sql: """
                SELECT cb.id, cb.chosen_variant_id FROM container_block cb
                WHERE cb.id IN (SELECT value FROM json_each(?))
                  AND cb.deleted_at IS NULL AND cb.chosen_variant_id IS NOT NULL
                UNION
                SELECT cb.id, cb.chosen_variant_id FROM container_block cb
                WHERE cb.block_id IN (SELECT value FROM json_each(?))
                  AND cb.deleted_at IS NULL AND cb.chosen_variant_id IS NOT NULL
                """,
            arguments: [
                jsonArray(touched.placementIDs), jsonArray(touched.blocksWithVariantChanges),
            ])
        for placement in placementScope {
            let chosenID: String = placement["chosen_variant_id"]
            let chosenIsTombstoned = try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS (SELECT 1 FROM variant WHERE id = ? AND deleted_at IS NOT NULL)",
                arguments: [chosenID]) ?? false
            guard chosenIsTombstoned else { continue }
            let placementID: String = placement["id"]
            try db.execute(
                sql: "UPDATE container_block SET chosen_variant_id = NULL, updated_at = ? WHERE id = ?",
                arguments: [nowStamp(), placementID])
            try enqueueExplicitly(db, table: "container_block", rowID: placementID)
            repairs += 1
        }

        // default_variant_id that arrived dead (or NULL, or archived): the
        // AppSpec §9 lifecycle rule, applied at sync time — reassign to the
        // most recently updated live active variant. A default pointing at a
        // MISSING row is straggler-tolerated like chosen above.
        for blockID in candidateBlocks {
            guard let block = try Row.fetchOne(
                db,
                sql: "SELECT default_variant_id FROM block WHERE id = ? AND deleted_at IS NULL",
                arguments: [blockID])
            else { continue }
            let defaultID: String? = block["default_variant_id"]
            if let defaultID {
                let defaultIsHealthy = try Bool.fetchOne(
                    db,
                    sql: """
                        SELECT EXISTS (SELECT 1 FROM variant
                        WHERE id = ? AND block_id = ? AND deleted_at IS NULL AND status = 'active')
                        """,
                    arguments: [defaultID, blockID]) ?? false
                if defaultIsHealthy { continue }
                let defaultExists = try Bool.fetchOne(
                    db,
                    sql: "SELECT EXISTS (SELECT 1 FROM variant WHERE id = ?)",
                    arguments: [defaultID]) ?? false
                if !defaultExists { continue }  // straggler
            }
            guard let replacement = try String.fetchOne(
                db,
                sql: """
                    SELECT id FROM variant
                    WHERE block_id = ? AND deleted_at IS NULL AND status = 'active'
                    ORDER BY updated_at DESC, id DESC LIMIT 1
                    """,
                arguments: [blockID]), replacement != defaultID
            else { continue }
            try db.execute(
                sql: "UPDATE block SET default_variant_id = ?, updated_at = ? WHERE id = ?",
                arguments: [replacement, nowStamp(), blockID])
            try enqueueExplicitly(db, table: "block", rowID: blockID)
            repairs += 1
        }

        // The daily-Journal keeper: fired by a book or the designation
        // setting landing — one small indexed check per fired batch, then
        // real work only when two independently minted Journals meet.
        var keeperMovedPosts = touched.journalKeeperMovedPostIDs
        if !touched.readingIDs.isEmpty || touched.dailyDesignationTouched {
            let converged = try convergeDailyJournalDuplicates(db, touched: touched)
            repairs += converged.repairs
            keeperMovedPosts.formUnion(converged.movedPosts)
        }
        // THE CROSS-WING MEND (VX-435 for the daily Journal; VX-857 — the
        // VX-808 run — for EVERY book, `BookWingMend.swift`), composed right
        // AFTER the keeper (so a Journal's members land in the converged
        // keeper's wing and the scope includes every post it just handed
        // over) and BEFORE OWNED exclusivity (which then meets a single-wing
        // set — A-808's repair order): a live member of a live book sitting in
        // another wing follows its anchor book; a membership left in a book
        // of another wing demotes to an arrival.
        // VX-893 (1): and, under a pull, a deferral the straggle belt left.
        if try !keeperMovedPosts.isEmpty || !touched.liveMemberLandingPosts.isEmpty
            || !touched.readingWingLandings.isEmpty
            || (touched.isPullBatch && wingMendDeferralPending(db)) {
            repairs += try mendBookMembersIntoTheirWing(
                db, touched: touched, keeperMoved: keeperMovedPosts)
        }
        // The dedupe's occasions — PULL-ONLY, three of them (the ladder's
        // F2, then R2-1/R2-6): a book touched by the batch, the one-shot
        // marker a deferred pass left, or a reserved-path tag application
        // arriving (the evidence a tag-leg deferral waited for). See
        // `sampleDedupeOccasion` for why the push path never fires it.
        if try sampleDedupeOccasion(db, touched: touched) {
            repairs += try dedupeSampleLibraryCopies(db, touched: touched)
        }
        // 13i-a (R2): OWNED exclusivity — fired by a membership landing or
        // a reading landing (an arriving owned flag can create the
        // violation from the book side with zero membership rows in the
        // batch).
        if !touched.membershipPostIDs.isEmpty || !touched.readingIDs.isEmpty {
            repairs += try repairOwnedExclusivity(db, touched: touched)
        }
        // 13i-a (R5): the Welcome-shelf keeper — fired by a shelf landing.
        if !touched.shelfIDs.isEmpty {
            repairs += try convergeWelcomeShelves(db, touched: touched)
        }
        // 17y B-DEDUPE (R-17y-5): the seeded-furniture pairwise fold —
        // pull-only occasions of its own (`furnitureDedupeOccasion`), run
        // AFTER the Welcome keeper so shelf pointers it reads are already
        // converged, and after the tag fold (the per-row apply) so rule
        // re-points see the folded vocabulary.
        if try furnitureDedupeOccasion(db, touched: touched) {
            repairs += try dedupeSeededFurniture(db, touched: touched)
        }
        return repairs
    }

    // MARK: - 13i-a: OWNED exclusivity (R2 — PROVISIONAL #167)

    /// Two devices racing acts that OWNED forbids from co-existing (a note
    /// membered in an owned book AND anywhere else) converge by the rule
    /// intake itself uses (sitting record §6): the EARLIEST act stands, and
    /// the later conflicting act repairs to what its door would have done
    /// knowing the truth —
    ///   * the later act is the OWNED-side membership → it DEMOTES to an
    ///     ARRIVAL (the bell: "lives elsewhere — claim / copy in / leave");
    ///   * the later act is a PLAIN-side membership beside a standing owned
    ///     one → it is TOMBSTONED (the ownership promise defended at the
    ///     door; the row is an ordinary recoverable tombstone).
    /// Rank: `ownedClaimOutranks` — the EARLIEST-FILED membership
    /// (`reading_post.created_at`), ties by id (VX-921, the VX-849 run — the
    /// VX-893 (3) worked pattern: converged bytes; the seq rank it replaces
    /// read each device's own latest-known `sync_row_seq`, so an innocuous
    /// later edit of one membership let two mid-convergence devices stand
    /// different claimants and leave the note a member of nothing).
    /// Deterministic on every device; idempotent (the repaired state has no
    /// violation); every write enqueues explicitly.
    private func repairOwnedExclusivity(_ db: Database, touched: TouchedRows) throws -> Int {
        // Scope: the batch's membership posts, plus every member post of a
        // touched OWNED reading (the flag may have just arrived).
        let candidatePosts = try String.fetchAll(
            db,
            sql: """
                SELECT DISTINCT post_id FROM reading_post
                WHERE post_id IN (SELECT value FROM json_each(?))
                   OR reading_id IN (
                        SELECT id FROM reading
                        WHERE id IN (SELECT value FROM json_each(?)) AND owned = 1)
                """,
            arguments: [jsonArray(touched.membershipPostIDs), jsonArray(touched.readingIDs)])
        var repairs = 0
        let stamp = nowStamp()
        // VX-808 Unit B2 (A-808-7 (i)/(ii)): an owned-side DEMOTION says why
        // and since when — `{"at": <this repair's stamp>, "kind":
        // "owned_elsewhere"}`, no client (a repair is no one's act).
        var demotion = ArrivalProvenance(kind: .ownedElsewhere)
        demotion.at = stamp
        let demotionStamp = try demotion.encodedJSON()
        for postID in candidatePosts.sorted() {
            let members = try Row.fetchAll(
                db,
                sql: """
                    SELECT rp.id AS id, r.owned AS owned, rp.created_at AS created_at
                    FROM reading_post rp
                    JOIN reading r ON r.id = rp.reading_id AND r.deleted_at IS NULL
                    WHERE rp.post_id = ? AND rp.deleted_at IS NULL
                      AND rp.status = 'member'
                    """,
                arguments: [postID]
            ).map { row in
                OwnedClaim(id: row["id"], owned: (row["owned"] as Int64) == 1, createdAt: row["created_at"])
            }
            guard members.contains(where: \.owned), members.count > 1 else { continue }
            let ranked = members.sorted(by: Self.ownedClaimOutranks)
            let earliestIsOwned = ranked[0].owned
            for (index, member) in ranked.enumerated() {
                let membershipID = member.id
                let owned = member.owned
                if earliestIsOwned {
                    if index == 0 { continue }  // the standing claim
                    if owned {
                        try db.execute(
                            sql: "UPDATE reading_post SET status = 'arrival', arrival_provenance = ? WHERE id = ?",
                            arguments: [demotionStamp, membershipID])
                    } else {
                        try db.execute(
                            sql: "UPDATE reading_post SET deleted_at = ? WHERE id = ?",
                            arguments: [stamp, membershipID])
                    }
                    try enqueueExplicitly(db, table: "reading_post", rowID: membershipID)
                    repairs += 1
                } else if owned {
                    // The note was already membered when the claim arrived:
                    // every owned-side membership bells instead.
                    try db.execute(
                        sql: "UPDATE reading_post SET status = 'arrival', arrival_provenance = ? WHERE id = ?",
                        arguments: [demotionStamp, membershipID])
                    try enqueueExplicitly(db, table: "reading_post", rowID: membershipID)
                    repairs += 1
                }
            }
        }
        return repairs
    }

    /// One live MEMBER row of a note, with the OWNED rank's facts.
    struct OwnedClaim {
        let id: String
        /// The row's book is OWNED (`reading.owned = 1`).
        let owned: Bool
        /// The row's `created_at` — immutable, the same bytes on every device
        /// holding the row (VX-921).
        let createdAt: String
    }

    /// The OWNED repair's rank (VX-921): earliest-filed (`created_at`
    /// ascending) → id. True when `lhs` outranks `rhs` (the standing claim is
    /// the minimum). A pure function of the rows — no per-device term (the
    /// retired seq rank's "never-accepted last" was one: a device's own unpushed
    /// row ranked by whether IT had pushed yet) — so every device holding the
    /// same rows stands the same claim.
    /// `created_at` is a wall clock used here only to RANK converged bytes,
    /// never as ordering authority (SyncSpec §9's `server_seq` stays that);
    /// skew changes WHICH filing stands, never whether every device agrees.
    static func ownedClaimOutranks(_ lhs: OwnedClaim, _ rhs: OwnedClaim) -> Bool {
        if lhs.createdAt != rhs.createdAt { return lhs.createdAt < rhs.createdAt }
        return lhs.id < rhs.id
    }

    // MARK: - K: the tag.path keeper

    /// One `tag` row's rank facts: its id and its `created_at` bytes.
    struct TagRank: Equatable, Sendable {
        let id: String
        let createdAt: String

        init(id: String, createdAt: String) {
            self.id = id
            self.createdAt = createdAt
        }

        /// A payload's rank facts. Every real row carries `created_at`
        /// (NOT NULL); an absent one ranks as the empty string, so the order
        /// stays total and falls to the id.
        init(_ row: SyncRow) {
            id = row.rowID
            createdAt = if case .text(let stamp) = row.columns["created_at"] { stamp } else { "" }
        }
    }

    /// **K — the tag.path keeper.** Of two tags colliding on
    /// `(wing_id, path)` the EARLIER-CREATED keeps: `created_at` ascending as
    /// bytes (one fixed-width UTC format, so byte order is time order), ties
    /// to the smaller id — `ownedClaimOutranks`'s measure. True when `lhs`
    /// keeps over `rhs`. Both terms are converged, immutable bytes, so every
    /// device holding the same two rows names the same keeper; the stamp
    /// ranks rows here and is never ordering authority (`server_seq` stays
    /// that). The fold and the push's drain order (`precedesInDrain`) both
    /// call it, so the keeper of any fold reaches the server before the copy
    /// folded into it (notes/plans/vx-1186/design.md §4, §6).
    static func tagKeeperOutranks(_ lhs: TagRank, _ rhs: TagRank) -> Bool {
        if lhs.createdAt != rhs.createdAt {
            return lhs.createdAt.utf8.lexicographicallyPrecedes(rhs.createdAt.utf8)
        }
        return lhs.id.utf8.lexicographicallyPrecedes(rhs.id.utf8)
    }

    // MARK: - 13i-a: the Welcome-shelf keeper (R5)

    /// Two devices' seeders racing the Welcome shelf offline converge on
    /// the daily keeper's pattern, keyed on the `role='welcome'` marker
    /// (never the name — she may rename Welcome): per wing, the smallest id
    /// keeps; the losers' books re-point to the keeper; the losers
    /// tombstone. Every write enqueues explicitly.
    private func convergeWelcomeShelves(_ db: Database, touched: TouchedRows) throws -> Int {
        let wings = try String.fetchAll(
            db,
            sql: """
                SELECT wing_id FROM shelf
                WHERE role = 'welcome' AND deleted_at IS NULL
                GROUP BY wing_id HAVING COUNT(*) > 1
                """)
        var repairs = 0
        let stamp = nowStamp()
        for wing in wings {
            let duplicates = try String.fetchAll(
                db,
                sql: """
                    SELECT id FROM shelf
                    WHERE role = 'welcome' AND wing_id = ? AND deleted_at IS NULL
                    ORDER BY id
                    """,
                arguments: [wing])
            guard duplicates.count > 1, let keeper = duplicates.first else { continue }
            for loser in duplicates.dropFirst() {
                let books = try String.fetchAll(
                    db,
                    sql: "SELECT id FROM reading WHERE shelf_id = ? AND deleted_at IS NULL",
                    arguments: [loser])
                for bookID in books {
                    try db.execute(
                        sql: "UPDATE reading SET shelf_id = ? WHERE id = ?",
                        arguments: [keeper, bookID])
                    try enqueueExplicitly(db, table: "reading", rowID: bookID)
                    repairs += 1
                }
                try db.execute(
                    sql: "UPDATE shelf SET deleted_at = ?, updated_at = ? WHERE id = ?",
                    arguments: [stamp, stamp, loser])
                try enqueueExplicitly(db, table: "shelf", rowID: loser)
                repairs += 1
            }
        }
        return repairs
    }

    // MARK: - The Journal keeper (pre-13u Act 0, R-pre13u-1)

    /// Two designated daily-Journal books, each minted by a device that
    /// correctly saw "no Journal exists yet", converge deterministically:
    /// **the smaller id keeps**, the loser's live
    /// chapters and memberships move to the keeper (a membership whose post
    /// the keeper already holds is a pure duplicate and tombstones —
    /// `uq_reading_post_live`), the loser is tombstoned, and the daily-book
    /// DESIGNATION converges to the keeper wherever it named a loser.
    ///
    /// The predicate is `Queries.dailyJournalBookCandidates` over the one
    /// pure function `Queries.isDailyJournalMintShape` — a live book wearing
    /// the `'daily'` marker. Names are never keys, so a renamed Journal
    /// converges with a fresh mint (that function's doc carries why the
    /// marker suffices).
    ///
    /// What deliberately does NOT move, the tag.path class ("worst case a
    /// lost rename, never corruption"): the loser's row metadata (a custom
    /// name, extents, a finish) and its shelf-pin entry (which dangles
    /// harmlessly — the pins read is liveness-filtered). A keeper that is
    /// FINISHED still receives the loser's memberships: a repair is not
    /// authoring, the resolveSyncConflict-under-seal doctrine.
    ///
    /// The designation half runs whenever a keeper stands at all — not only
    /// when this pass retired a loser (the ladder's R2-4): on a fresh store
    /// the feed can deliver the retired loser's tombstone in one batch and
    /// the `setting` row still naming it AFTER (registry order), and a
    /// designation left dangling at a dead Journal is exactly what makes
    /// the next ⌘J mint a third.
    func convergeDailyJournalDuplicates(
        _ db: Database, touched: TouchedRows
    ) throws -> (repairs: Int, movedPosts: Set<String>) {
        let candidates = try Queries.dailyJournalBookCandidates(db)
        guard let keeperID = candidates.first else { return (0, []) }
        var repairs = 0
        var movedPosts: Set<String> = []
        for loserID in candidates.dropFirst() {
            let stamp = nowStamp()
            // Chapters and memberships move whole to the keeper (the shared
            // leg direction 1 also runs, so the two roads cannot drift).
            let handed = try moveJournalChildren(db, from: loserID, to: keeperID, stamp: stamp)
            repairs += handed.repairs
            movedPosts.formUnion(handed.posts)
            // The loser retires. Its live children have all just moved, so
            // the (still-active) cascade trigger finds nothing — the victim
            // sweep is the §7 belt for anything it stamped anyway.
            try db.execute(
                sql: "UPDATE reading SET deleted_at = ?, updated_at = ? WHERE id = ?",
                arguments: [stamp, stamp, loserID])
            try enqueueExplicitly(db, table: "reading", rowID: loserID)
            repairs += 1
            repairs += try enqueueSuppressedCascadeVictims(
                db, parent: ("reading", loserID, stamp),
                arrivingDead: touched.arrivingDeadIDs)
        }
        repairs += try convergeDailyDesignation(db, to: keeperID, retiring: nil)
        return (repairs, movedPosts)
    }

    /// The daily-book designation converges to the keeper where it names a
    /// RETIRED candidate: the loser this call is retiring (`retiring` —
    /// direction 1, before its tombstone lands), or a reading that is DEAD
    /// here and wears the daily mint's shape (a loser another device
    /// retired, its tombstone already applied; the fresh-store leg). ONE
    /// rule for both roads, shared exactly like `moveJournalChildren` so
    /// they cannot drift (the ladder's R2-4).
    ///
    /// What it never touches: a designation naming a LIVE book — one she
    /// deliberately moved to a different, or renamed, book is hers, and the
    /// repair never overrides it. A designation at a dead NON-mint-shaped
    /// book is left dangling too (the ensure's own "reads as none" road).
    /// Plain UPDATE, never REPLACE: `sync_version` is the CAS token and
    /// must survive; enqueued explicitly (SyncSpec §7).
    private func convergeDailyDesignation(
        _ db: Database, to keeperID: String, retiring loserID: String?
    ) throws -> Int {
        guard let designated = try String.fetchOne(
                  db, sql: "SELECT value FROM setting WHERE key = 'daily_journal_book'"),
              designated != keeperID
        else { return 0 }
        if designated != loserID {
            guard let named = try Reading.fetchOne(db, key: designated),
                  named.deletedAt != nil,
                  Queries.isDailyJournalMintShape(named)
            else { return 0 }
        }
        try db.execute(
            sql: "UPDATE setting SET value = ? WHERE key = 'daily_journal_book'",
            arguments: [keeperID])
        try enqueueExplicitly(db, table: "setting", rowID: "daily_journal_book")
        return 1
    }

    func jsonArray(_ values: Set<String>) -> String {
        let data = try? JSONEncoder().encode(values.sorted())
        return data.flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
    }

    // MARK: - Orphan repair, direction 1

    /// Enqueues the local cascade's victims for one freshly-applied parent
    /// tombstone: every child row carrying the parent's exact stamp whose
    /// own tombstone did not arrive in this batch. Mirrors Triggers.swift's
    /// cascade graph exactly; a container's stamped blocks recurse one level
    /// into the block cascade (same stamp throughout).
    ///
    /// Internal (not private) since pre-13u Act 0: the furniture repairs —
    /// the Journal keeper above and the sample-library dedupe in
    /// `SampleLibraryDedupe.swift` — mint parent tombstones of their own
    /// inside apply mode, and this sweep is what keeps their cascades'
    /// victims reaching the outbox (SyncSpec §7).
    func enqueueSuppressedCascadeVictims(
        _ db: Database,
        parent: (table: String, rowID: String, stamp: String),
        arrivingDead: [String: Set<String>]
    ) throws -> Int {
        var enqueued = 0
        func enqueueMatching(_ childTable: String, _ whereClause: String, _ arguments: [String]) throws -> [String] {
            let ids = try String.fetchAll(
                db,
                sql: "SELECT id FROM \(childTable) WHERE \(whereClause) AND deleted_at = ?",
                arguments: StatementArguments(arguments + [parent.stamp]))
            for id in ids where arrivingDead[childTable]?.contains(id) != true {
                try enqueueExplicitly(db, table: childTable, rowID: id)
                enqueued += 1
            }
            return ids
        }
        switch parent.table {
        case "container":
            let placements = try enqueueMatching("container_block", "container_id = ?", [parent.rowID])
            _ = try enqueueMatching("reading_post", "post_id = ?", [parent.rowID])
            _ = try enqueueMatching("post_tag", "post_id = ?", [parent.rowID])
            _ = try enqueueMatching("reference", "container_id = ?", [parent.rowID])
            _ = try enqueueMatching("canvas_layout", "container_id = ?", [parent.rowID])
            // The container cascade tombstoned its lenses (same stamp);
            // each lens's own trigger cascaded its choices in turn.
            let lenses = try enqueueMatching("lens", "container_id = ?", [parent.rowID])
            for lensID in lenses {
                enqueued += try enqueueSuppressedCascadeVictims(
                    db, parent: ("lens", lensID, parent.stamp), arrivingDead: arrivingDead)
            }
            // The container cascade tombstoned its singly-owned blocks first
            // (same stamp); each of those fired the block cascade in turn.
            for placementID in placements {
                if let blockID = try String.fetchOne(
                    db,
                    sql: "SELECT block_id FROM container_block WHERE id = ? AND EXISTS (SELECT 1 FROM block WHERE id = block_id AND deleted_at = ?)",
                    arguments: [placementID, parent.stamp]) {
                    if arrivingDead["block"]?.contains(blockID) != true {
                        try enqueueExplicitly(db, table: "block", rowID: blockID)
                        enqueued += 1
                    }
                    enqueued += try enqueueSuppressedCascadeVictims(
                        db, parent: ("block", blockID, parent.stamp), arrivingDead: arrivingDead)
                }
            }
        case "block":
            _ = try enqueueMatching("variant", "block_id = ?", [parent.rowID])
            _ = try enqueueMatching("container_block", "block_id = ?", [parent.rowID])
            _ = try enqueueMatching(
                "edge", "(source_block_id = ? OR target_block_id = ?)",
                [parent.rowID, parent.rowID])
            _ = try enqueueMatching("block_tag", "block_id = ?", [parent.rowID])
            _ = try enqueueMatching("canvas_layout", "block_id = ?", [parent.rowID])
            _ = try enqueueMatching("lens_choice", "block_id = ?", [parent.rowID])
            // Phase 13 (A1): the block's comments died with it locally.
            _ = try enqueueMatching("block_comment", "block_id = ?", [parent.rowID])
        case "reading":
            _ = try enqueueMatching("reading_post", "reading_id = ?", [parent.rowID])
            // Phase 13 (A1): the reading's chapters died with it locally.
            _ = try enqueueMatching("reading_section", "reading_id = ?", [parent.rowID])
        case "tag":
            _ = try enqueueMatching("post_tag", "tag_id = ?", [parent.rowID])
            _ = try enqueueMatching("block_tag", "tag_id = ?", [parent.rowID])
        case "lens":
            _ = try enqueueMatching("lens_choice", "lens_id = ?", [parent.rowID])
        default:
            break
        }
        return enqueued
    }
}
