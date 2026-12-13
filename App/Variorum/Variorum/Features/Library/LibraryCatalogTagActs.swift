//
//  LibraryCatalogTagActs.swift
//  Variorum (Mac)
//
//  **The Library catalog model's TAG ACTS**, extracted from
//  `LibraryCatalogModel.swift` at 13u4 UNIT S2 — `KnownIssuesAndTechDebt`
//  row 50's second mechanical move (the 18h ladder's R2-12 named it:
//  *"the 529-line model's tag acts are its next split"*).
//
//  A MECHANICAL move, byte-identical: not one line of these four bodies
//  changed and no test changed either, which is the parity proof (the 3C
//  pattern). They are the Library's half of the ONE tag road — the walk,
//  the validation and the refusals all live in `Shared/TypedTagPath` and
//  `TagAssignmentViewModel` (13u4 UNIT C1's hoist); what is here is the
//  BATCH semantics this surface adds over them: every post gets its turn,
//  already-tagged is a no-op, and partiality is reported.
//
//  The one line that is NOT a move is `report(_:)` on the model itself:
//  `private(set)` scopes a setter to its declaring FILE, so a split either
//  widens `lastError` to the whole module or names one door for its one
//  other writer. It names the door.
//

import Foundation
import GRDB
import VariorumCore

@MainActor
extension LibraryCatalogModel {
    /// R46: the addable tags surface — apply one tag to MANY posts inline.
    func applyTag(_ tagID: String, to postIDs: [String]) async {
        do {
            try await session.runner.run { ops in
                for postID in postIDs {
                    do {
                        try ops.applyTag(tagID, toPost: postID)
                    } catch OperationError.alreadyTagged {
                        // Batch semantics: already-tagged is a no-op.
                    }
                }
            }
            await refresh()
        } catch {
            report(TagsViewModel.message(error))
        }
    }

    /// 13e E8 — the ADD half of her round-11 ask, through the SHIPPED
    /// type-to-create door (`TagAssignmentViewModel.applyTypedPath`, 13b
    /// 3D's N24 — the same door the context bar's `＋` uses, R6-1). So the
    /// hierarchy walk, the per-segment creation and the
    /// already-applied-is-a-no-op rule are one implementation with one set
    /// of semantics; this surface adds no tag rules of its own.
    ///
    /// The first post's turn creates whatever segments are missing and the
    /// rest find them existing, so a typed path applied to a selection
    /// mints the tag ONCE.
    func applyTypedPath(_ raw: String, to postIDs: [String]) async {
        // Ladder round B (B-2): the batch used to BREAK on the first
        // refusal in Set order — a vanished post's turn silently cost every
        // post after it, and WHICH posts got the tag depended on iteration
        // order. Now: deterministic order, every post gets its turn (the
        // REMOVE sibling's recorded forgiving-batch semantics — tagging is
        // idempotent and re-runnable; contrast the multi-delete door, whose
        // destructive act refuses whole), and partiality is REPORTED. A
        // path-shaped refusal simply fails every turn and reads as itself.
        var failed = 0
        var lastRefusal: String?
        for postID in postIDs.sorted() {
            let door = TagAssignmentViewModel(session: session, postID: postID)
            if await door.applyTypedPath(raw) == nil {
                failed += 1
                lastRefusal = door.lastError
            }
        }
        let report: String?
        if failed == 0 {
            report = nil
        } else if failed == postIDs.count {
            report = lastRefusal
        } else {
            report = "Tagged \(postIDs.count - failed) of \(postIDs.count) notes — "
                + "\(failed) refused (\(lastRefusal ?? "a note may be gone")). "
                + "The tagged ones keep the tag."
        }
        // The refresh AFTER, the report LAST — a successful `search()`
        // clears `lastError`, and the partiality report must survive it.
        await refresh()
        if let report { self.report(report) }
    }

    /// 13e E8 — the REMOVE half (*"see the posts at a high level and remove
    /// / add them"*). Keyed on the TAG the row is showing: it is drawn from
    /// the same rows this reads, and the operations layer refuses anything
    /// that changed underneath (`tagNotApplied` for a tag already taken off,
    /// which batch semantics treat as done rather than as an error — the
    /// `applyTag` mirror).
    func removeTag(_ tagID: String, from postIDs: [String]) async {
        do {
            try await session.runner.run { ops in
                for postID in postIDs {
                    do {
                        try ops.removeTag(tagID, fromPost: postID)
                    } catch OperationError.tagNotApplied {
                        // Batch semantics: already off is a no-op.
                    }
                }
            }
            await refresh()
        } catch {
            report(TagsViewModel.message(error))
        }
    }

    /// The tags carried by the given notes, each once, in path order — the
    /// bulk UNTAG menu's rows (a menu offering a tag nothing selected wears
    /// would be a door that cannot act, P-2).
    func tagsOn(_ postIDs: Set<String>) -> [Tag] {
        var seen: Set<String> = []
        var result: [Tag] = []
        for postID in postIDs.sorted() {
            for tag in postTags[postID] ?? [] where seen.insert(tag.id).inserted {
                result.append(tag)
            }
        }
        return result.sorted { $0.path < $1.path }
    }

    // MARK: - The bulk bar's tag acts, BY PATH (VX-1041 — P-1086-A-12, PROVISIONAL)

