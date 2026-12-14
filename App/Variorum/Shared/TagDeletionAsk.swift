//
//  TagDeletionAsk.swift
//  Variorum — SHARED (both platforms)
//
//  What a tag-delete door reads when she presses it, and holds while its one
//  confirm is up: the tag as it stands, the live tags under it, and the plan
//  of what the delete would write beside them (`Queries.tagDeletionPlan`).
//  The confirm draws its words from this value and the act is handed its
//  plan; nothing reads the plan again between the two but the operation
//  itself, which writes only what is in both (notes/plans/vx-1323/design.md
//  D-4).
//

import Foundation
import GRDB
import VariorumCore

nonisolated extension TagDeletion {
    /// One ask to delete a tag, read in one read.
    nonisolated struct Ask: Identifiable, Equatable, Sendable {
        let tagID: String
        /// The tag's name when the ask was read.
        let name: String
        /// How many live tags sit under it (the subtree the delete takes).
        let subtreeCount: Int
        /// What the delete would write beside the tags, and the books it
        /// would name — the confirm's words and the act's confirm.
        let plan: Queries.TagDeletionPlan

        var id: String { tagID }
    }

    /// **The read behind both platforms' delete doors.** A tag that is no
    /// longer live refuses `tagNotFound`, so the door presents nothing and
    /// says so. `now` places the Trash's window for the plan.
    static func ask(_ db: Database, tagID: String, now: Date) throws -> Ask {
        let subtree = try Queries.tagSubtree(db, rootID: tagID)
        guard let tag = subtree.first(where: { $0.id == tagID }) else {
            throw OperationError.tagNotFound(id: tagID)
        }
        return Ask(
            tagID: tagID, name: tag.name, subtreeCount: subtree.count - 1,
            plan: try Queries.tagDeletionPlan(db, tagID: tagID, now: now))
    }

    /// The Mac's confirm for this ask.
    static func consequence(_ ask: Ask) -> String {
        consequence(name: ask.name, subtreeCount: ask.subtreeCount, plan: ask.plan)
    }

    /// The phone's confirm for this ask.
    static func shortConsequence(_ ask: Ask) -> String {
        shortConsequence(name: ask.name, subtreeCount: ask.subtreeCount, plan: ask.plan)
    }
}
