//
//  MobileCaptureBoxRiseUITests.swift
//  VariorumMobileUITests
//
//  **THE CAPTURE BOX OPENS IN ONE MOTION, WITH A REAL SOFTWARE KEYBOARD.** From its one
//  line at rest to its settled place above the keyboard the box only ever grows toward
//  the height it settles at, and with the keyboard put away it only ever shrinks back.
//  Her words stand through it, and the caret is where today's box puts it.
//
//  WHAT IS JUDGED: the heights the shelf gave the box, in the order it gave them, from
//  the field's taking the caret to rest (`MobileTapProbe`'s `shelfSplit` runs). A box
//  opened at the caret is handed the whole page's height first and the keyboard's room
//  after it, and that first height is what this is red on. **What it cannot see is the
//  glass:** whether the frame, the hint and the caret are drawn together in every
//  picture is read from a recorded tap.
//
//  Each tap prints its heights, and each fault is named when every line is out:
//    `VM296-TAP|ui|<leg>|heights|tap=<n>|<the heights>|settles at <height>`
//  It judges no time: nothing here says how soon a keyboard comes.
//
//  HOW IT READS THE APP, and what it needs to run: as `MobileCaptureBoxTapUITests` does,
//  whose shared case it builds on. WHAT IT WRITES: one short note, into the simulator's
//  throwaway library. The rule by itself, and the shelf's side of it without a keyboard,
//  are `MobileShelfOpeningTests`' in the phone's unit target. The record:
//  `notes/plans/fixes/vm-296-capture-box-lags.md` §10.9 and §10.10.
//

import XCTest

@MainActor
final class MobileCaptureBoxRiseUITests: CaptureBoxTapCase {
    /// The launch's first keyboard, then three later ones.
    private static let taps = 4
    /// An opened box is at least this much taller than its one line: her six-line floor
    /// is five lines over it.
    private static let anOpening: Double = 100
    /// Under this, two heights are one.
    private static let hair: Double = 0.5
    /// "Kept." with a letter typed after a tap past its end in the folded box: the caret
    /// stands BEFORE her words. This is where today's box leaves it, not where a writer
    /// would want it, and it is held so that the opening is seen to change nothing of it.
    /// **What it cannot see:** an opening that throws the caret to the start, since it
    /// stands there already. `MobileShelfOpeningTests` holds that, with a caret set in the
    /// middle of a text. The record: `notes/plans/fixes/vm-296-capture-box-lags.md` §10.13.
    private static let aLetterTypedNext = "xKept."

    func testTheBoxOnlyGrowsTowardTheHeightItSettlesAt() throws {
        continueAfterFailure = false
        try launchSettled()

        var rising: [String] = []
        var goingBack: [String] = []
        for number in 1...Self.taps {
            let leg = number == 1 ? "rise-first" : "rise"
            let box = theBox()
            let tap = try tapAndRead(box, leg: leg, number: number)
            report(leg, number, tap)
            let up = heights(tap, from: tap.moments["caret"] ?? 0, leg, number)
            rising += faults(ofTheRise: up).map { "\(leg), tap \(number): \($0)" }

            passKeyboardCard()
            let back = try putAwayAndRead(leg: "\(leg)-back", number: number)
            let down = heights(back, from: 0, "\(leg)-back", number)
            goingBack += faults(ofTheWayBack: down, from: up.last).map { "\(leg), tap \(number): \($0)" }
        }

        continueAfterFailure = true
        XCTAssertTrue(rising.isEmpty, "THE RISE: " + rising.joined(separator: " · "))
        XCTAssertTrue(goingBack.isEmpty, "THE WAY BACK: " + goingBack.joined(separator: " · "))
    }

    func testHerWordsAndTheCaretStandThroughARise() throws {
        continueAfterFailure = false
        try launchSettled()
        let box = theBox()

        _ = try tapAndRead(box, leg: "words", number: 1)
        passKeyboardCard()
        // Short, so the box's middle, where the finger lands next, is past its end; closed
        // with a stop, so the keyboard offers nothing to finish it with.
        box.typeText("Kept.")
        // The note is made a second after the first letter, its words written half a second after the last.
        pause(2)
        XCTAssertEqual(words(in: box), "Kept.", "PREMISE: the box holds what was typed")

        _ = try putAwayAndRead(leg: "words-back", number: 1)
        XCTAssertEqual(words(in: box), "Kept.", "the box folds with her words in it")

        let again = try tapAndRead(box, leg: "words", number: 2)
        report("words", 2, again)
        _ = heights(again, from: again.moments["caret"] ?? 0, "words", 2)
        XCTAssertEqual(words(in: box), "Kept.", "opening the box changes none of her words")
        box.typeText("x")
        pause(1)
        XCTAssertEqual(words(in: box), Self.aLetterTypedNext,
                       "the next letter lands where today's box leaves the caret after this tap")

        // A page change files the note.
        goTab("Library")
        goTab("Bookcase")
    }

    // MARK: - The rule

    /// What is wrong with the heights of a rise; empty when nothing is.
    private func faults(ofTheRise heights: [Double]) -> [String] {
        guard let settled = heights.last, let first = heights.first else { return ["no height was read"] }
        var faults: [String] = []
        if let most = heights.max(), most > settled + Self.hair {
            faults.append("handed \(form(most)), above the \(form(settled)) it settles at")
        } else if settled < first + Self.anOpening {
            faults.append("it never opened: \(form(first)) to \(form(settled))")
        }
        for (was, now) in zip(heights, heights.dropFirst()) where now < was - Self.hair {
            faults.append("it fell from \(form(was)) to \(form(now)) while it rose")
        }
        return faults
    }

    /// The same of a way back, from the height the box stood open at.
    private func faults(ofTheWayBack heights: [Double], from open: Double?) -> [String] {
        guard let open, let last = heights.last else { return ["no height was read"] }
        var faults: [String] = []
        if last > open - Self.anOpening { faults.append("it never folded: \(form(open)) to \(form(last))") }
        for (was, now) in zip([open] + heights, heights) where now > was + Self.hair {
            faults.append("it grew from \(form(was)) to \(form(now)) while it folded")
        }
        return faults
    }

    // MARK: - The readings

    /// The heights the shelf gave the box in a record, in order, and their line.
    private func heights(_ record: TapRecord, from start: Double, _ leg: String, _ number: Int) -> [Double] {
        let given = record.runs.filter { $0.site == "shelfSplit" && $0.ms >= start }.compactMap(\.value)
        print("VM296-TAP|ui|\(leg)|heights|tap=\(number)|\(given.map(form).joined(separator: ", "))"
            + "|settles at \(given.last.map(form) ?? "none")")
        return given
    }

    /// The keyboard put away by the probe's own element, and what that set off.
    private func putAwayAndRead(leg: String, number: Int) throws -> TapRecord {
        pressKeyboardAway()
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 4),
                      "PREMISE: the keyboard went (\(leg), \(number))")
        pause(1.5)
        let record = try record()
        report(leg, number, record)
        return record
    }

    private func theBox() -> XCUIElement {
        let box = fieldOnThePage()
        XCTAssertEqual(box.label.lowercased(), "quick note", "PREMISE: the field on the Bookcase is the capture box")
        return box
    }

    private func words(in box: XCUIElement) -> String { box.value as? String ?? "" }

    private func form(_ height: Double) -> String { String(format: "%.0f", height) }
}