    /// **The bulk Tag menu's rows** — each PATH once: in the All Wings Library
    /// the union of the picked notes' wings' vocabularies (a pick that spans
    /// wings is offered every path any of them has; the standing wing's read
    /// live, `vocabulary(ofWing:standing:)`), in path order; on a one-wing
    /// listing the standing wing's vocabulary as it is (`standing`). A row
    /// stands for its path: its id is one of that path's tags, and the act
    /// reads the path (`applyTagPath`).
    func bulkTagOffers(_ postIDs: Set<String>, standing: [Tag]) -> [Tag] {
        guard listedSpan.isAllWings else { return standing }
        let wings = Set(postIDs.compactMap { noteIndex[$0].flatMap { noteHits[$0].wingID } })
        var byPath: [String: Tag] = [:]
        for wing in wings.sorted() {
            for tag in vocabulary(ofWing: wing, standing: standing) ?? [] where byPath[tag.path] == nil {
                byPath[tag.path] = tag
            }
        }
        return byPath.values.sorted { $0.path < $1.path }
    }

    /// **The bulk Untag menu's rows** — each worn PATH once (two wings' tags of
    /// one path are one row), in path order.
    func bulkWornOffers(_ postIDs: Set<String>) -> [Tag] {
        var seen: Set<String> = []
        return tagsOn(postIDs).filter { seen.insert($0.path).inserted }
    }

    /// **Tag the pick by PATH** — each note gets ITS OWN wing's tag of `path`
    /// through the one application road (living books hear it); a note whose
    /// wing has no tag of that path is left as it is, and nothing is minted.
    /// Every note gets its turn in id order — one note's refusal never stops
    /// the rest — and the act's one line says how many were tagged of how
    /// many and which wings have no such tag. The truth is read at the act:
    /// each note's wing as surfaces read it, that wing's tag of the path.
    func applyTagPath(_ path: String, to postIDs: [String]) async {
        do {
            let plan = try await session.database.read { db in
                try BulkTagPlan.read(db, path: path, postIDs: postIDs.sorted(), home: WingWords.home)
            }
            let turns = plan.turns
            let outcome = try await session.runner.run { ops -> BulkTagOutcome in
                var outcome = BulkTagOutcome()
                for turn in turns {
                    do {
                        try ops.applyTag(turn.tagID, toPost: turn.postID)
                    } catch OperationError.alreadyTagged {
                        // Batch semantics: already-tagged is a no-op.
                    } catch {
                        outcome.refused += 1
                        outcome.lastRefusal = error
                    }
                }
                return outcome
            }
            await refresh()
            if let line = LibraryCopy.bulkTagged(
                tagged: turns.count - outcome.refused, of: plan.notes, path: path,
                wingsWithout: plan.wingsWithout,
                refusal: outcome.lastRefusal.map(TagsViewModel.message)) {
                report(line)
            }
        } catch {
            report(TagsViewModel.message(error))
        }
    }

    /// **Untag the pick by PATH** — each note's own tag of `path` taken off
    /// (read at the act); a note not wearing it is left as it is; every note
    /// gets its turn.
    func removeTagPath(_ path: String, from postIDs: [String]) async {
        do {
            let worn = try await session.database.read { db in
                try TagChips.load(db, postIDs: postIDs.sorted())
            }
            let turns = postIDs.sorted().compactMap { postID in
                worn[postID]?.first { $0.path == path }.map { BulkTagPlan.Turn(postID: postID, tagID: $0.id) }
            }
            let outcome = try await session.runner.run { ops -> BulkTagOutcome in
                var outcome = BulkTagOutcome()
                for turn in turns {
                    do {
                        try ops.removeTag(turn.tagID, fromPost: turn.postID)
                    } catch OperationError.tagNotApplied {
                        // Batch semantics: already off is a no-op.
                    } catch {
                        outcome.refused += 1
                        outcome.lastRefusal = error
                    }
                }
                return outcome
            }
            await refresh()
            if let refusal = outcome.lastRefusal {
                report(TagsViewModel.message(refusal))
            }
        } catch {
            report(TagsViewModel.message(error))
        }
    }
}

/// **What a bulk tag by path will do, read at the act** (P-1086-A-12): each
/// picked note's own wing's tag of the path, and the wings that have none.
nonisolated struct BulkTagPlan: Sendable {
    nonisolated struct Turn: Sendable, Equatable {
        let postID: String
        let tagID: String
    }
    var turns: [Turn] = []
    /// The names of the picked notes' wings that have no tag of the path.
    var wingsWithout: [String] = []
    /// The picked notes still live — what the act's line counts "of".
    var notes = 0

    /// One read, ∝ the pick and its wings' vocabularies. A note gone since the
    /// pick (deleted, or no longer in the store) takes no turn and is not
    /// counted.
    static func read(_ db: Database, path: String, postIDs: [String], home: String) throws -> BulkTagPlan {
        var plan = BulkTagPlan()
        var tagOf: [String: String?] = [:]
        var without: [String] = []
        for postID in postIDs {
            guard try Bool.fetchOne(
                    db, sql: "SELECT deleted_at IS NULL FROM container WHERE id = ?", arguments: [postID]) == true,
                  let wing = try Queries.effectiveWing(db, ofPost: postID)
            else { continue }
            plan.notes += 1
            if tagOf[wing] == nil {
                tagOf[wing] = .some(try Queries.allTags(db, wingID: wing).first { $0.path == path }?.id)
            }
            if let tagID = tagOf[wing] ?? nil {
                plan.turns.append(Turn(postID: postID, tagID: tagID))
            } else if !without.contains(wing) {
                without.append(wing)
            }
        }
        plan.wingsWithout = try without.map { try Queries.wingName(db, id: $0, home: home) ?? home }
        return plan
    }
}

/// The writes' tally (returned from the runner — the refusal's words are made
/// on the main actor).
nonisolated struct BulkTagOutcome: Sendable {
    var refused = 0
    var lastRefusal: (any Error)?
}
