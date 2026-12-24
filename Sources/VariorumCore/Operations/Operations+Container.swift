import Dependencies
import Foundation
import GRDB

// Container CRUD: posts and pools. Deleting a container tombstones one row
// here — the trigger chain owns the cascade (placements → blocks → variants,
// edges, tags, references, memberships).
extension Operations {
    /// Day keys are canonical "yyyy-MM-dd" or nothing: a malformed key mints
    /// a live entry invisible to its own day (`createOrOpenJournalEntry`
    /// never finds it). The ops boundary is the enforcement line.
    ///
    /// `wingId` ('' = Home): the
    /// note is born in the wing the author is standing in (the Mac's ⌘N and
    /// toolbar door pass the current wing — §9: a wing is a separate
    /// library, so what she makes there lives there). A wing that is not live
    /// refuses (`wingNotFound`).
    @discardableResult
    public func createPost(
        title: String? = nil,
        profile: Profile? = nil,
        entryDate: String? = nil,
        wingId: String = ""
    ) throws -> Container {
        if let entryDate, !JournalDay.isValid(entryDate) {
            throw OperationError.invalidEntryDate(entryDate)
        }
        return try database.write { db in
            try requireLiveWing(db, wingId)
            return try insertPost(
                db, title: title, profile: profile, entryDate: entryDate, wingId: wingId)
        }
    }

    /// What `createOrOpenJournalEntry` did: the day's entry, and whether it
    /// was minted.
    public struct JournalEntryResult: Equatable, Sendable {
        public let container: Container
        /// False when the notebook rule opened an existing entry.
        public let created: Bool
    }

    /// The notebook rule: ⌘J's day door opens the day's entry — "today's
    /// entry" for a date that already has a live journal entry OPENS it
    /// instead of minting. Enforced here, at the operations level,
    /// deliberately NOT as a DB unique index (no new sync-repair class): an
    /// offline same-day double-create converges to two visible entries on
    /// that day's page.
    ///
    /// **Several entries a day are legal (VX-797).** The Journal's own New
    /// Entry door and ⌥⌘N mint a FRESH entry every press
    /// (`newJournalEntry`); this door stays open-today and opens the day's
    /// FIRST entry — the Journal's earliest member that day, else the
    /// notebook shape (`Queries.canonicalJournalEntry`'s two tiers,
    /// P-805-C1).
    ///
    /// When more than one entry carries the date (several entries, or that
    /// converged race), preference is **unarchived first, then earliest
    /// `(created_at, id)`** — deterministic on every device (`archived_at`
    /// is converged metadata). The live-first tier matters when the author
    /// archived one half of a converged double-create: "Today" must open the
    /// entry the day's page shows, never a list-invisible archived sibling.
    /// An archived entry still opens when it is ALL the day has — archive is
    /// kept-out-of-view, not gone, and opening it beats minting the
    /// same-day duplicate the notebook rule exists to prevent.
    ///
    /// `standingWing` (VX-435): the wing the author is standing in when she
    /// presses the door (the Mac's ⌘J / Today's Entry pass the app's one
    /// wing; '' = Home, every other caller). The day's entry lives BESIDE
    /// the daily Journal — in the live Journal's wing, wherever it has been
    /// moved (`journalEntryWing`) — and only when no Journal lives does the
    /// standing wing decide, so the entry and the fresh Journal
    /// `shelveInDailyJournalBook` then mints land together where she stands.
    @discardableResult
    public func createOrOpenJournalEntry(
        entryDate: String, standingWing: String = ""
    ) throws -> JournalEntryResult {
        // Well-formedness at the operations boundary: a malformed key
        // ("2026-7-7") would create a live entry invisible to the canonical
        // "2026-07-07" — two irreconcilable "same-day" pages and broken
        // lexicographic ordering. Every day-key caller arrives through this
        // op (⌘J, the phone's Today door).
        guard JournalDay.isValid(entryDate) else {
            throw OperationError.invalidEntryDate(entryDate)
        }
        return try database.write { db in
            let wing = try journalEntryWing(db, standingWing: standingWing)
            // ONE preference implementation, shared with every door that
            // opens a day by key.
            if let existing = try Queries.canonicalJournalEntry(db, day: entryDate, wingID: wing) {
                return JournalEntryResult(container: existing, created: false)
            }
            // The day's entry is born BESIDE its Journal (VX-435: the
            // Journal's wing, not Home).
            let created = try insertPost(
                db, title: nil, profile: .journal, entryDate: entryDate, wingId: wing)
            return JournalEntryResult(container: created, created: true)
        }
    }

    /// **Where a day's entry lives** (VX-435): the live daily Journal's
    /// EFFECTIVE wing (a dangling wing pointer reads as Home — as surfaces
    /// read it), else the standing wing while it is live, else Home. One
    /// read of the marker-bearers (∝ one or two books — P1).
    func journalEntryWing(_ db: Database, standingWing: String) throws -> String {
        if let journalID = try Queries.dailyJournalBookID(db),
           let journal = try Reading.fetchOne(db, key: journalID) {
            return try Queries.wingIsLive(db, id: journal.wingId) ? journal.wingId : ""
        }
        return try Queries.wingIsLive(db, id: standingWing) ? standingWing : ""
    }

