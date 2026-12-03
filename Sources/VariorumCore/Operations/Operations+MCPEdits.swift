import Dependencies
import Foundation
import GRDB

// THE MCP DOOR's EDIT-RUNG ACTS (13n-b U3 — R-13n-4's edit rung: "edit takes
// under insurance (R-13n-7), structural ops, tombstone-only delete"; R-13n-6's
// paper trail; AF-10). Like the suggest and write-new acts beside them
// (`Operations+MCPWrites`), these are ORDINARY OPERATIONS: each registers
// exactly ONE structural-undo entry labeled with THE CLIENT'S NAME, so ⌥⌘Z
// walks an AI edit back one act at a time — and they decide nothing about
// clients. The server decides whether a client may act; it hands that
// decision to the act as a `WriteGuard`, which runs FIRST inside the act's
// own write transaction (AF-10 (a) — the U2 ladder's F2 closed rung-wide: a
// note fenced, or a block moved, by a sync apply landing between the
// server's decision and the act can never be written past).
//
// The structural acts are HER DOORS' acts, composed exactly as her doors
// compose them (the keyboard bar, R-13nb-14): by default a divide on a fanned
// block is keep-on-top (`KeepOnTopDivide`, U-2) and a merge where either side
// carries a fan is the carry-all merge (`CarryAllMerge`, J4b); the divide's
// and merge's other arrangements are her sheets' presets and hand placement
// (`MCPDivideArrangement`, `MCPMergeArrangement`); every other case is the
// plain op. Each is relabeled for the client by `registeringUndo(as:)` —
// composition over the act's own registration, never a second inverse.
extension Operations {
    // MARK: - The client's label on a structural act

    /// Runs ONE structural act so the undo entry it registers carries
    /// `label` ("claude-code's divide") — `UndoStack.withCompound` over the
    /// act's own registration: the entry's inverse, redo and insurance are
    /// the act's own, exactly. With no stack, the act alone.
    public func registeringUndo<T>(as label: String, _ act: () throws -> T) throws -> T {
        guard let undoStack else { return try act() }
        return try undoStack.withCompound(label: label, operations: self, act)
    }

    // MARK: - EDIT: a take, under insurance (R-13n-7)

    /// What `editTakeUnderInsurance` did.
    public struct MCPTakeEdit: Equatable, Sendable {
        /// The take as it now stands.
        public let take: Variant
        /// "before <client>'s edit" — nil when the take's last commit already
        /// held the text it had (the standing dedupe: nothing to insure).
        public let before: CommitPoint?
        /// "after <client>'s edit".
        public let after: CommitPoint?
        /// False when the take already read as asked — nothing was written.
        public let changed: Bool
        /// VX-358 (PROVISIONAL MB-5): on a no-op, the text asked (after the
        /// U+0000 strip) reads as the take's under canonical equality but is
        /// SPELLED otherwise — other code points, NFC against NFD — so the
        /// stored bytes stand and differ from the ones asked
        /// (`StoredText.spellingDiffers`). Always false when `changed`.
        public let spellingDiffers: Bool
    }

    /// The two bracketing commits' names — THE CLIENT'S NAME, verbatim
    /// (R-13n-7: "the history reads as a cast of writers"; the app's voice,
    /// P-13n-1's boundary — sweepable at 13s-a).
    public static func mcpEditCommitNames(client: String) -> (before: String, after: String) {
        ("before \(client)'s edit", "after \(client)'s edit")
    }

