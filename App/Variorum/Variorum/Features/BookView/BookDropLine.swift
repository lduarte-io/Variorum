//
//  BookDropLine.swift
//  Variorum
//
//  **Where a drag's lit line stands in a book** — the one rule the book's
//  page, its navigator and the Book Panel read (R-1233-18: a line shows
//  exactly where the thing will land, and nothing lights where the drop would
//  change nothing). It reads what is in flight and the target under the
//  cursor, and answers through the book's own planners
//  (`BookStructureModel.postDropOutcome`, `chapterDropTarget`,
//  `chapterLanding`): it decides nothing a drop does, only where its line
//  stands — and whether one stands at all.
//

import Foundation
import VariorumCore

nonisolated enum BookDropLine: Equatable, Sendable {
    /// Above this note's row: the dragged note lands right above it.
    case aboveNote(String)
    /// Just under this chapter's name: a note held over the chapter's heading
    /// lands at the chapter's top, above its first note.
    case underChapterName(String)
    /// At the top of this chapter heading's reach: a chapter lands before it,
    /// and a note landing last in the chapter above lands there too.
    case beforeChapter(String)
    /// After the last chapter: a chapter lands last — before "unfiled" while
    /// it shows (unfiled trails every chapter).
    case afterChapters
    /// After every note: the dragged note leaves every chapter and lands last.
    case bookEnd
    /// Into this chapter (nil: among the notes outside every chapter) where
    /// the book's order places the note — a drop that names no slot (a stamp
    /// order; a chapter holding none of the note's own pin run, an empty one
    /// among them): the chapter's heading wears its line under the name and
    /// its rows a quiet outline, never a line between rows (a laned
    /// gathering's form, where the gathering's order places a moved note).
    /// The same drop lights it whether it is held over the heading or a row.
    case intoChapter(String?)

    /// The target under the cursor.
    enum Hover: Equatable, Sendable {
        /// A note's row (a page card or open note's header, a navigator row,
        /// a panel row).
        case note(String)
        /// A chapter's heading (the page's heading, a navigator or panel
        /// chapter row).
        case chapter(String)
        /// The room after the last row (the end zones; the panel's
        /// "unfiled" row): a chapter lands last there, a note leaves every
        /// chapter.
        case end
    }

    typealias Groups = [(section: ReadingSection?, entries: [Queries.ReadingEntry])]

    /// **The line for `drag` held over `hover`**, nil where nothing lights:
    /// nothing of this book's in flight (a foreign drag, or another window's
    /// drag of this book — its drop is refused, `acceptDrop`); a FINISHED or
    /// SEALED book (`frozen` — every order-changing drop there refuses at the
    /// operation, in words); or a drop that would move nothing (the dragged
    /// note's own slot and the one after it, a note already first in the
    /// chapter under it, a chapter onto itself or the boundary it already
    /// stands at, and a re-place inside the note's own chapter under a stamp
    /// order — `needsManualOrder`, whose drop refuses with its road and moves
    /// nothing, as a laned gathering's in-lane drop speaks its offer and
    /// moves nothing). A note held over a chapter's heading or another
    /// chapter's row lights where its plan lands it, and that chapter whole
    /// where no slot is named (`intoChapter`).
    ///
    /// `entries` is the reading's own order (the unfiled landing reads it:
    /// a note leaving its chapter keeps its place in that order).
    /// `reposition` is `postDropOutcome`'s; `frozen` is the book's finished
    /// or sealed state (`reading.locked`), answered here before any plan is
    /// read.
    static func line(
        carrying drag: BookStructureModel.BookDrag?, over hover: Hover,
        groups: Groups, entries: [Queries.ReadingEntry], sections: [ReadingSection],
        reposition: Bool, frozen: Bool
    ) -> BookDropLine? {
        // A finished or sealed book refuses every order-changing drop under
        // it, so nothing lights — the drop itself still runs and the
        // operation's own refusal (reopen / unseal) speaks, exactly as a
        // finished gathering's lanes light nothing
        // (`notes/plans/vx-1232/batch-4-fixes.md`).
        if frozen { return nil }
        switch drag {
        case nil:
            return nil
        case .chapter(let sectionID)?:
            return chapterLine(sectionID, over: hover, groups: groups, sections: sections)
        case .post(let postID)?:
            return postLine(
                postID, over: hover, groups: groups, entries: entries, reposition: reposition)
        }
    }

    // MARK: A chapter in flight

    private static func chapterLine(
        _ sectionID: String, over hover: Hover, groups: Groups, sections: [ReadingSection]
    ) -> BookDropLine? {
        let before: String?
        switch hover {
        case .note(let postID):
            // A note's row snaps to the nearest chapter boundary.
            before = BookStructureModel.chapterDropTarget(.post(postID), groups: groups)
        case .chapter(let target):
            before = target
        case .end:
            before = nil
        }
        guard let landing = BookStructureModel.chapterLanding(sectionID, before: before, sections: sections)
        else { return nil }
        if case .before(let target) = landing { return .beforeChapter(target) }
        return .afterChapters
    }

    // MARK: A note in flight

    private static func postLine(
        _ postID: String, over hover: Hover, groups: Groups, entries: [Queries.ReadingEntry],
        reposition: Bool
    ) -> BookDropLine? {
        let site: BookStructureModel.PostDropSite = switch hover {
        case .note(let target): .post(target)
        case .chapter(let target): .chapter(target)
        case .end: .unfiled
        }
        let plan: BookStructureModel.PostDropPlan
        // An open book: a frozen one answered first (`line`).
        switch BookStructureModel.postDropOutcome(
            site, dragged: postID, groups: groups, reposition: reposition, frozen: false) {
        case .nothing, .needsManualOrder:
            return nil
        case .plan(let resolved):
            plan = resolved
        }
        guard BookStructureModel.postDropChanges(plan, dragged: postID, groups: groups) else { return nil }
        switch hover {
        case .chapter(let target):
            // Where the plan lands the note, as a card of the chapter would
            // say it: at the chapter's top, under its name; below a run of
            // pinned notes, above its slot; where no slot is named (a stamp
            // order), the chapter whole — one face for one drop.
            guard let landed = landedLine(postID, plan: plan, groups: groups) else {
                return .intoChapter(plan.sectionID)
            }
            let first = groups.first { $0.section?.id == target }?
                .entries.first { $0.postID != postID }?.postID
            return landed == first.map(BookDropLine.aboveNote) ? .underChapterName(target) : landed
        case .note:
            return landedLine(postID, plan: plan, groups: groups) ?? .intoChapter(plan.sectionID)
        case .end:
            return unfiledLine(postID, groups: groups, entries: entries)
        }
    }

    /// The slot an ANCHORED plan gives the note: above the note that will
    /// follow it in its chapter, else the boundary after that chapter. nil —
    /// the plan names no slot (it only changes the chapter; the order places
    /// the note), and the chapter lights whole (`intoChapter`).
    private static func landedLine(
        _ postID: String, plan: BookStructureModel.PostDropPlan, groups: Groups
    ) -> BookDropLine? {
        guard let anchor = plan.anchor,
              let index = groups.firstIndex(where: { $0.section?.id == plan.sectionID })
        else { return nil }
        var ids = groups[index].entries.map(\.postID).filter { $0 != postID }
        let slot: Int
        switch anchor {
        case .before(let target):
            guard let at = ids.firstIndex(of: target) else { return nil }
            slot = at
        case .after(let target):
            guard let at = ids.firstIndex(of: target) else { return nil }
            slot = at + 1
        case .start, .end:
            return nil
        }
        ids.insert(postID, at: slot)
        if slot + 1 < ids.count { return .aboveNote(ids[slot + 1]) }
        return boundary(after: index, groups: groups)
    }

    /// The boundary after group `index`: the next chapter's heading, else the
    /// end of the chapters ("unfiled" follows), else the book's end.
    private static func boundary(after index: Int, groups: Groups) -> BookDropLine {
        guard groups[index].section != nil else { return .bookEnd }
        if let next = groups[(index + 1)...].first(where: { $0.section != nil })?.section {
            return .beforeChapter(next.id)
        }
        return groups[(index + 1)...].contains { $0.section == nil } ? .afterChapters : .bookEnd
    }

    /// A note leaving every chapter keeps its place in the reading's order
    /// among the notes outside every chapter: the line stands above the
    /// unfiled note that will follow it, else at the book's end.
    private static func unfiledLine(
        _ postID: String, groups: Groups, entries: [Queries.ReadingEntry]
    ) -> BookDropLine {
        let unfiled = Set(groups.first { $0.section == nil }?.entries.map(\.postID) ?? [])
        let after = entries.map(\.postID).filter { unfiled.contains($0) || $0 == postID }
        guard let at = after.firstIndex(of: postID), at + 1 < after.count else { return .bookEnd }
        return .aboveNote(after[at + 1])
    }
}