    /// What the Journal's New Entry did: the fresh entry, and what the one
    /// shelving road (`shelveInDailyJournalBook`) said about its filing — so
    /// each face words it in its own voice (⌘J's `DailyBookShelving`).
    public struct NewJournalEntryResult: Equatable, Sendable {
        public let container: Container
        public let shelving: DailyBookShelving
    }

    /// **THE JOURNAL'S NEW ENTRY** (VX-797) — the Journal's New Entry and
    /// ⌥⌘N in the focused book. Mints a FRESH entry every call — never the
    /// day's existing one (that is ⌘J's open-today,
    /// `createOrOpenJournalEntry`) — in exactly the
    /// day shape ⌘J mints (`profile = 'journal'`, `entry_date`, no title, no
    /// segmentation override — VX-799), BESIDE the Journal
    /// (`journalEntryWing`: the live Journal's effective wing, else the
    /// standing wing, else Home — P-805-B6), so the MCP fence's journal leg,
    /// the Library's journal lens and the date sort read it as any entry.
    ///
    /// **Filed through the SAME gate ⌘J's entry is** — `shelveInDailyJournalBook`,
    /// its ensure (a Journal minted where she stands when none lives), its
    /// comes-back (an archived Journal returns, as when a day arrives —
    /// P-805-C3) and its pair-decided law: a fresh entry has no pair row, so
    /// it files as ordinary membership at the end, unsectioned, the outflow
    /// riding (the hand-add's choke point).
    ///
    /// **REFUSE BEFORE MINT** (P-805-C2 — the mint doctrine of every other
    /// book door, `newPostInReading`'s and ⌥⌘N's declared refusals): a
    /// live Journal that cannot take a note — FINISHED (sealed included),
    /// FULL — throws its add refusal (`lockedReading`, `readingAtCapacity`)
    /// from inside the mint's own transaction and mints nothing, so a press
    /// never strands a stray entry in the Pool. A concurrent refusal landing
    /// between the mint and the filing (sync) reports through `shelving`
    /// instead, never a throw — the entry still exists and opens.
    ///
    /// No undo entry (`createPost`'s and `newPostInReading`'s class — the
    /// delete is the inverse). A malformed day key refuses at the boundary.
    @discardableResult
    public func newJournalEntry(
        entryDate: String, standingWing: String = ""
    ) throws -> NewJournalEntryResult {
        guard JournalDay.isValid(entryDate) else {
            throw OperationError.invalidEntryDate(entryDate)
        }
        let entry = try database.write { db -> Container in
            if let journalID = try Queries.dailyJournalBookID(db) {
                try assertReadingAcceptsPosts(db, journalID)
            }
            let wing = try journalEntryWing(db, standingWing: standingWing)
            return try insertPost(
                db, title: nil, profile: .journal, entryDate: entryDate, wingId: wing)
        }
        return NewJournalEntryResult(
            container: entry, shelving: shelveInDailyJournalBook(entry.id))
    }

    /// What `shelveInDailyJournalBook` did, so each surface can speak in its
    /// own voice while there stays exactly ONE implementation of the rules.
    public enum DailyBookShelving: Equatable, Sendable {
        /// The entry joined the designated daily journal book.
        case shelved(readingID: String)
        /// Nothing to do: the pair is already decided — a LIVE membership
        /// (shelved) or a TOMBSTONED one (the author took it off the shelf).
        case alreadyDecided
        /// The daily book is finished (`reading.locked`).
        case bookFinished
        /// The daily book is at its `max_posts` cap.
        case bookAtCapacity
        /// A GATHERING is designated as the daily journal — a gathering holds
        /// no `reading_post` rows and cannot take memberships at all. This is
        /// a refusal an author can actually cause AND fix, so it is modelled
        /// like its siblings rather than falling into the residual bucket,
        /// where it would render as a raw `wrongReadingKind` dump.
        case wrongKind
        /// Any other refusal — races (the book or the post died between the
        /// read and the write) and store failures. Carries a short human
        /// phrase, never an error dump (see `residualReason`).
        case refused(String)
        /// The ownership bell, never a throw: the ownership table
        /// would not let the entry in as a plain member — the Journal is
        /// plain and another book OWNS the entry, or the Journal is OWNED and
        /// the entry lives in other books — so it WAITS AT THE JOURNAL'S DOOR
        /// as an arrival for her judgment (copy in / move in / dismiss). The
        /// entry still opens; the door names the owner from
        /// `Queries.ownershipFacts`.
        case waitingAtDoor(readingID: String)
    }