    /// **`edit_take`'s act — an INSURANCE quiet auto-commit occasion**
    /// (R-13n-7: always on, never governed by
    /// `savepoint_cadence`). ONE transaction: the caller's guard first; the
    /// take must be editable (live, active, unlocked, not under a seal —
    /// `editableVariant`'s refusals) and its buffer must still read EXACTLY
    /// `expectedText` (else `bufferChangedSinceGesture` — a client that read
    /// a stale take writes nothing). Then the bracket: a `kind='auto'` commit
    /// named "before <client>'s edit" of the text it is about to replace
    /// (deduped like the other occasions — none when the take's last commit
    /// already holds it), the write, and "after <client>'s edit" of the new
    /// text, stamped one millisecond later so the history's `(created_at,
    /// id)` order always reads before → after. Touch + churn exactly as any
    /// text edit (it IS one). A text equal to the buffer writes nothing — no
    /// commit, no entry.
    ///
    /// ONE undo entry, `undoLabel`: the buffer back to its pre-edit text
    /// (the structural-undo occasion insures a buffer she edited since), the redo the
    /// edit again — exact pre-images, never a re-run. The bracketing commits
    /// stay: commits are append-only (I5), and the history of what an AI did
    /// and she undid is hers to keep.
    @discardableResult
    public func editTakeUnderInsurance(
        _ variantID: String, text newText: String, expectedText: String, client: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPTakeEdit {
        try editTakeUnderInsurance(
            variantID, rewrite: .whole(text: newText, expectedText: expectedText), client: client,
            undoLabel: undoLabel, guardedBy: guardian)
    }

    /// **The two forms of `edit_take`'s rewrite** (VX-761 — the VX-771 run,
    /// batch 2). `whole`: the take's whole new text, against the whole text
    /// the client read (the precondition — `bufferChangedSinceGesture`
    /// otherwise). `replacing`: ONE passage of the stored text replaced where
    /// it stands — `old` must occur exactly once, byte for byte
    /// (`UniqueReplacement`), resolved INSIDE the act's transaction, so the
    /// read, the replacement and the write are one act.
    public enum MCPTakeRewrite: Equatable, Sendable {
        case whole(text: String, expectedText: String)
        case replacing(old: String, new: String)
    }

    /// **Why the replace form wrote nothing** (VX-761). Never an
    /// `OperationError` case: no door of hers replaces by a passage, so her
    /// table never meets it — the wire words it (`MCPWireRefusalCopy`).
    public enum MCPTakeReplacementRefusal: Error, Equatable, Sendable {
        /// `old` occurs this many times in the stored text (0, or 2 or more).
        case occurrences(Int)
        /// The replacement would leave the take blank (whitespace alone is
        /// blank) — `edit_take` never empties a take (R-VX171-2, the door's
        /// rule, P-VX168-U3-2), and only the transaction knows the result.
        case wouldEmptyTake
    }

    /// `edit_take`'s act in either form (above) — ONE body: the guard, the
    /// editable take, the form's precondition and new text, then the shared
    /// road (the canonical no-op, the bracket, the write, touch + churn, one
    /// undo entry), byte for byte the same for both forms.
    @discardableResult
    public func editTakeUnderInsurance(
        _ variantID: String, rewrite: MCPTakeRewrite, client: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPTakeEdit {
        let names = Self.mcpEditCommitNames(client: client)
        let landed: (edit: MCPTakeEdit, preImage: TextPreImage?) = try database.write { db in
            try guardian?(db)
            var variant = try editableVariant(db, variantID)
            // VX-357: the new text with U+0000 removed (`StoredText`) — the
            // no-op check, the churn, the row, the after-commit, the entry's
            // pre-image and the answer's digest all read what is stored. The
            // precondition (`expectedText`) and the passage (`old`) stay as
            // sent: each is compared with the stored buffer, which never holds
            // a null character.
            let newText: String
            switch rewrite {
            case .whole(let text, let expectedText):
                guard variant.workingText == expectedText else {
                    throw OperationError.bufferChangedSinceGesture(variantID: variantID)
                }
                newText = StoredText.stripped(text)
            case .replacing(let old, let new):
                switch UniqueReplacement.apply(old, with: StoredText.stripped(new), in: variant.workingText) {
                case .notUnique(let occurrences):
                    throw MCPTakeReplacementRefusal.occurrences(occurrences)
                case .replaced(let text):
                    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                        throw MCPTakeReplacementRefusal.wouldEmptyTake
                    }
                    newText = text
                }
            }
            // The no-op rule is CANONICAL equality (Swift's `String ==`), kept
            // on purpose: an invisible re-normalization never rewrites prose,
            // churns, or mints commits and an undo entry (VX-358, MB-5). Read
            // HERE, in the act's transaction, whether the bytes differ.
            guard variant.workingText != newText else {
                return (MCPTakeEdit(
                    take: variant, before: nil, after: nil, changed: false,
                    spellingDiffers: StoredText.spellingDiffers(newText, from: variant.workingText)), nil)
            }
            let now = date.now
            let old = variant.workingText
            let before = try isDirty(db, variant)
                ? try insertCommit(db, variant: variant, kind: .auto, message: names.before, now: now)
                : nil
            variant.workingText = newText
            variant.updatedAt = now
            try variant.update(db)
            try registerTextChange(
                db, blockID: variant.blockId, charDelta: Self.churnCost(from: old, to: newText),
                forceMajorRevision: false, now: now)
            let after = try isDirty(db, variant)
                ? try insertCommit(
                    db, variant: variant, kind: .auto, message: names.after,
                    now: now.addingTimeInterval(0.001))
                : nil
            return (MCPTakeEdit(take: variant, before: before, after: after, changed: true, spellingDiffers: false),
                    TextPreImage(variantID: variantID, text: old, postOpText: newText))
        }
        if let preImage = landed.preImage {
            registerStructuralEntry(
                label: undoLabel,
                restoringTexts: [preImage],
                insuring: [preImage])
        }
        return landed.edit
    }

    /// An edit's churn (AppSpec §10): the inserted plus deleted UTF-16 units
    /// between the common prefix and suffix — the editor-reported delta's
    /// whole-buffer equivalent. ∝ the edit's text, never the note.
    static func churnCost(from old: String, to new: String) -> Int {
        let a = Array(old.utf16), b = Array(new.utf16)
        var prefix = 0
        while prefix < a.count, prefix < b.count, a[prefix] == b[prefix] { prefix += 1 }
        var suffix = 0
        while suffix < a.count - prefix, suffix < b.count - prefix,
              a[a.count - 1 - suffix] == b[b.count - 1 - suffix] { suffix += 1 }
        return (a.count - prefix - suffix) + (b.count - prefix - suffix)
    }

    // MARK: - EDIT: a block's name (R-13nb-8)

    /// **`set_block_name`'s act** — `setBlockName`'s rule exactly (nil or
    /// blank clears; no touch, no churn; refused under a seal; a no-op writes
    /// nothing) plus ONE undo entry, because EVERY MCP write registers one
    /// (P-13nb-U2-4): the old name back, the redo the new one — exact values,
    /// each only while the block still wears the other (VX-184 ladder round 1).
    /// Returns whether anything was written (a no-op registers nothing).
    @discardableResult
    public func setBlockName(
        _ blockID: String, name: String?, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> Bool {
        let change: (old: String?, new: String?)? = try database.write { db in
            try guardian?(db)
            var block = try liveBlock(db, blockID)
            try ensurePlacementUnlocked(db, blockID: blockID)
            // VX-357: U+0000 removed first (her `setBlockName`'s rule).
            let trimmed = StoredText.stripped(name)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let normalized = (trimmed?.isEmpty ?? true) ? nil : trimmed
            guard block.name != normalized else { return nil }
            let old = block.name
            block.name = normalized
            block.updatedAt = date.now
            try block.update(db)
            return (old, normalized)
        }
        guard let change else { return false }
        undoStack?.register(
            label: undoLabel,
            inverse: { try $0.restoreBlockName(blockID, from: change.new, to: change.old) },
            redo: { try $0.restoreBlockName(blockID, from: change.old, to: change.new) })
        return true
    }

    /// Both halves of the name entry, COMPARE-AND-SET (VX-184 ladder round 1 —
    /// the undo-overwrite class, brought to the U4/U5 rule): `to` only while
    /// the block is live and still wears `from`. A gone block, or a name she
    /// gave it since (her block-name door registers no entry), is the world
    /// moving past the entry (quiet); past that check, a sealed note refuses
    /// and keeps it (resolvable).
    @discardableResult
    func restoreBlockName(_ blockID: String, from: String?, to name: String?) throws -> Bool {
        try database.write { db in
            guard var block = try Block.fetchOne(db, key: blockID), block.deletedAt == nil,
                  block.name == from
            else { return false }
            try ensurePlacementUnlocked(db, blockID: blockID)
            block.name = name
            block.updatedAt = date.now
            try block.update(db)
            return true
        }
    }

    // MARK: - WRITE NEW: a chapter (R-13nb-11 G-1)

    /// **`create_section`'s act** — `createSection`'s rules exactly (a book,
    /// not a gathering; not finished; a non-blank name; at the chapter
    /// order's end) plus ONE undo entry (P-13nb-U2-4): the chapter tombstoned
    /// (memberships filed into it keep their pointer — a dangling one reads
    /// unsectioned, `deleteSection`'s doctrine), the redo the same row back.
    @discardableResult
    public func createSection(
        in readingID: String, name: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> ReadingSection {
        let section = try database.write { db in
            try guardian?(db)
            return try insertSection(db, in: readingID, name: name, at: .end)
        }
        let sectionID = section.id
        // VX-246 U2: the redo revives the chapter only on the stamp its own
        // undo wrote — her delete since (another stamp) is hers to keep.
        let undoneOn = LockIsolated<String?>(nil)
        undoStack?.register(
            label: undoLabel,
            inverse: { ops in
                guard let stamp = try ops.tombstoneCreatedSection(sectionID) else { return false }
                undoneOn.setValue(stamp)
                return true
            },
            redo: { try $0.reviveCreatedSection(sectionID, undoneOn: undoneOn.value) })
        return section
    }

    /// The chapter entry's two halves: a reading gone, or the row already as
    /// asked, is quiet; a finished (locked) reading refuses and keeps the
    /// entry (the chapter-structure rule).
    /// The undo: the live chapter tombstoned; returns the stamp, nil when it
    /// was already gone (VX-246 U2 — a quiet half).
    func tombstoneCreatedSection(_ id: String) throws -> String? {
        try database.write { db in
            guard var section = try ReadingSection.fetchOne(db, key: id), section.deletedAt == nil,
                  let reading = try Reading.fetchOne(db, key: section.readingId), reading.deletedAt == nil
            else { return nil }
            guard !reading.locked else { throw OperationError.lockedReading(id: reading.id) }
            let now = date.now
            section.deletedAt = now
            section.updatedAt = now
            try section.update(db)
            return DateFormatter.variorumISO8601.string(from: now)
        }
    }

    /// The redo: the chapter back only while it is dead on `stamp` — the
    /// stamp its own undo wrote (VX-246 U2); returns whether it revived.
    @discardableResult
    func reviveCreatedSection(_ id: String, undoneOn stamp: String?) throws -> Bool {
        guard let stamp else { return false }
        return try database.write { db in
            guard var section = try ReadingSection.fetchOne(db, key: id),
                  section.deletedAt.map({ DateFormatter.variorumISO8601.string(from: $0) }) == stamp,
                  let reading = try Reading.fetchOne(db, key: section.readingId), reading.deletedAt == nil
            else { return false }
            guard !reading.locked else { throw OperationError.lockedReading(id: reading.id) }
            section.deletedAt = nil
            section.updatedAt = date.now
            try section.update(db)
            return true
        }
    }

    // MARK: - EDIT: divide and merge, as her keyboard composes them

    /// What `divideBlock` did — the two blocks, and in counts what each
    /// arrangement did with the block's other takes (every count the
    /// arrangement does not use is 0).
    public struct MCPDivideResult: Equatable, Sendable {
        /// The block holding the first half (the source itself on a
        /// single-take divide; the fresh B on a fanned one).
        public let firstBlockID: String
        public let secondBlockID: String
        /// Other takes that rode WHOLE onto the first block (keep-on-top).
        public let keptOnTop: Int
        /// Takes left with the original block in lineage: the empty takes a
        /// kept-on-one-side arrangement cannot park (`KeepOnTopDivide.unparkable`
        /// — said, never swallowed), or the takes the per-take form did not name.
        public let stayedBehind: Int
        /// Other takes that rode whole onto the SECOND block (keep-below).
        public let keptBelow: Int
        /// Other takes copied whole onto both blocks (`divideDuplicating`).
        public let copiedToBoth: Int
        /// The per-take form: takes cut, and takes that rode whole to each side.
        public let cut: Int
        public let wholeOnFirst: Int
        public let wholeOnSecond: Int

        init(
            firstBlockID: String, secondBlockID: String, keptOnTop: Int = 0, stayedBehind: Int = 0,
            keptBelow: Int = 0, copiedToBoth: Int = 0, cut: Int = 0, wholeOnFirst: Int = 0, wholeOnSecond: Int = 0
        ) {
            self.firstBlockID = firstBlockID
            self.secondBlockID = secondBlockID
            self.keptOnTop = keptOnTop
            self.stayedBehind = stayedBehind
            self.keptBelow = keptBelow
            self.copiedToBoth = copiedToBoth
            self.cut = cut
            self.wholeOnFirst = wholeOnFirst
            self.wholeOnSecond = wholeOnSecond
        }
    }

    /// **How a wire divide arranges the block's takes** (R-1166-3; her
    /// divide sheet's presets and its per-take placement).
    public enum MCPDivideArrangement: Equatable, Sendable {
        /// The SHOWN take is cut at `cut` (a UTF-16 offset into its text);
        /// every other take is kept whole on one block or copied to both.
        case shown(cut: Int, others: OtherTakes)
        /// Per take, by id: cut at an offset into THAT take's text, or ridden
        /// whole to one side. A live active take not named stays with the
        /// original block, which is preserved whole in lineage (`divideW`).
        case perTake([String: TakeCut])

        public enum OtherTakes: Equatable, Sendable {
            /// Her ruled default (U-2, `KeepOnTopDivide.compose`).
            case onTop
            /// The mirror preset (`KeepOnTopDivide.compose(keepBelow:)`).
            case below
            /// The third preset (`divideDuplicating`).
            case copiedToBoth
        }

        public enum TakeCut: Equatable, Sendable {
            case at(Int)
            case wholeOnFirst
            case wholeOnSecond
        }
    }

    /// **`divide_block`'s act — her divide door's composition**: a block
    /// with one take divides in place (`divide`); a FANNED block divides
    /// keep-on-top (U-2: the shown take splits, every other take rides
    /// whole onto the first block — `KeepOnTopDivide` over `divideW`). `cut`
    /// is a UTF-16 offset into `shownTakeID`'s text, which the caller
    /// measured as `expectedText`. The fan is read here; the arrangement's
    /// body below re-checks it inside the act's transaction.
    public func divideBlock(
        _ blockID: String, cut: Int, shownTakeID: String, expectedText: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPDivideResult {
        let fan = try database.read { db in try liveActiveFan(db, blockID: blockID) }
        return try divideBlock(
            blockID, arranging: .shown(cut: cut, others: .onTop), measuredFan: fan, shownTakeID: shownTakeID,
            expectedText: expectedText, undoLabel: undoLabel, guardedBy: guardian)
    }

    /// **`divide_block`'s act in any arrangement.** `measuredFan` is the
    /// block's live active fan as the caller read it — every offset was
    /// measured in a take's text there — and `shownTakeID` / `expectedText`
    /// the block's rendered take as read with it. The guard re-checks the
    /// WHOLE composition inside the act's transaction: the fan's membership
    /// and texts (a whole ride parks at its take's length — positional), and
    /// the measured take still rendered with that text; anything moved
    /// refuses as `bufferChangedSinceGesture`, never a cut in a place nobody
    /// chose.
    ///
    /// On a block with ONE take every arrangement is the plain divide: the
    /// block keeps its identity as the first half (P-1166-5). Otherwise
    /// `.shown` composes her presets (`KeepOnTopDivide` over `divideW`, or
    /// `divideDuplicating`) and `.perTake` is `divideW` itself, its parking
    /// rule expressing a whole ride. The ops' own refusals ride (a sealed
    /// note, a locked take on the plain divide, an invalid cut). ONE undo
    /// entry, `undoLabel`.
    public func divideBlock(
        _ blockID: String, arranging arrangement: MCPDivideArrangement, measuredFan fan: [Variant],
        shownTakeID: String, expectedText: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPDivideResult {
        let measured: WriteGuard = { db in
            try guardian?(db)
            // THE COMPOSITION's premises, re-verified on the act's own rows
            // (the expectedText precondition class, widened to everything the
            // arrangement was built from). Only a sync apply can land between
            // the read and this transaction (the serial body); when one did,
            // ONE honest refusal.
            let current = try liveActiveFan(db, blockID: blockID)
            guard current.map(\.id) == fan.map(\.id),
                  current.map(\.workingText) == fan.map(\.workingText),
                  let shown = try? renderedVariant(db, blockID: blockID),
                  shown.id == shownTakeID, shown.workingText == expectedText
            else { throw OperationError.bufferChangedSinceGesture(variantID: shownTakeID) }
        }
        if fan.count <= 1, let plainCut = Self.plainCut(arrangement, shownTakeID: shownTakeID) {
            let result = try registeringUndo(as: undoLabel) {
                try divide(blockID, cut: plainCut, guardedBy: measured)
            }
            let isPerTake = if case .perTake = arrangement { true } else { false }
            return MCPDivideResult(firstBlockID: blockID, secondBlockID: result.block.id, cut: isPerTake ? 1 : 0)
        }
        switch arrangement {
        case .shown(let cut, .copiedToBoth):
            let result = try registeringUndo(as: undoLabel) {
                try divideDuplicating(blockID, displayedVariantID: shownTakeID, cut: cut, guardedBy: measured)
            }
            return MCPDivideResult(
                firstBlockID: result.first.block.id, secondBlockID: result.second.block.id,
                copiedToBoth: max(0, result.first.variants.count - 1))
        case .shown(let cut, let others):
            let below = others == .below
            guard let composition = below
                    ? KeepOnTopDivide.compose(keepBelow: shownTakeID, cut: cut, fan: fan)
                    : KeepOnTopDivide.compose(displayedID: shownTakeID, cut: cut, fan: fan)
            else { throw OperationError.bufferChangedSinceGesture(variantID: shownTakeID) }
            let result = try registeringUndo(as: undoLabel) {
                try divideW(
                    blockID, cuts: composition.cuts, displayedVariantID: composition.displayedID,
                    guardedBy: measured)
            }
            return MCPDivideResult(
                firstBlockID: result.first.block.id, secondBlockID: result.second.block.id,
                keptOnTop: below ? 0 : max(0, result.first.variants.count - 1),
                stayedBehind: composition.unparkable.count,
                keptBelow: below ? max(0, result.second.variants.count - 1) : 0)
        case .perTake(let placements):
            // A whole ride is divideW's parking rule: a cut at the take's END
            // rides into the first block, at its START into the second.
            let length = Dictionary(fan.map { ($0.id, $0.workingText.utf16.count) }, uniquingKeysWith: { a, _ in a })
            let offsets = placements.reduce(into: [String: Int]()) { offsets, entry in
                offsets[entry.key] = Self.parkedOffset(entry.value, length: length[entry.key] ?? 0)
            }
            let result = try registeringUndo(as: undoLabel) {
                try divideW(blockID, cuts: offsets, displayedVariantID: nil, guardedBy: measured)
            }
            let values = Array(placements.values)
            return MCPDivideResult(
                firstBlockID: result.first.block.id, secondBlockID: result.second.block.id,
                stayedBehind: fan.filter { placements[$0.id] == nil }.count,
                cut: values.filter { if case .at = $0 { true } else { false } }.count,
                wholeOnFirst: values.filter { $0 == .wholeOnFirst }.count,
                wholeOnSecond: values.filter { $0 == .wholeOnSecond }.count)
        }
    }

    /// The plain divide's cut, when an arrangement on a block with one take
    /// asks for one: the shown take's cut, or a per-take form naming exactly
    /// that take with a cut. Nil otherwise (`divideW` then refuses honestly).
    private static func plainCut(_ arrangement: MCPDivideArrangement, shownTakeID: String) -> Int? {
        switch arrangement {
        case .shown(let cut, _):
            return cut
        case .perTake(let placements):
            guard placements.count == 1, case .at(let cut)? = placements[shownTakeID] else { return nil }
            return cut
        }
    }

    /// A per-take placement as `divideW`'s offset: a cut where it falls, a
    /// whole ride parked at the take's end (first block) or start (second).
    private static func parkedOffset(_ placement: MCPDivideArrangement.TakeCut, length: Int) -> Int {
        switch placement {
        case .at(let offset): offset
        case .wholeOnFirst: length
        case .wholeOnSecond: 0
        }
    }

    /// What `mergeBlocks` did — the merged block, and in counts what the
    /// arrangement did with the two blocks' takes.
    public struct MCPMergeResult: Equatable, Sendable {
        /// The fresh merged block A′ (the sources stay as lineage).
        public let blockID: String
        /// Takes carried whole onto A′.
        public let carried: Int
        /// Joined takes minted on A′, one per pairing.
        public let paired: Int
        /// The two blocks' live active takes left with the released sources.
        public let stayedBehind: Int

        init(blockID: String, carried: Int, paired: Int, stayedBehind: Int) {
            self.blockID = blockID
            self.carried = carried
            self.paired = paired
            self.stayedBehind = stayedBehind
        }
    }

    /// **How a wire merge arranges the two blocks' takes** (R-1166-3; her
    /// merge sheet's presets and its hand pairing).
    public enum MCPMergeArrangement: Equatable, Sendable {
        /// Her ⌘⇧M default: the two shown takes joined, every other take
        /// carried whole (`CarryAllMerge`); the plain `merge` where neither
        /// block has a fan.
        case everyTake
        /// Her "Only the two shown": the plain `merge` — the two shown takes
        /// joined by the rendering join, every other take left with the
        /// released sources.
        case shownOnly
        /// Hand-placed pairings, each with its join, and takes of either
        /// block carried whole (`mergeCeremony`).
        case byHand(pairings: [MergePairing], carries: [String])
    }

    /// **What a wire merge was composed from**: both blocks' live active fans
    /// in fan order and the take each shows, read together before the act.
    /// The act's guard re-checks it inside its own transaction.
    public struct MCPMergeMeasure: Equatable, Sendable {
        public let firstFan: [Variant]
        public let secondFan: [Variant]
        public let firstShownID: String?
        public let secondShownID: String?

        public init(firstFan: [Variant], secondFan: [Variant], firstShownID: String?, secondShownID: String?) {
            self.firstFan = firstFan
            self.secondFan = secondFan
            self.firstShownID = firstShownID
            self.secondShownID = secondShownID
        }
    }

    /// **`merge_blocks`'s act — her ⌘⇧M composition**: two blocks with one
    /// take each merge by the instant `merge` (the rendering join, R-13u4-3);
    /// where either carries a fan, the CARRY-ALL merge (`CarryAllMerge` over
    /// `mergeCeremony` — the two shown takes paired, every other take carried
    /// whole). The fans and the shown takes are read here; the arrangement's
    /// body below re-checks them inside the act's transaction.
    public func mergeBlocks(
        _ firstBlockID: String, _ secondBlockID: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPMergeResult {
        let measure = try database.read { db in
            MCPMergeMeasure(
                firstFan: try liveActiveFan(db, blockID: firstBlockID),
                secondFan: try liveActiveFan(db, blockID: secondBlockID),
                firstShownID: try? renderedVariant(db, blockID: firstBlockID).id,
                secondShownID: try? renderedVariant(db, blockID: secondBlockID).id)
        }
        return try mergeBlocks(
            firstBlockID, secondBlockID, arranging: .everyTake, measured: measure,
            undoLabel: undoLabel, guardedBy: guardian)
    }

    /// **`merge_blocks`'s act in any arrangement.** `measure` is what the
    /// caller composed from. The guard re-checks it inside the act's
    /// transaction: both fans' MEMBERSHIP (which road, and which takes pair,
    /// carry or stay) and both SHOWN takes still their block's rendered one —
    /// a shown take that vanished since the read refuses as
    /// `bufferChangedSinceGesture`, never a fallback to another take.
    /// Texts need no check: the ops read them inside that same transaction.
    /// Adjacency, seals and the rest are the ops' own refusals. ONE undo
    /// entry, `undoLabel`.
    public func mergeBlocks(
        _ firstBlockID: String, _ secondBlockID: String, arranging arrangement: MCPMergeArrangement,
        measured measure: MCPMergeMeasure, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPMergeResult {
        let leadingFan = measure.firstFan, trailingFan = measure.secondFan
        let leadingShown = measure.firstShownID, trailingShown = measure.secondShownID
        let measured: WriteGuard = { db in
            try guardian?(db)
            // THE COMPOSITION's premises, re-verified on the act's own rows.
            // A sync apply landing in the window refuses honestly instead of
            // leaving its take behind in silence or pairing takes she was
            // never looking at. An empty side passes through: the op's own
            // typed refusal is the honest diagnosis there (the chain's rule).
            let leadingNow = try liveActiveFan(db, blockID: firstBlockID)
            let trailingNow = try liveActiveFan(db, blockID: secondBlockID)
            guard leadingNow.map(\.id) == leadingFan.map(\.id),
                  trailingNow.map(\.id) == trailingFan.map(\.id),
                  (try? renderedVariant(db, blockID: firstBlockID))?.id == leadingShown,
                  (try? renderedVariant(db, blockID: secondBlockID))?.id == trailingShown
            else { throw OperationError.bufferChangedSinceGesture(variantID: leadingShown ?? firstBlockID) }
        }
        let takes = (leadingFan + trailingFan).map(\.id)
        switch arrangement {
        case .everyTake where leadingFan.count <= 1 && trailingFan.count <= 1, .shownOnly:
            let result = try registeringUndo(as: undoLabel) {
                try merge(firstBlockID, secondBlockID, guardedBy: measured)
            }
            let shown = Set([leadingShown, trailingShown].compactMap { $0 })
            return MCPMergeResult(
                blockID: result.block.id, carried: 0, paired: 1,
                stayedBehind: takes.filter { !shown.contains($0) }.count)
        case .everyTake:
            guard let composition = CarryAllMerge.compose(
                leadingDisplayedID: leadingShown, leadingFan: leadingFan,
                trailingDisplayedID: trailingShown, trailingFan: trailingFan)
            else { throw OperationError.bufferChangedSinceGesture(variantID: leadingShown ?? firstBlockID) }
            let result = try registeringUndo(as: undoLabel) {
                try mergeCeremony(
                    firstBlockID, secondBlockID, pairings: [composition.pairing],
                    carries: composition.carries, guardedBy: measured)
            }
            return MCPMergeResult(
                blockID: result.block.id, carried: composition.carries.count, paired: 1, stayedBehind: 0)
        case .byHand(let pairings, let carries):
            let result = try registeringUndo(as: undoLabel) {
                try mergeCeremony(
                    firstBlockID, secondBlockID, pairings: pairings, carries: carries, guardedBy: measured)
            }
            let named = Set(pairings.flatMap { [$0.firstVariantID, $0.secondVariantID] } + carries)
            return MCPMergeResult(
                blockID: result.block.id, carried: carries.count, paired: pairings.count,
                stayedBehind: takes.filter { !named.contains($0) }.count)
        }
    }

    // MARK: - EDIT: a passage made its own block, a passage made a new take

    /// What `extractBlock` did.
    public struct MCPExtractResult: Equatable, Sendable {
        /// The fresh block holding the passage, and its one take.
        public let blockID: String
        public let takeID: String
        /// True when the passage was the take's START — its block stands
        /// before the source; false: the take's END, its block after.
        public let placedBefore: Bool
        /// The source block's other live active takes: each keeps its own
        /// copy of the passage (only the shown take is cut).
        public let otherTakesUntouched: Int
    }

    /// **`extract_block`'s act — her Extract** (`extract`): a passage at the
    /// start or the end of the block's SHOWN take leaves that take and becomes
    /// a block of its own beside it, linked in lineage; the source keeps its
    /// identity and every other take. `span` is UTF-16 offsets into
    /// `shownTakeID`'s text, which the caller measured as `expectedText`: the
    /// guard re-checks inside the act's transaction that the measured take is
    /// still this block's RENDERED take and still reads exactly that text
    /// (the `expectedText` class — anything moved refuses as
    /// `bufferChangedSinceGesture`, never a cut in a place nobody chose). The
    /// op's own refusals ride (a sealed note, a locked or archived shown
    /// take, a span that is not a clean start or end). ONE undo entry,
    /// `undoLabel`.
    public func extractBlock(
        _ blockID: String, span: Range<Int>, shownTakeID: String, expectedText: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> MCPExtractResult {
        let others = LockIsolated(0)
        let measured: WriteGuard = { db in
            try guardian?(db)
            guard let shown = try? renderedVariant(db, blockID: blockID),
                  shown.id == shownTakeID, shown.workingText == expectedText
            else { throw OperationError.bufferChangedSinceGesture(variantID: shownTakeID) }
            // Counted on the act's own rows, beside the cut they survive.
            let count = try liveActiveFan(db, blockID: blockID).filter { $0.id != shownTakeID }.count
            others.setValue(count)
        }
        let result = try registeringUndo(as: undoLabel) {
            try extract(blockID, span: span, guardedBy: measured)
        }
        return MCPExtractResult(
            blockID: result.block.id, takeID: result.variant.id,
            placedBefore: BoundarySnapping.extractableSpan(span, in: expectedText) == .prefix,
            otherTakesUntouched: others.value)
    }

    /// **`move_span_to_take`'s act — her "Move into a New Take"**
    /// (`moveSpanToNewTake`): the quiet savepoint of the take, the span
    /// leaving it exactly as given, a new take on the same block holding it
    /// (the fan's end, never chosen, unlabelled). `expectedText` is the text
    /// the caller measured `span` in, re-checked inside the act's transaction
    /// by the op itself (`bufferChangedSinceGesture`); `guardedBy` runs first
    /// there. ONE undo entry, `undoLabel`.
    @discardableResult
    public func moveSpanToNewTakeForClient(
        _ takeID: String, span: Range<Int>, expectedText: String,
        undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> SpanToTakeResult {
        try registeringUndo(as: undoLabel) {
            try moveSpanToNewTake(from: takeID, span: span, expectedText: expectedText, guardedBy: guardian)
        }
    }

    // MARK: - EDIT: takes made blocks

    /// **`take_to_block`'s act with a take — her Move Take into a Block Below**
    /// (`takeToBlockBelow`): a copy of the take becomes a block of its own
    /// right below its block, and the take is archived there with its
    /// commits, label and lock. The block is read here only to name the op: a
    /// take's block never changes after its insert, and the op re-checks it
    /// inside its transaction, where `guardedBy` runs first. The op reads
    /// everything it acts on in that transaction — the wire measured nothing
    /// before it — so the grant guard is the whole guard. ONE undo entry,
    /// `undoLabel`.
    @discardableResult
    public func takeToBlockForClient(
        _ takeID: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> TakeToBlockResult {
        let blockID = try database.read { db in
            try String.fetchOne(db, sql: "SELECT block_id FROM variant WHERE id = ?", arguments: [takeID])
        } ?? ""
        return try registeringUndo(as: undoLabel) {
            try takeToBlockBelow(blockID, variantID: takeID, guardedBy: guardian)
        }
    }

    /// **`take_to_block`'s act with a block — her Turn All Takes into
    /// Blocks** (`takesToBlocks`): every OTHER take with text becomes a block
    /// below it in fan order, each archived on the block, while the take the
    /// block shows stays; blank takes are skipped and counted. The op reads
    /// the fan inside its own transaction, where `guardedBy` runs first. ONE
    /// undo entry, `undoLabel`.
    @discardableResult
    public func takesToBlocksForClient(
        _ blockID: String, undoLabel: String, guardedBy guardian: WriteGuard? = nil
    ) throws -> TakesToBlocksResult {
        try registeringUndo(as: undoLabel) {
            try takesToBlocks(blockID, guardedBy: guardian)
        }
    }

    /// A block's live ACTIVE fan in fan order — read from the STORE (the 13d
    /// discipline: the compositions are authorized by store reads, never a
    /// projection; `Queries.liveActiveFan` is the one read).
    func liveActiveFan(_ db: Database, blockID: String) throws -> [Variant] {
        try Queries.liveActiveFan(db, blockID: blockID)
    }
}
