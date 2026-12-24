import Dependencies
import Foundation
import GRDB

/// The push/pull engine (SyncSpec §4–5). The transport is a dumb CAS +
/// changefeed; every bit of merge intelligence lives here, client-side (the
/// seq-ranked repairs can rank differently across devices — VX-969).
///
/// The standing discipline (the Phase 1 trap, SyncSpec §4): **every write
/// the engine makes on its own behalf runs in apply mode** — a bare
/// bookkeeping write re-enqueues the row it just pushed and the engine
/// pushes forever. (A write that touches only a local-only table with no
/// outbox trigger, such as the pull stage or the record of what was sent,
/// needs no such cover.) The deliberate exceptions are repair writes and
/// rescue/conflict variants, which run inside the apply transaction where
/// the triggers are muted and therefore enqueue their outbox rows
/// **explicitly** (SyncSpec §7) — without that, repairs apply locally but
/// never push and the devices silently diverge.

/// VX-314's injected facts (the `keyProvider` pattern): who the library
/// belongs to, and who is signed in — both app-side truths this module
/// cannot see. Each closure answers nil freely (unbound, signed out, or
/// simply unknown); only a double answer that DISAGREES refuses a round.
public struct SyncAccountBinding: Sendable {
    /// The library's bound account (the protection record's).
    public var boundAccount: @Sendable () async -> String?
    /// The signed-in account (the auth session's user).
    public var signedInAccount: @Sendable () async -> String?

    public init(
        boundAccount: @escaping @Sendable () async -> String?,
        signedInAccount: @escaping @Sendable () async -> String?
    ) {
        self.boundAccount = boundAccount
        self.signedInAccount = signedInAccount
    }
}

/// VX-496 — a long catch-up's progress, as the engine sees it (`notes/plans/fixes/vx-500-sync-followups.md`,
/// D-496): the download's rows so far — a resumed stage's included — with the server's count of the whole catch-up
/// when a transport could answer it (`SyncPullCountTransport`), then the save's rows so far against its batch.
/// Published ONLY once a round has needed a second window (a first window that came back full, or a resumed stage) —
/// an everyday round never carries one. The engine reports numbers; the row's words are the app's (`SyncStatusRow`).
public struct SyncProgress: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        case downloading
        case saving
    }

    public var phase: Phase
    /// Rows downloaded so far (`.downloading`) or rows applied so far (`.saving`).
    public var done: Int
    /// The whole catch-up's row count — the server's count past the committed cursor while downloading (nil when no
    /// transport could answer: a wrapper without the surface, a refusal, a 404 before the function is deployed), the
    /// staged batch's size while saving (always known). Fixed for the phase once read: the download's total is the
    /// count at the moment the report armed (R-500-1: index-only, exact to within the horizon's two seconds), so
    /// `done` may END ABOVE it when the feed grew during a long download — a face must tolerate `done > total`; the
    /// save's `done` may end BELOW its total on a straggler stall (the unapplied rows are fetched again next round).
    public var total: Int?

    public init(phase: Phase, done: Int, total: Int?) {
        self.phase = phase
        self.done = done
        self.total = total
    }
}

public struct SyncEngine: Sendable {
    @Dependency(\.database) var database
    @Dependency(\.date) var date
    @Dependency(\.uuid) var uuid

    public let transport: any SyncTransport
    /// The E2EE key seam (Phase 14b): each round half asks the provider
    /// once and seals/opens every payload with the answer. The default is
    /// the UNENROLLED provider — there is no plaintext mode, so an engine
    /// nobody wired keys into refuses every round visibly; the app wires
    /// the protection core's provider (`NewRoadSyncKeyProvider`).
    public let keyProvider: any SyncKeyProviding
    /// Rows per push chunk (transport granularity). The abuse guard's
    /// per-call cap is ten of these (`AbuseGuardTests` pins the relation).
    public var batchSize: Int
    /// VX-494 (D1): rows per pull window — its own size since the push chunk
    /// stopped sizing it. The server's changefeed re-sorts every row past the
    /// cursor on each call, so a window costs about the same whatever its
    /// size and the call count is what a first catch-up pays. Measured: at
    /// 200 rows her ~108k-row first catch-up took ~550 calls (11 min 36 s,
    /// her production server); at 2,000 the record's live proof downloaded a
    /// ~110k-row feed in 56 windows (~70 s — on the throwaway's lighter
    /// per-call cost; her server's ~1.5–3 s/call puts the same 56 windows
    /// nearer 1–2 minutes), each call well inside the 8 s statement timeout
    /// (the record's D1 server check). The pull APPLY covers
    /// everything staged, so window size never affects convergence — the
    /// soak randomizes it to prove that.
    public var pullWindowSize: Int
    /// One `push()` call re-pushes rejected-and-merged rows at most this
    /// many times; anything still dirty stays in the outbox for the next
    /// call. Bounded by design — retry/backoff hardening is Phase 12.
    public var maxPushIterations: Int
    /// The sample-library dedupe's injected facts (pre-13u Act 0,
    /// R-pre13u-8) — the `keyProvider` pattern: the identity predicate and
    /// per-note manifest live in app-target code this module cannot see,
    /// so the app layer hands them in at wiring (`SyncSession.configure`,
    /// shared by both platforms). EMPTY — the default — leaves that repair
    /// INERT: an engine nobody wired facts into cannot misidentify a book.
    /// pre-13x 5a (the batch's one `Sync/` touch, ruled): a LIST — one entry
    /// per seeded book (Sherlock, *Encryption Explained*); the pass runs per
    /// entry exactly as it ran for one — no rule or ordering change.
    public let sampleLibraryFacts: [SampleLibraryDedupeFacts]
    /// 17y B-DEDUPE (R-17y-5): the seeded-furniture pairwise fold's facts —
    /// the guide, the three gatherings, the quicknote/twin, the scraps pool
    /// (`SeededFurnitureDedupe.swift`). Nil = INERT, the standing pattern.
    public let furnitureFacts: SeededFurnitureDedupeFacts?
    /// VX-314 (the `keyProvider` pattern — nil = INERT): the account-binding
    /// facts the engine cannot see for itself. New writing belongs to the
    /// LIBRARY's account (the protection record's — "the record names the
    /// account; signing in or out never changes it"), not whoever is signed
    /// in, so a round under a mismatched sign-in refuses before any network
    /// contact. The gate refuses ONLY when both facts answer and disagree
    /// (an unbound library or a signed-out session is some other state's
    /// business, never this gate's).
    public let accountBinding: SyncAccountBinding?
    /// VX-497 (VX-500 U1b, D-497 (1)) — THE APPLY PROFILE SEAM (`ApplyProfile.swift`; the `keyProvider` pattern —
    /// nil = INERT): where a measurement hears a pull round's phases and its `PRAGMA foreign_key_list` reads. Nil in
    /// production and on every unwired engine — no clock is read, nothing is called; only the gated bench
    /// (`ApplyProfileMeasurementTests`) wires one. The engine reports; it never decides anything from the numbers.
    public let applyProfile: ApplyProfileHook?
    /// THE ECHO CHECK SEAM (`EchoCheck.swift`; the same pattern, nil = INERT): where a download reports whether each
    /// of this device's own accepted rows came back the row it holds. The Debug app and the test harness wire one; the
    /// engine decides nothing from it.
    public let echoCheck: EchoCheckHook?

    public init(
        transport: any SyncTransport, batchSize: Int = 200, pullWindowSize: Int = 2_000,
        maxPushIterations: Int = 5,
        keyProvider: any SyncKeyProviding = UnenrolledKeyProvider(),
        sampleLibraryFacts: [SampleLibraryDedupeFacts] = [],
        furnitureFacts: SeededFurnitureDedupeFacts? = nil,
        accountBinding: SyncAccountBinding? = nil,
        applyProfile: ApplyProfileHook? = nil,
        echoCheck: EchoCheckHook? = nil
    ) {
        self.transport = transport
        self.batchSize = batchSize
        self.pullWindowSize = pullWindowSize
        self.maxPushIterations = maxPushIterations
        self.keyProvider = keyProvider
        self.sampleLibraryFacts = sampleLibraryFacts
        self.furnitureFacts = furnitureFacts
        self.accountBinding = accountBinding
        self.applyProfile = applyProfile
        self.echoCheck = echoCheck
    }

