//
//  WingsPaneCopy.swift
//  Variorum (Mac)
//
//  Every word Settings ▸ Wings says (VX-1088). The frame's own sentences
//  where it has them (`notes/plans/vx-1036/mockup-3-round-2.html`, frame 7);
//  PROVISIONAL as a set (P-1086-B2-1, `notes/plans/vx-1086/batch-2-record.md`).
//

import Foundation
import VariorumCore

nonisolated enum WingsPaneCopy {
    // MARK: - The pane

    /// The pane's line under its title (the header's two lines hold it in
    /// either voice; the frame's second sentence opens the body).
    static let blurb = "Each wing is a separate library."
    /// The body's opening line (the frame's).
    static let intro = "Drag to set their order \u{2014} the switcher\u{2019}s, \u{2318}1\u{2013}\u{2318}9\u{2019}s "
        + "and the cycling\u{2019}s \u{2014} give each a colour, and choose which take part in all wings "
        + "and in Starred."

    // MARK: - The Starred choice

    static let starredTitle = "Starred in the sidebar shows"
    static func starredOption(_ scope: StarredScope) -> String {
        switch scope {
        case .wing: "This wing"
        case .all: "All wings"
        }
    }
    static let starredLine = "A star from another wing wears its wing\u{2019}s colour. These choices are "
        + "the library\u{2019}s, on every device."

    // MARK: - A wing's card

    static let allWingsTitle = "Take part in all-wings search"
    static let allStarredTitle = "Show in all-wings Starred"
    /// The (i) beside the first switch (R-1036-36: one switch decides both).
    static let allWingsExplainer = "The same switch decides whether this wing is in the All Wings Library."
    static let explainerLabel = "About this switch"

    /// What a wing holds — the delete ask's own read, in its words.
    static func holds(_ contents: Queries.WingContents) -> String {
        contents.isEmpty ? "Empty" : WingWords.contents(contents)
    }

    /// The ⌘-number a wing's place gives it — places 1 to 9 only.
    static func chord(place index: Int) -> String? {
        index < 9 ? "\u{2318}\(index + 1)" : nil
    }

    /// The card's door words (the wing is the card's, so the noun is left
    /// off; the registry's verbs are their accessibility labels).
    static let renameLabel = "Rename\u{2026}"
    static let moveEverythingLabel = "Move Everything\u{2026}"
    static let deleteLabel = "Delete\u{2026}"
    static let newWingLabel = "New Wing\u{2026}"

    /// The keyboard road of the drag.
    static let moveUp = "Move Up"
    static let moveDown = "Move Down"
    /// The grip's hover.
    static let gripHelp = "Drag to move this wing in the order"

    // MARK: - The colour

    static func colourTitle(name: String) -> String {
        "Colour for \u{201C}\(name)\u{201D}"
    }

    /// The swatch's hover: what the wing wears, and whether it is its default.
    static func colourHelp(name: String, chosen: TagColorChoice?, wears: TagColorChoice) -> String {
        guard chosen != nil else {
            return "\u{201C}\(name)\u{201D} wears \(TagManagerCopy.colourDescription(wears)), its default "
                + "\u{2014} choose a colour"
        }
        return "\u{201C}\(name)\u{201D} is \(TagManagerCopy.colourDescription(wears)) \u{2014} choose "
            + "another colour, or none for its default"
    }

    /// The swatch's accessibility value.
    static func colourValue(chosen: TagColorChoice?, wears: TagColorChoice) -> String {
        let said = TagManagerCopy.colourDescription(wears)
        return chosen == nil ? "\(said), its default" : said
    }

    /// The popover's none cell's hover.
    static func noneHelp(default color: TagColorChoice) -> String {
        "No colour chosen \u{2014} the wing wears its default, \(TagManagerCopy.colourDescription(color))"
    }

    // MARK: - The registry's verbs and the acts' home

    static let reorderVerb = "Move Wing"
    static let colourVerb = "Choose Colour\u{2026}"
    static let allWingsVerb = "Take Part in All Wings"
    static let allStarredVerb = "Show in All-Wings Starred"
    static let starredScopeVerb = "Choose What Starred Shows"
    static let home = "A wing\u{2019}s order, colour and switches are set in Settings \u{25B8} Wings."
}
