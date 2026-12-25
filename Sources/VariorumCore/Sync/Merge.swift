import Foundation
import GRDB

/// The merge matrix (SyncSpec §6) — client-side, deterministic, and shared
/// by both paths on which a dirty local row meets a newer server row: a push
/// reject (CAS rebase) and a pull. Both enter by `meetServerRow`, which first
/// asks whether that row is news at all. Callers guarantee the surrounding
/// transaction is in apply mode; anything the merge creates (rescue/conflict
/// variants) is enqueued explicitly past the muted triggers.
extension SyncEngine {
    /// What a dirty local row came to when a server row met it.
    enum ServerRowOutcome: Equatable {
        /// The server's row is one this device sent, and the local row has
        /// changed since: the local row stands, still queued.
        case ownUploadKept
        /// Merged by the matrix below.
        case merged
        /// The caller put it off: nothing was written and what was sent of
        /// the row stands, its outcome still unknown.
        case deferred
    }

    /// **THE ONE MEETING of a dirty local row and a server row** — the
    /// download's row loop and the refused upload both come through here, so
    /// the question "is this news, or my own upload coming back?" has one
    /// answer (`notes/plans/fixes/vx-1334-lost-reply-change.md` §3.6).
    ///
    /// This device's own upload, with a change made since
    /// (`isOwnUploadWithAChangeToKeep`): the reply was lost, so the row comes
    /// back looking like the server's newer truth, and it is not. The local
    /// row is left exactly as it is and takes the server's version, so its
    /// next upload lands on top; the outbox entry stays. No row is written,
    /// no conflict take is minted and no repair runs: the row lands, for
    /// every repair whose occasion is a landing, when its own next accepted
    /// upload echoes.
    ///
    /// Anything else: `merge`, unless `mustDefer` puts the row off first. A
    /// refused upload has one deferral that comes before this whole question
    /// (`refusalMustWait`), and hands in only the other.
    /// Either answer that settles the row clears what was sent of it.
    /// Callers guarantee apply mode, so the version write re-enqueues nothing.
    func meetServerRow(
        _ db: Database, local: SyncRow, server: SyncRow, serverSeq: Int64,
        touched: inout TouchedRows, deferringWhen mustDefer: () throws -> Bool = { false }
    ) throws -> ServerRowOutcome {
        if try isOwnUploadWithAChangeToKeep(db, local: local, server: server, touched: touched) {
            try setLocalSyncVersion(db, table: local.table, rowID: local.rowID, to: server.syncVersion)
            try recordSeq(db, table: local.table, rowID: local.rowID, seq: serverSeq)
            try SentRows.clear(db, table: local.table, rowID: local.rowID)
            return .ownUploadKept
        }
        if try mustDefer() { return .deferred }
        try merge(db, local: local, server: server, serverSeq: serverSeq, touched: &touched)
        try SentRows.clear(db, table: local.table, rowID: local.rowID)
        return .merged
    }

    /// **WHETHER THE SERVER'S ROW IS THIS DEVICE'S OWN UPLOAD, COME BACK.**
    /// Asked here by the meeting and, ahead of it, by the wait of a refused
    /// upload (`refusalMustWait`): with two answers, a row let past the wait
    /// for this device's own could be merged as another's, which lands the
    /// very death the wait holds off. BOTH of:
    /// - **One step up.** A sending can land only one version above its base,
    ///   and the local version has not moved while the record stands (every
    ///   road that moves it clears the record). Content that matches at any
    ///   other step is another device's writing: a change made and unmade
    ///   elsewhere leaves the same bytes two steps up.
    /// - **Identical to a row this device sent** (`SentRows`).
    func isOwnUpload(_ db: Database, local: SyncRow, server: SyncRow) throws -> Bool {
        guard server.syncVersion == local.syncVersion + 1 else { return false }
        return try SentRows.holds(
            db, table: server.table, rowID: server.rowID, digest: server.contentDigest)
    }

