import Dependencies
import Foundation
import GRDB

// `editTakesAtomically`: ONE transaction applying per-take text
// replacements across any number of takes and blocks, all or nothing. Its
// contract and its doors are `notes/OperationContracts.md`'s
// `editTakesAtomically` entry.
extension Operations {
    /// One take's replacement: the whole new buffer text plus this edit's
    /// churn cost (inserted + deleted, UTF-16 — AppSpec §10).
    public struct TakeEdit: Equatable, Sendable {
        public let variantID: String
        public let newText: String
        public let charDelta: Int
        /// COMPARE-AND-SET (the edit-during-await guard): when present, the
        /// take's current buffer must equal this or the WHOLE batch refuses
        /// (`bufferChangedSinceGesture`) — a gesture planned against one
        /// surface must never overwrite a newer one.
        public let expectedText: String?

        public init(
            variantID: String, newText: String, charDelta: Int,
            expectedText: String? = nil
        ) {
            self.variantID = variantID
            self.newText = newText
            self.charDelta = charDelta
            self.expectedText = expectedText
        }
    }

    /// Applies every edit in ONE transaction (all-or-nothing — a refusal on
    /// any target leaves every buffer untouched). Guards per target are
    /// exactly `autosave`'s (live + active + unlocked variant, unsealed
    /// post). **Insurance (the quiet-auto-commit doctrine — a commit
    /// insures exactly what an operation is about to make unreachable):**
    /// each take it changes, when dirty against its last commit, is
    /// auto-committed FIRST, so text removed from an UNSEEN take stays one
    /// restore away beyond the session. Registers ONE structural-undo entry
    /// restoring the pre-image texts (none when no buffer changed);
    /// churn/touch flow per block like any text edit.
    @discardableResult
    public func editTakesAtomically(_ edits: [TakeEdit], undoLabel: String) throws -> Int {
        guard !edits.isEmpty else { return 0 }
        let preImages: [TextPreImage] = try database.write { db in
            var pre: [TextPreImage] = []
            let now = date.now
            for edit in edits.sorted(by: { $0.variantID < $1.variantID }) {
                var variant = try editableVariant(db, edit.variantID)
                if let expected = edit.expectedText, variant.workingText != expected {
                    throw OperationError.bufferChangedSinceGesture(variantID: edit.variantID)
                }
                // VX-357: the new text with U+0000 removed (`StoredText`) —
                // the no-op check, the row and the entry's pre-image read what
                // is stored; `expectedText` compares with the stored buffer.
                let newText = StoredText.stripped(edit.newText)
                guard variant.workingText != newText else { continue }
                if try isDirty(db, variant) {
                    _ = try insertCommit(db, variant: variant, kind: .auto, message: nil, now: now)
                }
                pre.append(TextPreImage(
                    variantID: variant.id,
                    text: variant.workingText,
                    postOpText: newText))
                variant.workingText = newText
                variant.updatedAt = now
                try variant.update(db)
                try registerTextChange(
                    db, blockID: variant.blockId, charDelta: edit.charDelta,
                    forceMajorRevision: false, now: now)
            }
            return pre
        }
        guard !preImages.isEmpty else { return 0 }
        // The redo reads the same pre-images' other field (each buffer back
        // to its post-edit text); `insuring` carries the buffers this undo
        // would restore, as data, so the warning can be asked before the act.
        registerStructuralEntry(
            label: undoLabel,
            restoringTexts: preImages,
            insuring: preImages)
        return preImages.count
    }
}