    /// **THE SECOND HALF OF THE DAILY DOOR** (AppSpec §9
    /// `shelveInDailyJournalBook`): the day's entry joins the daily Journal as
    /// ordinary membership. It is the one filing body the day-entry doors
    /// share (`newJournalEntry` among them), so no door can drift into
    /// leaving an entry bookless — and bookless notes are what the Pool lists.
    ///
    /// **The ENSURE is whole here (QUESTIONS #37, option (iii)).** With no
    /// daily journal book designated — or a designation dangling at a
    /// deleted book, which reads the same way — this door creates and stars
    /// the Journal book (`insertDailyJournalBook`), and ⌘J delegates its whole
    /// ensure here.
    ///
    /// Three rules, each deliberate:
    ///
    /// - **NEVER THROWS, so it can never block a mint.** It returns what
    ///   happened; the caller words it, so a finished book, a full book, a
    ///   gathering, a failed creation and any unexpected error all report
    ///   rather than propagate.
    /// - **Never re-shelves what she took off the shelf.** ANY membership
    ///   row for the pair — live or tombstoned — means the pair is already
    ///   decided, so a headless round can never undo a deliberate
    ///   `removePostFromReading`.
    /// - **…and that same rule is what makes this a REPAIR**: an entry with
    ///   no membership row of any kind gets shelved whenever a door reaches
    ///   it again, which is how entries that landed bookless before this
    ///   existed find their way onto the shelf.
    ///
    /// What creation does NOT do: it never replaces a book she designated.
    /// A FINISHED, FULL or GATHERING daily book keeps its own status and its own
    /// wording — those are her deliberate states (the bounded-notebook
    /// flow's expected end among them), and answering them by minting a
    /// second Journal beside the first would be inventing product behavior.
    @discardableResult
    public func shelveInDailyJournalBook(_ postID: String) -> DailyBookShelving {
        do {
            // The ordinary path stays a READ (a designation exists on every
            // round after the first). Only its absence opens a write, and
            // that write re-reads inside the writer — GRDB serializes
            // writers, so two doors racing the very first entry cannot mint
            // two Journal books.
            let plan: (bookID: String, decided: Bool)
            if let existing = try database.read({ try Self.shelvingPlan($0, postID: postID) }) {
                plan = existing
            } else {
                plan = try database.write { db in
                    if let raced = try Self.shelvingPlan(db, postID: postID) { return raced }
                    // VX-435: the fresh Journal is born where its first entry
                    // lives — the wing she stands in (`createOrOpenJournalEntry`
                    // put the entry there when no Journal lived), so the
                    // filing below never crosses wings.
                    let wing = try Queries.effectiveWing(db, ofPost: postID) ?? ""
                    let book = try insertDailyJournalBook(db, wingID: wing)
                    // A book minted in this transaction can carry no
                    // membership row, so nothing is decided about the pair.
                    return (book.id, false)
                }
            }
            guard !plan.decided else {
                // The daily door un-archives on EVERY press, a decided pair
                // included — the comes-back decoupled from the filing. The
                // pair itself stays decided (nothing re-files; the
                // never-re-shelve rule holds), so a deliberate removal is
                // never undone while the Journal still returns.
                try database.write { db in
                    if let book = try Reading.fetchOne(db, key: plan.bookID),
                       book.deletedAt == nil, book.archivedAt != nil {
                        _ = try unarchiveReading(db, id: plan.bookID, now: date.now)
                    }
                }
                return .alreadyDecided
            }
            // THE COMES-BACK: an archived Journal returns when a day
            // arrives. ONE write: an ARCHIVED Journal (the derived read finds
            // it — archived is live) is un-archived through
            // `unarchiveReading`'s own body FIRST — its exact-stamp entries
            // return, its catch-up runs — and then the day's entry is filed
            // inside a SAVEPOINT, so a REFUSED filing (finished, full, an
            // ownership bell, another wing) rolls back the filing alone: the
            // day arrived, so the Journal comes back either way, and the bell
            // rings at a door she can see (PROVISIONAL P-13ie-U1-12; its
            // decided arm is the branch above). A DEAD Journal is not found
            // and mints fresh.
            let refusal: OperationError? = try database.write { db -> OperationError? in
                if let book = try Reading.fetchOne(db, key: plan.bookID),
                   book.deletedAt == nil, book.archivedAt != nil {
                    _ = try unarchiveReading(db, id: plan.bookID, now: date.now)
                }
                do {
                    try db.inSavepoint {
                        _ = try addPostToReading(db, postID, to: plan.bookID, at: .end)
                        return .commit
                    }
                    return nil
                } catch let refused as OperationError {
                    return refused
                }
            }
            if let refusal { throw refusal }
            return .shelved(readingID: plan.bookID)
        } catch OperationError.alreadyInReading {
            // Raced to shelved between the read and the write — the outcome
            // we wanted.
            return .alreadyDecided
        } catch OperationError.lockedReading {
            return .bookFinished
        } catch OperationError.readingAtCapacity {
            return .bookAtCapacity
        } catch OperationError.wrongReadingKind {
            return .wrongKind
        } catch let OperationError.noteOwnedElsewhere(_, readingID, _),
                let OperationError.noteMemberedElsewhere(_, readingID, _) {
            // The bell, never a throw: the pair is rung at the door unless
            // something decided it meanwhile.
            do {
                return try bellAtDailyDoor(postID: postID, readingID: readingID)
                    ? .waitingAtDoor(readingID: readingID) : .alreadyDecided
            } catch {
                return .refused(Self.residualReason(error))
            }
        } catch {
            return .refused(Self.residualReason(error))
        }
    }

    /// The name a freshly created daily journal book takes; the Mac's
    /// `JournalBooks` forwards to it so the two can never drift. Lowercase
    /// (R-13s-36), and FRESH MINTS ONLY by construction: this constant is
    /// read at the mint (`insertDailyJournalBook`, the phone's starter
    /// journal) and as a storeless display fallback; no writer renames an
    /// existing book, and the daily designation and the keeper repair both
    /// key the `'daily'` MARKER, never the name — so an existing "Journal"
    /// keeps its name and converges as any Journal does.
    public static let defaultDailyJournalBookName = "journal"

