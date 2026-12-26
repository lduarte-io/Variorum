//
//  MeasuringButton.swift
//  VariorumMobile
//
//  VM-297 — THE FIRST PROBE: a button that makes the note's one small change through the
//  text view's own replace call, which asks the editor nothing. What the change is in each
//  note, the button on the note's row of icon doors, and its lines in the record. This file
//  is compiled into the measuring build only (`MEASURING_BUILD`, the phone target's Debug
//  configuration on the measuring branch).
//
//  The recorder makes the change and puts the caret back (`MeasuringRecorder.changePressed`),
//  since it knows the note's change, its page and whether the visit has made it.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P3's row 1e and P11.)
//

#if MEASURING_BUILD

import SwiftUI
import VariorumCore

// MARK: - The change

nonisolated extension MeasuringSmallChange {
    enum Found: Equatable, Sendable {
        case edit(MeasuringSmallChange, NSRange, old: String, new: String)
        case nothing(why: String)
    }

    /// The word the two changes above the caret are made to, in the note's first block.
    static let word = "first"

    /// `firstBlock`: nil where no block stands in the page.
    func find(in page: NSString, firstBlock: NSRange?, caret: NSRange) -> Found {
        let new: String
        switch self {
        case .atTheCaret:
            guard caret.length == 0 else { return .nothing(why: "a stretch is selected, and there is no caret") }
            return .edit(self, caret, old: "", new: "now ")
        case .sameLengthAbove: new = "First"
        case .longerAbove: new = "very first"
        }
        let at = firstBlock.map { page.range(of: "\\b\(Self.word)\\b", options: .regularExpression, range: $0) }
        guard let at, at.location != NSNotFound else {
            return .nothing(why: "the first block has no word \(Self.word.debugDescription)")
        }
        return .edit(self, at, old: Self.word, new: new)
    }

    /// Where what was selected as the button was pressed stands in the words once `changed` reads `new`. An end inside the
    /// changed word goes to the end of the new one, since the letters it stood between are gone. nil for the change at the
    /// caret: no caret is set after it.
    func selection(_ held: NSRange, onceChanged changed: NSRange, reads new: String) -> NSRange? {
        guard self != .atTheCaret else { return nil }
        let length = (new as NSString).length
        func moved(_ end: Int) -> Int {
            if end <= changed.location { return end }
            return end < changed.upperBound ? changed.location + length : end + length - changed.length
        }
        let start = moved(held.location)
        return NSRange(location: start, length: moved(held.upperBound) - start)
    }
}

/// What the record says of the button: before the change, after it, once the caret is put back, and where a press makes
/// no change.
nonisolated enum MeasuringChangeSaid: Equatable, Sendable {
    case isToBeMade(MeasuringSmallChange, NSRange, old: String, new: String, caret: NSRange)
    /// `caret`: as UIKit's own call left it.
    case isMade(MeasuringSmallChange, caret: NSRange, pageHoldsTheKeyboard: Bool)
    /// `to`: where it has to stand. `found`: as UIKit's own call left it. `caret`: as the text view answers in the end.
    case caretIsPutBack(to: NSRange, found: NSRange, caret: NSRange)
    case nothing(why: String, caret: NSRange)

    var words: String {
        switch self {
        case .isToBeMade(let which, let range, let old, let new, let caret):
            "1, the button · pressed, to change \(old.debugDescription) to \(new.debugDescription) at "
                + "\(MeasuringWords.told(range)), \(which.rawValue) · the caret \(MeasuringWords.told(caret))"
        case .isMade(let which, let caret, let holds):
            "1, the button · the change is made · the caret \(MeasuringWords.told(caret)), as UIKit left it · "
                + MeasuringWords.pageHolds(holds) + (which == .atTheCaret ? " · no caret is set" : "")
        case .caretIsPutBack(let place, let found, let caret):
            "1, the button · " + (caret != place ? "THE CARET COULD NOT BE PUT BACK to \(MeasuringWords.told(place))"
                : found == place ? "the caret stands where it was in the words already, and is not set"
                : "the caret is put back to where it was in the words") + " · the caret \(MeasuringWords.told(caret))"
        case .nothing(let why, let caret):
            "1, the button · pressed, and NOTHING IS CHANGED: \(why) · the caret \(MeasuringWords.told(caret))"
        }
    }
}

// MARK: - The button

/// Tells SwiftUI that a visit with the button has begun or ended. The editor's recorder is not observed (`measuring` in
/// `MobileEditorViewModel`), and it is set after the page is attached, so what is drawn from it is drawn again by this.
/// Visits without the button never tell it, so nothing is drawn again in their notes.
@MainActor
@Observable
final class MeasuringVisitsWithTheButton {
    private(set) var told = 0

    /// On the main thread's next turn: a visit begins while SwiftUI makes the page's view, and is the editor's only then.
    func oneBeganOrEnded() { Task { told += 1 } }
}

/// Stands over the trailing end of the note's row of icon doors, and draws nothing in a note whose visit has it not. Its
/// size is fixed at the default text size, so a larger setting never pushes it over a door.
struct MeasuringChangeButton: View {
    let model: MobileEditorViewModel
    let tokens: VoiceTokens
    /// Into the page's gutter, so that the word ends as far from the screen's edge as the mark does.
    static let intoTheGutter = PhoneMetrics.gutter - PhoneMetrics.Space.s8

    var body: some View {
        let _ = MeasuringRecord.visitsWithTheButton.told
        if model.measuring?.hasTheButton == true {
            Button(MeasuringSentences.change) { model.measuring?.changePressed() }
                .buttonStyle(PhoneInlineActStyle(tokens: tokens))
                .lineLimit(1)
                .fixedSize()
                .dynamicTypeSize(.large)
                .padding(.trailing, -Self.intoTheGutter)
        }
    }
}

#endif