    /// Whether the local row stands over the server's: that one is this
    /// device's own upload (`isOwnUpload`), and BOTH of:
    /// - **Changed since.** A row still as it was sent has nothing to protect,
    ///   and its landing is an occasion: `merge` lands it, clears its outbox
    ///   entry, and the tag fold spends a retired copy's colour on exactly
    ///   that (`settleClassColour`).
    /// - **Not her own delete of a note, a book or a tag she has put back**,
    ///   by whatever door (`isOwnDeleteMeetingAPutBack`).
    private func isOwnUploadWithAChangeToKeep(
        _ db: Database, local: SyncRow, server: SyncRow, touched: TouchedRows
    ) throws -> Bool {
        guard !Self.isOwnDeleteMeetingAPutBack(local: local, server: server, touched: touched),
              try isOwnUpload(db, local: local, server: server)
        else { return false }
        return local.contentDigest != server.contentDigest
    }

    /// **WHETHER HER OWN DELETE OF SUCH A ROW STANDS OVER HER LATER PUT-BACK:**
    /// yes for a note, a book and a tag, the PARENTS (P-1334-1); no for a row
    /// of any other table, where the put-back stands. Each parent's own death
    /// takes a family that only its own put-back returns. Another device may
    /// already have honoured the delete, and what its cascade took does not
    /// come back with the parent alone; a rule about one row cannot answer for
    /// the family.
    ///
    /// This is NOT the list of every row whose death takes a family: a block's
    /// death takes its fan and its placement, a lens's its picks, and both are
    /// left out on purpose. A dead block is also one row of an act (the half a
    /// divide's undo took back, the piece a merge minted), and when she has
    /// turned the act round its other rows are kept as she left them: with the
    /// block's own delete winning alone, the act would stand in half, words on
    /// no surface. Leaving a block out has a cost, VX-1436's: putting back a
    /// paragraph she deleted by itself can lose words another device typed in
    /// it and had not uploaded, and one whose delete was cut between two
    /// upload calls can end among its note's preserved originals. A lens holds
    /// picks and no words, and comes back only as part of an act undone or
    /// redone.
    static func ownDeleteStandsOverAPutBack(_ table: String) -> Bool {
        ["container", "reading", "tag"].contains(table)
    }

    /// Her delete of a note, a book or a tag (`ownDeleteStandsOverAPutBack`),
    /// uploaded with its reply lost, comes back to a row put back since. It
    /// takes the merge, so the delete wins. A note or a book is whole in the
    /// Trash on one stamp, where one Put back returns it. A TAG HAS NO WAY
    /// BACK: it has no Trash and its delete's undo is spent, so it is off every
    /// note for good. What all of this costs, named below, is VX-1440's.
    ///
    /// WHAT A NOTE'S PUT BACK DOES NOT RETURN: words another device typed in a
    /// paragraph both hold, and uploaded before this sync. They arrive on a
    /// dead row, the note's cascade has taken the take down here too, and dead
    /// against dead `merge` lets this device's older text ride over them, so
    /// the note comes back with the older words on both devices.
    ///
    /// Each of these rows can be one row of an act too, and the act then ends
    /// in half: that row deleted, its other rows as she left them.
    /// - A NOTE's: an act that made a note (a book's own copy, a duplicate),
    ///   undone and then made again. A book given its own copy holds neither
    ///   the original nor the copy until the copy is put back.
    /// - A TAG's and a GATHERING's (in `reading`, with the books): her undo of a
    ///   tag's delete. The tag, and each gathering that delete sent to the
    ///   Trash, are deleted again; a lane and a tagging-list entry it removed
    ///   are on rows that never died, so they stay put back and name a dead tag.
    ///
    /// NOT SEEN BY IT: a row she has put back and then deleted AGAIN. Both
    /// sides are dead then, on two stamps, and her second delete stands as any
    /// later change does, on every table; so what she typed between the
    /// put-back and that delete goes down with its note and comes back with
    /// it. What another device's cascade took on the first delete stays on the
    /// first stamp, and bringing back what lies on the second does not reach
    /// it: a note's paragraph, a paragraph's own take, a book's membership, a
    /// tag's wearing. VX-1407 is about the note's alone.
    ///
    /// "Put back" is read as `merge` reads live: a tag the fold retired
    /// PROVISIONALLY in this transaction (B1) counts as the live row it was,
    /// so this delete still lands over that state. In this transaction ONLY:
    /// when a stall leaves the delete to be met in a later one, the local row
    /// reads as dead there, so the retirement is kept as a change made since
    /// and goes up, pointer and all (VX-1440).
    private static func isOwnDeleteMeetingAPutBack(
        local: SyncRow, server: SyncRow, touched: TouchedRows
    ) -> Bool {
        guard ownDeleteStandsOverAPutBack(server.table) else { return false }
        return server.isTombstoned
            && (!local.isTombstoned || touched.provisionalTagIDs.contains(local.rowID))
    }

