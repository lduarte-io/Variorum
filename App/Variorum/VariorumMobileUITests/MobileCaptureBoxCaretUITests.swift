//
//  MobileCaptureBoxCaretUITests.swift
//  VariorumMobileUITests
//
//  **WHERE A TAP INTO THE CAPTURE BOX LEAVES THE CARET WHEN IT HOLDS WORDS** — read,
//  and never judged: this is an instrument, not a check. It fails only when it could
//  not read (no keyboard, or her words not back as they were between two taps).
//
//  Six taps, each at a known point. Two on the open box, its keyboard up, are the
//  control: they show that a pressed point reaches the field and puts the caret there.
//  Four on the folded box: the element's own tap, as `MobileCaptureBoxRiseUITests`
//  makes it; the field's middle by its coordinate, past the end of the words; a word;
//  and the margin inside the dashed frame, which only the box's own tap can take.
//
//  THE PLACE IS READ TWICE, before and by a letter: two pictures of the screen half a
//  second apart (the caret blinks), kept in the run's bundle, then one letter typed,
//  read in the field's value and taken out again. Before each fold the caret stands
//  after the last word, so a field that kept its last place would say "the end".
//    `VM296-TAP|ui|caret|<n> <tap>|<time>|finger (x, y)|field (x, y, w, h)|"<value>"|the letter landed at <n> of 14`
//
//  WHAT IT NEEDS AND WRITES: as `MobileCaptureBoxTapUITests`, whose shared case it
//  builds on; one short note into the simulator's throwaway library. The record:
//  `notes/plans/fixes/vm-296-capture-box-lags.md` §10.13.
//

import XCTest

@MainActor
final class MobileCaptureBoxCaretUITests: CaptureBoxTapCase {
    /// One line of the folded box, ending left of its middle. In Study's type at the
    /// default size it is 103 pt long, and "two" lies 30 to 57 pt in.
    private static let words = "one two three."
    private static let letter = "x"

    func testWhereATapLeavesTheCaret() throws {
        continueAfterFailure = false
        try launchSettled()
        let box = fieldOnThePage()
        XCTAssertEqual(box.label.lowercased(), "quick note", "PREMISE: the field on the Bookcase is the capture box")
        box.tap()
        pause(1.5)
        passKeyboardCard()
        box.typeText(Self.words)
        // The note is made a second after the first letter, its words written half a second after the last.
        pause(2)
        XCTAssertEqual(words(in: box), Self.words, "PREMISE: the box holds what was typed")

        // From the field's left edge and from the middle of its first line.
        let onTwo = { (field: CGRect) in CGPoint(x: field.minX + 44, y: field.minY + 11) }
        let pastTheEnd = { (field: CGRect) in CGPoint(x: field.midX, y: field.minY + 11) }
        let onTheMargin = { (field: CGRect) in CGPoint(x: field.midX, y: field.minY - 5) }

        _ = try read(box, "1 open, on two", at: onTwo)
        var landed = try read(box, "2 open, past the end", at: pastTheEnd)

        let folded: [(String, ((CGRect) -> CGPoint)?)] = [
            ("3 folded, the element's own tap", nil),
            ("4 folded, past the end", pastTheEnd),
            ("5 folded, on two", onTwo),
            ("6 folded, on the margin", onTheMargin),
        ]
        for (name, point) in folded {
            try fold(box, caretAt: landed, pastTheEnd: pastTheEnd)
            landed = try read(box, name, at: point)
        }

        // A page change files the note.
        goTab("Library")
        goTab("Bookcase")
    }

    /// One tap, the two pictures, the letter. Returns how many characters stood before it.
    private func read(_ box: XCUIElement, _ name: String, at point: ((CGRect) -> CGPoint)?) throws -> Int {
        let field = box.frame
        let finger = point?(field) ?? CGPoint(x: field.midX, y: field.midY)
        pause(1)
        let tapped = Date()
        if point == nil { box.tap() } else { press(finger) }
        // No query before the pictures: the caret is seen as the tap left it.
        pause(1)
        keep(name, "first")
        pause(0.5)
        keep(name, "second")
        XCTAssertGreaterThan(app.keyboards.count, 0, "INCONCLUSIVE: no software keyboard is up (\(name))")

        box.typeText(Self.letter)
        pause(0.5)
        let value = words(in: box)
        let before = value.range(of: Self.letter).map { value.distance(from: value.startIndex, to: $0.lowerBound) }
        let parts: [String] = [
            "VM296-TAP|ui|caret|\(name)",
            tapped.formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true, timeZone: .current)),
            point == nil ? "finger: XCTest's own (the field's middle is \(form(finger)))" : "finger \(form(finger))",
            "field (\(whole(field.minX)), \(whole(field.minY)), \(whole(field.width)), \(whole(field.height)))",
            "\"\(value)\"",
            "the letter landed at \(before.map { "\($0)" } ?? "none") of \(Self.words.count)",
        ]
        print(parts.joined(separator: "|"))

        box.typeText(XCUIKeyboardKey.delete.rawValue)
        pause(0.5)
        XCTAssertEqual(words(in: box), Self.words, "INCONCLUSIVE: her words are not back as they were (\(name))")
        return try XCTUnwrap(before, "INCONCLUSIVE: the letter is not in the box (\(name))")
    }

    /// The keyboard put away with the caret after the last word. It is put there by a tap
    /// only when it stands elsewhere: a tap on a caret opens the edit menu.
    private func fold(
        _ box: XCUIElement, caretAt place: Int, pastTheEnd: (CGRect) -> CGPoint
    ) throws {
        if place != Self.words.count {
            press(pastTheEnd(box.frame))
            pause(1)
        }
        pressKeyboardAway()
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 4), "PREMISE: the keyboard went")
        pause(1)
        XCTAssertEqual(words(in: box), Self.words, "PREMISE: the box folds with her words in it")
    }

    private func press(_ point: CGPoint) {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y)).tap()
    }

    private func keep(_ name: String, _ which: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = "caret \(name), \(which)"
        picture.lifetime = .keepAlways
        add(picture)
    }

    private func words(in box: XCUIElement) -> String { box.value as? String ?? "" }
    private func form(_ point: CGPoint) -> String { "(\(whole(point.x)), \(whole(point.y)))" }
    private func whole(_ number: CGFloat) -> String { String(format: "%.0f", number) }
}
