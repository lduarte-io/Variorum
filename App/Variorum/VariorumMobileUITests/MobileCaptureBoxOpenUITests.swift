//
//  MobileCaptureBoxOpenUITests.swift
//  VariorumMobileUITests
//
//  **ONE OPEN, FROM THE CAPTURE BOX INTO ITS NOTE, WITH A REAL SOFTWARE KEYBOARD**
//  — what the press sets off in the app and when: the box's keyboard told to leave
//  and gone, every time the shell makes the note's screen, the note's words in its
//  page and then on screen, the note's keyboard announced and up, and the stretches
//  in which the main thread did not come to rest. The road as traced by reading is
//  `notes/plans/fixes/vm-296-open-trace.md` (its §7 has the candidates this can
//  tell apart); the commands and the readings are in §10.2 of
//  `notes/plans/fixes/vm-296-capture-box-lags.md`.
//
//  HOW IT READS THE APP: as `MobileCaptureBoxTapUITests` does, whose shared case it
//  builds on. The probe's clock starts at the finger. The press and the words are
//  the app's own marks (`AppTiming`), placed on that clock by the one moment both
//  hear: the note's keyboard up ends the app's "Open → keyboard up".
//
//  THE LEGS, turn about in one launch so neither is measured on a longer-running
//  app than the other: `open-first`, the launch's first Open, kept apart;
//  `open-keyboard-up`, the box's keyboard standing at the press;
//  `open-keyboard-away`, the same with the keyboard put away first and the words
//  still in the box. The app has no door for that, so the probe has one
//  (`TapKeyboardAway`), which takes the caret from the field and does nothing else.
//  The leg goes on only when the keyboard is seen gone and the box folded to its one
//  line with its words and its open door; otherwise it prints what it saw and is
//  left out, never failed.
//
//  IT JUDGES NO NUMBER. It fails only when the instrument did: no readout, no Open
//  the app recorded, a keyboard where the leg needs none or none where it needs
//  one, a printed series with fewer samples than the Opens it stands for (said by
//  name once every line is out). The lines have the tap test's shape:
//    `VM296-TAP|ui|<leg>|<series>|n=<opens>|median=…|min=…|max=…|<ms|count>`
//    `VM296-TAP|ui|<leg>|timeline|tap=<n>|…`, and `…|<leg>|placed|open=<n>|…`
//  **Every duration is a simulator's**, of a Debug build, never a phone's.
//
//  WHAT IT WRITES: one short note per Open, into the simulator's throwaway library.
//  It needs what the tap test needs: a dedicated simulator, the software keyboard.
//

import XCTest

/// The counts and the times.
@MainActor
final class MobileCaptureBoxOpenUITests: CaptureBoxTapCase {
    private static let opens = 5

    func testWhatAnOpenSetsOff() throws {
        continueAfterFailure = false
        try launchSettled()

        if let first = try anOpen("open-first", 1, keyboardAway: false) { series("open-first", [first], of: 1) }

        var up: [OpenRead] = []
        var away: [OpenRead] = []
        var keyboardGoesAway = true
        for number in 1...Self.opens {
            if let read = try anOpen("open-keyboard-up", number, keyboardAway: false) { up.append(read) }
            guard keyboardGoesAway else { continue }
            if let read = try anOpen("open-keyboard-away", number, keyboardAway: true) {
                away.append(read)
            } else {
                keyboardGoesAway = false
            }
        }
        series("open-keyboard-up", up, of: Self.opens)
        // Left out from the first Open whose keyboard would not go (the header), so it stands for those it made.
        series("open-keyboard-away", away, of: away.count, keyboardAway: true)
        noSeriesRanShort()
    }
}

/// One Open after a still stretch, for a screen recording taken from outside: the
/// launch's first Open is spent before it, so the LAST Open in the recording is the
/// one to look at. A class of its own, so a run names it without naming a method.
@MainActor
final class MobileCaptureBoxOpenClipUITests: CaptureBoxTapCase {
    func testOneOpenForTheRecording() throws {
        continueAfterFailure = false
        try launchSettled()
        _ = try anOpen("open-clip-first", 1, keyboardAway: false)
        pause(3)
        if let read = try anOpen("open-clip", 1, keyboardAway: false) { series("open-clip", [read], of: 1) }
        noSeriesRanShort()
    }
}

