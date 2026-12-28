//
//  MobileCaptureBoxRiseUITests.swift
//  VariorumMobileUITests
//
//  **THE CAPTURE BOX OPENS IN ONE MOTION, WITH A REAL SOFTWARE KEYBOARD.** From its one
//  line at rest to its settled place above the keyboard the box only ever grows toward
//  the height it settles at, and with the keyboard put away it only ever shrinks back.
//  Her words stand through it, and the caret stays where the finger put it.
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
//  THE FIRST KEYBOARD AFTER A NOTE'S is judged by the same rule, in a test of its own.
//  The system may take less of the page than such a keyboard covers. Where the keyboard
//  guide the shell reads shows the shortfall, the shell mends the page's foot
//  (`MobileKeyboardFloor`), and the room under the box changes twice on one rise; where
//  that guide is short by as much, it mends nothing. The test says whether a mend was
//  seen, since a green run without one leaves the mended rise unread:
//    `VM296-TAP|ui|after-note|the shell's mend|<SEEN, NOT SEEN or NOT TOLD: why>|<the heights>`
//
//  HOW IT READS THE APP, and what it needs to run: as `MobileCaptureBoxTapUITests` does,
//  whose shared case it builds on. WHAT IT WRITES: one short note and one empty one, into
//  the simulator's throwaway library. The rule by itself, and the shelf's side of it
//  without a keyboard, are `MobileShelfOpeningTests`' in the phone's unit target. The
//  record: `notes/plans/fixes/vm-296-capture-box-lags.md`.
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
    /// The shell mends no shortfall of this or less (`MobileKeyboardFloor.tolerance`).
    private static let unmended: Double = 2
    /// Her words here, closed with a stop so the keyboard offers nothing to finish them with.
    private static let herWords = "one two three."
    /// A finger on "two", from the field's top left corner. It is as far from the word's
    /// middle as from the middle of the space after it, about 8 pt, so a hair in the type
    /// cannot change which edge of a word the caret takes.
    private static let onTwo = CGVector(dx: 52, dy: 11)
    /// The next letter, typed where that finger puts the caret. A caret thrown to the start
    /// gives "xone two three."; one thrown to the end, or left where the typing ended,
    /// gives "one two three.x".
    private static let aLetterAtTheFinger = "one twox three."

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
        box.typeText(Self.herWords)
        // The note is made a second after the first letter, its words written half a second after the last.
        pause(2)
        XCTAssertEqual(words(in: box), Self.herWords, "PREMISE: the box holds what was typed")

        let back = try putAwayAndRead(leg: "words-back", number: 1)
        let folded = try XCTUnwrap(heights(back, from: 0, "words-back", 1).last,
                                   "INCONCLUSIVE: no height was read as the box folded")
        XCTAssertEqual(words(in: box), Self.herWords, "the box folds with her words in it")

        let again = try tapAndRead(box, at: Self.onTwo, leg: "words", number: 2)
        report("words", 2, again)
        // The way up is the other test's to judge. Here the box has only to have opened:
        // without an opening, a caret at the finger shows nothing.
        let opened = try XCTUnwrap(heights(again, from: again.moments["caret"] ?? 0, "words", 2).last,
                                   "INCONCLUSIVE: no height was read after the press")
        XCTAssertGreaterThan(opened, folded + Self.anOpening, "PREMISE: the box opened after the press")
        XCTAssertEqual(words(in: box), Self.herWords, "opening the box changes none of her words")
        box.typeText("x")
        pause(1)
        XCTAssertEqual(words(in: box), Self.aLetterAtTheFinger,
                       "the next letter lands at the finger, after the opening its press set off")

        // A page change files the note.
        goTab("Library")
        goTab("Bookcase")
    }

    func testTheBoxOpensOnceAfterANotesKeyboard() throws {
        continueAfterFailure = false
        try launchSettled()

        // An ordinary rise, with no note's keyboard before it: what the other is laid beside.
        let ordinary = try tapAndRead(theBox(), leg: "ordinary", number: 1)
        report("ordinary", 1, ordinary)
        _ = heights(ordinary, from: ordinary.moments["caret"] ?? 0, "ordinary", 1)
        passKeyboardCard()
        _ = heights(try putAwayAndRead(leg: "ordinary-back", number: 1), from: 0, "ordinary-back", 1)

        try raiseANotesKeyboardAndGoBack()

        let rise = try tapAndRead(theBox(), leg: "after-note", number: 1)
        report("after-note", 1, rise)
        let up = heights(rise, from: rise.moments["caret"] ?? 0, "after-note", 1)
        sayWhetherTheShellMended(rise, beside: ordinary)

        let faults = faults(ofTheRise: up)
        XCTAssertTrue(faults.isEmpty, "THE RISE AFTER A NOTE'S KEYBOARD: " + faults.joined(separator: " · "))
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

    /// A new note opened for writing by the Bookcase's own door, its keyboard up with the
    /// editor's bar on it, and Back with that keyboard standing.
    private func raiseANotesKeyboardAndGoBack() throws {
        door("New Note").tap()
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 8)
        passKeyboardCard()
        pause(1.5)
        report("note", 1, try record())
        XCTAssertTrue(app.keyboards.count > 0 && app.buttons["kbar.block"].exists,
                      "PREMISE: the note's keyboard stood before Back, the editor's bar on it")

        onScreen(app.navigationBars.buttons).tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 4),
                      "PREMISE: Back took the note's keyboard down")
        pause(1.5)
        report("note-back", 1, try record())
    }

    /// Prints whether the shell mended the page's foot on a rise. The probe hears no mend.
    /// It has the height the system gave the shell's pages, which is the one before a mend,
    /// and the height the shelf gave the box, which is the one after it. So pages given more
    /// height than on an ordinary rise, over a keyboard with the same top, were left short of
    /// that keyboard; and a box that settles at the ordinary height all the same did so in a
    /// room that was changed again, but only where the room decides the box's height. Where
    /// the six-line floor decides it (`MobileShelfLayout.split`) the box settles alike in two
    /// rooms, and the line cannot tell a mend from a page left short: a SEEN is read with the
    /// heights printed beside it.
    private func sayWhetherTheShellMended(_ rise: TapRecord, beside ordinary: TapRecord) {
        func given(_ record: TapRecord, at site: String) -> [Double] {
            record.runs.filter { $0.site == site && $0.ms >= (record.moments["caret"] ?? 0) }.compactMap(\.value)
        }
        func keyboardTop(_ record: TapRecord) -> Double? { record.keyboard.last { $0.name == "keyboardDidShow" }?.top }

        let (pages, usualPages) = (given(rise, at: "shellPages"), given(ordinary, at: "shellPages"))
        let (box, usualBox) = (given(rise, at: "shelfSplit").last, given(ordinary, at: "shelfSplit").last)
        let said: String
        if let room = pages.last, let usualRoom = usualPages.last, let box, let usualBox,
           let top = keyboardTop(rise), let usualTop = keyboardTop(ordinary) {
            let short = room - usualRoom
            if abs(top - usualTop) > Self.hair {
                said = "NOT TOLD: the two keyboards do not stand alike"
            } else if short < -Self.unmended {
                said = "NOT TOLD: the page was given \(form(-short)) less than on the ordinary rise"
            } else if short <= Self.unmended {
                said = "NOT SEEN: the system gave the page the keyboard's whole room"
            } else if abs(box - usualBox) <= Self.hair {
                said = "SEEN: the page came out \(form(short)) short, and its room was changed again"
            } else {
                said = "NOT SEEN: the page came out \(form(short)) short, and was left so"
            }
        } else {
            said = "NOT TOLD: the probe is missing a height"
        }
        func list(_ heights: [Double]) -> String { heights.map(form).joined(separator: ", ") }
        func one(_ height: Double?) -> String { height.map(form) ?? "none" }
        print("VM296-TAP|ui|after-note|the shell's mend|\(said)"
            + "|the pages were given \(list(pages)); on the ordinary rise \(list(usualPages))"
            + "|the keyboard's top \(one(keyboardTop(rise))); \(one(keyboardTop(ordinary)))"
            + "|the box settles at \(one(box)); \(one(usualBox))")
    }

    private func theBox() -> XCUIElement {
        let box = fieldOnThePage()
        XCTAssertEqual(box.label.lowercased(), "quick note", "PREMISE: the field on the Bookcase is the capture box")
        return box
    }

    private func words(in box: XCUIElement) -> String { box.value as? String ?? "" }

    private func form(_ height: Double) -> String { String(format: "%.0f", height) }
}
