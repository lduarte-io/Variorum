//
//  TagDeletionCopy.swift
//  Variorum — SHARED (both platforms)
//
//  **THE TAG-DELETE CONFIRM'S WORDS, HOISTED** (VX-221, 2026-10-13 — the run
//  record `notes/plans/fixes/vx-214-settings-launch-polish.md`, BATCH 3; the
//  13u4 UNIT C1 `TypedTagPath` precedent).
//
//  The phone's tag manager has confirmed this act since the parity round
//  (C3) with the consequence named; the Mac deleted on one click from a
//  context row. VX-221 gives the Mac a visible delete door and ONE confirm for
//  both of its doors — and the Mac ADOPTS the phone's already-ruled sentence
//  rather than writing a second one (two copies of one sentence is the
//  forked-brains drift class). `MobileTagsModel` keeps its two pre-move names
//  as forwarders, so no test on either platform moved (the 3C parity pattern
//  — a zero-test-edit run is the proof the hoist moved an address, not a
//  behaviour).
//
//  Why it confirms at all: the confirmation-consistency principle (13j,
//  written at 13l — recoverability × scale): a tag delete takes the whole
//  subtree off every note, and it has no restore road (VX-238).
//
//  The delete is ONE structural-undo entry, "Delete Tag" (VX-247 — ⌥⌘Z on the
//  Mac, the note ⋯ sheet's undo on the phone: the same session stack), so the
//  confirm names the consequence and then that road (VX-399), its words built
//  from the operation's own undo label so the two can never drift.
//

import Foundation
import VariorumCore

nonisolated enum TagDeletion {
    /// The confirm's title — the phone's alert says the same.
    static let confirmTitle = "Delete Tag?"
    /// The confirm's destructive button.
    static let confirmVerb = "Delete"

    /// How many live tags sit UNDER this one (the subtree the delete takes
    /// along) — pure over the listed taxonomy, the same prefix rule the op's
    /// own SQL applies.
    static func subtreeCount(of tag: Tag, in all: [Tag]) -> Int {
        let prefix = tag.path + "/"
        return all.count { $0.path.hasPrefix(prefix) }
    }

    /// The confirm's message — the CONSEQUENCE named, never a platform (the
    /// C3 brief's letter), then the road back. Two arms: a leaf tag, and a
    /// tag carrying a subtree.
    static func consequence(name: String, subtreeCount: Int) -> String {
        if subtreeCount == 0 {
            return "Deleting “\(name)” takes it off every note that wears it. " + undoLine
        }
        let word = subtreeCount == 1 ? "sub-tag" : "sub-tags"
        return "Deleting “\(name)” also deletes its \(subtreeCount) \(word) — "
            + "every note wearing any of them loses those tags. " + undoLine
    }

    /// **The road back** (VX-399): the undo door's title for the delete's one
    /// entry, built from `Operations.deleteTagUndoLabel` — "Undo Delete Tag",
    /// what the Mac's Edit menu and the phone's undo row both say.
    static let undoLine =
        "You can undo this with \(StructuralUndoCopy.undoDoorTitle(Operations.deleteTagUndoLabel))."
}