/// One Open's moments on the finger's clock, in ms from its touch-down.
private struct OpenRead {
    let record: CaptureBoxTapCase.TapRecord
    /// The press, as the app took it.
    let pressed: Double
    /// The note's words on screen.
    let words: Double
    /// The note's keyboard up.
    let up: Double

    /// nil when the app recorded no Open.
    init?(_ record: CaptureBoxTapCase.TapRecord) {
        let lifted = record.moments["touchUp"] ?? 0
        guard let toWords = record.appSpans["boxOpenToNote"],
              let toKeyboard = record.appSpans["boxOpenToKeyboard"],
              let up = record.keyboard.first(where: { $0.name == "keyboardDidShow" && $0.ms > lifted })?.ms
        else { return nil }
        self.record = record
        self.up = up
        pressed = up - toKeyboard
        words = up - toKeyboard + toWords
    }

    /// The box's keyboard told to leave, and gone.
    var toldToLeave: Double? { record.keyboard.first { $0.name == "keyboardWillHide" && $0.ms >= pressed }?.ms }
    var gone: Double? {
        guard let toldToLeave else { return nil }
        return record.keyboard.first { $0.name == "keyboardDidHide" && $0.ms >= toldToLeave }?.ms
    }
    /// The note's keyboard announced: the last announcement before it was up.
    var announced: Double? { record.keyboard.last { $0.name == "keyboardWillShow" && $0.ms <= up }?.ms }
    /// The note's words put into its page: the note asks for the caret next, in the
    /// same turn, so nothing of them shows until that call has returned.
    var inThePage: Double? { record.moments["noteWordsInPage"] }
    /// The note's text took the caret.
    var caret: Double? { record.moments["caret"] }

    /// When the shell made the note's screen, each time.
    var builds: [Double] { record.runs.filter { $0.site == "noteScreen" }.map(\.ms) }
    var lastBuildBeforeTheWords: Double? { builds.last { $0 <= words } }

    func runs(_ site: String, from start: Double, to end: Double) -> Int {
        record.runs.count { $0.site == site && $0.ms >= start && $0.ms < end }
    }

    /// The parts of the main thread's holds that fall between two moments.
    func held(from start: Double, to end: Double) -> [Double] {
        record.held.map { min($0.ms + $0.length, end) - max($0.ms, start) }.filter { $0 > 0 }
    }
}

extension CaptureBoxTapCase {
    /// Plain words with no ⏎, which would itself be an Open.
    private static let sentence = "A line written in the capture box, then opened as a note."

    // MARK: - One Open

    /// The box tapped, the sentence typed and left to save, the keyboard put away
    /// when the leg asks, the open door pressed, the record read, and Back. nil
    /// when the keyboard was to be put away and the box did not stand as it should
    /// after: no Open is made then, and a page change files the box for the next.
    fileprivate func anOpen(_ leg: String, _ number: Int, keyboardAway: Bool) throws -> OpenRead? {
        XCTAssertEqual(app.keyboards.count, 0,
                       "PREMISE: no keyboard is up before the box is tapped (\(leg), \(number))")
        let box = captureBox()
        XCTAssertTrue(box.waitForExistence(timeout: 5), "the capture box is on the screen (\(leg), \(number))")
        pause(2)
        box.tap()
        pause(1.5)
        passKeyboardCard()
        box.typeText(Self.sentence)
        // The note is made a second after the first letter, its words written half a second after the last.
        pause(2)

        if keyboardAway, try !putTheKeyboardAway(from: box, leg, number) {
            goTab("Library")
            goTab("Bookcase")
            return nil
        }
        let read = try pressAndRead(leg, number, keyboardUp: !keyboardAway)
        backToTheBookcase()
        return read
    }