    /// VX-314's gate, FIRST in the round-entry refusal cascade (before
    /// keys): the signed-in account against the library's bound account. A
    /// mismatch refuses `SyncError.accountMismatch` — outbox intact, cursor
    /// unmoved, before any network contact.
    private func refuseIfAccountMismatched() async throws {
        guard let binding = accountBinding else { return }
        guard let bound = await binding.boundAccount(),
              let signedIn = await binding.signedInAccount(),
              bound != signedIn
        else { return }
        throw SyncError.accountMismatch(bound: bound, signedIn: signedIn)
    }

    // MARK: - Pull to head, and the outbox's size

    /// PULL TO HEAD: pull until the changefeed is read to head, retrying a
    /// STALLED pull (a straggler whose referents another device still owes)
    /// a bounded number of times; a pull that never un-stalls refuses typed
    /// (`pullStalled`) with the cursor where it holds.
    @discardableResult
    public func pullToHead(
        maxAttempts: Int = 6, progress: (@Sendable (SyncProgress) -> Void)? = nil
    ) async throws -> PullReport {
        var last = PullReport()
        for _ in 0..<max(1, maxAttempts) {
            last = try await pullRound(progress: progress, context: nil)
            if !last.stalled { return last }
        }
        throw SyncError.pullStalled(cursor: last.newCursor)
    }