    /// The shelving question, asked once: which book is designated, and is
    /// this pair already decided (ANY membership row — live or tombstoned)?
    /// nil ⇒ no live designation. Used from the read path AND re-used inside
    /// the writer, so the race re-check cannot ask a different question.
    private static func shelvingPlan(
        _ db: Database, postID: String
    ) throws -> (bookID: String, decided: Bool)? {
        guard let bookID = try Queries.dailyJournalBookID(db) else { return nil }
        let decided = try Bool.fetchOne(
            db,
            sql: """
                SELECT EXISTS (
                  SELECT 1 FROM reading_post
                  WHERE reading_id = ? AND post_id = ?
                )
                """,
            arguments: [bookID, postID]) ?? false
        return (bookID, decided)
    }

    /// Creates, designates and stars the daily journal book: a book wearing
    /// the `'daily'` marker (`Queries.dailyJournalBookProfile`) sorted by
    /// `entry_date` descending, designated, and born starred
    /// (`setShelfPinned` is the one star write); all three in the CALLER's
    /// transaction so a partial state cannot exist.
    ///
    /// `wingID` (VX-435):
    /// the Journal is born in the wing the author stands in — one Journal per
    /// store, movable to any wing afterwards (`moveReadingToWing`), its
    /// entries beside it (`journalEntryWing`).
    private func insertDailyJournalBook(_ db: Database, wingID: String) throws -> Reading {
        let now = date.now
        let book = Reading(
            id: newID(), ownerId: currentOwnerID(),
            name: Self.defaultDailyJournalBookName, kind: .book,
            // The shared mint-mark: the Journal-keeper repair's predicate
            // filters on exactly this constant.
            profile: Queries.dailyJournalBookProfile, sortField: .entryDate, sortDir: .desc,
            wingId: wingID,
            createdAt: now, updatedAt: now)
        try book.insert(db)
        try setDailyJournalBook(db, book.id)
        try setShelfPinned(db, book.id, pinned: true)
        return book
    }

    /// The residual bucket's wording. Its callers put this string in front
    /// of the author, and raw `String(describing:)` on an `OperationError`
    /// renders its associated values — row ids and fully-qualified enum case
    /// paths — so the wording is decided here, at the source.
    ///
    /// What can reach here after the named cases above are races (the
    /// designated book or the entry died between the read and the write)
    /// and store failures. None is actionable, so each gets a short human
    /// phrase and the internals stay out — structurally, not per-case.
    private static func residualReason(_ error: Error) -> String {
        guard let operationError = error as? OperationError else {
            return "the daily journal book could not be reached"
        }
        switch operationError {
        case .readingNotFound:
            return "the daily journal book is no longer there"
        case .containerNotFound, .wrongContainerKind:
            return "the entry is no longer there"
        default:
            return "the daily journal book could not be reached"
        }
    }

    /// The one shared post mint (internal, one shape) behind every op that
    /// creates a note.
    func insertPost(
        _ db: Database, title: String?, profile: Profile?, entryDate: String?,
        wingId: String = ""
    ) throws -> Container {
        let now = date.now
        // VX-357 — the row-level guarantee: a title never stores a U+0000.
        // VX-799: no profile seeds a per-post segmentation override, so
        // every mint — a journal entry included — inherits the global
        // `default_segmentation`. The one_block face stays a per-note choice
        // (the Write/Takes chip, `setSegmentationDefault`).
        let post = Container(
            id: newID(), ownerId: currentOwnerID(), kind: .post, title: StoredText.stripped(title),
            profile: profile, entryDate: entryDate, wingId: wingId,
            createdAt: now, updatedAt: now)
        try post.insert(db)
        return post
    }

    /// **VX-799's one-time clearing pass.** Journal-profile mints once
    /// stamped `segmentation_default = 'one_block'` (a retired seed); this
    /// clears that override on every LIVE journal-profile post still
    /// carrying it, so each inherits the global default like any other note.
    ///
    /// Exactly the class, nothing else: `kind = 'post' AND profile = 'journal'
    /// AND segmentation_default = 'one_block' AND deleted_at IS NULL` —
    /// archived, sealed and saved-version rows included (all live rows; a
    /// segmentation override is container metadata a seal never froze — the
    /// chip's own setter is allowed under seal). Every other row is untouched:
    /// other profiles' overrides (hers by the chip), a journal entry's
    /// `paragraph`/`sentence` override, and TOMBSTONED rows (an UPDATE would
    /// re-push a tombstone for a value nothing reads — v1_20's reasoning; a
    /// Trash restoree keeps its override, the chip still turns it off).
    ///
    /// The write is `setSegmentationDefault`'s own, row by row: `updated_at`
    /// stamped, no `last_touched_at`, no churn (container metadata — no
    /// listing reorders), the outbox capturing each through the ordinary
    /// trigger (CAS metadata; every device running the pass converges on the
    /// same value). No retroactive re-segmentation: blocks are never touched;
    /// only future typing at an entry's end crystallizes paragraphs. One
    /// transaction; idempotent (a second run finds nothing and writes
    /// nothing). No undo entry (a one-time store pass, not a gesture).
    /// Returns how many rows it cleared — the occasion's "converged" signal
    /// (zero means nothing was left to clear).
    @discardableResult
    public func clearJournalOneBlockOverrides() throws -> Int {
        try database.write { db in
            let ids = try String.fetchAll(
                db,
                sql: """
                    SELECT id FROM container
                    WHERE kind = 'post' AND profile = 'journal'
                      AND segmentation_default = 'one_block'
                      AND deleted_at IS NULL
                    ORDER BY id
                    """)
            guard !ids.isEmpty else { return 0 }
            let now = date.now
            for id in ids {
                guard var post = try Container.fetchOne(db, key: id) else { continue }
                post.segmentationDefault = nil
                post.updatedAt = now
                try post.update(db)
            }
            return ids.count
        }
    }