    private func pressAndRead(_ leg: String, _ number: Int, keyboardUp: Bool) throws -> OpenRead {
        let open = door("Open this note in the editor")
        XCTAssertTrue(open.waitForExistence(timeout: 5), "the box's open door (\(leg), \(number))")
        XCTAssertEqual(app.keyboards.count > 0, keyboardUp,
                       "PREMISE: the keyboard is \(keyboardUp ? "up" : "away") at the press (\(leg), \(number))")
        let last = try self.record().tap
        pause(2)
        open.tap()
        // No query in here: each one walks the app's whole tree on its main thread.
        pause(4)
        var record = try self.record()
        for _ in 0..<3 where record.appSpans["boxOpenToKeyboard"] == nil {
            print("VM296-TAP|ui|\(leg)|open=\(number)|the note's keyboard was not up yet; read again")
            pause(2)
            record = try self.record()
        }
        report(leg, number, record)
        XCTAssertEqual(record.tap, last + 1, "INCONCLUSIVE: the record is not this one press's (\(leg), \(number))")
        let read = try XCTUnwrap(OpenRead(record), "INCONCLUSIVE: the app recorded no whole Open (\(leg), \(number))")
        if record.quietMS < 500 {
            let ago = Int(record.quietMS)
            print("VM296-TAP|ui|\(leg)|open=\(number)|NOT AT REST: something ran \(ago) ms before the reading")
        }
        place(leg, number, read)
        return read
    }

    /// How the box stands.
    private struct BoxLook {
        var keyboardUp: Bool
        var words: String
        /// The room the shelf last gave the box, by the app's own split: one line of
        /// it at rest, the writing region while the box has the caret.
        var room: Double?
        var openDoor: Bool
    }

    private func look(at box: XCUIElement) throws -> BoxLook {
        let box = box.exists ? box : captureBox()
        let open = door("Open this note in the editor")
        return BoxLook(
            keyboardUp: app.keyboards.count > 0,
            words: box.value as? String ?? "",
            room: try record().runs.last { $0.site == "shelfSplit" }?.value,
            openDoor: open.exists && open.isHittable)
    }

