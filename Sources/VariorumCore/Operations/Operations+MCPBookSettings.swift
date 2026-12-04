import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's BOOK SETTINGS AND PINS (`notes/plans/vx-1168-execution-plan.md`).
// Her doors here are undo-less setters: a note's word target
// (`setPostWordTarget`), a book's Length & Extent (`setReadingWordTarget`,
// `setReadingMaxPosts`), Pin to Top / Unpin (`setMembershipPinned`),
// Date-Stamped Entries (`setJournalTrait`, with the order her door sets beside
// it — `JournalTraitOrder`) and a gathering's Show or Hide Owned Notes
// (`setReadingHideOwned`). Each wire act runs HER body inside
// one transaction behind the caller's `WriteGuard`, run first; a value already
// as asked writes nothing and registers nothing; otherwise the act registers
// ONE client-named entry whose halves are COMPARE-AND-SET — a half writes only
// while the row still reads the value its partner left, and is quiet otherwise
// (the entry retires: a change of hers since is hers) — and past that check her
// body's own guards speak (a finished book, a sealed note), keeping the entry.
// These ops decide nothing about clients (`MCPWriteTools+BookSettings`).
extension Operations {
    // MARK: - A note's word target

    /// What `setNoteWordTargetForClient` did.
    public struct MCPNoteWordTarget: Equatable, Sendable {
        public let noteID: String
        /// The target as stored after the act (nil: none).
        public let wordTarget: Int?
        /// False when the note already had that target: nothing written, no entry.
        public let changed: Bool
    }