    @discardableResult
    public func createPool(title: String? = nil) throws -> Container {
        let now = date.now
        let pool = Container(
            id: newID(), ownerId: currentOwnerID(), kind: .pool, title: StoredText.stripped(title),
            profile: .pool, createdAt: now, updatedAt: now)
        try database.write { db in try pool.insert(db) }
        return pool
    }

    /// VX-357: any U+0000 in the title is removed before it is stored.
    public func renameContainer(_ id: String, title: String?) throws {
        let title = StoredText.stripped(title)
        try updateLiveContainer(id) { $0.title = title }
    }

    /// Day keys are canonical "yyyy-MM-dd" or nothing: the notebook rule's
    /// open-by-date never finds a malformed key — a live entry invisible to
    /// its own day. `nil` stays allowed (un-dating a post is legitimate);
    /// the same boundary `createOrOpenJournalEntry` enforces.
    public func setEntryDate(_ id: String, entryDate: String?) throws {
        if let entryDate, !JournalDay.isValid(entryDate) {
            throw OperationError.invalidEntryDate(entryDate)
        }
        try updateLiveContainer(id) { $0.entryDate = entryDate }
    }

    /// **"Shift date a day earlier"** (VX-587, R-805-3 — late-night
    /// journaling backfill). Moves the note's `entry_date` `days` calendar days
    /// (`JournalDay.shifted` — the door passes −1) and returns the new day.
    ///
    /// `setEntryDate`'s own road and posture, in ONE transaction that reads the
    /// STORED day — so two quick presses land two days earlier, never one day
    /// twice off a stale read: identity-level date metadata, `updated_at`
    /// stamped, no `last_touched_at`, no churn, no undo entry (the date
    /// setter's class); legal wherever `setEntryDate` is (a seal does not
    /// freeze the date). A note with no valid date has nothing to shift: nil,
    /// and NOTHING is written (the door speaks the registry's note — P-2's
    /// belt; the doors draw only on a dated note). A missing or tombstoned
    /// note refuses as `setEntryDate` does (`containerNotFound`).
    @discardableResult
    public func shiftEntryDate(_ id: String, byDays days: Int) throws -> String? {
        try database.write { db in
            var container = try liveContainer(db, id)
            guard let day = container.entryDate,
                  let shifted = JournalDay.shifted(day, byDays: days)
            else { return nil }
            container.entryDate = shifted
            container.updatedAt = date.now
            try container.update(db)
            return shifted
        }
    }

    public func setProfile(_ id: String, profile: Profile?) throws {
        try updateLiveContainer(id) { $0.profile = profile }
    }

    public func setSegmentationDefault(_ id: String, segmentation: Segmentation?) throws {
        try updateLiveContainer(id) { $0.segmentationDefault = segmentation }
    }

    /// Sets (or clears, with nil) the per-POST words-based extent TARGET
    /// (v1_12; the `setReadingWordTarget` twin). Display/progress semantics
    /// only, never an add/type-time refusal — word counts change with every
    /// edit, so nothing gates on them. Non-positive targets refuse; a no-op
    /// set writes nothing (the identity-level class — no touch, no churn,
    /// `updated_at` unmoved). PROVISIONAL (the seal posture): a SEALED post
    /// refuses, mirroring the reading extent setters' refuse-under-locked
    /// rule — a sealed post is marked complete, and its writing goal is part
    /// of what "complete" froze. The alternative — the container-row
    /// metadata class (title/date/profile/segmentation stay editable under
    /// seal) — is one guard-line away.
    public func setPostWordTarget(_ id: String, wordTarget: Int?) throws {
        try database.write { db in
            _ = try writePostWordTarget(db, id, wordTarget: wordTarget)
        }
    }

    /// `setPostWordTarget`'s row work inside a caller's transaction (the MCP
    /// door's `set_word_target` runs it under its guard). Returns whether it
    /// wrote (false = the no-op guard held).
    @discardableResult
    func writePostWordTarget(_ db: Database, _ id: String, wordTarget: Int?) throws -> Bool {
        var post = try livePost(db, id)
        try ensureUnlocked(post)
        if let wordTarget, wordTarget <= 0 {
            throw OperationError.invalidExtent(value: wordTarget)
        }
        guard post.wordTarget != wordTarget else { return false }
        post.wordTarget = wordTarget
        post.updatedAt = date.now
        try post.update(db)
        return true
    }

