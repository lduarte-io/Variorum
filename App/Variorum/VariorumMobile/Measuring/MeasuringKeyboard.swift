//
//  MeasuringKeyboard.swift
//  VariorumMobile
//
//  VM-297 — THE KEYBOARD, AND THE TAKES SHEET AS IT CLOSES: when iOS says that the
//  keyboard comes and goes, when the page's own editing begins and ends, and how the page
//  stands as the sheet closes and two seconds later. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on the
//  measuring branch).
//
//  Where the keyboard is, is known from iOS's own four notices alone, so a visit in which
//  none has come says that, and guesses nothing. Whether the page holds the keyboard is
//  whether it is the first responder. Nothing here runs at a key. What the second probe did
//  at a closing has a line of its own (`MeasuringRecorder.giveTheKeyboardBack`).
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P3 and D-78's piece 2.)
//

#if MEASURING_BUILD

import UIKit

/// One of iOS's four notices of the keyboard.
nonisolated enum MeasuringKeyboardNotice: Equatable, Sendable {
    case willShow
    case didShow
    case willHide
    case didHide

    var words: String {
        switch self {
        case .willShow: "it will show"
        case .didShow: "it did show"
        case .willHide: "it will hide"
        case .didHide: "it did hide"
        }
    }

    /// Where the last notice of a visit left the keyboard; nil where none has come.
    static func whereItIs(after last: MeasuringKeyboardNotice?) -> String {
        switch last {
        case .willShow: "the keyboard is on its way up"
        case .didShow: "the keyboard is up"
        case .willHide: "the keyboard is on its way down"
        case .didHide: "the keyboard is down"
        case nil: "iOS has said nothing of the keyboard in this visit"
        }
    }
}

/// What stands as the takes sheet has closed.
nonisolated struct MeasuringSheetClosed: Equatable, Sendable {
    enum Road: Sendable {
        /// Done, or a tap on the dimmed page: the app has one act for both.
        case byHand
        /// The block it was open on is no longer in the note.
        case itsBlockWent
    }

    /// Its place among the visit's closings.
    let number: Int
    /// nil where the closing was not told of.
    let road: Road?
    /// The page's selection as the sheet was asked for; nil where that was before this visit.
    let caretAsItOpened: NSRange?
    let caret: NSRange?
    let pageHoldsTheKeyboard: Bool?

    var words: String {
        let by = switch road {
        case .byHand: "by Done or a tap on the dimmed page"
        case .itsBlockWent: "BECAUSE ITS BLOCK WENT"
        case nil: "by a road that was not seen"
        }
        func told(_ caret: NSRange?) -> String { caret.map { MeasuringWords.told($0) } ?? "not known" }
        return "closing \(number) · \(by) · the caret as the sheet opened \(told(caretAsItOpened)), now \(told(caret)) · "
            + MeasuringWords.pageHolds(pageHoldsTheKeyboard)
    }
}

/// How the keyboard stands a while after such a closing.
nonisolated struct MeasuringAfterTheSheet: Equatable, Sendable {
    static let wait = Duration.seconds(2)

    let closing: Int
    /// The visit ended inside the two seconds, and this is how it stood then.
    let visitEndedFirst: Bool
    let keyboard: MeasuringKeyboardNotice?
    let pageHoldsTheKeyboard: Bool?
    /// The caret as the second probe left it at this closing; nil where the probe did not act.
    let givenBack: NSRange?
    let caret: NSRange?

    var words: String {
        let moment = visitEndedFirst ? "AS THE VISIT ENDED, before the two seconds were over" : "two seconds later"
        let line = "after closing \(closing), \(moment) · \(MeasuringKeyboardNotice.whereItIs(after: keyboard)) · "
            + MeasuringWords.pageHolds(pageHoldsTheKeyboard)
        guard let givenBack, let caret else { return line }
        return line + (caret == givenBack
            ? " · the caret is where the probe left it, \(MeasuringWords.told(caret))"
            : " · THE CARET HAS MOVED since the probe, from \(MeasuringWords.told(givenBack)) to \(MeasuringWords.told(caret))")
    }
}

/// What the second probe did as the sheet closed: that the keyboard came back is its doing, not the editor's.
nonisolated struct MeasuringKeyboardBack: Equatable, Sendable {
    let pageTookIt: Bool
    /// The page's selection as the sheet was asked for; nil where that is not known.
    let opened: NSRange?
    /// The page's selection once it had the keyboard, and as the probe left it.
    let found: NSRange
    let caret: NSRange

    var words: String {
        "2, the keyboard given back · \(pageTookIt ? "the page took it" : "THE PAGE DID NOT TAKE IT") · \(ofTheCaret)"
    }

    private var ofTheCaret: String {
        let now = MeasuringWords.told(caret)
        guard let opened else { return "the caret as the sheet opened is not known, and it stays at \(now)" }
        if found == opened { return "the caret is where it was as the sheet opened, \(now)" }
        if caret == opened { return "the caret had moved to \(MeasuringWords.told(found)) and is set back to \(now)" }
        return "the caret as the sheet opened, \(MeasuringWords.told(opened)), could not be set, and it is at \(now)"
    }
}

nonisolated extension MeasuringWords {
    /// nil where the page had gone and could not be asked.
    static func pageHolds(_ holds: Bool?) -> String {
        switch holds {
        case true?: "the page holds the keyboard"
        case false?: "the page does not hold the keyboard"
        case nil: "whether the page holds the keyboard is not known, the page had gone"
        }
    }
}

/// Hears iOS's four notices of the keyboard and the page's own two, from its making until it is told to stop.
@MainActor
final class MeasuringKeyboardEar: NSObject {
    private let notices: NotificationCenter
    private let keyboard: @MainActor (MeasuringKeyboardNotice) -> Void
    private let editing: @MainActor (_ begins: Bool) -> Void

    init(
        on notices: NotificationCenter, page: UITextView,
        keyboard: @escaping @MainActor (MeasuringKeyboardNotice) -> Void,
        editing: @escaping @MainActor (_ begins: Bool) -> Void
    ) {
        self.notices = notices
        self.keyboard = keyboard
        self.editing = editing
        super.init()
        // The page's two are heard of this page alone: the card in the takes sheet is a text view too.
        let heard: [(Selector, Notification.Name, UITextView?)] = [
            (#selector(willShow), UIResponder.keyboardWillShowNotification, nil),
            (#selector(didShow), UIResponder.keyboardDidShowNotification, nil),
            (#selector(willHide), UIResponder.keyboardWillHideNotification, nil),
            (#selector(didHide), UIResponder.keyboardDidHideNotification, nil),
            (#selector(editingBegins), UITextView.textDidBeginEditingNotification, page),
            (#selector(editingEnds), UITextView.textDidEndEditingNotification, page),
        ]
        for (selector, name, whose) in heard { notices.addObserver(self, selector: selector, name: name, object: whose) }
    }

    func stop() { notices.removeObserver(self) }

    @objc private func willShow(_ notice: Notification) { keyboard(.willShow) }
    @objc private func didShow(_ notice: Notification) { keyboard(.didShow) }
    @objc private func willHide(_ notice: Notification) { keyboard(.willHide) }
    @objc private func didHide(_ notice: Notification) { keyboard(.didHide) }
    @objc private func editingBegins(_ notice: Notification) { editing(true) }
    @objc private func editingEnds(_ notice: Notification) { editing(false) }
}

#endif