extension BookStructureModel {
    /// **Where a dragged chapter lands, or nil where it would not move**
    /// (R19's no-op rules: onto itself, or onto the boundary it already stands
    /// at). `before` nil is the end of the chapter order. The one home of the
    /// rule the chapter drag (`moveChapter(_:before:)`), the Book Panel's drop
    /// (`BookPanelBrain.dropPlan`) and the lit line (`BookDropLine`) read.
    nonisolated static func chapterLanding(
        _ sectionID: String, before targetID: String?, sections: [ReadingSection]
    ) -> Operations.InsertPosition? {
        guard sectionID != targetID, sections.contains(where: { $0.id == sectionID }) else { return nil }
        if let targetID {
            guard let targetIndex = sections.firstIndex(where: { $0.id == targetID }) else { return nil }
            if targetIndex > 0, sections[targetIndex - 1].id == sectionID { return nil }
            return .before(targetID)
        }
        guard sections.last?.id != sectionID else { return nil }
        return .end
    }

    /// **Whether a post drop's plan changes what the book shows**: the note
    /// joins another chapter, or moves inside its own. A plan that files the
    /// note where it already stands (its own chapter with no anchor, or an
    /// anchor that leaves it in its slot — the note right after it) changes
    /// nothing. A note this book does not hold answers true (its drop is the
    /// operation's to refuse, in words).
    nonisolated static func postDropChanges(
        _ plan: PostDropPlan, dragged postID: String,
        groups: [(section: ReadingSection?, entries: [Queries.ReadingEntry])]
    ) -> Bool {
        guard let group = groups.first(where: { $0.entries.contains { $0.postID == postID } })
        else { return true }
        if plan.sectionID != group.section?.id { return true }
        guard let anchor = plan.anchor else { return false }
        let ids = group.entries.map(\.postID)
        var moved = ids.filter { $0 != postID }
        switch anchor {
        case .before(let target):
            guard let at = moved.firstIndex(of: target) else { return true }
            moved.insert(postID, at: at)
        case .after(let target):
            guard let at = moved.firstIndex(of: target) else { return true }
            moved.insert(postID, at: at + 1)
        case .start, .end:
            return true
        }
        return moved != ids
    }
}