    /// Floating notes are post *content*, so a locked post refuses the edit
    /// (title/date/profile above are library metadata and stay editable —
    /// the lock freezes edits, commits, order, and chosen variants).
    public func updateFloatingNotes(_ id: String, notes: String?) throws {
        try database.write { db in
            var container = try liveContainer(db, id)
            try ensureUnlocked(container)
            container.floatingNotes = StoredText.stripped(notes)  // VX-357
            container.updatedAt = date.now
            try container.update(db)
        }
    }

    /// Domain archive (kept, out of view) — NOT a sync tombstone.
    public func archiveContainer(_ id: String) throws {
        let now = date.now
        try database.write { db in
            try archiveContainerRow(db, id, now: now)
        }
    }

    public func unarchiveContainer(_ id: String) throws {
        try database.write { db in
            try unarchiveContainerRow(db, id)
        }
    }

    /// `archiveContainer`'s row work inside a caller's transaction (the MCP
    /// door's `archive_note` shares it); the clock read stays the door's,
    /// before the write.
    func archiveContainerRow(_ db: Database, _ id: String, now: Date) throws {
        var container = try liveContainer(db, id)
        container.archivedAt = now
        container.updatedAt = now
        try container.update(db)
    }

    /// `unarchiveContainer`'s row work inside a caller's transaction (the
    /// MCP door's `unarchive_note` shares it).
    func unarchiveContainerRow(_ db: Database, _ id: String) throws {
        var container = try liveContainer(db, id)
        container.archivedAt = nil
        container.updatedAt = date.now
        try container.update(db)
    }

    /// Tombstone (S2). The trigger chain cascades: placements and their
    /// singly-owned blocks, those blocks' variants/edges/block_tags, plus the
    /// container's reading memberships, post tags, and references.
    ///
    /// **AND ITS SAVED VERSIONS GO WITH IT** (V2 — no confirmation asked):
    /// **versions ARE the note's past, and a thing's past goes where the
    /// thing goes** — delete the doc, its history goes, so no version is ever
    /// orphaned. They ride the SAME 30-day clock, row in the Trash under
    /// their note's group, and come back with it.
    ///
    /// **It lives HERE, in the operation, and not in a door**, because a note
    /// is deleted through many doors (the `note ▾` menus, the Library and
    /// Pool rows, multi-select, a redo's re-apply …). A rule that any one of
    /// them could forget is a rule that gets forgotten.
    ///
    /// **ONE clock read for the whole compound**: the versions carry the
    /// note's EXACT `deleted_at`, which is what lets `restoreContainer`
    /// recognise them as its cascade victims and lets an independently-deleted
    /// version stay dead (the exact-stamp doctrine).
    /// **AND IT CLEARS THE REDO FUTURE**: removing a note's whole content is
    /// a new structural act, and AppSpec §9's rule has no exception for the
    /// recovery-door class that registers nothing. Without it a redo could
    /// revive a block from the abandoned timeline into a tombstoned note, or
    /// refuse on a cascade-tombstoned take and wedge the session's stack. It
    /// runs after the write, so a refusal leaves the future as it found it.
    /// (The Trash stays the recovery door, not structural undo: this gives
    /// `deleteContainer` no inverse, it only stops an abandoned one.) Like
    /// `register`, it runs OUTSIDE the transaction: a compound that composed
    /// this op as a leg and then rolled back would still have cleared the
    /// future — an accepted hazard (the R1-10 class); no caller composes it.
    public func deleteContainer(_ id: String) throws {
        try database.write { db in
            try tombstoneNoteFamily(db, id: id, now: date.now)
        }
        undoStack?.clearRedoFuture()
    }

    /// The `deleteContainer` body — the note and its saved versions on ONE
    /// stamp — shared with `deleteReadingWithNotes`, whose notes go to the
    /// Trash exactly as this door sends one, versions riding.
    ///
    /// `deletedAt` is the stamp the family goes down on (`now` when nil): a
    /// wire restore's undo passes the note's ORIGINAL stamp, so the cascade
    /// re-stamps the live family with it and the Trash shows the note where it
    /// stood (`notes/plans/vx-1168-execution-plan.md`, A-1168-14). `updated_at`
    /// is always `now`.
    func tombstoneNoteFamily(_ db: Database, id: String, now: Date, deletedAt: Date? = nil) throws {
        let stamp = deletedAt ?? now
        var container = try liveContainer(db, id)
        for versionID in try Queries.noteVersionIDs(db, of: id) {
            guard var version = try Container.fetchOne(db, key: versionID),
                  version.deletedAt == nil
            else { continue }
            version.deletedAt = stamp
            version.updatedAt = now
            try version.update(db)
        }
        container.deletedAt = stamp
        container.updatedAt = now
        try container.update(db)
    }

