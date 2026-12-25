//
//  PublishCopy.swift
//  Variorum (Mac)
//
//  Every word Publish… says: its door, its sheet, what stands in the preview's
//  place when nothing can be published, the ask before a file is replaced, and
//  the receipt. A failed write is `NoteExport`'s. Pure, so each sentence is
//  pinned without a window.
//
//  PROVISIONAL, all of it, as drawn in
//  `notes/plans/vx-24/sitting-2-the-screens.html` §3.
//

import Foundation
import VariorumCore

nonisolated enum PublishCopy {
    // MARK: - The door

    static let verb = "Publish\u{2026}"
    static let unavailableNote =
        "Publish saves the note you have open as a file for readers \u{2014} open one first."
    /// Something already stands over Write's take panel, so the sheet has
    /// nowhere to open.
    static let somethingOverTheTakes =
        "Publish opens over this block\u{2019}s takes, and something is open there already \u{2014} close that first."
    static let alreadyOpen = "Publish is already open in this window."

    // MARK: - The sheet's head and foot

    static func title(noteTitle: String) -> String { "Publish \u{201C}\(noteTitle)\u{201D}" }
    static let lead =
        "Saves a file for readers. Nothing is uploaded. Readers can change any passage to any take you leave ticked."

    static let pageTick = "Also save a web page with the reader built in"
    static let pageIs = "Anyone can open it by double-clicking, with no internet. Nothing is uploaded."
    static let pageOffersTheEdition = "The saved page offers \u{201C}Download this edition\u{201D}."
    static let cancel = "Cancel"
    static let publish = "Publish\u{2026}"

    // MARK: - The readings

    static let readingsHeader = "Readings"
    static let readingsAside = "a reader can always return to one"
    static let noteReading = "the note as it reads now"
    static let rename = "rename"
    static let lensReading = "your Lens"
    static let opensHere = "opens here"
    static let renameField = "The name readers see for this reading"
    /// What a reading with nothing to see in its name is called on the sheet.
    static let namelessNoteReading = "no name"
    static func lens(place: Int) -> String { "Lens \(place)" }
    /// Why the reading that opens keeps its tick.
    static let openingHeld =
        "The file opens on this reading, so it stays ticked. Choose another to open on first."
    static let onlyATickedReadingOpens = "Tick this reading to open on it."

    // MARK: - The passages

    static func passage(place: Int) -> String { "Passage \(place)" }
    static func takes(_ number: Int) -> String { count(number, "take", "takes") ?? "no takes" }
    static let oneTakeAlwaysIn = "1 take, always in"
    static let noWords = "no words"
    static let everyTakeIsArchived = "every take archived"
    static let blankTakeStartsUnticked = "a blank take \u{00B7} starts unticked"
    static let blankTake = "a blank take"
    static func label(_ label: String) -> String { "label: \(label)" }
    static let showWhole = "show all of it"
    static let showLess = "show less"
    static let addedSince = "added since you last published"
    /// Why a passage's last tick stays.
    static let lastTickHeld =
        "A passage keeps at least one take ticked. Tick another take of it first."

    static func readBy(_ readings: [String]) -> String { readings.joined(separator: " \u{00B7} ") }
    static let noReading = "no reading picks it"
    static func pickedBy(_ readings: [String]) -> String { "\(named(readings)) picked this" }

    static let remembers =
        "The next time you publish this note, the sheet opens the way you left it, and points out any take added since."

    // MARK: - What an untick does

    /// A reading reads another take than its own. `reads` is the words it reads
    /// there, nil where they are blank.
    static func readsAnother(_ reading: String, pickedIsArchived: Bool, reads: String?) -> String {
        let picked = pickedIsArchived ? "an archived take" : "a take you have unticked"
        let there = reads.map { "read \u{201C}\($0)\u{201D} there" } ?? "leave this passage out"
        return "\(reading) picks \(picked). Published, \(reading) will \(there)."
    }

    /// Said right after `readsAnother`, of the same reading.
    static func thenReadsTheSame(as other: String) -> String {
        "It then reads the same as \(other), and is still published under its own name."
    }

    static func readsTheSame(_ reading: String, as other: String) -> String {
        "\(reading) reads the same as \(other), and is still published under its own name."
    }

    static let blankPassage = "This passage has no words, so it is left out of the file."
    /// The note shows words here all the same: they are an archived take's.
    static let blankPassageShowsArchived =
        "This passage is left out of the file: its takes are blank, and the words the note shows here are an "
        + "archived take\u{2019}s. To publish them, bring that take back first."

    // MARK: - What a reader gets

    static let previewHeader = "What a reader gets"
    static let previewAside = "the reader\u{2019}s own page, showing this file"
    static let preparing = "Preparing the preview\u{2026}"

    static let inHeader = "In the file"
    static func inTheFile(_ inventory: Publishing.Inventory) -> String {
        listed([
            inventory.title == nil ? "No title" : "The title",
            count(inventory.passages.count, "passage", "passages"),
            count(inventory.passages.reduce(0) { $0 + $1.takesIn.count }, "take", "takes"),
            count(inventory.readings.count, "reading", "readings"),
        ])
    }

    /// One callout frame, each part as the file holds it.
    static func callout(_ frame: BlockPresentation, on passage: String) -> String {
        let parts = [frame.kind, frame.color, frame.emoji].compactMap(\.self).filter { !$0.isEmpty }
        return "A callout frame on \(passage): \(parts.joined(separator: ", "))"
    }

    static let outHeader = "Left out"
    /// By count and never by its words. A count of nothing is left off.
    static func leftOut(_ left: Publishing.LeftOut) -> String {
        listed([
            count(left.takes, "take you unticked", "takes you unticked"),
            count(left.blankTakes, "blank take", "blank takes"),
            count(left.readings, "reading", "readings"),
            count(left.comments, "comment", "comments"),
            left.hasFloatingNotes ? "the note\u{2019}s floating notes" : nil,
            count(left.commits, "commit", "commits"),
            count(left.archivedTakes, "archived take", "archived takes"),
            count(left.archivedBlocks + left.leftBehindBlocks, "earlier block", "earlier blocks"),
            count(left.versions, "saved Version", "saved Versions"),
            count(left.tags, "tag", "tags"),
            count(left.blockNames, "block name", "block names"),
            count(left.takeLabels, "take label", "take labels"),
            count(left.references, "link to a web page", "links to web pages"),
            "the book and every other note",
        ])
    }

    // MARK: - Nothing to publish

    /// Why there is nothing to show and nothing to save, in the preview's
    /// place. `passage` names a block as the sheet heads it; `words` is what
    /// the note shows in it.
    static func stop(
        _ stop: Publishing.Stop, lenses: [Publishing.Source], passage: (String) -> String, words: (String) -> String?
    ) -> String {
        switch stop {
        case .refused(let refusal):
            self.refusal(refusal, lenses: lenses, passage: passage, words: words)
        case .nullCharacter:
            "A character in this note can\u{2019}t go into a file. Type the passage it is in again, then publish."
        case .fault(.fileRefused(let failure)):
            failure.pageRefusal
        case .fault(.noPage):
            "This copy of Variorum is missing the reader\u{2019}s page, so there is nothing to show. "
                + "Nothing can be published from it."
        case .fault(.fileNotWritten), .fault(.listDoesNotAgree):
            "Couldn\u{2019}t make a file that agrees with what is ticked here. Nothing can be published until it does; "
                + "the note is unchanged."
        }
    }

    private static func refusal(
        _ refusal: Publishing.Refusal, lenses: [Publishing.Source], passage: (String) -> String,
        words: (String) -> String?
    ) -> String {
        switch refusal {
        case .everyTakeArchived(let blocks):
            let shown = blocks.map { block in words(block).map { "\u{201C}\($0)\u{201D}" } ?? passage(block) }
            return "Every take of \(named(shown)) is archived. "
                + "Bring a take \(blocks.count == 1 ? "" : "of each ")back, then publish."
        case .noTakeTicked(let blocks):
            return "No take is ticked in \(named(blocks.map(passage))). Every passage needs one."
        case .noReadingTicked:
            return "No reading is ticked. Tick the one a reader should get."
        case .openingNotTicked:
            return "The reading the file opens on isn\u{2019}t ticked. Tick it, or choose another to open on."
        case .noteReadingWithoutName:
            return "The note\u{2019}s own reading needs a name readers can see. Rename it, or untick it."
        case .readingWithoutName(let readings):
            let places = readings.compactMap { reading in lenses.firstIndex(of: reading).map { lens(place: $0 + 1) } }
            return "\(named(places)) in the list of readings \(readings.count == 1 ? "has" : "have") no name readers "
                + "can see. Name \(readings.count == 1 ? "it" : "them") in Lenses, or untick \(readings.count == 1 ? "it" : "them")."
        case .nothingToPublish:
            return "This note has no words to publish yet."
        case .notOffered:
            return "Something ticked here is no longer in the note. Close this sheet and choose Publish\u{2026} again."
        }
    }

    // MARK: - Saving

    /// The folder panel's own button.
    static let chooseFolder = "Publish Here"

    /// The ask before anything in the folder is replaced.
    static func alreadyThere(_ names: [String], folder: String) -> String {
        "\(named(names.map { "\u{201C}\($0)\u{201D}" })) \(names.count == 1 ? "is" : "are") already in "
            + "\u{201C}\(folder)\u{201D}."
    }
    static func replacing(_ names: [String]) -> String {
        names.count == 1 ? "Publishing here replaces it." : "Publishing here replaces them."
    }
    static let replace = "Replace"

    /// The receipt names every file it saved.
    static func published(_ names: [String]) -> String {
        "Published \(named(names.map { "\u{201C}\($0)\u{201D}" }))."
    }

    /// The edition is saved and the web page is not: both are said.
    static func pageNotSaved(edition: String, page: String, reason: String) -> String {
        "Published \u{201C}\(edition)\u{201D}, without its web page. "
            + NoteExport.couldNotWrite(fileName: page, reason: reason)
    }

    // MARK: - Internals

    /// "1 take", "4 takes"; nil for none, which is left out of its line.
    private static func count(_ number: Int, _ one: String, _ several: String) -> String? {
        number == 0 ? nil : "\(number) \(number == 1 ? one : several)"
    }

    private static func listed(_ parts: [String?]) -> String {
        parts.compactMap(\.self).joined(separator: " \u{00B7} ")
    }

    /// "A", "A and B", "A, B and C"; past four, the rest by number.
    private static func named(_ names: [String]) -> String {
        guard names.count > 1 else { return names.first ?? "" }
        if names.count > 4 { return names.prefix(3).joined(separator: ", ") + " and \(names.count - 3) more" }
        return names.dropLast().joined(separator: ", ") + " and " + names[names.count - 1]
    }
}