    /// The outbox's size — the scheduler's pending-push count.
    public func outboxCount() async throws -> Int {
        try await database.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM sync_outbox") ?? 0
        }
    }

    /// The round's crypto seam, or the visible refusal (Phase 14b): ANY
    /// provider throw maps to `SyncError.encryptionKeysUnavailable` — a
    /// self-explaining status naming the fix, pinned exactly like the §12
    /// lockstep-skew refusal. Called BEFORE any network contact, so a
    /// locked device refuses for free.
    private func roundCrypto() throws -> SyncPayloadCrypto {
        do {
            return SyncPayloadCrypto(keys: try keyProvider.currentKeys())
        } catch {
            throw SyncError.encryptionKeysUnavailable
        }
    }

    // MARK: - Push (SyncSpec §4)

    public struct PushReport: Equatable, Sendable {
        public var accepted = 0
        /// Rejects merged locally this call (each re-pushes next iteration
        /// or next call).
        public var rejected = 0
        /// Rejects put off — left enqueued untouched until a pull brings what
        /// they wait for, then the next push retries: rows this store has not
        /// seen yet (a straggler, SyncSpec §5), or a delete in its own place
        /// in the feed (`refusalMustWait`).
        public var deferred = 0
        /// Phase 13j: rows the server refused as PURGED (the ledger fence)
        /// — outbox entry dropped, local family removed. Never retried.
        public var purged = 0
        /// Of `rejected`: refusals whose current row was this device's own
        /// earlier upload, its reply lost, met by a change made since. The
        /// change stands and re-pushes (`meetServerRow`).
        public var ownUploadsKept = 0
        public var iterations = 0
        public init() {}
    }

    /// Drains the outbox: snapshot dirty rows → load current payloads (a
    /// tombstone is a push like any other) → CAS batch → accepted rows get
    /// their server-granted `sync_version` recorded in apply mode and leave
    /// the outbox **only if not re-dirtied since the snapshot**; a rejected
    /// row meets the server's current one (`meetServerRow`: merged per
    /// SyncSpec §6, or kept over this device's own earlier upload) and
    /// re-pushes on the next iteration.
    @discardableResult
    public func push() async throws -> PushReport {
        try await push(context: nil)
    }

    /// The push half. `context` (VX-1110 B2) is the scheduler's round context — given one, the half skips its own
    /// schema check and signs with the round's signer; `nil` (every other caller) makes its own check and signer.
    func push(context: SyncRoundContext?) async throws -> PushReport {
        // The library's account, not whoever is signed in (VX-314): a
        // mismatched sign-in refuses before keys say anything — the bound
        // account's keys may well be in custody, and "keys unavailable"
        // would name the wrong fix.
        try await refuseIfAccountMismatched()
        // Keys first (Phase 14b): absent/locked keys refuse the round
        // before any network contact — outbox intact, cursor unmoved.
        let crypto = try roundCrypto()
        // 13y UNIT B: one challenge signer per round half — a nonce batch
        // fetched once, one nonce consumed per RPC call. VX-1110 B2: under
        // the scheduler, one per ROUND (the context's), its schema check
        // made once at the round's start.
        let signer = try await roundSigner(crypto, context: context)
        var report = PushReport()
        // Whether a note's, a book's or a tag's own row has been put off in
        // THIS push (`refusalMustWait`), across its chunks and iterations.
        var parentPutOff = false
        for _ in 0..<maxPushIterations {
            // The tag fold's pre-pass (`settleOutboxFiledUnderRetiredTags`):
            // an outbox row still filed under a retired copy is filed under
            // its survivor before the batch is built.
            try await settleOutboxFiledUnderRetiredTags()
            let batch: [SyncRow] = try await database.read { db in
                let entries = try Row.fetchAll(
                    db, sql: "SELECT table_name, row_id FROM sync_outbox")
                return try entries
                    .compactMap { entry -> SyncRow? in
                        guard let table = SyncSchema.table(named: entry["table_name"]) else { return nil }
                        return try SyncRow.fetch(db, table: table, rowID: entry["row_id"])
                    }
                    .sorted(by: Self.precedesInDrain)
            }
            guard !batch.isEmpty else { break }
            report.iterations += 1
            let heldTagDeletes = Self.tagDeletesHeldInDrain(batch)

            var madeProgress = false
            for chunk in Self.drainChunks(batch, size: batchSize, heldTagDeletes: heldTagDeletes) {
                // THE SEAM, push half (Phase 14b): the wire carries sealed
                // payloads; `chunk` itself stays PLAINTEXT — it is what the
                // accept bookkeeping compares against the live row
                // (clear-vs-re-dirty) and what the reject path merges from.
                // Phase 14c: the round's held key id rides every call — the
                // server's vault-key-id fence compares it (THE DESIGN 2).
                let wireChunk = try chunk.map(crypto.encryptForWire)
                // pre-13x: the key proof rides beside the key id — the
                // authorization (decision 12); the id stays the honesty
                // check. 13y UNIT B: PER-REQUEST — the round's signer
                // turns the material into one single-use bound proof per
                // call (the stale-retry-once and enroll roads live there).
                let keyID = crypto.keys.corpusKeyID
                // WRITTEN BEFORE THE CALL (`SentRows`): what this chunk
                // sends, so a reply that never comes (a dropped connection, a
                // quit, a suspension) leaves the record in place. If the
                // write fails, the chunk is not sent.
                let sending = chunk.map(SentRows.Entry.init(sending:))
                try await database.write { db in try SentRows.remember(db, sending) }
                let rawOutcomes = try await signer.call(rpc: "sync_push") { proof in
                    try await self.transport.push(
                        wireChunk, activeKeyID: keyID, keyProof: proof)
                }
                // THE SEAM, reject-merge half: a reject's `current` row is
                // opened HERE, before the FK check and the merge — inland
                // logic sees plaintext only.
                let outcomes = try rawOutcomes.map { outcome -> SyncPushOutcome in
                    guard case .rejected(let current) = outcome, let current else {
                        return outcome
                    }
                    return .rejected(current: try crypto.decryptFromWire(current))
                }
                let parentPutOffBefore = parentPutOff
                let processed: ChunkResult = try await applyingRemoteWithDeferredFKs { db in
                    var result = ChunkResult()
                    result.parentPutOff = parentPutOffBefore
                    var touched = TouchedRows()
                    for (pushed, outcome) in zip(chunk, outcomes) {
                        // THE DRAIN GUARD: a deleted-Journal tombstone
                        // (VX-436), or a tag delete a same-path tag follows
                        // (`tagDeletesHeldInDrain`), that the server did not
                        // ACCEPT holds this drain iteration before any later
                        // row.
                        if Self.isDeletedJournalTombstone(pushed)
                            || (pushed.table == "tag" && heldTagDeletes.contains(pushed.rowID)) {
                            if case .accepted = outcome {} else if case .purged = outcome {} else {
                                result.holdsTheDrain = true
                            }
                        }
                        switch outcome {
                        case .purged:
                            // Phase 13j (the memo's §2 ledger): the server
                            // says this id was PURGED. Drop the outbox
                            // entry — and the local copy, family-complete,
                            // or the two stores would never converge (the
                            // row would linger here as a live orphan no
                            // feed can ever correct, since its mirror rows
                            // no longer exist). Runs inside the apply
                            // transaction with the triggers muted, so the
                            // family removal's survivor detachment and
                            // intent completion enqueue EXPLICITLY (the
                            // SyncSpec §7 repair-write discipline).
                            let family = try PurgeFamily.expand(
                                db,
                                roots: [SyncPurgeTarget(table: pushed.table, rowID: pushed.rowID)])
                            try PurgeFamily.deleteLocal(
                                db, family: family, stamp: nowStamp(),
                                enqueue: { try self.enqueueExplicitly(db, table: $0, rowID: $1) })
                            try clearOutboxEntry(db, table: pushed.table, rowID: pushed.rowID)
                            result.purged += 1
                        case .accepted(let newVersion, let serverSeq):
                            try recordAccepted(
                                db, pushed: pushed, newVersion: newVersion, serverSeq: serverSeq)
                            result.accepted += 1
                        case .rejected(let current):
                            guard let current else {
                                // The server has no row for a non-zero base
                                // (mirror reset): rebase to 0; the next
                                // iteration re-pushes it as an insert.
                                try setLocalSyncVersion(db, table: pushed.table, rowID: pushed.rowID, to: 0)
                                try SentRows.clear(db, table: pushed.table, rowID: pushed.rowID)
                                result.rejected += 1
                                continue
                            }
                            // Merge against the CURRENT local row, never the
                            // pre-transport snapshot: an edit landing during
                            // the network await must be rescued, not
                            // clobbered-and-unenqueued (Phase 5 review
                            // BLOCKER — the reject-path twin of
                            // recordAccepted's content comparison).
                            guard let table = SyncSchema.table(named: pushed.table),
                                  let local = try SyncRow.fetch(db, table: table, rowID: pushed.rowID)
                            else {
                                // The row is gone: an earlier `.purged`
                                // outcome in this chunk ran
                                // `PurgeFamily.deleteLocal` over its family,
                                // which took its outbox entry in the same
                                // transaction, so nothing is left to drain.
                                // At rest an outbox entry never outlives its
                                // row — the purge is the one physical delete
                                // of a synced row and clears the outbox with
                                // it.
                                try SentRows.clear(db, table: pushed.table, rowID: pushed.rowID)
                                result.deferred += 1
                                continue
                            }
                            if try refusalMustWait(
                                db, local: local, current: current.row, parentPutOff: result.parentPutOff) {
                                result.deferred += 1
                                if Self.ownDeleteStandsOverAPutBack(pushed.table) {
                                    result.parentPutOff = true
                                }
                                continue
                            }
                            // A row that is news and names rows this store
                            // has never seen (a straggler, SyncSpec §5) is
                            // put off too: a download brings them.
                            let met = try meetServerRow(
                                db, local: local, server: current.row, serverSeq: current.serverSeq,
                                touched: &touched,
                                deferringWhen: {
                                    try !foreignKeysSatisfiable(db, row: current.row, arriving: [:])
                                })
                            switch met {
                            case .ownUploadKept:
                                result.rejected += 1
                                result.ownUploadsKept += 1
                            case .merged:
                                result.rejected += 1
                            case .deferred:
                                result.deferred += 1
                            }
                        }
                    }
                    // One repair pass per chunk transaction — batch-scoped
                    // like the pull path.
                    try runPostApplyRepairs(db, touched: touched)
                    return result
                }
                report.accepted += processed.accepted
                report.rejected += processed.rejected
                report.deferred += processed.deferred
                report.purged += processed.purged
                report.ownUploadsKept += processed.ownUploadsKept
                parentPutOff = processed.parentPutOff
                madeProgress = madeProgress || processed.accepted > 0 || processed.rejected > 0
                    || processed.purged > 0
                // The drain guard ends THIS iteration here: the merged
                // tombstone re-leads the next one (still dirty, it sorts to
                // the same place again), so no re-mint ever reaches
                // `server_seq` ahead of the delete it follows.
                if processed.holdsTheDrain { break }
            }
            guard madeProgress else { break }
        }
        return report
    }

    /// Whether a refused row waits for a download: left enqueued and
    /// untouched, what was sent of it still remembered. ASKED FIRST, for every
    /// table, ahead of whether the row is this device's own upload
    /// (`meetServerRow`), and only of a row whose current state is TOMBSTONED
    /// while the local row is LIVE:
    ///
    /// - A PARENT's own row (`ownDeleteStandsOverAPutBack`: a note, a book, a
    ///   tag) waits at base 0.
    /// - THIS DEVICE'S OWN DELETE of any other row (its digest held, one step
    ///   up) waits only while a parent is put off, and then whatever its base.
    /// - ANOTHER DEVICE'S DELETE of any other row waits at base 0.
    ///
    /// WHY A DEATH WAITS AT BASE 0: "my never-acked row was killed before I
    /// learned", reachable only through a drain whose answers never came (rows
    /// travel nowhere but by push). Landing that tombstone here delivers a
    /// death outside SyncSpec §9's ordering authority, ahead of any context:
    /// the local cascade would take the stranded children (tag applications,
    /// Journal memberships) that §7 promises to the keeper, and no repair leg
    /// could fire on either device. The refusal itself proves the current
    /// state sits on the feed beyond our cursor, so a later download delivers
    /// the death IN seq order, where the repairs adjudicate with full context:
    /// a tag retirement lands with its fold pointer, cascades nothing, and the
    /// settle files its stranded children under the survivor.
    ///
    /// WHY HER OWN DELETE DOES NOT WAIT: no death lands here. `meetServerRow`
    /// keeps the row she put back, and this same push sends it up again. So
    /// the rows of a merge or a divide she turned round go up together, a
    /// piece never synced among them; that piece alone held back, another
    /// device would read the note without it until this device's next round.
    ///
    /// WHY IT WAITS ONCE A PARENT IS PUT OFF (`parentPutOff`; a parent drains
    /// ahead of its children): the parent's delete has yet to land here and
    /// take its family down again. A paragraph of a put-back note, known for
    /// this device's own, would go up live ahead of that, a live child of a
    /// note the server holds dead. Its base tells nothing: a paragraph made
    /// with the note stands at 0, one synced before and moved into it stands
    /// above (P-1334-B2-1). The download then decides the family, the parent
    /// first: a delete's own row leads the upload that carried it (the drain's
    /// order) and has not been written since, so the feed serves it ahead of
    /// the family's.
    ///
    /// NOT DECIDED BY IT, two ways to one end: a block and its take alive under
    /// a note in the Trash, on no surface until the note is put back (VX-1437).
    /// A paragraph typed after the put-back: the server never held it, so
    /// nothing refuses it, and it goes up live beside the family put off. And a
    /// paragraph she deleted by itself and put back, ever synced or not, whose
    /// note another device has deleted meanwhile: when the note's own row is
    /// not in this push there is no parent to put off, so nothing here knows of
    /// that delete, and the paragraph goes up live ahead of the download that
    /// brings it.
    private func refusalMustWait(
        _ db: Database, local: SyncRow, current: SyncRow, parentPutOff: Bool
    ) throws -> Bool {
        guard current.isTombstoned, !local.isTombstoned else { return false }
        let neverAccepted = local.syncVersion == 0
        if Self.ownDeleteStandsOverAPutBack(current.table) { return neverAccepted }
        let isOwnDelete = try current.syncVersion == local.syncVersion + 1
            && SentRows.holds(
                db, table: current.table, rowID: current.rowID, digest: current.contentDigest)
        return isOwnDelete ? parentPutOff : neverAccepted
    }

    private struct ChunkResult: Sendable {
        var accepted = 0
        var rejected = 0
        var deferred = 0
        var purged = 0
        var ownUploadsKept = 0
        /// A note's, a book's or a tag's own row was put off, in this chunk or
        /// earlier in the push (`refusalMustWait`).
        var parentPutOff = false
        /// A held row in this chunk — a deleted-Journal tombstone or a tag
        /// delete a same-path tag follows — was rejected or deferred: the
        /// drain guard ends the iteration.
        var holdsTheDrain = false
    }

    /// **THE DRAIN'S CHUNKS** — the guard's localized half: the push's
    /// ordinary `size`-row chunks, with one extra cut right after the last
    /// deleted-Journal tombstone (which `precedesInDrain` sorts first inside
    /// `reading`) and one right after EACH held tag delete
    /// (`tagDeletesHeldInDrain`), so a held row never shares a server call
    /// with the rows behind it. The server applies a call row by row, so a
    /// re-mint in the SAME call would be accepted beside a rejected delete;
    /// across calls the guard (`ChunkResult.holdsTheDrain`) stops the
    /// iteration first. With no held row in the batch the chunks are
    /// byte-identical to the plain stride.
    static func drainChunks(_ batch: [SyncRow], size: Int) -> [[SyncRow]] {
        drainChunks(batch, size: size, heldTagDeletes: tagDeletesHeldInDrain(batch))
    }

    /// `drainChunks` cut at `heldTagDeletes` — the set the push's guard holds
    /// on, passed in so the cuts and the guard always read one set.
    static func drainChunks(_ batch: [SyncRow], size: Int, heldTagDeletes: Set<String>) -> [[SyncRow]] {
        let size = max(1, size)
        func chunked(_ rows: ArraySlice<SyncRow>) -> [[SyncRow]] {
            stride(from: rows.startIndex, to: rows.endIndex, by: size).map {
                Array(rows[$0..<min($0 + size, rows.endIndex)])
            }
        }
        var cuts = batch.indices
            .filter { batch[$0].table == "tag" && heldTagDeletes.contains(batch[$0].rowID) }
            .map { $0 + 1 }
        if let last = batch.lastIndex(where: isDeletedJournalTombstone) { cuts.append(last + 1) }
        var chunks: [[SyncRow]] = []
        var start = batch.startIndex
        for cut in Set(cuts).sorted() {
            chunks += chunked(batch[start..<cut])
            start = cut
        }
        return chunks + chunked(batch[start...])
    }

    /// **THE DRAIN ORDER** — the one comparator the push sorts the outbox
    /// by: registry (apply) order across tables, then ASCENDING `rowID`
    /// within a table — except `tag`, which drains in its keeper's rank.
    /// Named rather than inlined because repairs silently depend on the
    /// within-table order:
    ///
    /// - The Journal keeper's fresh-store leg (`Repairs.swift`, direction 1)
    ///   holds only because the keeper's `reading` INSERT precedes the
    ///   loser's `reading` TOMBSTONE in `server_seq` whenever both ride one
    ///   push — and they do precisely because the keeper is, by the repair's
    ///   own definition, the SMALLER id. Reverse the order and a third device
    ///   meets the loser's tombstone with no keeper in sight: an ordinary
    ///   dead insert, its memberships dangling live under a dead book until
    ///   the repairer's re-points happen to arrive.
    /// - **Inside `tag`, rows drain in K's rank** (`tagKeeperOutranks`: the
    ///   earlier-created first, ties to the smaller id) — the fold's own
    ///   keeper function, so the two are one rule. The keeper of any fold
    ///   reaches the server before the copy folded into it, and her delete
    ///   of a tag reaches it before a same-path tag she made after it, which
    ///   is newer (notes/plans/vx-1186/design.md §6, D). This orders one
    ///   table's rows of one push; `server_seq` stays the only ordering
    ///   authority.
    ///
    /// Pinned as the architectural class it is (`TheDrainOrderTests`): red
    /// the day someone changes the comparator.
    ///
    /// **VX-436 — BELT (a), the ruled option A:** inside `reading`, a
    /// DELETED-JOURNAL tombstone (`isDeletedJournalTombstone`) drains ahead
    /// of every other `reading` row of the push, then ascending id as
    /// before. So a re-mint can never reach `server_seq` before the delete it
    /// follows — same device, same push, the re-mint the smaller id included
    /// (a third device would otherwise meet two live 'daily' books and the
    /// keeper would MERGE them — a backfill by another door). The Journal
    /// keeper's half above is untouched: a keeper RETIREMENT's tombstone
    /// keeps wearing 'daily', so it still sorts by id behind the keeper's
    /// insert.
    static func precedesInDrain(_ lhs: SyncRow, _ rhs: SyncRow) -> Bool {
        let (a, b) = (SyncSchema.applyOrderIndex(of: lhs.table),
                      SyncSchema.applyOrderIndex(of: rhs.table))
        guard a == b else { return a < b }
        let (lFirst, rFirst) = (isDeletedJournalTombstone(lhs), isDeletedJournalTombstone(rhs))
        if lFirst != rFirst { return lFirst }
        if lhs.table == "tag" { return tagKeeperOutranks(TagRank(lhs), TagRank(rhs)) }
        return lhs.rowID < rhs.rowID
    }

    /// **H — THE PAIRED HOLD's rows.** The `tag` rows of a drain batch
    /// (sorted by `precedesInDrain`) that are a DELETE — tombstoned with no
    /// fold pointer — and that a LIVE `tag` row of the same `(wing_id, path)`
    /// FOLLOWS later in the batch: her delete of a path she made again before
    /// this push. Each ends its chunk (`drainChunks`), and if the server
    /// does not accept it — rejected or deferred — the
    /// drain iteration ends before the recreation is sent; the merged
    /// tombstone keeps its `created_at`, so it re-sorts to the same place and
    /// re-leads the next iteration. A retirement carries a pointer and never
    /// qualifies. A delete that a live same-path row PRECEDES is the clock
    /// skew road: K keeps that earlier row on every device and nothing is
    /// held (notes/plans/vx-1186/design.md §6, H).
    static func tagDeletesHeldInDrain(_ batch: [SyncRow]) -> Set<String> {
        var liveLater: Set<[String]> = []
        var held: Set<String> = []
        for row in batch.reversed() where row.table == "tag" {
            guard case .text(let path) = row.columns["path"] else { continue }
            let wing: String = if case .text(let value) = row.columns["wing_id"] { value } else { "" }
            let key = [wing, path]
            if !row.isTombstoned {
                liveLater.insert(key)
            } else if case .text = row.columns["folded_into"] {
                continue
            } else if liveLater.contains(key) {
                held.insert(row.rowID)
            }
        }
        return held
    }

    // MARK: - Pull (SyncSpec §5)

    public struct PullReport: Equatable, Sendable {
        /// Locally-clean rows written verbatim (echoes of our own pushes
        /// included).
        public var applied = 0
        /// Locally-dirty rows that met a newer server row: merged per §6, or
        /// kept over this device's own returning upload.
        public var merged = 0
        /// Of `merged`: rows whose arriving copy was this device's own
        /// earlier upload, its reply lost, met by a change made since. The
        /// local row stands, still queued (`meetServerRow`).
        public var ownUploadsKept = 0
        /// Repair writes (SyncSpec §7) made inside the apply transaction.
        public var repairs = 0
        public var newCursor: Int64 = 0
        /// True when the batch stopped early at a row whose referents have
        /// not reached the server yet (the other device's outbox still owes
        /// them); the cursor holds just before that row and the next pull
        /// retries. Self-heals when the owing device drains.
        public var stalled = false
        /// RUN B B2 row 9 (17d P8): the stall's IDENTITY — which arriving
        /// row truncated the batch, whether it is a tombstone, and which
        /// referents could not be satisfied. Client-side detail only (no
        /// wire change); the scheduler hands it to the janitor's
        /// ledger-verified orphan heal, which is the ONLY consumer that
        /// may act on it.
        public var stall: PullStall?
        public init() {}
    }

    /// The stalled row's identity (row 9 — 17d P8). `tombstoneStamp` is
    /// the arriving row's `deleted_at` when it carries one: the heal's
    /// ruled narrowing (a LIVE stalled row is never healed) and the
    /// cascade-residue discriminator both read it.
    public struct PullStall: Equatable, Sendable {
        public struct MissingReferent: Equatable, Sendable {
            public var table: String
            public var rowID: String
            public init(table: String, rowID: String) {
                self.table = table
                self.rowID = rowID
            }
        }

        public var table: String
        public var rowID: String
        public var tombstoneStamp: String?
        public var missingReferents: [MissingReferent]
        /// LADDER R1 F-R4: the stalled row's FK targets that DID resolve —
        /// locally, or via the batch's applied prefix (which committed with
        /// it). The heal's completion set scopes its same-stamp cascade
        /// residue THROUGH these, never by a store-wide stamp sweep: a
        /// millisecond stamp collision must not hand an unrelated family
        /// to `executePurge` (a pre-horizon mirror purge — the §4f class).
        /// The element type is the same (table, row) pair; the field name
        /// carries the meaning.
        public var presentReferents: [MissingReferent]
        public init(
            table: String, rowID: String, tombstoneStamp: String?,
            missingReferents: [MissingReferent],
            presentReferents: [MissingReferent] = []
        ) {
            self.table = table
            self.rowID = rowID
            self.tombstoneStamp = tombstoneStamp
            self.missingReferents = missingReferents
            self.presentReferents = presentReferents
        }
    }

    /// Fetches the changefeed to head — each window staged as it arrives, so
    /// an interrupted round resumes (VX-494) — then applies **everything
    /// staged in one `applyingRemote` transaction** with `PRAGMA defer_foreign_keys = ON`
    /// set inside it (multi-row operations arrive as row sets; deferred FKs
    /// make the batch atomic-consistent at commit). Locally-clean rows are
    /// written verbatim with their server `sync_version`; locally-dirty rows
    /// merge per §6 and stay enqueued as long as local intent survives.
    /// Repairs run inside the same transaction, after rows land. The cursor
    /// advances inside the transaction — a rollback rewinds it with
    /// everything else.
    ///
    /// `progress` (VX-496, D-496): where a LONG catch-up reports itself — after each window once the round has needed a
    /// second one, and through the save every `saveProgressStride` rows; nil (the default) reports nothing. Called off
    /// the actor that reads it (the scheduler hops); never awaited, never able to fail the round.
    @discardableResult
    public func pull(progress: (@Sendable (SyncProgress) -> Void)? = nil) async throws -> PullReport {
        try await pullRound(progress: progress, context: nil)
    }

    /// The pull half under the scheduler's round context (VX-1110 B2): the same body, its schema check and signer
    /// the round's. `pull(progress:)` and `pullToHead` pass none and make their own.
    func pull(
        progress: (@Sendable (SyncProgress) -> Void)?, context: SyncRoundContext?
    ) async throws -> PullReport {
        try await pullRound(progress: progress, context: context)
    }

    /// **VX-1110 B2 — THE ROUND CONTEXT, made once by the scheduler at a round's start.** Its refusals come in the
    /// pull half's own order — the half that surfaced first before this (the ledger pre-pass swallowed its own): the
    /// account binding, the keys and the device identity (no network before any of them), then the ONE schema
    /// check. So a failure here is the same error, and the same status face, the round gave before, outbox intact and
    /// cursor unmoved. The halves still make their own non-network checks after it.
    func makeRoundContext() async throws -> SyncRoundContext {
        try await refuseIfAccountMismatched()
        let crypto = try roundCrypto()
        _ = try roundDeviceIdentity()
        try await verifySchemaLockstep()
        return SyncRoundContext(
            keyID: crypto.keys.corpusKeyID,
            signer: SyncChallengeSigner(
                transport: transport, material: crypto.keys.keyProof,
                activeKeyID: crypto.keys.corpusKeyID))
    }

    /// A half's signer: the round context's when one is given (its key id checked against this half's own key read;
    /// no schema check — the context made it), else the §12 check, then a signer of the half's own.
    private func roundSigner(
        _ crypto: SyncPayloadCrypto, context: SyncRoundContext?
    ) async throws -> SyncChallengeSigner {
        if let context {
            try context.admit(keyID: crypto.keys.corpusKeyID)
            return context.signer
        }
        try await verifySchemaLockstep()
        return SyncChallengeSigner(
            transport: transport, material: crypto.keys.keyProof,
            activeKeyID: crypto.keys.corpusKeyID)
    }

    /// VX-496: the save publishes its progress every this many applied rows (and at its start and end).
    static let saveProgressStride = 1_000

    /// VX-496 (D-496): the whole catch-up's row count from the transport that can answer it — ONCE per round, through
    /// the round's own signer; a transport without the surface, a refusal, a 404 before `sync_pull_remaining` is
    /// deployed, a cancelled call — each reads as "no total" and the round goes on. Never a thrown error: the count
    /// can never fail a round.
    private func countRemaining(since: Int64, keyID: String, signer: SyncChallengeSigner) async -> Int? {
        guard let counting = transport as? any SyncPullCountTransport else { return nil }
        let count = try? await signer.call(rpc: "sync_pull_remaining") { proof in
            try await counting.pullRemaining(since: since, activeKeyID: keyID, keyProof: proof)
        }
        return count.map { Int(clamping: $0) }
    }

    /// The pull's body (`pull()` and `pullToHead` share it).
    private func pullRound(
        progress: (@Sendable (SyncProgress) -> Void)?, context: SyncRoundContext?
    ) async throws -> PullReport {
        // VX-314: the push half's twin — here rather than `pull()` so
        // `pullToHead` is gated too (the binding is nil on every
        // deliberate-act engine, so only the live session's rounds feel it).
        try await refuseIfAccountMismatched()
        // Keys first (Phase 14b): absent/locked keys refuse the round
        // before any network contact — outbox intact, cursor unmoved.
        let crypto = try roundCrypto()
        // The device identity, read through the same provider (this
        // device's protection-record section — `SyncKeyProviding
        // .deviceIdentity`).
        // No identity ⇒ the same visible refusal as absent keys.
        let deviceID = try roundDeviceIdentity()
        // 13y UNIT B: the pull half's own signer (one per round half).
        // VX-1110 B2: under the scheduler, the round's (its schema check
        // made once at the round's start).
        let signer = try await roundSigner(crypto, context: context)
        let since = try await database.read { try cursor($0) }
        // Phase 14c: the held key id rides the pull half too — both round
        // halves are fenced (THE DESIGN 2).
        let keyID = crypto.keys.corpusKeyID
        // VX-494 (D2): THE STAGE. Each window lands in `sync_pull_stage` as it
        // arrives, so a round interrupted before its apply (a lock, a quit, a
        // dropped connection) resumes the download here instead of starting
        // again from the cursor — her ~108k-row first catch-up was ~12
        // minutes of download that every interruption threw away. A stage
        // resumes only for this round's own identity (`PullStage.plan`).
        var fetchCursor = since
        let plan = try await database.read {
            try PullStage.plan($0, base: since, keyID: keyID, deviceID: deviceID)
        }
        switch plan {
        case .resume(let reach):
            fetchCursor = reach
        case .fresh:
            break
        case .discardThenFresh:
            try await database.write { try PullStage.clear($0) }
        }
        // Ladder R1, F1 (2): only a stage an EARLIER round left can fail to
        // decode (this round's own windows were encoded by this build a
        // moment ago) — so one discard-and-refetch from the committed cursor,
        // then never again this round.
        var mayRefetch = plan != .fresh && plan != .discardThenFresh
        // VX-496 (D-496): the download's progress. `downloaded` counts the rows
        // this catch-up holds so far — a resumed stage's included — and the
        // report ARMS only once the round has needed a second window (a first
        // window that came back full, or a resumed stage: by definition long),
        // so an everyday round never flashes numbers. The total is asked of the
        // transport ONCE, when the report arms.
        var downloaded = 0
        var reportsProgress = false
        var askedForTotal = false
        var remaining: Int?
        // Ladder round 1, F3: the COUNT(*) feeds only `downloaded`, which only
        // the publishes read — a nil-progress caller (a deliberate-act engine,
        // a `pullToHead` caller) pays nothing here.
        if case .resume = plan, progress != nil {
            downloaded = try await database.read { try PullStage.stagedRowCount($0) }
            reportsProgress = true
        }
        // VX-497 (U1b): the profile seam's lap marks — a nil hook reads no clock (`ApplyProfile.swift`).
        var marks = ApplyProfileMarks(applyProfile)
        var pulled: [SyncPulledRow]
        while true {
            while true {
                // VX-494 (D3): a retired round (a lock's teardown, a chain
                // replacement) stops between windows instead of downloading the
                // rest of the feed in the background. The windows it COMPLETED
                // are staged; the one in flight is dropped (its stage write
                // meets the cancellation too) and is fetched again next round.
                // Only the download: the save below is shielded (ladder R3, R3-1).
                try Task.checkCancellation()
                // Phase 13j: the device id rides only a window whose `since` is
                // this device's COMMITTED cursor — the server's device_cursor
                // upsert is what makes the purge horizon computable. Any other
                // window (mid-round, or a resumed round's first) passes nil: its
                // `since` is an uncommitted fetch position, and recording one
                // would over-report what this device has integrated if the apply
                // below never commits.
                let windowSince = fetchCursor
                let windowDevice = fetchCursor == since ? deviceID : nil
                let window = try await signer.call(rpc: "sync_pull") { proof in
                    try await self.transport.pull(
                        since: windowSince, limit: self.pullWindowSize, activeKeyID: keyID,
                        keyProof: proof, deviceID: windowDevice)
                }
                guard !window.isEmpty else { break }
                // THE SEAM, pull half (Phase 14b): every arriving row is opened
                // BEFORE it is written anywhere — a decrypt refusal (plaintext-in-
                // encrypted-column, tamper, wrong key) throws here, with the
                // cursor unmoved and this window unstaged. Everything downstream
                // (the stage, straggler guard, merge, repairs, apply) is
                // plaintext-only and byte-untouched.
                let opened = try window.map(crypto.decryptFromWire)
                let windowEnd = window.last!.serverSeq
                let staged = try PullStage.encode(opened)  // off the writer (R1, N3)
                try await database.write { db in
                    try PullStage.stage(
                        db, staged, base: since, keyID: keyID, deviceID: deviceID,
                        from: windowSince, through: windowEnd)
                }
                fetchCursor = windowEnd
                downloaded += window.count
                if let progress {
                    if !reportsProgress, window.count >= pullWindowSize { reportsProgress = true }
                    if reportsProgress {
                        if !askedForTotal {
                            askedForTotal = true
                            remaining = await countRemaining(since: since, keyID: keyID, signer: signer)
                        }
                        progress(SyncProgress(phase: .downloading, done: downloaded, total: remaining))
                    }
                }
            }
            marks.lap(.download)
            // The batch: every staged row in `server_seq` order — each row
            // once, at its newest staged seq: what a fresh round from the base
            // would fetch — now including windows an earlier, interrupted round
            // already downloaded.
            if let rows = try await database.read({ try PullStage.rows($0) }) {
                pulled = rows
                marks.lap(.stageDecode)
                break
            }
            // F1 (2): a staged row nobody can read is a stage nobody can vouch
            // for — discarded like an unreadable header, never resumed again.
            try await database.write { try PullStage.clear($0) }
            guard mayRefetch else { throw PullStage.UndecodableStage() }
            PullStage.log.error(
                "pull stage: a staged row would not decode; the stage was discarded and the download starts again from the committed cursor \(since, privacy: .public)")
            mayRefetch = false
            fetchCursor = since
            // Ladder round 1, F1: the honest count restarts with the refetch —
            // the discarded stage's rows are downloaded again and would
            // otherwise count twice (`done` up to ~2× the feed).
            // `askedForTotal`/`remaining` rightly stay: the total was counted
            // from `since`, which is still the refetch's base.
            downloaded = 0
        }
        var emptyReport = PullReport()
        emptyReport.newCursor = since
        guard !pulled.isEmpty else {
            // The ladder's F2: a sample-library dedupe pass deferred at the
            // previous batch (a copy's book had just arrived) re-runs at an
            // empty window too — the head-reached moment is exactly when
            // "quiescent since a prior batch" becomes true with nothing
            // else arriving. One local-only marker read per empty pull;
            // the apply transaction opens only when the marker is set.
            // (`isPullBatch`: this IS a pull — the dedupe's only road.)
            // 17y B-DEDUPE: the seeded-furniture fold's own deferral marker
            // rides the same head-reached moment.
            if try await database.read({ db in
                try self.sampleDedupePending(db)
                    || Bool.fetchOne(
                        db, sql: "SELECT EXISTS (SELECT 1 FROM sync_state WHERE key = ?)",
                        arguments: [Self.furnitureDedupePendingKey]) ?? false
            }) {
                emptyReport.repairs = try await applyingRemoteWithDeferredFKs { db in
                    try runPostApplyRepairs(db, touched: TouchedRows(isPullBatch: true))
                }
            }
            return emptyReport
        }

        let batch = pulled
        let reach = fetchCursor
        // VX-496 (D-496): the save's progress — only on a round that reported
        // its download (the stride keeps the hops rare); the batch's size is
        // the exact, server-free total. The first publish lands BEFORE the
        // straggler fixpoint so the row turns to "saving" at once.
        let saveProgress: (@Sendable (Int, Int) -> Void)? = {
            guard reportsProgress, let progress else { return nil }
            return { done, total in progress(SyncProgress(phase: .saving, done: done, total: total)) }
        }()
        saveProgress?(0, batch.count)
        // Ladder R3, R3-1: the save runs to its end once it starts — a retire
        // (D3) stops the download above, never this transaction.
        let saved = try await applyingRemoteShieldedFromCancellation { db in
            // Ladder R1, N2 — THE ONE-WRITER BELT (`PullStage`'s doc): the
            // stage extends the cursor this round started from; if another
            // round committed under this one, saving now could move the
            // cursor past rows nobody applied. Refuse before any write — the
            // stage stays, the next round re-plans from the new cursor.
            var inner = ApplyProfileMarks(applyProfile)
            let committed = try cursor(db)
            guard committed == since else {
                throw PullStage.CursorMovedUnderRound(roundBase: since, committed: committed)
            }
            // Ladder R2, R2-2 — the belt's CONTINUITY half: another round can
            // empty or replace the stage without moving the cursor, so the
            // value check alone cannot see it. Save only this round's own
            // stage — its identity, reaching exactly this round's fetch cursor.
            try PullStage.verifyRoundsStage(
                db, base: since, keyID: keyID, deviceID: deviceID, reach: reach)
            inner.lap(.belt)
            var report = PullReport()
            // Straggler guard, to a FIXPOINT: rows apply in seq order up to
            // the first row whose FK closure is satisfiable neither locally
            // nor by a row in the APPLIED PREFIX. Satisfiability against the
            // full fetched set would let a prefix row lean on a referent
            // that itself stalls past the stop point — turning the designed
            // graceful stall into a deferred-FK commit failure and a
            // whole-batch rollback on every retry (Phase 5 review MAJOR).
            // The index strictly decreases, so the loop terminates.
            var stopIndex = batch.count
            while true {
                let prefixArriving = arrivingRowIDs(Array(batch[..<stopIndex]))
                var shrunk = stopIndex
                for (index, item) in batch[..<stopIndex].enumerated() {
                    guard try foreignKeysSatisfiable(db, row: item.row, arriving: prefixArriving) else {
                        shrunk = index
                        break
                    }
                }
                if shrunk == stopIndex { break }
                stopIndex = shrunk
            }
            inner.lap(.fixpoint)
            // Before any row lands (`checkEchoes`): the rows held are still
            // the ones their echoes answer.
            checkEchoes(db, in: batch[..<stopIndex])

            // A pull's apply: the sample-library dedupe's one firing road
            // (the ladder's R2-1 — the push path's per-chunk pass never
            // runs it; see `TouchedRows.isPullBatch`).
            var touched = TouchedRows(isPullBatch: true)
            for item in batch[..<stopIndex] where item.row.isTombstoned {
                touched.arrivingDeadIDs[item.row.table, default: []].insert(item.row.rowID)
            }
            // B1: the tag tombstones of the WHOLE download, the part past a
            // stall included — what the batch already knows is dead.
            for item in batch where item.row.table == "tag" && item.row.isTombstoned {
                touched.arrivingDeadTagVersions[item.row.rowID] = item.row.syncVersion
            }
            // The save's total is the BATCH's count throughout (D-496: "the
            // batch's count" — the rows the download ended on, the number the
            // row has been showing), never the stall point: a denominator that
            // moves mid-save would make the fraction jump. On a stall `done`
            // ends at `stopIndex` below the total — honest: those rows are not
            // applied this round and are fetched again by the next.
            var applied = 0
            for item in batch[..<stopIndex] {
                applied += 1
                if applied % Self.saveProgressStride == 0 { saveProgress?(applied, batch.count) }
                if try isEnqueued(db, table: item.row.table, rowID: item.row.rowID),
                   let table = SyncSchema.table(named: item.row.table),
                   let local = try SyncRow.fetch(db, table: table, rowID: item.row.rowID) {
                    // Echo/stale guard (Phase 5 review BLOCKER): the
                    // changefeed replays this device's own accepted rows. A
                    // dirty local row with `local.syncVersion >=` the
                    // incoming version holds a PENDING CAS WIN — the next
                    // push lands it cleanly on top of that very version.
                    // Merging here would revert the buffer under the
                    // author's cursor and demote her newer text to a
                    // spurious 'conflict' card. Same version ⇒ same
                    // server state we already integrated; nothing to merge.
                    // This covers an upload whose reply CAME (it raised the
                    // local version). One whose reply was lost arrives above
                    // the local version; `meetServerRow` knows it by what was
                    // sent.
                    guard item.row.syncVersion > local.syncVersion else {
                        try recordSeq(db, table: item.row.table, rowID: item.row.rowID, seq: item.serverSeq)
                        continue  // stays enqueued; push ships the local intent
                    }
                    let met = try meetServerRow(
                        db, local: local, server: item.row, serverSeq: item.serverSeq, touched: &touched)
                    report.merged += 1
                    if met == .ownUploadKept { report.ownUploadsKept += 1 }
                } else {
                    // Locally clean (or an outbox entry with no local row,
                    // impossible in production): write verbatim.
                    try writeResolvedRow(db, item.row, serverSeq: item.serverSeq, touched: &touched)
                    try recordSeq(db, table: item.row.table, rowID: item.row.rowID, seq: item.serverSeq)
                    report.applied += 1
                }
            }
            inner.lap(.rowLoop)
            report.repairs = try runPostApplyRepairs(db, touched: touched) + touched.inlineRepairs
            inner.lap(.repairs)
            saveProgress?(stopIndex, batch.count)
            let newCursor = stopIndex > 0 ? batch[stopIndex - 1].serverSeq : since
            try setCursor(db, newCursor)
            // VX-494 (D2): the stage leaves with the commit that moves the
            // cursor — a stall included, so the next round fetches from the
            // stall point exactly as before the stage existed (rows past the
            // stall are re-fetched, never kept beside a cursor they outran).
            // A rollback keeps it: the next round resumes, not restarts.
            try PullStage.clear(db)
            report.newCursor = newCursor
            report.stalled = stopIndex < batch.count
            if stopIndex < batch.count {
                // Row 9 (17d P8): name the stall — the first unsatisfiable
                // row and exactly which referents are missing (neither
                // local nor in the applied prefix). Read-only detail; the
                // janitor's ledger-verified heal is its one consumer.
                let stalledRow = batch[stopIndex].row
                let prefixArriving = arrivingRowIDs(Array(batch[..<stopIndex]))
                var missing: [PullStall.MissingReferent] = []
                var present: [PullStall.MissingReferent] = []
                for fk in try foreignKeyColumns(db, table: stalledRow.table) {
                    guard case .text(let target) = stalledRow.columns[fk.column] else { continue }
                    // A prefix-satisfied referent commits WITH this batch —
                    // it is local by the time any consumer reads the stall
                    // (F-R4: the heal's residue scoping needs it named).
                    if prefixArriving[fk.targetTable]?.contains(target) == true {
                        present.append(.init(table: fk.targetTable, rowID: target))
                        continue
                    }
                    let exists = try Bool.fetchOne(
                        db,
                        sql: "SELECT EXISTS (SELECT 1 FROM \(fk.targetTable) WHERE \(fk.targetPrimaryKey) = ?)",
                        arguments: [target]) ?? false
                    if exists {
                        present.append(.init(table: fk.targetTable, rowID: target))
                    } else {
                        missing.append(.init(table: fk.targetTable, rowID: target))
                    }
                }
                var stamp: String?
                if case .text(let value) = stalledRow.columns["deleted_at"] { stamp = value }
                report.stall = PullStall(
                    table: stalledRow.table, rowID: stalledRow.rowID,
                    tombstoneStamp: stamp, missingReferents: missing,
                    presentReferents: present)
            }
            inner.lap(.commitPrep)
            return report
        }
        marks.lap(.applyTransaction)
        return saved
    }

    // MARK: - Wipe-and-repush re-initialization (Phase 14b, ruling R-2)

    /// The CLIENT half of wipe-and-repush — core semantics only (batch 3
    /// productizes the door behind an explicit, announced act; this is the
    /// harness-proven function the gate runs after the mirror's data-table
    /// truncate). No in-place migration machinery exists: local SQLite is
    /// truth, the mirror is a peer, so the mirror re-initializes by
    /// truncate + a full re-push through the (now encrypting) serializer.
    ///
    /// One plain write transaction — deliberately NOT apply mode: the
    /// `sync_version = 0` sweeps fire the outbox triggers, which is the
    /// goal, and the explicit outbox INSERTs guarantee totality regardless
    /// (tombstoned rows, `commit_point`, `setting` — EVERY row of EVERY
    /// synced table re-pushes; tombstones must reach the fresh mirror or a
    /// later device would resurrect the dead).
    ///
    ///  - every synced row's `sync_version` → 0 (the CAS base for a fresh
    ///    insert against an empty mirror);
    ///  - `sync_row_seq` cleared (no row has a server seq anymore — repair
    ///    ranking starts over, SyncSpec §3);
    ///  - the pull cursor cleared (the next pull reads from 0; the account's
    ///    `server_seq` itself is NEVER reset — SyncSpec §9);
    ///  - `sync_sent` cleared (a row met after this is judged afresh, never
    ///    against an upload from before it);
    ///  - EVERY row enqueued into the outbox.
    ///
    /// The device identity is untouched: it lives in the protection record
    /// — a local-only table inside the store (`SyncKeyProviding
    /// .deviceIdentity`) — never in a synced table, so re-initialization
    /// neither spares nor resets it.
    public func resyncReinitialize() async throws {
        try await database.write { db in
            for table in SyncSchema.tables {
                try db.execute(sql: "UPDATE \(table.name) SET sync_version = 0")
                try db.execute(sql: """
                    INSERT OR REPLACE INTO sync_outbox (table_name, row_id, queued_at)
                    SELECT '\(table.name)', \(table.primaryKey),
                           strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
                    FROM \(table.name)
                    """)
            }
            try db.execute(sql: "DELETE FROM sync_row_seq")
            try db.execute(sql: "DELETE FROM sync_state WHERE key = 'last_server_seq'")
            // VX-494 (D2): a stage extends the cursor just cleared — gone with it.
            try PullStage.clear(db)
            // What was sent was sent at versions this just set back.
            try SentRows.clearAll(db)
        }
    }

    // MARK: - The §12 version check (Phase 11, Step A1)

    /// SyncSpec §12's version-check mechanism, shipped with the first
    /// post-sync migration that needs it (the Phase 11 lockstep event):
    /// every round half opens by comparing the mirror's deployed schema
    /// marker against this client's `SyncSchema.lockstepVersion`. ANY
    /// mismatch — behind OR ahead — refuses the round with a visible,
    /// self-explaining error; the outbox keeps everything and the cursor
    /// never moves. Stalling is free (offline is free); a client that
    /// guessed would push columns `jsonb_populate_record` silently drops,
    /// or pull tables it has no home for.
    public func verifySchemaLockstep() async throws {
        let server = try await transport.schemaVersion()
        guard server == SyncSchema.lockstepVersion else {
            throw SyncError.schemaLockstepMismatch(
                client: SyncSchema.lockstepVersion, server: server)
        }
    }

    // MARK: - Accept bookkeeping

    /// The Phase 1 trap made concrete: this runs inside apply mode. The
    /// outbox entry is cleared **only if the row still matches what was
    /// pushed** — a row re-dirtied mid-push keeps its entry and re-pushes
    /// (clearing it would lose the newer edit forever; the plan's named
    /// clear-vs-re-dirty race).
    private func recordAccepted(
        _ db: Database, pushed: SyncRow, newVersion: Int, serverSeq: Int64
    ) throws {
        try setLocalSyncVersion(db, table: pushed.table, rowID: pushed.rowID, to: newVersion)
        try recordSeq(db, table: pushed.table, rowID: pushed.rowID, seq: serverSeq)
        try SentRows.clear(db, table: pushed.table, rowID: pushed.rowID)
        guard let table = SyncSchema.table(named: pushed.table),
              let current = try SyncRow.fetch(db, table: table, rowID: pushed.rowID),
              current.columns == pushed.columns
        else { return }
        try clearOutboxEntry(db, table: pushed.table, rowID: pushed.rowID)
    }

    func setLocalSyncVersion(
        _ db: Database, table: String, rowID: String, to version: Int
    ) throws {
        guard let table = SyncSchema.table(named: table) else { return }
        try db.execute(
            sql: "UPDATE \(table.name) SET sync_version = ? WHERE \(table.primaryKey) = ?",
            arguments: [version, rowID])
    }

    // MARK: - Apply-transaction plumbing

    /// One apply-mode transaction with deferred FK enforcement — the pragma
    /// must be executed INSIDE the transaction (it resets at commit;
    /// SyncSpec §5, Phase 5 plan risk list).
    func applyingRemoteWithDeferredFKs<T>(_ body: (Database) throws -> T) throws -> T {
        try database.applyingRemote { db in
            try db.execute(sql: "PRAGMA defer_foreign_keys = ON")
            return try body(db)
        }
    }

    /// The async twin the engine's own paths use, so an apply transaction
    /// never blocks a cooperative-pool thread (Phase 5 review).
    func applyingRemoteWithDeferredFKs<T: Sendable>(
        _ body: @escaping @Sendable (Database) throws -> T
    ) async throws -> T {
        try await database.applyingRemote { db in
            try db.execute(sql: "PRAGMA defer_foreign_keys = ON")
            return try body(db)
        }
    }

    /// VX-494 ladder R3, R3-1 — THE SAVE, SHIELDED from the round's cancellation. A retired round (a lock's
    /// teardown, a chain replacement — D3) stops its DOWNLOAD between windows, but never its SAVE: GRDB turns a
    /// task's cancellation into an interrupt of the write in flight, which rolls it back, and the save is the long
    /// phase of a first catch-up (~4 min on her ~108k rows) — cancelled, the next round would redo it whole, and a
    /// Mac that locks while left alone would never land it. So the save runs in an unstructured task this round
    /// awaits: it inherits the round's task-locals (the dependencies), never its cancellation. A lock that lands
    /// during it waits for it on the writer (`StoreBinding.lock()` checkpoints on the outgoing writer before it
    /// closes) — the behavior before D3, and P-VX308-U4-2's precedent (a lock asked while an act runs waits for it).
    func applyingRemoteShieldedFromCancellation<T: Sendable>(
        _ body: @escaping @Sendable (Database) throws -> T
    ) async throws -> T {
        try await Task { try await self.applyingRemoteWithDeferredFKs(body) }.value
    }

    /// All row IDs arriving in this batch, by table — a forward-referenced
    /// parent inside the batch satisfies a child under deferred FKs.
    private func arrivingRowIDs(_ pulled: [SyncPulledRow]) -> [String: Set<String>] {
        var arriving: [String: Set<String>] = [:]
        for item in pulled {
            arriving[item.row.table, default: []].insert(item.row.rowID)
        }
        return arriving
    }

    /// True when every non-NULL FK value in the row resolves to a row that
    /// exists locally (live or tombstoned) or arrives in this batch. FK
    /// columns are introspected from the live schema, never hardcoded.
    func foreignKeysSatisfiable(
        _ db: Database, row: SyncRow, arriving: [String: Set<String>]
    ) throws -> Bool {
        for fk in try foreignKeyColumns(db, table: row.table) {
            guard case .text(let target) = row.columns[fk.column] else { continue }
            if arriving[fk.targetTable]?.contains(target) == true { continue }
            let exists = try Bool.fetchOne(
                db,
                sql: "SELECT EXISTS (SELECT 1 FROM \(fk.targetTable) WHERE \(fk.targetPrimaryKey) = ?)",
                arguments: [target]) ?? false
            guard exists else { return false }
        }
        return true
    }

    private func foreignKeyColumns(
        _ db: Database, table: String
    ) throws -> [(column: String, targetTable: String, targetPrimaryKey: String)] {
        // VX-497 (U1b): the profile seam times each introspection read — a nil hook reads no clock.
        let started = applyProfile == nil ? nil : ContinuousClock.now
        defer { if let started { applyProfile?.foreignKeyList(ContinuousClock.now - started) } }
        return try Row.fetchAll(db, sql: "PRAGMA foreign_key_list(\(table))").compactMap { fk in
            let targetTable: String = fk["table"]
            guard let target = SyncSchema.table(named: targetTable) else { return nil }
            return (fk["from"], targetTable, target.primaryKey)
        }
    }

    // MARK: - Local sync-state helpers

    func cursor(_ db: Database) throws -> Int64 {
        let value = try String.fetchOne(
            db, sql: "SELECT value FROM sync_state WHERE key = 'last_server_seq'")
        return value.flatMap(Int64.init) ?? 0
    }

    func setCursor(_ db: Database, _ seq: Int64) throws {
        try db.execute(
            sql: "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('last_server_seq', ?)",
            arguments: [String(seq)])
    }

    /// The round's device identity, from the provider, mapped to the keys
    /// refusal exactly as `roundCrypto` maps absent keys.
    func roundDeviceIdentity() throws -> String {
        do {
            return try keyProvider.deviceIdentity()
        } catch {
            throw SyncError.encryptionKeysUnavailable
        }
    }

    /// Per-row server_seq bookkeeping (v1_3): what makes "higher server_seq
    /// wins" decidable client-side. Rows the server never accepted rank 0.
    func recordSeq(_ db: Database, table: String, rowID: String, seq: Int64) throws {
        try db.execute(
            sql: "INSERT OR REPLACE INTO sync_row_seq (table_name, row_id, server_seq) VALUES (?, ?, ?)",
            arguments: [table, rowID, seq])
    }

    func knownSeq(_ db: Database, table: String, rowID: String) throws -> Int64 {
        try Int64.fetchOne(
            db,
            sql: "SELECT server_seq FROM sync_row_seq WHERE table_name = ? AND row_id = ?",
            arguments: [table, rowID]) ?? 0
    }

    func isEnqueued(_ db: Database, table: String, rowID: String) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: "SELECT EXISTS (SELECT 1 FROM sync_outbox WHERE table_name = ? AND row_id = ?)",
            arguments: [table, rowID]) ?? false
    }

    /// The explicit enqueue for writes made while the triggers are muted —
    /// repairs and rescue variants MUST reach the outbox or the devices
    /// silently diverge (SyncSpec §7; every repair test asserts this row).
    func enqueueExplicitly(_ db: Database, table: String, rowID: String) throws {
        try db.execute(
            sql: """
                INSERT OR REPLACE INTO sync_outbox (table_name, row_id, queued_at)
                VALUES (?, ?, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
                """,
            arguments: [table, rowID])
    }

    func clearOutboxEntry(_ db: Database, table: String, rowID: String) throws {
        try db.execute(
            sql: "DELETE FROM sync_outbox WHERE table_name = ? AND row_id = ?",
            arguments: [table, rowID])
    }

    // MARK: - Shared timestamp

    /// Repair tombstones and rescue variants stamp with the injected clock,
    /// in the canonical format. Wall time is display/domain data only —
    /// never sync ordering (SyncSpec §9).
    func nowStamp() -> String {
        DateFormatter.variorumISO8601.string(from: date.now)
    }
}