    /// Undo a `deleteContainer` (deleted posts are recoverable): clear the
    /// container's tombstone and every
    /// cascade victim stamped with its exact `deleted_at` — placements,
    /// their singly-owned blocks (and those blocks' variants/edges/tags via
    /// the shared flip helper), reading memberships, post tags, references —
    /// and the blocks that had already left the note when it went, which come
    /// back out of it, as they were.
    /// Independently-deleted rows carry different stamps and stay dead, as
    /// do memberships/applications whose reading or tag died in the
    /// meantime (a live pointer under a dead parent helps nobody).
    ///
    /// **AND ITS VERSIONS COME BACK WITH IT** (V2's other half). A saved
    /// version is a separate CONTAINER, so it
    /// is not reachable through the placement cascade the body below walks;
    /// it is identified instead by the classifier plus the note's exact
    /// `deleted_at`, and then restored through this very body — its own
    /// blocks, takes, edges and lenses carry that same stamp, because one
    /// transaction wrote them all.
    ///
    /// What stays dead is what diverged: a version she deleted on its own
    /// earlier carries a different stamp, and so does one deleted after the
    /// note. Both are ordinary Trash rows with their own Put back.
    ///
    /// **And OWNERSHIP holds after it**: the note's revived memberships pass
    /// through `enforceOwnershipAfterRevival` in this transaction — a note
    /// that came back into an owned book AND another (added elsewhere while
    /// it lay in the Trash) keeps its earliest membership, the later one
    /// bells or goes (AppSpec §9's revival pass).
    public func restoreContainer(_ id: String) throws {
        try database.write { db in
            try restoreNoteFamily(db, id: id)
            try enforceOwnershipAfterRevival(db, postIDs: [id], now: date.now)
        }
    }

    /// The `restoreContainer` body — the note and the versions that died with
    /// it, exact-stamp — shared with `restoreReading`'s return-WHOLE half
    /// (a book deleted with its notes brings them back first).
    func restoreNoteFamily(_ db: Database, id: String) throws {
        let stamp = try Container.fetchOne(db, key: id)?.deletedAt
            .map { DateFormatter.variorumISO8601.string(from: $0) }
        try restoreContainerRows(db, id: id)
        guard let stamp else { return }
        for versionID in try Queries.versionHistoryDeletedWith(db, note: id, stamp: stamp) {
            try restoreContainerRows(db, id: versionID)
        }
    }