    /// The probe's own door pressed. True when the keyboard is gone and the box is
    /// folded with its words and its open door; what was seen is printed either way.
    private func putTheKeyboardAway(from box: XCUIElement, _ leg: String, _ number: Int) throws -> Bool {
        let away = app.descendants(matching: .any).matching(identifier: "tap-probe-keyboard-away").firstMatch
        guard away.waitForExistence(timeout: 5) else {
            print("VM296-TAP|ui|\(leg)|put away|open=\(number)|NOT REACHED: the probe's door is not in the app")
            return false
        }
        let before = try look(at: box)
        away.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        pause(1.5)
        let after = try look(at: box)

        // The room is read from the two touches' own records, so a fold shows as a smaller one in the second.
        let folded = if let was = before.room, let now = after.room { now < was } else { false }
        let kept = !after.words.isEmpty && after.words == before.words
        let reached = !after.keyboardUp && folded && kept && after.openDoor
        func room(_ value: Double?) -> String { value.map { String(format: "%.0f", $0) } ?? "unread" }
        let parts: [String] = [
            "VM296-TAP|ui|\(leg)|put away|open=\(number)",
            reached ? "the box folded, the keyboard gone" : "NOT REACHED, left out",
            "keyboard \(after.keyboardUp ? "still up" : "gone")",
            "the box's room \(room(before.room)) to \(room(after.room))",
            "its words \(kept ? "kept" : "changed: \"\(before.words)\" to \"\(after.words)\"")",
            "its open door \(after.openDoor ? "there" : "not there")",
        ]
        print(parts.joined(separator: "|"))
        if number == 1 {
            let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            picture.name = "\(leg) \(number), after the keyboard was put away"
            picture.lifetime = .keepAlways
            add(picture)
        }
        return reached
    }

    private func backToTheBookcase() {
        let back = onScreen(app.navigationBars.buttons)
        XCTAssertTrue(back.waitForExistence(timeout: 5), "the note's Back")
        back.tap()
        pause(1.5)
        XCTAssertTrue(door("Bookcase").waitForExistence(timeout: 5), "Back lands on the Bookcase, its bar standing")
        if app.keyboards.count > 0 {
            print("VM296-TAP|ui|back|a keyboard stood after Back; a page change took it down")
            goTab("Library")
            goTab("Bookcase")
        }
    }

    // MARK: - The lines

    /// One Open's moments in one line, in ms from the press.
    private func place(_ leg: String, _ number: Int, _ read: OpenRead) {
        func after(_ moment: Double?) -> String { moment.map { String(format: "%.1f", $0 - read.pressed) } ?? "none" }
        let builds = read.builds.map { after($0) }.joined(separator: " ")
        let parts: [String] = [
            "VM296-TAP|ui|\(leg)|placed|open=\(number)|ms from the press",
            "the box's keyboard told to leave \(after(read.toldToLeave))",
            "gone \(after(read.gone))",
            "words in the page \(after(read.inThePage))",
            "words \(after(read.words))",
            "the note's caret \(after(read.caret))",
            "its keyboard announced \(after(read.announced))",
            "up \(after(read.up))",
            "the note's screen built at \(builds)",
        ]
        print(parts.joined(separator: "|"))
    }

    /// `opens`: how many Opens the leg stands for. `keyboardAway`: the box's
    /// keyboard was gone before the press, so the series of its leaving stand for none.
    fileprivate func series(_ leg: String, _ reads: [OpenRead], of opens: Int, keyboardAway: Bool = false) {
        guard !reads.isEmpty else {
            line(leg, "Opens", [], "count", of: opens)
            return
        }
        let leavings = keyboardAway ? 0 : opens
        func ms(_ name: String, of expected: Int? = nil, _ value: (OpenRead) -> Double?) {
            line(leg, name, reads.compactMap(value), "ms", of: expected ?? opens)
        }
        func count(_ name: String, of expected: Int? = nil, _ value: (OpenRead) -> Int?) {
            line(leg, name, reads.compactMap(value).map(Double.init), "count", of: expected ?? opens)
        }

        ms("finger up to the press taken") { read in read.record.moments["touchUp"].map { read.pressed - $0 } }
        ms("press to the box's keyboard told to leave", of: leavings) { read in
            read.toldToLeave.map { $0 - read.pressed }
        }
        ms("press to the box's keyboard gone", of: leavings) { read in read.gone.map { $0 - read.pressed } }
        ms("press to the note's screen first built") { read in read.builds.first.map { $0 - read.pressed } }
        ms("press to the note's screen last built before the words") { read in
            read.lastBuildBeforeTheWords.map { $0 - read.pressed }
        }
        ms("press to the words in the page") { read in read.inThePage.map { $0 - read.pressed } }
        ms("press to the words") { $0.words - $0.pressed }
        ms("press to the note's caret") { read in read.caret.map { $0 - read.pressed } }
        ms("the words in the page to the note's caret") { read in
            guard let put = read.inThePage, let caret = read.caret else { return nil }
            return caret - put
        }
        ms("press to the note's keyboard announced") { read in read.announced.map { $0 - read.pressed } }
        ms("press to the note's keyboard up") { $0.up - $0.pressed }
        ms("the app's own filing") { $0.record.appSpans["boxFile"] }
        ms("the app's own last build to the words") { $0.record.appSpans["noteOpenToScreen"] }
        // The two clocks' check: near 0 when the press and the words are placed right.
        ms("CHECK that span less the probe's") { read in
            guard let own = read.record.appSpans["noteOpenToScreen"], let last = read.lastBuildBeforeTheWords
            else { return nil }
            return own - (read.words - last)
        }
        ms("the main thread's longest hold, press to words") { $0.held(from: $0.pressed, to: $0.words).max() ?? 0 }
        ms("the main thread's holds together, press to words") { $0.held(from: $0.pressed, to: $0.words).reduce(0, +) }
        // The same stretch, cut where the words are put into the page.
        ms("the main thread's holds together, press to words in the page") { read in
            read.inThePage.map { read.held(from: read.pressed, to: $0).reduce(0, +) }
        }
        ms("the main thread's holds together, words in the page to words") { read in
            read.inThePage.map { read.held(from: $0, to: read.words).reduce(0, +) }
        }
        ms("the main thread's longest hold, words to keyboard up") { $0.held(from: $0.words, to: $0.up).max() ?? 0 }

        count("editors the app counted built") { $0.record.editorsBuilt }
        for site in reads[0].record.counts.keys.sorted() {
            count("\(site) press-to-rest") { $0.runs(site, from: $0.pressed, to: .infinity) }
            count("\(site) press-to-words") { $0.runs(site, from: $0.pressed, to: $0.words) }
            count("\(site) words-to-keyboard-up") { $0.runs(site, from: $0.words, to: $0.up) }
            count("\(site) after") { $0.runs(site, from: $0.up, to: .infinity) }
            // Two stretches that may overlap those: the one keyboard leaving, the other rising.
            count("\(site) while the box's keyboard leaves", of: leavings) { read in
                guard let start = read.toldToLeave, let end = read.gone else { return nil }
                return read.runs(site, from: start, to: end)
            }
            count("\(site) while the note's keyboard rises") { read in
                read.announced.map { read.runs(site, from: $0, to: read.up) }
            }
        }
    }
}
