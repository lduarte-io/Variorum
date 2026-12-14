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
//  The delete is ONE structural-undo entry, "Delete Tag" (⌥⌘Z on the Mac, the
//  note ⋯ sheet's undo on the phone: the same session stack), so the confirm
//  names the consequence and then that road (VX-399), its words built from
//  the operation's own undo label so the two can never drift.
//
//  Beside the tag, the delete removes what can never match again and names
//  the books that stop collecting (`Queries.tagDeletionPlan`); the confirm
//  lists them over the plan the door read — the Mac in full, the phone in
//  shorter words — and with nothing beside the tag it reads exactly as the
//  two-arm sentence alone (notes/plans/vx-1323/design.md section 11).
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

    /// The confirm's message with nothing beside the tag to name — the
    /// CONSEQUENCE named, never a platform, then the road back. Two arms: a
    /// leaf tag, and a tag carrying a subtree.
    static func consequence(name: String, subtreeCount: Int) -> String {
        tagSentence(name: name, subtreeCount: subtreeCount) + " " + undoLine
    }

    /// What the delete does to the tag and to the notes wearing it.
    static func tagSentence(name: String, subtreeCount: Int) -> String {
        if subtreeCount == 0 {
            return "Deleting “\(name)” takes it off every note that wears it."
        }
        let word = subtreeCount == 1 ? "sub-tag" : "sub-tags"
        return "Deleting “\(name)” also deletes its \(subtreeCount) \(word) — "
            + "every note wearing any of them loses those tags."
    }

    /// **The road back** (VX-399): the undo door's title for the delete's one
    /// entry, built from `Operations.deleteTagUndoLabel` — "Undo Delete Tag",
    /// what the Mac's Edit menu and the phone's undo row both say.
    static let undoLine = "You can undo this with \(undoDoor)."

    /// The road back when more than the tag goes: the same one entry returns
    /// all of it, inside the session (structural undo is session-scoped).
    static let undoAllLine = "One \(undoDoor) puts all of it back while the app stays open."

    private static let undoDoor = StructuralUndoCopy.undoDoorTitle(Operations.deleteTagUndoLabel)

    // MARK: - Over the plan (what goes with the tag, and whom it stops)

    typealias Facts = Queries.TagDeletionPlan.ReadingFacts

    /// The plan names something the confirm says: a lane, a gathering, a
    /// tagging-list entry or a book that stops collecting. A stored group-by
    /// the delete clears is not named: no door sets one, and where a page
    /// draws it (a reading with no chapters and no lanes) its headings simply
    /// go (`notes/plans/vx-1323-execution-plan.md` §9).
    static func namesMore(_ plan: Queries.TagDeletionPlan) -> Bool {
        !plan.lanes.isEmpty || !plan.gatheringsToTrash.isEmpty
            || !plan.taggingListEntries.isEmpty || !plan.stoppingBooks.isEmpty
    }

    /// **The Mac's confirm over the plan the door read.** The tag's sentence;
    /// then, one line each, the lanes that go (by gathering), the gatherings
    /// that go to the Trash, the books whose new notes stop being tagged with
    /// it, the books that keep their notes and stop collecting; then the road
    /// back. It says what goes and whom it stops, never what keeps working.
    /// With nothing more to name it is `consequence(name:subtreeCount:)`,
    /// byte for byte.
    static func consequence(name: String, subtreeCount: Int, plan: Queries.TagDeletionPlan) -> String {
        let more = [
            lanesLine(plan.lanes),
            trashLine(plan.gatheringsToTrash),
            taggingLine(plan.taggingListEntries, pronoun: pronoun(subtreeCount)),
            stoppingLine(plan.stoppingBooks),
        ].compactMap { $0 }
        guard !more.isEmpty else { return consequence(name: name, subtreeCount: subtreeCount) }
        return [
            tagSentence(name: name, subtreeCount: subtreeCount),
            more.joined(separator: "\n"),
            undoAllLine,
        ].joined(separator: "\n\n")
    }

    /// **The phone's confirm over the plan** (R-1186-7): the same facts in
    /// shorter words, one paragraph — lanes by count, one or two readings by
    /// name and more by count. With nothing more to name it is
    /// `consequence(name:subtreeCount:)`, byte for byte.
    static func shortConsequence(name: String, subtreeCount: Int, plan: Queries.TagDeletionPlan) -> String {
        let more = [
            shortLanesLine(plan.lanes),
            shortTrashLine(plan.gatheringsToTrash),
            shortTaggingLine(plan.taggingListEntries, pronoun: pronoun(subtreeCount)),
            shortStoppingLine(plan.stoppingBooks),
        ].compactMap { $0 }
        guard !more.isEmpty else { return consequence(name: name, subtreeCount: subtreeCount) }
        return ([tagSentence(name: name, subtreeCount: subtreeCount)] + more + [undoAllLine])
            .joined(separator: " ")
    }

    // MARK: The Mac's lines

    /// "It also removes the lane “walk” from “week”." — lanes grouped by
    /// gathering in the plan's order; a gathering's lanes one or two by name,
    /// more by count; the gatherings two by name, more by count.
    static func lanesLine(_ lanes: [Queries.TagDeletionPlan.Lane]) -> String? {
        let clauses = lanesByGathering(lanes).map { gathering, headings -> String in
            let from = " from " + named(gathering)
            switch headings.count {
            case 1: return "the lane " + quoted(headings[0]) + from
            case 2: return "the lanes " + quoted(headings[0]) + " and " + quoted(headings[1]) + from
            default: return "\(headings.count) lanes" + from
            }
        }
        guard !clauses.isEmpty else { return nil }
        return "It also removes "
            + twoByName(clauses, joiner: "and") { "lanes from \($0) more \($0 == 1 ? "gathering" : "gatherings")" }
            + "."
    }

    /// "The gathering “walks” goes to the Trash for 30 days." — the Trash and
    /// its clock named, as every container-scale delete confirms.
    static func trashLine(_ gatherings: [Facts]) -> String? {
        let gatherings = distinct(gatherings)
        guard !gatherings.isEmpty else { return nil }
        let clock = " to the \(RecoveryCopy.trashSection) for \(TrashWindow.days) days."
        if gatherings.count == 1 { return "The gathering \(named(gatherings[0])) goes" + clock }
        return "The gatherings " + twoByName(gatherings.map(named), joiner: "and") { "\($0) more" } + " go" + clock
    }

    /// "Notes written in “notebook” will no longer be tagged with it." — the
    /// book settings' own words ("Notes written here are tagged:"), each
    /// reading once.
    static func taggingLine(_ entries: [Queries.TagDeletionPlan.Entry], pronoun: String) -> String? {
        let books = distinct(entries.map(\.reading))
        guard !books.isEmpty else { return nil }
        return "Notes written in "
            + twoByName(books.map(named), joiner: "or") { "\($0) more \($0 == 1 ? "book" : "books")" }
            + " will no longer be tagged with \(pronoun)."
    }

    /// "The book “walk book” keeps its notes and stops collecting new ones."
    /// (R-1186-4: the confirm names the book.)
    static func stoppingLine(_ books: [Facts]) -> String? {
        let books = distinct(books)
        guard !books.isEmpty else { return nil }
        if books.count == 1 {
            return "The book \(named(books[0])) keeps its notes and stops collecting new ones."
        }
        return "The books " + twoByName(books.map(named), joiner: "and") { "\($0) more" }
            + " keep their notes and stop collecting new ones."
    }

    // MARK: The phone's lines

    /// "Also removes a lane." / "Also removes 2 lanes." — the shorter form
    /// counts the lanes rather than naming them (R-1186-7).
    static func shortLanesLine(_ lanes: [Queries.TagDeletionPlan.Lane]) -> String? {
        switch lanes.count {
        case 0: nil
        case 1: "Also removes a lane."
        default: "Also removes \(lanes.count) lanes."
        }
    }

    /// "The gathering “walks” goes to the Trash for 30 days." — past two, "3
    /// gatherings go to the Trash for 30 days." Shorter than the Mac's, never
    /// without the clock: every deletion door names the Trash and its clock.
    static func shortTrashLine(_ gatherings: [Facts]) -> String? {
        let gatherings = distinct(gatherings)
        let trash = " to the \(RecoveryCopy.trashSection) for \(TrashWindow.days) days."
        switch gatherings.count {
        case 0: return nil
        case 1: return "The gathering \(named(gatherings[0])) goes" + trash
        case 2: return "The gatherings \(named(gatherings[0])) and \(named(gatherings[1])) go" + trash
        default: return "\(gatherings.count) gatherings go" + trash
        }
    }

    /// "“notebook” stops tagging new notes with it." — past two, "3 books
    /// stop tagging new notes with it."
    static func shortTaggingLine(_ entries: [Queries.TagDeletionPlan.Entry], pronoun: String) -> String? {
        let books = distinct(entries.map(\.reading))
        let tail = " tagging new notes with \(pronoun)."
        switch books.count {
        case 0: return nil
        case 1: return named(books[0]) + " stops" + tail
        case 2: return named(books[0]) + " and " + named(books[1]) + " stop" + tail
        default: return "\(books.count) books stop" + tail
        }
    }

    /// "The book “walk book” stops collecting." — past two, "3 books stop
    /// collecting."
    static func shortStoppingLine(_ books: [Facts]) -> String? {
        let books = distinct(books)
        switch books.count {
        case 0: return nil
        case 1: return "The book \(named(books[0])) stops collecting."
        case 2: return "The books \(named(books[0])) and \(named(books[1])) stop collecting."
        default: return "\(books.count) books stop collecting."
        }
    }

    // MARK: Pieces both forms and the Mac's receipt share

    /// A reading as the confirm names it: its name in quotes, "(archived)"
    /// when it is archived (out of view, so she can find it).
    static func named(_ reading: Facts) -> String {
        quoted(reading.name) + (reading.isArchived ? " (archived)" : "")
    }

    /// What "it" is once the tag goes: the tag, or the tag and its sub-tags.
    static func pronoun(_ subtreeCount: Int) -> String {
        subtreeCount == 0 ? "it" : "them"
    }

    /// Each reading once, in first-appearance order (a tagging list naming
    /// the tag and a sub-tag is two plan entries on one book).
    static func distinct(_ readings: [Facts]) -> [Facts] {
        var seen: Set<String> = []
        return readings.filter { seen.insert($0.id).inserted }
    }

    /// Two by name, more by count: "a", "a and b", "a, b and 3 more".
    static func twoByName(_ items: [String], joiner: String, more: (Int) -> String) -> String {
        switch items.count {
        case 0: ""
        case 1: items[0]
        case 2: "\(items[0]) \(joiner) \(items[1])"
        default: "\(items[0]), \(items[1]) \(joiner) \(more(items.count - 2))"
        }
    }

    private static func quoted(_ text: String) -> String { "“\(text)”" }

    /// The plan's lanes grouped by gathering, the gatherings in first-
    /// appearance order, each group's headings in the plan's order.
    private static func lanesByGathering(
        _ lanes: [Queries.TagDeletionPlan.Lane]
    ) -> [(Facts, [String])] {
        var order: [Facts] = []
        var headings: [String: [String]] = [:]
        for lane in lanes {
            if headings[lane.gathering.id] == nil { order.append(lane.gathering) }
            headings[lane.gathering.id, default: []].append(lane.heading)
        }
        return order.map { ($0, headings[$0.id] ?? []) }
    }
}