    /// Merges the authoritative server row into the dirty local row.
    ///
    /// | Class                | Rule                                                      |
    /// |----------------------|-----------------------------------------------------------|
    /// | metadata / positions / counters | server-version-wins (CAS rebase; local intent dropped) |
    /// | any `deleted_at`     | tombstone wins over edits — whichever side carries it     |
    /// | `variant.working_text` | conflict-as-variant (S5): the losing side's text becomes a new variant; nothing clobbered |
    ///
    /// After the merge the local row carries the server's `sync_version`.
    /// The outbox entry is cleared when the row that LANDED equals the
    /// server row wholesale (nothing of local intent left to push); it stays
    /// when local intent survived (a tombstone overlay) — or when an inline
    /// repair altered the landing (a collision tombstone, an orphan stamp,
    /// the Journal keeper's re-point), so the repair's explicit enqueue is
    /// honored and the next push carries it (SyncSpec §7; the ladder's F1
    /// found the pre-repair copy being compared instead).
    func merge(
        _ db: Database, local: SyncRow, server: SyncRow, serverSeq: Int64,
        touched: inout TouchedRows
    ) throws {
        guard let table = SyncSchema.table(named: server.table) else {
            throw SyncError.unknownTable(server.table)
        }
        var merged = server  // server-version-wins baseline

        // Tombstone-wins overlay: a local tombstone racing a server edit is
        // re-applied on top of the server row and pushed on the next cycle.
        if table.hasTombstone, local.isTombstoned, !server.isTombstoned {
            merged.columns["deleted_at"] = local.columns["deleted_at"]
            // VX-436 — BELT (b): her delete of the daily Journal carries its
            // MARK with the tombstone (a concurrent rename elsewhere would
            // otherwise land her delete wearing 'daily' — read everywhere as
            // the keeper's retirement). SyncSpec §6's metadata row: the
            // server's row wins whole, except a local delete mark and this
            // mark, which ride over it — one column of one table.
            if Self.isDeletedJournalTombstone(local) {
                merged.columns["profile"] = local.columns["profile"]
            }
            // W5 (notes/plans/vx-1186/design.md §5): a local RETIREMENT
            // carries its fold pointer with its tombstone — without it a
            // retirement racing any edit of the copy would land as a plain
            // tombstone, which reads as her delete and cascades. Every other
            // tag pairing (local deleted against a server retirement, local
            // retired against a server delete, two different survivors) lands
            // the server's row whole.
            if Self.carriesFoldPointer(local) {
                merged.columns["folded_into"] = local.columns["folded_into"]
            }
        }
        // W5's colour ride: a live, dirty local tag meeting its RETIRED
        // server row lands retired (server-wins), but a non-NULL local colour
        // rides the merged row when colour is the row's only divergence — the
        // merged row then differs from the server's, stays enqueued, and the
        // settle's carry takes the colour to the survivor. A rival B1 retired
        // provisionally in this transaction counts as the live row it was:
        // this is the row B1 was waiting for.
        let localIsLive = !local.isTombstoned || touched.provisionalTagIDs.contains(local.rowID)
        if table.name == "tag", localIsLive, Self.carriesFoldPointer(server),
           case .text = local.columns["color"], local.columns["color"] != server.columns["color"],
           Self.colourIsTheOnlyDivergence(local: local, server: server) {
            merged.columns["color"] = local.columns["color"]
        }
        // …and where BOTH sides are dead, her deliberate delete outranks a
        // repairer's retirement of the same book (`'daily'`, made on an
        // incomplete picture — the drain's residual corner): the mark rides.
        if local.isTombstoned, server.isTombstoned, Self.isDeletedJournalTombstone(local),
           server.columns["profile"] == .text(Queries.dailyJournalBookProfile) {
            merged.columns["profile"] = local.columns["profile"]
        }

        // The one mutable text (S5): whichever side's text loses the row is
        // rescued as a conflict variant — never clobbered.
        if table.name == "variant" {
            let cardMinted = try rescueLosingText(
                db, local: local, server: server, touched: &touched)
            // RUN B B2 row 15 Part 1 (F-1's bytes; PROVISIONAL — the §6
            // silent-cell reading, QUESTIONS #143(a)): when the LOCAL
            // side's dirty text loses the row and the conflict-card
            // rescue cannot land (the block is dead — a whole-family
            // tombstone arriving over an unpushed edit), the edit RIDES
            // THE ROW instead of being clobbered by the server's old
            // text: the same end-state B1's P1 probe blessed for the
            // pushed direction ("the edit rides the row INTO the
            // Trash"), applied to the unpushed one. §6's own ratified
            // warrant: "deleting an edit nobody chose to lose is the one
            // forbidden outcome." The merged row then differs from the
            // server, so the outbox entry SURVIVES below and the ridden
            // text pushes — both devices converge with the edit intact
            // on the (still tombstoned) row, and Put back returns it.
            // SCOPED to the arriving-TOMBSTONE shape, the traced
            // construction — and the LOCAL side's tombstone state is
            // deliberately NOT consulted, because the loss's real shape
            // is (true, true): the arriving BLOCK tombstone's local
            // cascade stamps the dirty row EARLIER IN THE SAME BATCH
            // (cascades stay active during apply), so by the time the
            // variant row merges, the unpushed edit sits on a
            // locally-tombstoned row. That is F-1's B-side mechanism
            // and the phone-first P1 order alike. What stays UNCHANGED,
            // recorded in the run record rather than silently decided:
            // a LIVE server row over a dirty local edit under a dead
            // block (the untraced both-edited corner, where riding
            // would merely swap WHOSE bytes die — one row, no card
            // possible) keeps its shipped server-wins behavior; and in
            // (true, true) with BOTH sides edited (both rode), riding
            // keeps the LOCAL edit where the old code kept the first
            // pusher's — one side's bytes lose the row either way,
            // recorded as the same corner's other face.
            //
            // LADDER R1 F-R1: dirty ROW is not dirty TEXT. The outbox
            // is a dirty-ROW set (SyncSpec §3) — `setTakeLabel`, a lock,
            // a fan reorder all enqueue the row with `working_text`
            // untouched, and the first overlay rode that STALE ancestor
            // text over a server row carrying the peer's newer, final
            // edit (the only new bytes died — §6's forbidden class, a
            // regression against pre-run server-wins). State-based rows
            // hold no last-acked pre-image, so "is my text an edit" is
            // answered by the one discriminator current state can
            // honestly give: the ride fires ONLY when `working_text` is
            // the SOLE divergence between the rows (every column equal
            // but text and the volatile bookkeeping). A metadata-only-
            // dirty row diverges in the metadata it dirtied → server-
            // wins again; a text-only-dirty row rides exactly as ruled.
            // Recorded corners (#143(a)'s amendment; on-ramps sharpened
            // at ladder R2): mixed dirt (text edit + metadata divergence
            // on either side) refuses the ride and falls back to the
            // PRE-run server-wins — never worse than old code. Metadata
            // equality can also arise WITHOUT a two-device coincidence:
            // a NET-ZERO metadata round-trip on one device (set a label
            // then clear it before a round — the coalescing outbox keeps
            // the row dirty with intent columns equal to the server's)
            // reaches this ride with a stale ancestor text; latently,
            // resyncReinitialize's no-divergence re-enqueues share the
            // shape. No better client-side discriminator exists without
            // a text pre-image (schema — refused); recorded, not fixed
            // (ladder R2 MINOR, disposition sustained).
            if !cardMinted, server.isTombstoned,
               let localText = local.workingText,
               let serverText = server.workingText,
               localText != serverText,
               Self.textIsTheOnlyDivergence(local: local, server: server) {
                merged.columns["working_text"] = .text(localText)
            }
        }

        let landed = try writeResolvedRow(db, merged, serverSeq: serverSeq, touched: &touched)
        try recordSeq(db, table: merged.table, rowID: merged.rowID, seq: serverSeq)
        if landed.columns == server.columns {
            // Server accepted wholesale: local state now IS server state —
            // nothing left to push for this row.
            try clearOutboxEntry(db, table: merged.table, rowID: merged.rowID)
        }
    }