    /// **`set_word_target`'s note form — her `setPostWordTarget`.** The guard
    /// first, then her body (a sealed note refuses `lockedPost`, a value below
    /// one `invalidExtent`, the same value writes nothing). ONE entry, its
    /// halves compare-and-set on `word_target`.
    @discardableResult
    public func setNoteWordTargetForClient(
        _ postID: String, wordTarget: Int?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPNoteWordTarget {
        let previous: Int?? = try database.write { db in
            try guardian?(db)
            let before = try livePost(db, postID).wordTarget
            guard try writePostWordTarget(db, postID, wordTarget: wordTarget) else { return .none }
            return .some(before)
        }
        guard case .some(let before) = previous else {
            return MCPNoteWordTarget(noteID: postID, wordTarget: wordTarget, changed: false)
        }
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayPostWordTarget(postID, from: wordTarget, to: before) },
            redo: { try $0.replayPostWordTarget(postID, from: before, to: wordTarget) })
        return MCPNoteWordTarget(noteID: postID, wordTarget: wordTarget, changed: true)
    }

    /// Both halves of the note's entry: `to` is written only while the note is
    /// a live post still reading `from`; then her body (a note sealed since
    /// refuses and the entry is kept — unseal it, then undo).
    @discardableResult
    func replayPostWordTarget(_ postID: String, from: Int?, to target: Int?) throws -> Bool {
        try database.write { db in
            guard let post = try Container.fetchOne(db, key: postID), post.deletedAt == nil, post.kind == .post,
                  post.wordTarget == from
            else { return false }
            return try writePostWordTarget(db, postID, wordTarget: target)
        }
    }

    // MARK: - A book's word target and note cap

    /// A book's two extent columns, as one act reads and writes them.
    struct MCPExtentValues: Equatable, Sendable {
        var wordTarget: Int?
        var maxPosts: Int?
    }

    /// The parts of the extent entry (an entry with PARTS acts only on the
    /// parts its partner last changed — `UndoStack`'s rule).
    enum MCPExtentColumn: Hashable, Sendable {
        case wordTarget, maxPosts
    }

    /// What `setBookExtentForClient` did.
    public struct MCPBookExtent: Equatable, Sendable {
        public let bookID: String
        /// Both values as stored after the act (nil: none).
        public let wordTarget: Int?
        public let maxNotes: Int?
        /// False when every value asked for was already stored: nothing written, no entry.
        public let changed: Bool
    }

    /// **`set_word_target`'s book form — her Length & Extent's two setters, in
    /// her sheet's order** (the word target, then the cap). For each, `nil`
    /// leaves the column as it is and `.some(nil)` clears it. The guard first,
    /// then her bodies in ONE transaction (a gathering's non-nil value refuses
    /// `wrongReadingKind`, a finished book `lockedReading`, a value below one
    /// `invalidExtent` — any refusal rolls back both columns). ONE entry for
    /// both columns, compare-and-set per column.
    @discardableResult
    public func setBookExtentForClient(
        _ readingID: String, wordTarget: Int??, maxNotes: Int??, undoLabel: String,
        guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPBookExtent {
        let landed: (before: MCPExtentValues, after: MCPExtentValues, changed: Bool) = try database.write { db in
            try guardian?(db)
            let before = try liveReading(db, readingID)
            var changed = false
            if case .some(let words) = wordTarget {
                changed = try writeReadingWordTarget(db, readingID, wordTarget: words) || changed
            }
            if case .some(let cap) = maxNotes {
                changed = try writeReadingMaxPosts(db, readingID, maxPosts: cap) || changed
            }
            let after = try liveReading(db, readingID)
            return (MCPExtentValues(wordTarget: before.wordTarget, maxPosts: before.maxPosts),
                    MCPExtentValues(wordTarget: after.wordTarget, maxPosts: after.maxPosts), changed)
        }
        let result = MCPBookExtent(
            bookID: readingID, wordTarget: landed.after.wordTarget, maxNotes: landed.after.maxPosts,
            changed: landed.changed)
        guard landed.changed else { return result }
        let before = landed.before, after = landed.after
        let parts = LockIsolated<Set<MCPExtentColumn>?>(nil)
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                let changed = try ops.replayBookExtent(readingID, from: after, to: before, only: parts.value)
                parts.setValue(changed)
                return !changed.isEmpty
            },
            redo: { ops in
                let changed = try ops.replayBookExtent(readingID, from: before, to: after, only: parts.value)
                parts.setValue(changed)
                return !changed.isEmpty
            })
        return result
    }

    /// Both halves of the extent entry: each column the act changed (`only`:
    /// those its partner last changed) is written only while the reading is a
    /// live BOOK still reading `from` there; then her body (a book finished
    /// since refuses `lockedReading` and the entry is kept — reopen it, then
    /// undo). Returns the columns it wrote.
    func replayBookExtent(
        _ readingID: String, from: MCPExtentValues, to values: MCPExtentValues, only: Set<MCPExtentColumn>?
    ) throws -> Set<MCPExtentColumn> {
        try database.write { db in
            guard let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
                  reading.kind == .book
            else { return [] }
            let may = { (column: MCPExtentColumn) in only?.contains(column) ?? true }
            var changed: Set<MCPExtentColumn> = []
            if may(.wordTarget), from.wordTarget != values.wordTarget, reading.wordTarget == from.wordTarget {
                try writeReadingWordTarget(db, readingID, wordTarget: values.wordTarget)
                changed.insert(.wordTarget)
            }
            if may(.maxPosts), from.maxPosts != values.maxPosts, reading.maxPosts == from.maxPosts {
                try writeReadingMaxPosts(db, readingID, maxPosts: values.maxPosts)
                changed.insert(.maxPosts)
            }
            return changed
        }
    }

    // MARK: - A note pinned in a book

    /// What `setMembershipPinnedForClient` did.
    public struct MCPMembershipPin: Equatable, Sendable {
        public let noteID: String
        public let bookID: String
        public let pinned: Bool
        /// False when the membership already was as asked: nothing written, no entry.
        public let changed: Bool
    }

    /// **`pin_note_in_book`'s act — her Pin to Top / Unpin** (`writeMembershipPin`:
    /// a gathering refuses `wrongReadingKind`, a finished or sealed book
    /// `lockedReading`, a note that is not a member `postNotInReading`, the same
    /// state writes nothing). The guard first. ONE entry on the membership row's
    /// `pinned_at`, compare-and-set on its exact stamp — undoing an unpin puts
    /// the earlier stamp back, so the note returns to its place among the pins.
    @discardableResult
    public func setMembershipPinnedForClient(
        _ postID: String, in readingID: String, pinned: Bool, undoLabel: String,
        guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPMembershipPin {
        let landed: (rowID: String, before: String?, after: String?)? = try database.write { db in
            try guardian?(db)
            let before = try liveMembership(db, postID: postID, readingID: readingID)?.pinnedAt
            guard try writeMembershipPin(db, postID: postID, readingID: readingID, pinned: pinned),
                  let after = try liveMembership(db, postID: postID, readingID: readingID)
            else { return nil }
            return (after.id, Self.pinStamp(before), Self.pinStamp(after.pinnedAt))
        }
        guard let landed else {
            return MCPMembershipPin(noteID: postID, bookID: readingID, pinned: pinned, changed: false)
        }
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayMembershipPin(landed.rowID, from: landed.after, to: landed.before) },
            redo: { try $0.replayMembershipPin(landed.rowID, from: landed.before, to: landed.after) })
        return MCPMembershipPin(noteID: postID, bookID: readingID, pinned: pinned, changed: true)
    }

    /// A pin's stamp exactly as stored (nil: unpinned).
    static func pinStamp(_ date: Date?) -> String? {
        date.map { DateFormatter.variorumISO8601.string(from: $0) }
    }

    /// Both halves of the pin entry: `to` is written only while the membership
    /// row is still a live member of a live book reading exactly `from`; then
    /// her guard (a book finished or sealed since refuses `lockedReading` and
    /// the entry is kept). No touch, no churn, no `updated_at` — her pin's own
    /// posture.
    @discardableResult
    func replayMembershipPin(_ rowID: String, from: String?, to stamp: String?) throws -> Bool {
        try database.write { db in
            guard var membership = try ReadingPost.fetchOne(db, key: rowID), membership.deletedAt == nil,
                  membership.status == .member, Self.pinStamp(membership.pinnedAt) == from,
                  let reading = try Reading.fetchOne(db, key: membership.readingId), reading.deletedAt == nil,
                  reading.kind == .book
            else { return false }
            guard !reading.locked else { throw OperationError.lockedReading(id: reading.id) }
            membership.pinnedAt = stamp.flatMap { DateFormatter.variorumISO8601.date(from: $0) }
            try membership.update(db)
            return true
        }
    }

    // MARK: - A book's journal setting

    /// What `setJournalTraitForClient` did.
    public struct MCPJournalSetting: Equatable, Sendable {
        public let bookID: String
        public let journal: Bool
        /// False when the book's trait already was as asked: nothing written, no entry.
        public let changed: Bool
        /// The book's order as stored after the act (as it was, on a no-op).
        public let order: Queries.ReadingOrder
        /// True when the act also set that order (`JournalTraitOrder`).
        public let setOrder: Bool
    }

    /// A book's two journal-setting values, as one act reads and writes them.
    struct MCPJournalValues: Equatable, Sendable {
        var profile: String?
        var order: Queries.ReadingOrder
    }

    /// The parts of the journal entry (an entry with PARTS acts only on the
    /// parts its partner last changed — `UndoStack`'s rule).
    enum MCPJournalPart: Hashable, Sendable {
        case profile, order
    }

    /// **`set_book_journal`'s act — her Date-Stamped Entries door, whole.**
    /// The guard first, then her refusals in her order (THE daily Journal, a
    /// finished book — the whole call); the TRAIT already as asked writes
    /// nothing, whatever the order reads — her switch acts only when it
    /// changes the trait, so `false` on a book whose profile is not the
    /// trait's never rewrites that profile; otherwise her body, then the order
    /// her door sets beside it (`JournalTraitOrder`: ON sorts by entry date,
    /// newest first, unless the book already sorts by entry date) in the same
    /// transaction. ONE entry with two parts, each compare-and-set: the
    /// profile restored to its exact earlier value, and the order restored
    /// only where this act changed it and the book still reads the act's order.
    @discardableResult
    public func setJournalTraitForClient(
        _ readingID: String, on: Bool, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPJournalSetting {
        let landed: (before: MCPJournalValues, after: MCPJournalValues, changed: Bool) = try database.write { db in
            try guardian?(db)
            let reading = try liveReading(db, readingID)
            try ensureJournalTraitChangeable(reading)
            let before = MCPJournalValues(
                profile: reading.profile,
                order: Queries.ReadingOrder(field: reading.sortField, direction: reading.sortDir))
            guard (reading.profile == Queries.journalTraitProfile) != on else { return (before, before, false) }
            try writeJournalTrait(db, readingID, on: on)
            if let order = JournalTraitOrder.order(turningOn: on, current: before.order) {
                try writeReadingSort(db, readingID, field: order.field, direction: order.direction)
            }
            let after = try liveReading(db, readingID)
            return (before, MCPJournalValues(
                profile: after.profile, order: Queries.ReadingOrder(field: after.sortField, direction: after.sortDir)),
                    true)
        }
        let before = landed.before, after = landed.after
        let result = MCPJournalSetting(
            bookID: readingID, journal: on, changed: landed.changed, order: after.order,
            setOrder: before.order != after.order)
        guard landed.changed else { return result }
        let parts = LockIsolated<Set<MCPJournalPart>?>(nil)
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                let changed = try ops.replayJournalSetting(readingID, from: after, to: before, only: parts.value)
                parts.setValue(changed)
                return !changed.isEmpty
            },
            redo: { ops in
                let changed = try ops.replayJournalSetting(readingID, from: before, to: after, only: parts.value)
                parts.setValue(changed)
                return !changed.isEmpty
            })
        return result
    }

    /// Both halves of the journal entry: each part the act changed (`only`:
    /// those its partner last changed) is written only while the reading is a
    /// live BOOK still reading `from` there; then her refusals — a book
    /// finished since refuses `lockedReading` and the entry is kept (reopen
    /// it, then undo). Returns the parts it wrote.
    func replayJournalSetting(
        _ readingID: String, from: MCPJournalValues, to values: MCPJournalValues, only: Set<MCPJournalPart>?
    ) throws -> Set<MCPJournalPart> {
        try database.write { db in
            guard var reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
                  reading.kind == .book
            else { return [] }
            let may = { (part: MCPJournalPart) in only?.contains(part) ?? true }
            let stored = Queries.ReadingOrder(field: reading.sortField, direction: reading.sortDir)
            var changed: Set<MCPJournalPart> = []
            if may(.profile), from.profile != values.profile, reading.profile == from.profile {
                try ensureJournalTraitChangeable(reading)
                reading.profile = values.profile
                reading.updatedAt = date.now
                try reading.update(db)
                changed.insert(.profile)
            }
            if may(.order), from.order != values.order, stored == from.order {
                try writeReadingSort(db, readingID, field: values.order.field, direction: values.order.direction)
                changed.insert(.order)
            }
            return changed
        }
    }

    // MARK: - A gathering's hide-owned setting

    /// What `setReadingHideOwnedForClient` did.
    public struct MCPHideOwned: Equatable, Sendable {
        public let bookID: String
        /// The setting as stored after the act: true hides notes an owned book
        /// holds, false shows them, nil follows the author's default.
        public let hideOwned: Bool?
        /// False when the gathering already was as asked: nothing written, no entry.
        public let changed: Bool
    }

    /// **`set_hide_owned`'s act — her Show or Hide Owned Notes chips**
    /// (`writeReadingHideOwned`: a book refuses `wrongReadingKind`, the same
    /// value writes nothing). The guard first. ONE entry on the three-state
    /// value, compare-and-set. Which client may run it is the caller's rule
    /// (`MCPWriteTools+BookSettings` decides it on the gathering's whole wing).
    @discardableResult
    public func setReadingHideOwnedForClient(
        _ readingID: String, hideOwned: Bool?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPHideOwned {
        let previous: Bool?? = try database.write { db in
            try guardian?(db)
            let before = try liveReading(db, readingID).hideOwned
            guard try writeReadingHideOwned(db, readingID, hideOwned) else { return .none }
            return .some(before)
        }
        guard case .some(let before) = previous else {
            return MCPHideOwned(bookID: readingID, hideOwned: hideOwned, changed: false)
        }
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.replayHideOwned(readingID, from: hideOwned, to: before) },
            redo: { try $0.replayHideOwned(readingID, from: before, to: hideOwned) })
        return MCPHideOwned(bookID: readingID, hideOwned: hideOwned, changed: true)
    }

    /// Both halves of the hide-owned entry: `to` is written only while the
    /// reading is a live GATHERING still reading `from` — quiet otherwise (her
    /// chips since are hers). A gathering has no finished state, so no half
    /// refuses.
    @discardableResult
    func replayHideOwned(_ readingID: String, from: Bool?, to hide: Bool?) throws -> Bool {
        try database.write { db in
            guard let reading = try Reading.fetchOne(db, key: readingID), reading.deletedAt == nil,
                  reading.kind == .gathering, reading.hideOwned == from
            else { return false }
            return try writeReadingHideOwned(db, readingID, hide)
        }
    }
}
