//
//  WorkingCopyExportCopy.swift
//  Variorum (Mac)
//
//  Every word Export Working Copy… says: its door, its sheet and its own
//  refusal. The receipt and a failed write are `NoteExport`'s. Pure, so each
//  sentence is pinned without a window.
//
//  PROVISIONAL, all of it, as drawn in
//  `notes/plans/vx-24/sitting-2-the-screens.html` §1 and §2.
//

import Foundation
import VariorumCore

nonisolated enum WorkingCopyExportCopy {
    // MARK: - The door

    static let verb = "Export Working Copy\u{2026}"
    static let unavailableNote =
        "Export Working Copy writes the note you have open to a file \u{2014} open one first."
    /// Something already stands over Write's take panel, so the sheet has
    /// nowhere to open.
    static let somethingOverTheTakes =
        "Export Working Copy opens over this block\u{2019}s takes, and something is open there already "
        + "\u{2014} close that first."
    static let alreadyOpen = "Export Working Copy is already open in this window."
    /// The note could not be made into a file: a fault, named without a word of
    /// the note.
    static let couldNotMake =
        "Couldn\u{2019}t make the working copy \u{2014} something in this note can\u{2019}t be written to a file. "
        + "The note is unchanged."

    // MARK: - The sheet

    static let title = "Export a working copy"
    static func lead(noteTitle: String) -> String {
        "\u{201C}\(noteTitle)\u{201D}, whole, for someone to open in their own Variorum and keep working on."
    }

    static let alwaysHeader = "Always in the file"
    static func always(lenses: Int) -> String {
        listed([
            "Every block in order", "every take, blank ones too, with its label", "which take is chosen",
            count(lenses, "Lens", "Lenses"), "block names, callouts and locks", "the title, tags and date",
            "links to web pages",
        ])
    }

    static let choiceHeader = "Your choice"
    static let commentsTick = "Comments"
    static let historyTick = "History"
    static let nothingToAdd = "nothing to add"

    /// What the Comments tick adds, the History tick standing as given.
    static func comments(_ counts: VariorumFile.Note.Counts, withHistory: Bool) -> String {
        let said = [
            count(counts.comments, "comment", "comments"),
            counts.hasFloatingNotes ? "the note\u{2019}s floating notes" : nil,
        ].compactMap(\.self)
        if !said.isEmpty { return said.joined(separator: " and ") }
        return counts.commentsAddSomething(withHistory: withHistory)
            ? "only on earlier blocks and in saved Versions" : nothingToAdd
    }

    /// What the History tick adds. Where nothing it counts is there and two
    /// blocks are still linked, as a cut in place leaves them, it says that.
    static func history(_ counts: VariorumFile.Note.Counts) -> String {
        let said = listed([
            count(counts.commits, "commit", "commits"),
            count(counts.archivedTakes, "archived take", "archived takes"),
            count(counts.earlierBlocks, "earlier block", "earlier blocks"),
            count(counts.versions, "saved Version", "saved Versions"),
        ])
        if !said.isEmpty { return said }
        return counts.historyAddsSomething ? "which of its blocks came from which" : nothingToAdd
    }

    static let historyIs =
        "History is earlier wording. A sentence you deleted is still in its take\u{2019}s commits, and a paragraph "
        + "you deleted is still in any saved Version from before. Untick History to send the note only as it "
        + "stands now."
    static let otherLibraryThins =
        "The library that opens this file thins old automatic commits by its own setting."

    static let neverHeader = "Never in the file"
    static let never = listed([
        "Anything in the Trash", "links to other notes", "the book and wing it sits in", "files on your Mac",
        "stars", "AI sharing and Private marks",
    ])

    static let cancel = "Cancel"
    static let export = "Export\u{2026}"

    // MARK: - Internals

    /// "1 commit", "4 commits"; nil for none, which is left out of its line.
    private static func count(_ number: Int, _ one: String, _ several: String) -> String? {
        number == 0 ? nil : "\(number) \(number == 1 ? one : several)"
    }

    private static func listed(_ parts: [String?]) -> String {
        parts.compactMap(\.self).joined(separator: " \u{00B7} ")
    }
}
