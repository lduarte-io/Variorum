//
//  MeasuringFrame.swift
//  VariorumMobile
//
//  VM-297 — THE FIRST CORRECT FRAME AFTER A CHANGE. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on
//  the measuring branch).
//
//  A FRAME here is one display-link tick, the shape of `MobileTiming.afterNextFrame`:
//  by then the frame that carries what the caller did has been handed over. It never
//  says that the glass was lit.
//
//  CORRECT is: the page reads as the change was to leave it. What is held against the
//  page is its length and the one stretch the change replaced, never the whole text,
//  so it costs as much as the change is long. The rest of the page was held against
//  the heard replacements at the change's own report, and a change made since is one
//  of its own, with its own expectation in this one's place. Where the library does
//  the act (a refused edit's compound, a repair, a block made), the frame is the one
//  after its drawing, and nothing is compared: the page then shows the library's own
//  text.
//

#if MEASURING_BUILD

import UIKit

/// What the page is to read once a change has landed.
nonisolated struct MeasuringExpected: Equatable, Sendable {
    let length: Int
    let location: Int
    /// What is to stand at `location`.
    let text: String

    /// Of a change the editor was asked about: the page before it, with the question's range replaced by its text.
    init(asked range: NSRange, _ text: String, pageBefore: Int) {
        length = pageBefore - range.length + (text as NSString).length
        location = range.location
        self.text = text
    }

    /// Of a change that is not timed from a question: what it left. No other intention is known of it as a whole.
    init?(leftIn page: NSString, at stretch: NSRange) {
        guard stretch.location >= 0, stretch.upperBound <= page.length else { return nil }
        length = page.length
        location = stretch.location
        text = page.substring(with: stretch)
    }

    func isHeld(by page: NSString) -> Bool {
        let stretch = NSRange(location: location, length: (text as NSString).length)
        guard page.length == length, stretch.upperBound <= page.length else { return false }
        return page.compare(text, options: .literal, range: stretch) == .orderedSame
    }
}

/// One tick, and what it was the first frame after.
nonisolated struct MeasuringFrame: Equatable, Sendable {
    /// Changes the page now reads right for, by number.
    var changes: [Int] = []
    /// Changes the page does not read right for; the next drawing is waited for.
    var notYet: [Int] = []
    /// Questions whose edit the library made, by number.
    var acts: [Int] = []
    var made: [String] = []
    /// How the page was drawn since the last tick.
    var drawings: [String] = []
    /// What the mark on the screen was told to say.
    var cues: [MeasuringMarkWord] = []
    /// The text was held against what it was to read.
    var isCompared = false
    /// The visit ended before a frame was seen for these.
    var isUnseen = false

    var isEmpty: Bool {
        changes.isEmpty && notYet.isEmpty && acts.isEmpty && made.isEmpty && drawings.isEmpty && cues.isEmpty
    }

    var words: String {
        func numbered(_ word: String, _ numbers: [Int]) -> String? {
            guard !numbers.isEmpty else { return nil }
            return "\(word)\(numbers.count == 1 ? "" : "s") \(numbers.map(String.init).joined(separator: ", "))"
        }
        var after = [numbered("change", changes + notYet), numbered("the act of question", acts)].compactMap { $0 }
        if !made.isEmpty { after.append("the making of \(MeasuringAct.told(made))") }
        after += drawings
        after += cues.map { "the mark's \(MeasuringSentences.mark($0).debugDescription)" }
        var cells = [(isUnseen ? "NONE SEEN before the visit ended, after " : "after ") + after.joined(separator: ", and ")]
        if isUnseen { return cells[0] }
        if !notYet.isEmpty {
            cells.append("NOT YET AS THE CHANGE WAS TO LEAVE THE PAGE, so the next drawing is waited for")
        } else if isCompared {
            cells.append("the page reads as the change was to leave it")
        } else {
            cells.append("not compared")
        }
        return cells.joined(separator: " · ")
    }
}

/// What the next tick is looked at for. Pure: the recorder says what has happened, and each answer is whether a tick is
/// wanted for it now.
nonisolated struct MeasuringOwed: Equatable, Sendable {
    private var changes: [Int] = []
    private var expected: MeasuringExpected?
    /// The page is known to read wrong, or did at the last tick: only a drawing by the editor makes it right.
    private var waitsForADrawing = false
    private var acts: [Int] = []
    private var made: [String] = []
    private var drawings: [String] = []
    private var cues: [MeasuringMarkWord] = []

    /// `toRead` nil: the editor has set out to repair the page from the library.
    mutating func changeEnded(_ number: Int, toRead: MeasuringExpected?) -> Bool {
        changes.append(number)
        guard let toRead, !waitsForADrawing else {
            expected = nil
            waitsForADrawing = true
            return false
        }
        expected = toRead
        return true
    }

    /// The editor wrote over the page itself, so what an earlier change was to leave no longer says how the page reads.
    mutating func editorWrote() { expected = nil }

    /// The gate refused an edit that the library is to make instead.
    mutating func actStarted(byQuestion number: Int) { acts.append(number) }

    /// The structural act is over and the page holds what it left. One that no drawing followed changed nothing.
    mutating func actLanded() {
        if drawings.isEmpty { acts = [] }
    }

    mutating func blocksMade(_ ids: [String]) -> Bool {
        made += ids
        return true
    }

    mutating func drawn(_ how: String) -> Bool {
        drawings.append(how)
        expected = nil
        waitsForADrawing = false
        return true
    }

    /// The mark has been told a cue's word. It is not on the page, so the tick owes it whatever the page reads.
    mutating func cueShown(_ word: MeasuringMarkWord) -> Bool {
        cues.append(word)
        return true
    }

    /// A tick has come, over this page. nil when it was the first after nothing.
    mutating func tick(over page: NSString) -> MeasuringFrame? {
        var frame = MeasuringFrame(made: made, drawings: drawings, cues: cues)
        if !waitsForADrawing {
            if let expected {
                frame.isCompared = true
                if expected.isHeld(by: page) {
                    frame.changes = changes
                    changes = []
                } else {
                    frame.notYet = changes
                    waitsForADrawing = true
                }
            } else {
                frame.changes = changes
                changes = []
            }
            expected = nil
        }
        if !drawings.isEmpty {
            frame.acts = acts
            acts = []
        }
        made = []
        drawings = []
        cues = []
        return frame.isEmpty ? nil : frame
    }

    /// What no frame was seen for, as the visit ends.
    var unseen: MeasuringFrame? {
        let frame = MeasuringFrame(
            changes: changes, acts: acts, made: made, drawings: drawings, cues: cues, isUnseen: true)
        return frame.isEmpty ? nil : frame
    }
}

/// One display-link tick for a recorder, then gone. The run loop holds the link and the link holds this until it is
/// cancelled, which its one tick does. Only a recorder makes one, so there is none where nothing is recorded.
@MainActor
final class MeasuringFrameTick: NSObject {
    /// How many this process has made.
    private(set) static var made = 0

    private weak var recorder: MeasuringRecorder?
    private var link: CADisplayLink?

    init(for recorder: MeasuringRecorder) {
        self.recorder = recorder
        super.init()
        let link = CADisplayLink(target: self, selector: #selector(fire))
        link.add(to: .main, forMode: .common)
        self.link = link
        Self.made += 1
    }

    @objc private func fire() {
        cancel()
        recorder?.frameHandedOver()
    }

    func cancel() {
        link?.invalidate()
        link = nil
    }
}

#endif