    /// One container's own restore — the body `restoreContainer` runs for the
    /// note and then for each version that died with it.
    private func restoreContainerRows(_ db: Database, id: String) throws {
            guard var container = try Container.fetchOne(db, key: id) else {
                throw OperationError.containerNotFound(id: id)
            }
            guard let deletedAt = container.deletedAt else {
                throw OperationError.containerNotDeleted(id: id)
            }
            let stamp = DateFormatter.variorumISO8601.string(from: deletedAt)
            let now = date.now
            let nowStamp = DateFormatter.variorumISO8601.string(from: now)

            // The blocks this cascade took down: reachable through this
            // container's same-stamp placements AND themselves same-stamped.
            let blockIDs = try String.fetchAll(
                db,
                sql: """
                    SELECT b.id FROM block b
                    JOIN container_block cb ON cb.block_id = b.id
                    WHERE cb.container_id = ? AND cb.deleted_at = ? AND b.deleted_at = ?
                    """,
                arguments: [id, stamp, stamp])
            // And the ones that had left this note before it died and were
            // taken back with it (the undo of a working copy's import): this
            // note is their home, they died on its stamp, and no slot died
            // with them. A block whose slot died in another note is that
            // note's. They come back unplaced: the slots they released keep
            // their own days, so nothing below revives one.
            let departedIDs = try String.fetchAll(
                db,
                sql: """
                    SELECT b.id FROM block b
                    WHERE b.last_container_id = ? AND b.deleted_at = ?
                      AND NOT EXISTS (
                        SELECT 1 FROM container_block cb
                        JOIN container cc ON cc.id = cb.container_id
                        WHERE cb.block_id = b.id
                          AND cb.deleted_at = b.deleted_at
                          AND cc.deleted_at = b.deleted_at)
                    """,
                arguments: [id, stamp])

            container.deletedAt = nil
            container.updatedAt = now
            // RE-HOME on Put back (PROVISIONAL P-13id-U5-2): a note
            // whose wing was deleted while it lay in the Trash (it listed in
            // HOME's Trash by the dangling-wing rule) comes back as an
            // ordinary HOME note, never a permanently dangling one.
            if try !Queries.wingIsLive(db, id: container.wingId) {
                container.wingId = ""
            }
            try container.update(db)
            // A restored row voids any live intent naming it — a leftover
            // intent must never claim it later.
            // Cascade-revived blocks carry no intents of their own (an
            // intent is minted per TRASH ROW, and a cascade victim never
            // lists there), so voiding the container's is the whole job.
            try voidPurgeIntents(db, table: "container", rowID: id)
            // A departed block can carry one: a build that does not fold it
            // under this note's row lists it on its own, Delete Now and all.
            for blockID in departedIDs {
                try voidPurgeIntents(db, table: "block", rowID: blockID)
            }

            // The container's LENSES revive by the exact-stamp contract —
            // BEFORE the block flips
            // below, so each block's cascade flip sees live lenses when it
            // revives that block's picks (the lens-live guard). A lens
            // deleted independently (different stamp) stays dead, and so
            // do its picks.
            try db.execute(
                sql: """
                    UPDATE lens SET deleted_at = NULL, updated_at = ?
                    WHERE container_id = ? AND deleted_at = ?
                    """,
                arguments: [nowStamp, id, stamp])

            // A placement revives only when its block will be live after
            // this restore (dying with us, or independently restored) AND
            // has no live placement meanwhile — a block that was restored
            // and re-placed elsewhere keeps its new home (I2), and one that
            // was restored then re-deleted (different stamp) stays dead.
            // Must run before the block flips below, while `deleted_at =
            // stamp` still identifies "dying with us".
            try db.execute(
                sql: """
                    UPDATE container_block SET deleted_at = NULL, updated_at = ?
                    WHERE container_id = ? AND deleted_at = ?
                      AND block_id IN
                          (SELECT id FROM block WHERE deleted_at IS NULL OR deleted_at = ?)
                      AND block_id NOT IN
                          (SELECT block_id FROM container_block WHERE deleted_at IS NULL)
                    """,
                arguments: [nowStamp, id, stamp, stamp])
            for blockID in blockIDs + departedIDs {
                try db.execute(
                    sql: "UPDATE block SET deleted_at = NULL, updated_at = ? WHERE id = ?",
                    arguments: [nowStamp, blockID])
                try flipBlockCascadeTombstones(db, blockID: blockID, stamp: stamp, now: now)
            }
            // A membership revives into a SEALED book only when the note is
            // itself sealed (PROVISIONAL P-13ic-U2-6). A note that lay in the
            // Trash while its book was sealed was never part of that edition;
            // reviving it there would put an editable note inside a book
            // whose text is immutable — the door's own answer (a sealed book
            // refuses every add) is that it comes back OUTSIDE the edition.
            //
            // A FINISHED (not sealed) book takes its membership back
            // (R-13id-3): a restore returns what was there — the membership
            // existed before the delete, so the table of contents gains
            // nothing new — and the finish freeze keeps binding NEW adds
            // (her doors), never recovery. (The same
            // exact-stamp letter revives a waiting ARRIVAL row with its note;
            // `dismissArrival` stays legal on a finished book — its door.)
            //
            // And only into a book of the note's OWN wing (PROVISIONAL
            // P-13id-U5b-5), read AFTER the re-home above — a
            // book never spans wings (§9), so a book that moved to another
            // wing while the note lay in the Trash does not take it back (the
            // row stays decided-dead: "rows whose story diverged stay as they
            // are"). `Queries.revivalWingScope` is the one predicate both
            // revival sites read.
            let sameWing = Queries.revivalWingScope(wingID: container.wingId)
            let revivalArguments: [(any DatabaseValueConvertible)?] =
                [id, stamp, container.locked ? 1 : 0] + sameWing.arguments
            try db.execute(
                sql: """
                    UPDATE reading_post SET deleted_at = NULL
                    WHERE post_id = ? AND deleted_at = ?
                      AND reading_id IN (SELECT id FROM reading WHERE deleted_at IS NULL
                                           AND (sealed_at IS NULL OR ? = 1)
                                           AND \(sameWing.sql))
                    """,
                arguments: StatementArguments(revivalArguments))
            try db.execute(
                sql: """
                    UPDATE post_tag SET deleted_at = NULL
                    WHERE post_id = ? AND deleted_at = ?
                      AND tag_id IN (SELECT id FROM tag WHERE deleted_at IS NULL)
                    """,
                arguments: [id, stamp])
            // A wearing of a tag a sync fold retired since comes back under
            // its survivor.
            try reviveWearingsOfRetiredTags(
                db, table: "post_tag", targetColumn: "post_id", targetID: id, stamp: stamp)
            try db.execute(
                sql: """
                    UPDATE reference SET deleted_at = NULL, updated_at = ?
                    WHERE container_id = ? AND deleted_at = ?
                    """,
                arguments: [nowStamp, id, stamp])
            // The departed-block corner: the container cascade stamps
            // canvas rows and lens
            // picks for blocks that DEPARTED before the delete too (their
            // rows stay live by design — the remembered position; the
            // inert pick), and those blocks are never in the per-block
            // loop above (nothing tombstoned them). Flip every exact-stamp
            // victim whose block is LIVE — revived in this restore or
            // living elsewhere; a block that died independently keeps its
            // rows dead (the standing live-parent guard shape).
            try db.execute(
                sql: """
                    UPDATE canvas_layout SET deleted_at = NULL, updated_at = ?
                    WHERE container_id = ? AND deleted_at = ?
                      AND block_id IN (SELECT id FROM block WHERE deleted_at IS NULL)
                    """,
                arguments: [nowStamp, id, stamp])
            try db.execute(
                sql: """
                    UPDATE lens_choice SET deleted_at = NULL, updated_at = ?
                    WHERE deleted_at = ?
                      AND lens_id IN
                          (SELECT id FROM lens WHERE container_id = ? AND deleted_at IS NULL)
                      AND block_id IN (SELECT id FROM block WHERE deleted_at IS NULL)
                    """,
                arguments: [nowStamp, stamp, id])
    }

    private func updateLiveContainer(
        _ id: String, now: Date? = nil, _ mutate: (inout Container) -> Void
    ) throws {
        try database.write { db in
            var container = try liveContainer(db, id)
            mutate(&container)
            container.updatedAt = now ?? date.now
            try container.update(db)
        }
    }
}