    /// F-R1's discriminator: true when `working_text` is the ONLY
    /// divergence between the two rows. Volatile bookkeeping is excluded —
    /// `deleted_at` (tombstone semantics are the tombstone-wins rules'),
    /// `updated_at` (touch bookkeeping, bumped by both sides' acts) —
    /// and `sync_version` rides outside `columns` by construction. What
    /// remains for a variant row (id, block_id, parent_variant_id,
    /// status, locked, label, fan_position, created_at) is exactly the
    /// row's INTENT surface: equality there means the local dirt, if
    /// any, is text.
    private static func textIsTheOnlyDivergence(local: SyncRow, server: SyncRow) -> Bool {
        let volatile: Set<String> = ["working_text", "deleted_at", "updated_at"]
        let keys = Set(local.columns.keys).union(server.columns.keys).subtracting(volatile)
        return keys.allSatisfy { local.columns[$0] == server.columns[$0] }
    }

    /// W5's colour-ride discriminator: true when, apart from the fold's own
    /// columns (`deleted_at`, `folded_into`) and `updated_at`, the colour is
    /// the ONLY column the local tag row and the server's differ in — so
    /// the local dirt the ride keeps is her colour and nothing else.
    static func colourIsTheOnlyDivergence(local: SyncRow, server: SyncRow) -> Bool {
        let volatile: Set<String> = ["color", "deleted_at", "folded_into", "updated_at"]
        let keys = Set(local.columns.keys).union(server.columns.keys).subtracting(volatile)
        return keys.allSatisfy { local.columns[$0] == server.columns[$0] }
    }

    /// S5 + the §6 tombstone-rescue rule, symmetric by side:
    /// - both live, texts differ → server text wins the row; the LOCAL text
    ///   is the loser (conflict-as-variant);
    /// - server tombstoned vs live local edit → the tombstone is honored;
    ///   the LOCAL edit is rescued first;
    /// - local tombstone vs live server edit → the tombstone overlay wins
    ///   the row; the SERVER text is rescued (deleting it would clobber an
    ///   edit no one chose to lose);
    /// - both tombstoned → nothing to rescue.
    ///
    /// A rescue lands only while the block is still live locally — a dead
    /// block's fan is unreachable, and inserting a live variant under a dead
    /// block would dangle (rescue skipped; coarse, not forensic). Returns
    /// whether a card WAS minted (row 15 Part 1's caller reads it: a
    /// losing local edit no card could hold rides the merged row instead).
    @discardableResult
    private func rescueLosingText(
        _ db: Database, local: SyncRow, server: SyncRow, touched: inout TouchedRows
    ) throws -> Bool {
        guard let localText = local.workingText,
              let serverText = server.workingText,
              localText != serverText
        else { return false }

        let losingText: String
        switch (local.isTombstoned, server.isTombstoned) {
        case (false, false), (false, true):
            losingText = localText
        case (true, false):
            losingText = serverText
        case (true, true):
            return false
        }

        guard case .text(let blockID) = server.columns["block_id"] else { return false }
        let blockIsLive = try Bool.fetchOne(
            db,
            sql: "SELECT EXISTS (SELECT 1 FROM block WHERE id = ? AND deleted_at IS NULL)",
            arguments: [blockID]) ?? false
        guard blockIsLive else { return false }

        let parent: String?
        if case .text(let value) = local.columns["parent_variant_id"] {
            parent = value
        } else {
            parent = nil
        }
        let conflict = try Operations.insertConflictVariant(
            db, blockID: blockID, parentVariantID: parent,
            losingText: losingText, id: uuid().uuidString, now: date.now)
        // Born inside apply mode: the triggers are muted, so the new variant
        // reaches the outbox explicitly or it never syncs (SyncSpec §7).
        try enqueueExplicitly(db, table: "variant", rowID: conflict.id)
        touched.blocksWithVariantChanges.insert(blockID)
        return true
    }
}
