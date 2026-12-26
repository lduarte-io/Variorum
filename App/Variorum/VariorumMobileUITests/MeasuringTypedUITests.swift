//
//  MeasuringTypedUITests.swift
//  VariorumMobileUITests
//
//  VM-297 — ONE SHORT SCRIPT, TYPED KEY BY KEY ON THE SIMULATOR'S SOFTWARE KEYBOARD
//  into the measuring build, once with Record on (the listener on the note's text
//  storage) and once with it off (nothing on it). What the two launches wrote down
//  is compared outside; this file judges nothing and fails only where a step
//  cannot be made.
//
//  THE SCRIPT. The caret at the first paragraph's end; a space; t o m o, slowly, so
//  that iOS has the time to offer "tomorrow" in grey; Space, which takes it; a space
//  if the paragraph does not end in one; t e h, Space, which iOS corrects. The note
//  is left, and the app writes down what its edit trace held and what is stored.
//
//  THE CASE (VM-310), two more tests, each over one of the sitting's notes, with Record
//  on. The caret at the note's very end; Return; t o m o r; three seconds, so that iOS's
//  grey letters stand; the note's Back. Once the note is opened again at once and read
//  then and five seconds later; once five seconds pass on the Library first. The six keys
//  are tapped with nothing read between them: the editor makes a block of an open tail
//  that has been still for two seconds, and a page read after each key takes longer than
//  that. Whether a run reached the case, and how it ended, is read from the record and
//  from the times told here; no test says it.
//
//  THREE MORE WAYS OUT OF IT, the same words typed the same way. Put away with Home while
//  the grey letters stand, ended from outside five seconds later, and the note opened in a
//  second launch: the record then has two headers in one run. Left by the swipe from the
//  screen's left edge. Left by Back as soon after the last key as this file can: Back's
//  place is read with the keys' and nothing is read before the press, so of that run only
//  the record says whether it reached the case.
//
//  THE ROWS, a test for each: the steps a person does at the sitting, in that row's own note, by
//  the keyboard and by touch. Each note is opened by its title, left by Back, opened again and left
//  for good. Nothing is read from the screen between the keys of a word. Where a row waits for the
//  mark to read "Now" or "Again", the screen is read for that alone, ten seconds at the most; a word
//  that does not come is told, and the steps go on. The mark always reads some word, so where no
//  reading of the run has had one the runner cannot see it: then the clock stands in for it, the next
//  step coming at a time counted from the last key or from the handle let go, and the line of that
//  step says "BY THE CLOCK". Three of the rows end with whether the mark asks
//  for the row's spare: the same test types into it, with the spare's title in MEASURING_NOTE. A row
//  needs the notes made anew, and most need the probes switched on by the app's own "Start
//  recording", since an argument of a launch turns Record on and no probe. This file cannot see
//  whether a visit was armed: the record has it in the visit's first line.
//
//  THE ROWS OF THE GREY LETTERS, nine more, each looked at once more five seconds after the reopening.
//  Seven begin a word for iOS to finish: t o m o r at the first paragraph's end or on a new line at the
//  note's, and two seconds later the letters behind the last r that nobody typed are told, or that there
//  are none. Then one act: a tap on the letters themselves, one more key, Backspace, Takes, Back, a wait
//  past the editor's idle moment, or Home and the app brought back by its icon. Only the tap needs the
//  letters, and stops without them; the others go on with an ordinary word. The tap goes to where a
//  picture has the letters drawn, and never to the keyboard's own bar, which can offer the same word. Two
//  rows type t e h, which iOS corrects.
//
//  THE OTHER ROWS, seven more, looked at once more after the reopening like those. Takes right after Return, and
//  Takes at rest with the keyboard watched for three seconds afterwards. A word right after Return on a list
//  line. A text typed over a selection from the first block into the third where no mark says that the
//  selection reached it: the handle's own place says it. Backspace under a locked paragraph, with one letter
//  after it. Backspace held until the last paragraph is gone, with a short word after it; and the same begun after
//  the letters of MEASURING_LETTERS_FIRST, a space and "so" where none are given. And the long note:
//  a reading of the screen holds the first 512 letters of a text and no more, so what is told of that note's
//  text says so, and what lies further down is in the pictures and in the record. The letters typed over a
//  selection are counted: how many were asked for, and which of them the page has.
//
//  THE LONG NOTE'S END, one test, in which nothing is typed: hard flicks down until the page moves no further,
//  the way back by the status bar, and the scroll bar held and drawn to the page's foot.
//
//  A FINGER ON THE MEASURING SCREEN, one test: the recording handed to the system's share sheet and
//  nothing chosen there, the notes reset by the question's own "Start over" and made anew, and the
//  recording started, which switches the probes on. So it comes before the rows, and leaves them
//  fresh notes. In Settings it presses "Measuring…" and nothing else: Settings has doors of other
//  kinds, and of a page that is not this run's nothing is told and no picture is taken.
//
//  THE APP'S NAME, one test: on the switcher's card, as the Home Screen's own process has it, and in the
//  simulator's Settings app, on the row and on the page of this app. The two halves do not wait for
//  each other: where one cannot be reached this file tells what is there, the other goes on, and the
//  run ends as one that missed. Nothing in Settings is changed. The card's picture is cut to the card,
//  since cards of other apps can stand beside it.
//
//  WHAT A LAUNCH MADE HERE MAY NEVER SHOW is a new library's words card, since the
//  runner may be recording the screen. So the app is launched over a library that a
//  launch without a runner has opened, with the argument that ends it where none
//  stands; and nothing here reads the screen before the app has said that its shell
//  is up and the note or the notes stand. (`MeasuringRehearsal`;
//  `notes/plans/vm-297-phone-editor-measuring-build.md`, D-15 and D-36.)
//
//  RUN IT (from App/Variorum/, on a simulator of its own, under a held stage claim),
//  one test at a time:
//    xcodebuild build-for-testing -project Variorum.xcodeproj -scheme TK2SpikeUITests \
//      -configuration Debug -destination 'generic/platform=iOS Simulator' \
//      -derivedDataPath DerivedData/<yours>
//    xcodebuild test-without-building -project Variorum.xcodeproj -scheme TK2SpikeUITests \
//      -configuration Debug -destination 'id=<the simulator>' -derivedDataPath DerivedData/<yours> \
//      -parallel-testing-enabled NO -collect-test-diagnostics never \
//      -only-testing:VariorumMobileUITests/MeasuringTypedUITests/testTypedWithRecordOn
//  With TEST_RUNNER_MEASURING_RUN_DIR set, its lines and its pictures go to that folder.
//  With TEST_RUNNER_MEASURING_NOTE set to a title of the sitting's, the case or the row is typed
//  into that note: a second run needs a copy that nobody has typed into, and a spare is one.
//

import UIKit
import XCTest
import notify

@MainActor
final class MeasuringTypedUITests: XCTestCase {
    private var app: XCUIApplication!
    private var told: [String] = []
    private var shellIsUp = false
    private var firstKeyAt: Date?
    /// Whether any reading of the screen in this run has had a word of the mark's.
    private var theMarkWasRead = false
    /// Set in the long note alone, where nothing is asked of the app that a reading has told already.
    private var knownScreen: CGRect?
    /// What each reading of the long note took.
    private var readingsOfTheLongNote: [Double] = []

    /// The words the app makes the note of (`MeasuringRehearsal.typedParagraphs`).
    private static let paragraphs = ["The boat leaves", "A blue door stands open", "Rain fell on the roof"]
    /// After each key: long enough for the keyboard's own answer to it to stand.
    private static let betweenKeys = 2.0

    func testTypedWithRecordOn() throws { try drive { try self.theComparison(recordOn: true) } }
    func testTypedWithRecordOff() throws { try drive { try self.theComparison(recordOn: false) } }
    func testTheCaseReopenedAtOnce() throws { try drive { try self.theCase(in: "1a++", onTheLibrary: 0) } }
    func testTheCaseAfterFiveSeconds() throws { try drive { try self.theCase(in: "1b", onTheLibrary: 5) } }
    func testPutAwayAndEnded() throws { try drive { try self.theCasePutAwayAndEnded(in: "1a++") } }
    func testLeftByTheSwipe() throws { try drive { try self.theCaseLeftByTheSwipe(in: "1a · 1") } }
    func testBackAtOnce() throws { try drive { try self.theCaseWithBackAtOnce(in: "1a · 2") } }

    func testRow1c2() throws { try drive { try self.theTailAtRest(in: "1c · 2") } }
    func testRow1c4() throws { try drive { try self.takesAskedTwice(in: "1c · 4") } }
    func testRow1c5() throws { try drive { try self.takesAskedAndLeftAtOnce(in: "1c · 5") } }
    func testRow1h() throws { try drive { try self.typedOverASelection(in: "1h") } }
    func testRow1e1() throws { try drive { try self.typedAfterTheSmallChange(in: "1e · 1") } }
    func testRow1e2() throws { try drive { try self.typedAfterTheSmallChange(in: "1e · 2") } }
    func testRow1e3() throws { try drive { try self.typedAfterTheSmallChange(in: "1e · 3") } }
    func testRow1d() throws { try drive { try self.typedAfterTheSheet(in: "1d") } }
    func testRowS() throws { try drive { try self.theStepsOfS(in: "S") } }

    func testRow1a1() throws { try drive { try self.aWordBegun(in: "1a · 1", then: .tapTheLetters) } }
    func testRow1a2() throws { try drive { try self.aWordBegun(in: "1a · 2", then: .typeX) } }
    func testRow1a3() throws { try drive { try self.aWordBegun(in: "1a · 3", then: .backspace) } }
    func testRow1a4() throws { try drive { try self.aWordBegun(in: "1a · 4", then: .takes) } }
    func testRow1a5() throws { try drive { try self.aWordBegun(in: "1a · 5", then: .back) } }
    func testRow1aPlus() throws { try drive { try self.aWordBegunAndLetAlone(in: "1a+") } }
    func testRow1aPlusPlus() throws { try drive { try self.aWordBegunAndTheAppPutAway(in: "1a++") } }
    func testRow1b() throws { try drive { try self.aWordForIOSToCorrect(in: "1b") } }
    func testRow1bPlus() throws { try drive { try self.aCorrectedWordAndTwoBackspaces(in: "1b+") } }

    func testRow1c1() throws { try drive { try self.takesRightAfterReturn(in: "1c · 1") } }
    func testRow1c3() throws { try drive { try self.theTailAtRestAndTheKeyboardAfterwards(in: "1c · 3") } }
    func testRow1e4() throws { try drive { try self.typedAfterAListLine(in: "1e · 4") } }
    func testRow1f1() throws { try drive { try self.typedOverASelectionWithNoMark(in: "1f · 1") } }
    func testRow1f2() throws { try drive { try self.backspaceUnderALockedParagraph(in: "1f · 2") } }
    func testRowHeldBackspace() throws { try drive { try self.backspaceHeld(in: "held Backspace") } }
    func testRowHeldBackspaceFromLater() throws { try drive { try self.backspaceHeldFromLater(in: "held Backspace") } }
    func testRowLong() throws { try drive { try self.theStepsOnTheLongNote(in: "long") } }
    func testLongNotesEnd() throws { try drive { try self.theWayToTheLongNotesEnd(in: "long") } }

    func testAFingerOnTheScreen() throws { try drive { try self.theScreensActs() } }
    func testTheAppsName() throws { try drive { try self.theAppsName() } }

    private func theComparison(recordOn: Bool) throws {
        try launch(recordOn: recordOn)
        try typeTheScript()
        try leaveAndHaveItWrittenDown()
    }

    private func drive(_ parts: () throws -> Void) throws {
        continueAfterFailure = false
        app = XCUIApplication(bundleIdentifier: "io.lduarte.VariorumMeasuring")
        defer {
            app.terminate()
            keepWhatWasTold()
        }
        do {
            try parts()
            tell("done")
        } catch {
            tell("STOPPED: \(error)")
            shoot("stopped")
            throw error
        }
    }

    // MARK: The three parts

    private func launch(recordOn: Bool) throws {
        let clock = Calendar.current.dateComponents([.hour, .minute, .second], from: Date())
        let title = String(
            format: "Typed %@ %02d%02d%02d", recordOn ? "on" : "off", clock.hour ?? 0, clock.minute ?? 0, clock.second ?? 0)
        try launch(recordOn: recordOn, ["-MeasuringTyped", title], until: "its shell is up and the note is made")
        tell("the app is ready; the note is \(quoted(title))")

        try press(button("Library"), "the bar's Library")
        pause(1.5)
        try press(
            onscreen(app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", title)), wait: 6),
            "the note's row in the Library")
        pause(2.5)
        let page = try read()
        guard page.text == Self.paragraphs.joined(separator: "\n") else {
            throw stop("the page opened does not read as the note was made: \(quoted(page.text))")
        }
        tell("the note is open, word for word")
    }

    /// The app's own word is waited for with nothing asked of the screen. Without an answer for Record it is as the app has
    /// it stored.
    private func launch(recordOn: Bool?, _ more: [String], until said: String) throws {
        MobileKeyboardRevealUITests.setHardwareKeyboard(attached: false)
        // An argument with no value stands last: the system reads what follows a dashed word as its value.
        app.launchArguments = (recordOn.map { ["-VariorumMeasuringRecord", $0 ? "YES" : "NO"] } ?? [])
            + ["-VariorumMobileEditTraceArmed", "YES"] + more + ["-MeasuringLibraryStands"]
        let ready = XCTDarwinNotificationExpectation(notificationName: "io.lduarte.VariorumMeasuring.typed.ready")
        app.launch()
        guard XCTWaiter().wait(for: [ready], timeout: 90) == .completed else {
            throw stop("the app never said that \(said)")
        }
        shellIsUp = true
    }

    private func typeTheScript() throws {
        let page = onscreen(
            app.textViews.matching(NSPredicate(format: "label !=[c] 'Quick note'")), wait: 4).frame
        let line = firstLine(in: page)
        tell("the page is at \(whole(page)); its first line is drawn at \(line.map { "\(Int($0))" } ?? "a place not found")")
        tap(at: CGPoint(x: page.maxX - 30, y: line ?? page.minY + 21))
        try waitForTheKeyboard()
        // A keyboard that has just risen reads its words from the disk. The picture is taken inside the six seconds.
        let risen = Date()
        shoot("0-before-the-first-key")
        tell("before the first key: iOS's own card over the keyboard \(keyboardsCardWasPassed ? "stood and was passed" : "did not stand")")
        pause(until: risen.addingTimeInterval(6))

        var typed = Self.paragraphs[0]
        try typeKey(" ")
        typed += " "
        var now = try read()
        // By its beginning: iOS may offer a word in grey after the space already.
        guard now.paragraphs.first?.hasPrefix(typed) == true, now.paragraphs.dropFirst() == Self.paragraphs.dropFirst() else {
            throw stop("the caret was not at the first paragraph's end: the page reads \(quoted(now.text))")
        }
        for letter in ["t", "o", "m", "o"] {
            try typeKey(letter)
            typed += letter
        }
        now = try read()
        let deadline = Date().addingTimeInterval(6)
        while now.paragraphs.first == typed, Date() < deadline {
            pause(0.5)
            now = try read()
        }
        tell("a grey completion stands after the keys: \(now.paragraphs.first == typed ? "NO" : "yes"), "
            + "the paragraph reads \(quoted(now.paragraphs.first)); "
            + "the keyboard's bar offers \(quoted(now.offers.joined(separator: " | ")))")
        shoot("1-before-the-space")

        try typeKey(" ")
        now = try read()
        let taken = now.paragraphs.first?.hasPrefix(Self.paragraphs[0] + " tomorrow") == true
        tell("the paragraph holds tomorrow after Space: \(taken ? "yes" : "NO")")
        shoot("2-after-the-space")
        if now.paragraphs.first?.hasSuffix(" ") != true {
            tell("one more space, since the paragraph does not end in one")
            try typeKey(" ")
        }
        for letter in ["t", "e", "h"] { try typeKey(letter) }
        try typeKey(" ")
        pause(1)
        now = try read()
        let corrected = now.paragraphs.first?.hasSuffix(" the ") == true
        tell("iOS corrected teh: \(corrected ? "yes" : "NO"), the page reads \(quoted(now.text))")
        shoot("3-after-the-correction")
    }

    private func leaveAndHaveItWrittenDown() throws {
        try press(onscreen(app.navigationBars.buttons, wait: 3), "the note's Back")
        pause(3)
        let written = XCTDarwinNotificationExpectation(notificationName: "io.lduarte.VariorumMeasuring.typed.written")
        notify_post("io.lduarte.VariorumMeasuring.typed.write")
        guard XCTWaiter().wait(for: [written], timeout: 30) == .completed else {
            throw stop("the app never said that it wrote the run down")
        }
        tell("the note is left and the app has written the run down")
    }

    // MARK: The case

    /// `MeasuringList`'s notes, which this process cannot reach. In one paragraph of each a copy's own word stands before the
    /// last.
    private static let sittingsNote: ListsNote = (
        above: ["Alpha first paragraph", "- Bravo second item"], marked: "Charlie last paragraph ", end: " grove", below: [])
    private static let sittingsNoteOfPlainLines: ListsNote = (
        above: ["Alpha one", "Beta two"], marked: "Gamma three ", end: " grove", below: [])
    private static let noteEndingInAListLine: ListsNote = (
        above: [], marked: "Alpha first paragraph ", end: " grove", below: ["- Delta first item"])
    private static let noteWithALockedParagraph: ListsNote = (
        above: ["Alpha locked paragraph"], marked: "Beta open paragraph ", end: " grove", below: [])
    private static let noteForAHeldBackspace: ListsNote = (
        above: [], marked: "First one ", end: " grove", below: [
            "Second two",
            "Third three goes on for a while, past an old wall and a low gate, until it comes down to the water at last",
        ])
    private typealias ListsNote = (above: [String], marked: String, end: String, below: [String])
    /// After each of the case's keys: longer than the grey letters take, and with the tap's own 0.4 s well under the
    /// editor's two seconds.
    private static let betweenTheCasesKeys = 0.7
    private static let letters = ["t", "o", "m", "o", "r"]
    private static let theCasesKeys = ["return"] + letters

    private func theCase(in planned: String, onTheLibrary seconds: Double) throws {
        let (title, made) = try openToType(in: planned, "on the Library for \(Int(seconds)) s before it is opened again")
        try typeTheTail(under: made)
        let left = try leave("the first Back")
        let again = try openAgain(title, after: left, onTheLibrary: seconds)
        try tellOfIt(again, over: made, fiveSecondsLaterToo: seconds == 0)
        try leaveForTheLastTime()
    }

    /// The ending is the runner's own, from outside. Whether Home had put the app away by then is read from the record: the
    /// runner's state of the app can be old, so it is told as a fact and no step leans on it.
    private func theCasePutAwayAndEnded(in planned: String) throws {
        let (title, made) = try openToType(in: planned, "put away, ended five seconds later, and opened in another launch")
        try typeTheTail(under: made, picture: "1-before-home")
        let page = try read()
        let home = Date()
        XCUIDevice.shared.press(.home)
        tell("Home: pressed at \(clock(home)), as the page read \(quoted(page.text))")
        // From here to the second launch's own word the screen is neither read nor kept.
        shellIsUp = false
        pause(until: home.addingTimeInterval(5))
        tell("five seconds after Home the runner has the app as \(named(app.state)); whether it was put away, the record says")

        let ending = Date()
        app.terminate()
        tell("the app was ended from outside: asked at \(clock(ending)), \(span(home, ending)) after Home; "
            + "\(span(ending, Date())) later it is \(named(app.state))")
        let launched = Date()
        try launchOverTheSittingsNotes()
        tell("launched again at \(clock(launched)), and its shell is up \(span(launched, Date())) after that")
        try press(button("Library"), "the bar's Library")
        pause(1.5)
        let again = try openAgain(title, after: home, "that Home", onTheLibrary: 0)
        try tellOfIt(again, over: made, fiveSecondsLaterToo: true)
        try leaveForTheLastTime()
    }

    private func theCaseLeftByTheSwipe(in planned: String) throws {
        let (title, made) = try openToType(in: planned, "left by the swipe from the screen's left edge")
        try typeTheTail(under: made, picture: "1-before-the-swipe")
        let height = writingPage().frame.minY + Self.underTheText
        let across = app.frame.width * 0.85
        let page = try read()
        let began = Date()
        place(CGPoint(x: 1, y: height)).press(
            forDuration: 0.05, thenDragTo: place(CGPoint(x: across, y: height)), withVelocity: .default, thenHoldForDuration: 0)
        tell("the swipe: begun at \(clock(began)), took \(span(began, Date())), as the page read \(quoted(page.text))")
        try waitUntilItIsGone(made, after: began, "that swipe")
        let again = try openAgain(title, after: began, "that swipe", onTheLibrary: 0)
        try tellOfIt(again, over: made, fiveSecondsLaterToo: true)
        try leaveForTheLastTime()
    }

    private func theCaseWithBackAtOnce(in planned: String) throws {
        let (title, made) = try openToType(in: planned, "left by Back at once after the last key")
        let places = try keysOnceTheCaretStands(under: made)
        let door = onscreen(app.navigationBars.buttons, wait: 3)
        guard door.exists, door.isHittable else { throw stop("the note's Back cannot be pressed") }
        let back = CGPoint(x: door.frame.midX, y: door.frame.midY)

        let taps = tapInTurn(places, pausingAfterTheLast: false)
        let pressed = Date()
        tap(at: back)
        tellOf(taps, Self.theCasesKeys)
        let last = taps.last ?? (pressed, pressed)
        tell("the first Back: pressed at \(clock(pressed)), \(span(last.began, pressed)) after the last key's tap began and "
            + "\(span(last.ended, pressed)) after it ended, by its place; the page was not read before it")
        try waitUntilItIsGone(made, after: pressed, "that Back")
        let again = try openAgain(title, after: pressed, onTheLibrary: 0)
        try tellOfIt(again, over: made, fiveSecondsLaterToo: true)
        try leaveForTheLastTime()
    }

    // MARK: The rows

    /// Return and `Dog` at the note's end, and Takes once the mark reads "Now".
    private func theTailAtRest(in planned: String) throws {
        try theRow(planned) { _ in
            _ = try self.dogAndTakesOnceItReadsNow()
            return nil
        }
    }

    /// `done`: when Done was pressed, and nil where no sheet opened.
    private func dogAndTakesOnceItReadsNow() throws -> (pressed: Date, done: Date?) {
        let seen = try typeDogAndWaitForNow().seen
        let now = picture()
        let pressed = try pressTakes(on: seen.page, orByTheClock: seen.clock)
        keep(now, as: "1-now")
        return (pressed, try doneIfASheetOpened(after: pressed))
    }

    /// The same, and Takes once more as the writer is let go.
    private func takesAskedTwice(in planned: String) throws {
        try theRow(planned, hasASpare: true) { _ in
            let (atRest, last) = try self.typeDogAndWaitForNow()
            let now = self.picture()
            let first = try self.pressTakes(on: atRest.page, orByTheClock: atRest.clock)
            self.keep(now, as: "1-now")
            let seen = try self.waitForTheMark(
                "Again", after: first, "the takes button was pressed", orByTheClock: self.clockAfterTheKey(last, 6.5))
            let again = self.picture()
            if seen.page.done == nil {
                let second = try self.pressTakes(
                    on: seen.page, "the takes button, the second time", orByTheClock: seen.clock)
                self.keep(again, as: "2-again")
                _ = try self.doneIfASheetOpened(after: second)
            } else {
                self.keep(again, as: "2-again")
                self.tell("THE TAKES BUTTON IS NOT PRESSED A SECOND TIME: a sheet stands over it since the first")
                _ = try self.doneIfASheetOpened(after: first)
            }
            return nil
        }
    }

    /// The same up to the first press, then Back at once: its place is read with the mark's word, and nothing after that.
    private func takesAskedAndLeftAtOnce(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true, hasASpare: true) { made in
            let seen = try self.typeDogAndWaitForNow().seen
            guard let back = seen.page.back else {
                throw self.stop("the note's Back is not on the screen: \(self.everything(on: seen.page))")
            }
            let now = self.picture()
            let pressed = try self.pressTakes(on: seen.page, orByTheClock: seen.clock)
            let left = Date()
            self.tap(at: self.middle(back))
            self.tell("the first Back: pressed at \(self.clock(left)), \(self.span(pressed, left)) after the takes button, "
                + "by its place; the page was not read before it")
            self.keep(now, as: "1-now")
            try self.waitUntilItIsGone(made, after: left, "that Back")
            return left
        }
    }

    /// A selection drawn from the first block into the third, and `New text` over it while it is let alone.
    private func typedOverASelection(in planned: String) throws {
        try theRow(planned, over: Self.sittingsNoteOfPlainLines, hasASpare: true) { _ in
            let seen = try self.drawASelectionIntoTheThirdLine()
            let selection = self.picture()
            if let clock = seen.clock { self.waitForTheClock(clock, "the typing begins") }
            try self.typeOut("New text", on: seen.page)
            self.keep(selection, as: "1-the-selection")
            return nil
        }
    }

    /// The caret at the end of the second paragraph, the note's one change by its button, and ten letters after it.
    private func typedAfterTheSmallChange(in planned: String) throws {
        try theRow(planned) { _ in
            let (page, lines) = try self.theThreeLines()
            let end = CGPoint(x: page.maxX - 30, y: lines[1][0].midY)
            let settled = try self.tapThePage(at: end, "at the second paragraph's end")
            self.shoot("1-the-button")
            guard let button = settled.change else {
                throw self.stop("the button Change is not on the note's row, where a visit armed for the first probe has it; "
                    + "on the screen: \(self.everything(on: settled))")
            }
            let pressed = Date()
            self.tap(at: self.middle(button))
            // Longer than a keyboard takes to go down.
            self.pause(until: pressed.addingTimeInterval(1))
            let after = try self.read()
            self.tell("the button Change, at \(self.whole(button)): pressed at \(self.clock(pressed)); "
                + "\(self.span(pressed, after.at)) later \(self.whatStands(on: after))")
            try self.typeOut("abcdefghij", on: after)
            return nil
        }
    }

    /// Takes on the first paragraph, its sheet closed by Done, and a word typed without a touch on the page.
    private func typedAfterTheSheet(in planned: String) throws {
        try theRow(planned) { _ in
            let lines = try self.theThreeLines().lines
            guard lines[0].count == 3 else {
                throw self.stop("the first line is not drawn as three words, but as \(lines[0].count)")
            }
            let settled = try self.tapThePage(at: self.middle(lines[0][1]), "on the first paragraph's second word")
            let pressed = try self.pressTakes(on: settled)
            guard let done = try self.doneIfASheetOpened(after: pressed) else {
                throw self.stop("no sheet opened, so there is no Done to press")
            }
            self.pause(until: done.addingTimeInterval(2))
            let after = try self.read()
            self.shoot("1-two-seconds-after-done")
            self.tell("\(self.span(done, after.at)) after Done \(self.whatStands(on: after))")
            try self.typeOut("word", on: after)
            return nil
        }
    }

    /// A word taken from iOS's grey letters in the first paragraph, a new paragraph at the end, Takes a moment after it, and
    /// one more word there.
    private func theStepsOfS(in planned: String) throws {
        try theRow(planned) { _ in
            let (page, _, settled) = try self.theCaretAtTheFirstEnd()
            try self.typeOut(" tomor ", on: settled)
            self.pause(Self.betweenTheCasesKeys)
            let taken = try self.read()
            self.tell("after the second space \(self.whatStands(on: taken))")

            let end = self.theVeryEnd(of: page)
            self.tap(at: end)
            self.pause(1)
            try self.typeOut("\nDog", on: taken)
            self.pause(Self.betweenTheCasesKeys)
            let pressed = try self.pressTakes(on: taken)
            // With a line of words in a sheet's place the words are in what this tells.
            if let done = try self.doneIfASheetOpened(after: pressed) { self.pause(until: done.addingTimeInterval(2)) }
            var after = try self.read()
            self.shoot("1-after-takes")
            self.tell("\(self.span(pressed, after.at)) after the takes button \(self.whatStands(on: after))")
            if !after.hasTheKeyboard {
                self.tell("NO KEYBOARD STANDS, so one tap on the page comes before the word")
                after = try self.tapThePage(at: end, "at the page's end", settling: 1)
            }
            try self.typeOut(" walks", on: after)
            return nil
        }
    }

    // MARK: The rows of the grey letters

    private enum Act { case tapTheLetters, typeX, backspace, takes, back }

    /// A word begun at the first paragraph's end, one act two seconds later, and the page two seconds after that. Back alone
    /// comes at once, while the letters stand.
    private func aWordBegun(in planned: String, then act: Act) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let (page, line, settled) = try self.theCaretAtTheFirstEnd()
            let last = try self.typeOut(" " + Self.begun, on: settled)
            let typed = Self.sittingsNote.above[0] + " " + Self.begun
            let (stands, grey) = try self.theBegunWord(typed, after: last)
            let moment: Date, what: String
            switch act {
            case .tapTheLetters:
                guard let grey, !grey.isEmpty else { throw self.stop("there are no grey letters to tap") }
                let (letters, how) = try self.whereTheyAreDrawn(grey, on: page, line: line)
                (moment, what) = (Date(), "the tap on the letters")
                self.tap(at: self.middle(letters))
                self.tell("the letters \(self.quoted(grey)) are drawn at \(self.whole(letters)), found \(how); "
                    + "one tap in their middle at \(self.clock(moment)), \(self.span(last.began, moment)) after the last key's "
                    + "tap began")
            case .typeX:
                (moment, what) = (try self.tapKey("x", "x", on: stands, after: last).began, "the tap of x")
            case .backspace:
                (moment, what) = (
                    try self.tapKey("delete", "Backspace", on: stands, after: last).began, "the tap of Backspace")
            case .takes:
                let pressed = try self.pressTakes(on: stands)
                let done = try self.doneIfASheetOpened(after: pressed)
                (moment, what) = (done ?? pressed, done == nil ? "the takes button" : "Done")
            case .back:
                return nil
            }
            self.pause(until: moment.addingTimeInterval(2))
            let after = try self.read()
            self.shoot("2-two-seconds-after-it")
            self.tell("\(self.span(moment, after.at)) after \(what) \(self.whatStands(on: after))")
            return nil
        }
    }

    /// The word begun on a new line and never taken, past the moment at which the editor makes a block of a line at rest.
    private func aWordBegunAndLetAlone(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let last = try self.beginAWordOnANewLine()
            _ = try self.theBegunWord(Self.begun, after: last)
            // Five seconds by the clock and not three: the letters are read and pictured first, and that can take three.
            let seen = try self.waitForTheMark(
                "Now", after: last.began, "the last key's tap began", orByTheClock: self.clockAfterTheKey(last, 5))
            if let clock = seen.clock { self.waitForTheClock(clock, "the page is read") }
            let page = try self.read()
            self.shoot("2-past-the-idle-moment")
            self.tell("\(self.span(last.began, page.at)) after the last key's tap began "
                + "\(self.lettersNobodyTyped(behind: Self.begun, on: page)); \(self.whatStands(on: page))")
            return nil
        }
    }

    /// The same word, Home while the letters stand, and the app in front again three seconds later. What the runner takes the
    /// app's state to be is not asked: it can be old. Whether the app was away is read from the record.
    private func aWordBegunAndTheAppPutAway(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let last = try self.beginAWordOnANewLine()
            _ = try self.theBegunWord(Self.begun, after: last)
            let page = try self.read()
            let home = Date()
            XCUIDevice.shared.press(.home)
            // Until the page stands again nothing of the app's is told, and no picture is taken.
            self.shellIsUp = false
            self.tell("Home: pressed at \(self.clock(home)), \(self.span(last.began, home)) after the last key's tap began, "
                + "as the page read \(self.quoted(page.text))")
            self.pause(until: home.addingTimeInterval(3))
            let (asked, how) = self.askForTheAppAgain()
            self.tell("the app was asked for again at \(self.clock(asked)), \(self.span(home, asked)) after Home, \(how)")
            let back = try self.theNotesPageAgain(after: asked)
            self.shoot("2-in-front-again")
            self.tell("the note's page stands again, read \(self.span(asked, back.at)) after that; "
                + "\(self.lettersNobodyTyped(behind: Self.begun, on: back)); \(self.whatStands(on: back))")
            return nil
        }
    }

    private func aWordForIOSToCorrect(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let last = try self.typeOut(" teh ", on: self.theCaretAtTheFirstEnd().settled)
            self.pause(until: last.ended.addingTimeInterval(1))
            let page = try self.read()
            self.shoot("1-after-the-second-space")
            self.tell("\(self.span(last.began, page.at)) after the last key's tap began \(self.whatStands(on: page))")
            return nil
        }
    }

    /// Return right after the word, and Backspace twice. The keys and Back come a second and a half apart, so that the
    /// editor makes no block of the open line meanwhile; so Back is pressed by its place, and the one picture is written
    /// down after it.
    private func aCorrectedWordAndTwoBackspaces(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { made in
            let apart = 1.5
            let settled = try self.tapThePage(at: self.theVeryEnd(of: self.writingPage().frame), "at the note's very end")
            var last = try self.typeOut(" teh\n", on: settled)
            var began = [last.began]
            var page = try self.readBetweenTheKeys(after: last, "Return")
            for which in ["the first Backspace", "the second Backspace"] {
                self.pause(until: last.began.addingTimeInterval(apart))
                last = try self.tapKey("delete", which, on: page, after: last)
                began.append(last.began)
                page = try self.readBetweenTheKeys(after: last, which)
            }
            let picture = self.picture()
            guard let back = page.back else {
                throw self.stop("the note's Back is not on the screen: \(self.everything(on: page))")
            }
            self.pause(until: last.began.addingTimeInterval(apart))
            let left = Date()
            self.tap(at: self.middle(back))
            began.append(left)
            self.tell("the first Back: pressed at \(self.clock(left)), \(self.span(last.began, left)) after the second "
                + "Backspace's tap began, by its place; the page was last read \(self.span(page.at, left)) before it")
            let gaps = zip(began.dropFirst(), began).map { $0.timeIntervalSince($1) }
            self.tell("from Return to the first Backspace, to the second, to Back: "
                + "\(gaps.map { String(format: "%.2f", $0) }.joined(separator: ", ")) s; "
                + "the editor's clock over an open tail is 2.00 s")
            self.keep(picture, as: "1-after-the-second-backspace")
            try self.waitUntilItIsGone(made, after: left, "that Back")
            return left
        }
    }

    // MARK: Their parts

    /// The word that iOS finishes in grey, as far as it is typed.
    private static let begun = letters.joined()

    private func beginAWordOnANewLine() throws -> Tap {
        let settled = try tapThePage(at: theVeryEnd(of: writingPage().frame), "at the note's very end")
        return try typeOut("\n" + Self.begun, on: settled)
    }

    /// Two seconds after the last key. `typed`: the paragraph up to the last letter typed. `grey`: nil where no paragraph
    /// begins so, and empty where nothing stands behind it.
    private func theBegunWord(_ typed: String, after last: Tap) throws -> (page: Page, grey: String?) {
        pause(until: last.ended.addingTimeInterval(2))
        let page = try read()
        shoot("1-the-word-begun")
        tell("\(span(last.began, page.at)) after the last key's tap began \(lettersNobodyTyped(behind: typed, on: page)); "
            + whatStands(on: page))
        return (page, whatStandsBehind(typed, on: page))
    }

    /// The first letter of a line can have been made a capital.
    private func whatStandsBehind(_ typed: String, on page: Page) -> String? {
        page.paragraphs.first { $0.lowercased().hasPrefix(typed.lowercased()) }.map { String($0.dropFirst(typed.count)) }
    }

    /// The page's text does not say which letters are grey: whatever stands behind the typed ones is iOS's.
    private func lettersNobodyTyped(behind typed: String, on page: Page) -> String {
        guard let behind = whatStandsBehind(typed, on: page) else {
            return "NO PARAGRAPH BEGINS WITH \(quoted(typed)), so whether grey letters stand is not told"
        }
        return behind.isEmpty ? "NO GREY LETTERS stand behind the last r"
            : "behind the last r stand letters nobody typed, \(quoted(behind))"
    }

    /// One key where that reading of the screen has it.
    private func tapKey(_ name: String, _ what: String, on page: Page, after before: Tap?) throws -> Tap {
        try needTheKeyboard(on: page, for: what)
        let taps = tapInTurn(try places(of: [name], on: page), pausingAfterTheLast: false)
        guard let now = taps.last else { throw stop("there was no key to press") }
        let since = before.map { "\(span($0.began, now.began)) after the one before it" } ?? "the first"
        tell("\(what): its tap began at \(clock(now.began)), \(since), and took \(span(now.began, now.ended))")
        return now
    }

    private func needTheKeyboard(on page: Page, for what: String) throws {
        guard !page.hasTheKeyboard else { return }
        // As in `typeOut`: the record goes to the disk a second after a line.
        pause(2)
        throw stop("NO KEYBOARD STANDS, so \(what) is not pressed: \(whatStands(on: page))")
    }

    private func readBetweenTheKeys(after last: Tap, _ what: String) throws -> Page {
        pause(until: last.ended.addingTimeInterval(0.3))
        let page = try read()
        tell("\(span(last.began, page.at)) after the tap of \(what) began \(whatStands(on: page))")
        return page
    }

    /// The letters right of the caret on that line, by pictures of it: the first word of them. They can be too light for the
    /// limit that finds a word's ink, so this search has a lower one, held against the paper at the line's right end. The
    /// caret is known by its colour. It blinks, so several pictures are looked at, and where none has it the letters are
    /// those behind the last dark one. What is found is held against how many letters there are.
    private func whereTheyAreDrawn(
        _ grey: String, on page: CGRect, line: CGRect
    ) throws -> (frame: CGRect, how: String) {
        let pictures = 6
        var withACaret = 0
        var behindTheDark: CGRect?
        for n in 1...pictures {
            let drawn = try theTopDrawn(of: page)
            let rows = drawn.rows(from: line.minY, to: line.maxY), columns = 0..<drawn.wide
            let paper = drawn.grey(drawn.wide - 1, (rows.lowerBound + rows.upperBound) / 2)
            let strength = columns.map { x in rows.map { abs(drawn.grey(x, $0) - paper) }.max() ?? 0 }
            func letters(from column: Int) -> CGRect? {
                let words = drawn.stretches(of: min(column, drawn.wide)..<drawn.wide, closing: 2.5) { strength[$0] > 20 }
                guard let first = words.first, let last = words.last else { return nil }
                let each = CGFloat(last.upperBound - first.lowerBound) / drawn.scale / CGFloat(grey.count)
                return (3...20).contains(each) ? drawn.place(first, rows) : nil
            }
            // A point further on, past the soft edge of what stands before them.
            let edge = Int(drawn.scale.rounded(.up))
            if let caret = theCaret(of: drawn, in: rows) {
                withACaret += 1
                if let found = letters(from: caret.upperBound + edge) {
                    return (found, "right of the caret, which stands at \(Int(drawn.place(caret, rows).midX)), in picture \(n)")
                }
            } else if let darkest = strength.max(), let last = strength.lastIndex(where: { $0 * 10 > darkest * 7 }) {
                behindTheDark = letters(from: last + 1 + edge) ?? behindTheDark
            }
            pause(0.1)
        }
        if withACaret == 0, let behindTheDark {
            return (behindTheDark, "behind the last dark letter, since NO CARET is seen in \(pictures) pictures")
        }
        throw stop("the letters \(quoted(grey)) stand in the page's text and ARE NOT FOUND ON ITS FIRST LINE, at "
            + "\(whole(line)), in \(pictures) pictures, \(withACaret) of them with the caret; nothing is tapped in their stead")
    }

    /// The caret on that line, by its colour: narrow, and as high as most of the line.
    private func theCaret(of drawn: Drawn, in rows: Range<Int>) -> Range<Int>? {
        drawn.stretches(of: 0..<drawn.wide, closing: 0.5) { x in
            rows.filter { drawn.isColoured(x, $0) }.count * 2 > rows.count
        }.last { CGFloat($0.count) < 5 * drawn.scale }
    }

    /// By its icon, looked for on the Home Screen's page that stands and on the two right of it. Of what the Home Screen has
    /// the icons alone are looked at.
    private func askForTheAppAgain() -> (at: Date, how: String) {
        let home = XCUIApplication(bundleIdentifier: Self.homeScreen)
        var met: [String] = []
        for n in 0...2 {
            if n > 0 {
                let screen = home.frame, height = screen.height * 0.45
                place(CGPoint(x: screen.width * 0.85, y: height), on: home).press(
                    forDuration: 0.05, thenDragTo: place(CGPoint(x: screen.width * 0.15, y: height), on: home),
                    withVelocity: .default, thenHoldForDuration: 0)
                pause(1)
            }
            let icons = ((try? things(of: home, "the Home Screen's process")) ?? []).filter { $0.kind == .icon }
            if let icon = icons.first(where: isOurs) {
                let at = Date()
                place(middle(icon.frame), on: home).tap()
                return (at, "by its icon \(quoted(icon.label)), at \(whole(icon.frame)), pages turned: \(n)")
            }
            for icon in icons where !met.contains(icon.label) { met.append(icon.label) }
        }
        let at = Date()
        app.activate()
        return (at, "BY THE RUNNER and not by its icon, which is not among the Home Screen's: \(listed(met))")
    }

    /// The first reading that has the note's words. Of one that has not nothing is told, and where none comes no picture is
    /// taken.
    private func theNotesPageAgain(after asked: Date) throws -> Page {
        shellIsUp = true
        let deadline = asked.addingTimeInterval(12)
        while Date() < deadline {
            if let page = try? read(), page.text?.isEmpty == false { return page }
            pause(0.1)
        }
        shellIsUp = false
        throw stop("THE NOTE'S PAGE DOES NOT STAND AGAIN \(span(asked, Date())) after the app was asked for; of what stands "
            + "there nothing is told and no picture is taken")
    }

    // MARK: The other rows

    /// Takes as soon after Return as this file can: its place is read before the key.
    private func takesRightAfterReturn(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let settled = try self.tapThePage(at: self.theVeryEnd(of: self.writingPage().frame), "at the note's very end")
            let key = try self.typeOut("\n", on: settled)
            let pressed = try self.pressTakes(on: settled)
            self.tell("the takes button came \(self.span(key.began, pressed)) after Return's tap began and "
                + "\(self.span(key.ended, pressed)) after it ended, with nothing read between them")
            _ = try self.doneIfASheetOpened(after: pressed)
            let after = try self.read()
            self.shoot("1-after-takes")
            self.tell("\(self.span(pressed, after.at)) after the takes button \(self.whatStands(on: after))")
            return nil
        }
    }

    /// `theTailAtRest`'s steps, and whether the keyboard comes back by itself.
    private func theTailAtRestAndTheKeyboardAfterwards(in planned: String) throws {
        try theRow(planned, fiveSecondsLaterToo: true) { _ in
            let done = try self.dogAndTakesOnceItReadsNow().done
            let page = try self.watchForTheKeyboard(
                after: done ?? Date(), done == nil ? "it was seen that no sheet stands" : "Done was pressed")
            self.shoot("2-three-seconds-later")
            self.tell("then \(self.whatStands(on: page))")
            return nil
        }
    }

    /// For three seconds from that moment nothing is touched, and the screen is read each half second.
    private func watchForTheKeyboard(after moment: Date, _ what: String) throws -> Page {
        var page: Page, looks: [String] = [], came: Date?
        repeat {
            page = try read()
            looks.append("\(span(moment, page.at)) \(page.hasTheKeyboard ? "yes" : "NO")")
            if came == nil, page.hasTheKeyboard { came = page.at }
            let halves = (page.at.timeIntervalSince(moment) * 2).rounded(.down) + 1
            if page.at < moment.addingTimeInterval(3) { pause(until: moment.addingTimeInterval(halves / 2)) }
        } while page.at < moment.addingTimeInterval(3)
        let stoodAtOnce = looks.first?.hasSuffix("yes") == true
        let ending = stoodAtOnce ? "it stood at the first look"
            : came.map { "IT CAME, first seen \(span(moment, $0)) after that" } ?? "IT DID NOT COME"
        tell("nothing is touched after \(what); whether the keyboard stands, look by look: "
            + "\(looks.joined(separator: ", ")); \(ending)")
        return page
    }

    /// Return at the end of the list line, and the next letter as soon after it as this file can.
    private func typedAfterAListLine(in planned: String) throws {
        try theRow(planned, over: Self.noteEndingInAListLine, fiveSecondsLaterToo: true) { made in
            let settled = try self.tapThePage(at: self.theVeryEnd(of: self.writingPage().frame), "at the end of the list line")
            let key = try self.typeOut("\n", on: settled)
            let last = try self.typeOut("Echo", on: settled)
            self.pause(until: last.ended.addingTimeInterval(1))
            let page = try self.read()
            self.shoot("1-after-the-word")
            let under = Array(page.paragraphs.dropFirst(made.components(separatedBy: "\n").count))
            var said = "under the list line NO LINE STANDS"
            if let line = under.first {
                let word = line.range(of: "echo", options: .caseInsensitive)
                said = "under the list line stands \(self.listed(under)); " + (word.map {
                    "it begins with \(self.quoted(String(line[..<$0.lowerBound]))), and Echo stands behind that"
                } ?? "ECHO IS NOT WHOLE IN IT")
            }
            self.tell("\(self.span(key.began, page.at)) after Return's tap began \(said); \(self.whatStands(on: page))")
            return nil
        }
    }

    /// The selection from the first block into the third in a note without a cue, and `New text` over it.
    private func typedOverASelectionWithNoMark(in planned: String) throws {
        try theRow(planned, over: Self.sittingsNoteOfPlainLines, fiveSecondsLaterToo: true) { made in
            let (page, lines, _) = try self.selectTheFirstWord()
            try self.drawTheSelectionsEnd(into: lines, on: page)
            let before = try self.read()
            self.tell("before the first key \(self.whatStands(on: before))")
            let selection = self.picture()
            let last = try self.typeOut(Self.typedOver, on: before, pausing: 0)
            self.keep(selection, as: "1-the-selection")
            self.pause(until: last.ended.addingTimeInterval(1))
            let after = try self.read()
            self.shoot("2-after-the-typing")
            self.tell("\(self.counted(Self.typedOver, over: made, on: after)); \(self.whatStands(on: after))")
            return nil
        }
    }

    /// Backspace at the start of a paragraph whose upper neighbour is locked, and one letter after it.
    private func backspaceUnderALockedParagraph(in planned: String) throws {
        try theRow(planned, over: Self.noteWithALockedParagraph, fiveSecondsLaterToo: true) { _ in
            let settled = try self.theCaretAtTheSecondStart()
            let key = try self.tapKey("delete", "Backspace", on: settled, after: nil)
            self.pause(until: key.began.addingTimeInterval(1))
            let page = try self.read()
            self.shoot("1-a-second-after-backspace")
            let stood = Set(settled.things.map(\.label))
            var fresh: [String] = []
            for word in page.things.map(\.label) where !word.isEmpty && !stood.contains(word) && !fresh.contains(word) {
                fresh.append(word)
            }
            self.tell("\(self.span(key.began, page.at)) after Backspace's tap began the screen says, beside what it said before "
                + "it: \(self.listed(fresh)); \(self.whatStands(on: page))")
            try self.typeZ(on: page, after: key, picture: "2-after-the-letter")
            return nil
        }
    }

    /// Backspace held at the note's very end, past the edges of its blocks, until the last paragraph is gone: once, and a
    /// second time where letters of it are left. Then a short word and a space where it stopped, so that iOS has nothing to
    /// correct as the note is left.
    private func backspaceHeld(in planned: String) throws {
        try theRow(planned, over: Self.noteForAHeldBackspace, fiveSecondsLaterToo: true) { made in
            let settled = try self.tapThePage(at: self.theVeryEnd(of: self.writingPage().frame), "at the note's very end")
            try self.holdUntilTheLastParagraphIsGone(on: settled, over: made)
            return nil
        }
    }

    /// The same hold in the same note, begun a few letters later. The held key takes single letters first and pairs of words
    /// after them, so how many letters stand behind the last word decides which two words fall together, and whether a pair
    /// begins at a paragraph's first letter. What iOS makes of the letters is told, and the hold goes on whatever it is.
    private func backspaceHeldFromLater(in planned: String) throws {
        let letters = ProcessInfo.processInfo.environment["MEASURING_LETTERS_FIRST"].flatMap { $0.isEmpty ? nil : $0 } ?? " so"
        try theRow(planned, over: Self.noteForAHeldBackspace, fiveSecondsLaterToo: true) { made in
            let settled = try self.tapThePage(at: self.theVeryEnd(of: self.writingPage().frame), "at the note's very end")
            let typed = try self.typeOut(letters, on: settled)
            self.pause(until: typed.ended.addingTimeInterval(1))
            let page = try self.read()
            self.shoot("1-before-the-hold")
            let ends = switch page.text {
            case nil: "whether the page ends in them is NOT SEEN"
            case made + letters: "the page ends in them, after the note as it was made"
            case let text? where text.hasSuffix(letters): "the page ends in them, BUT WHAT STANDS BEFORE THEM IS NOT THE NOTE AS IT WAS MADE"
            default: "THE PAGE DOES NOT END IN THEM"
            }
            self.tell("before the hold \(letters.count) letters were asked for, \(self.quoted(letters)): \(ends); the page's last 40 letters are "
                + "\(self.quoted(page.text.map { String($0.suffix(40)) })); \(self.whatStands(on: page))")
            try self.holdUntilTheLastParagraphIsGone(on: page, over: made)
            return nil
        }
    }

    private func holdUntilTheLastParagraphIsGone(on settled: Page, over made: String) throws {
        var page = try holdBackspace(
            on: settled, for: 12, "Backspace, held for 12 s", over: made, picture: "1-after-the-held-key")
        let last = made.components(separatedBy: "\n").count - 1
        let left = page.paragraphs.count > last ? page.paragraphs[last].count : 0
        if page.text == nil {
            tell("whether letters of the last paragraph are left is NOT SEEN, and Backspace is not held again")
        } else if left == 0 {
            tell("no letter of the last paragraph is left, so Backspace is not held again")
        } else {
            tell("of the last paragraph \(left) letters are left, so Backspace is held a second time")
            page = try holdBackspace(
                on: page, for: 6, "Backspace, held A SECOND TIME, for 6 s", over: made, picture: "1-after-the-second-hold")
        }
        let word = "so ", typed = try typeOut(word, on: page)
        pause(until: typed.ended.addingTimeInterval(1))
        let after = try read()
        shoot("2-after-the-letters")
        tell("\(counted(word, over: page.text ?? "", on: after)); \(whatStands(on: after))")
    }

    /// One hold of the key where that reading of the screen has it, and what the page has once it is let go.
    private func holdBackspace(
        on page: Page, for seconds: Double, _ what: String, over made: String, picture name: String
    ) throws -> Page {
        try needTheKeyboard(on: page, for: "Backspace")
        guard let key = try places(of: ["delete"], on: page).first else { throw stop("there was no key to hold") }
        let began = Date()
        place(key).press(forDuration: seconds)
        let ended = Date(), now = try read()
        shoot(name)
        tell("\(what) at \(Int(key.x)),\(Int(key.y)): begun at \(clock(began)), let go before \(clock(ended)); "
            + "read \(span(ended, now.at)) after that; \(whatIsGone(of: made, on: now)); \(whatStands(on: now))")
        return now
    }

    // MARK: Their parts, and the long note's

    /// Typed by its two rows with no pause between the keys: they ask what becomes of the letters that come while the first
    /// one's act still lands, and in the usual pause that act can be over before the next key.
    private static let typedOver = "New text"

    private func typeZ(on page: Page, after before: Tap, picture name: String) throws {
        let key = try tapKey("z", "Z", on: page, after: before)
        pause(until: key.ended.addingTimeInterval(1))
        let after = try read()
        shoot(name)
        tell("\(counted("Z", over: page.text ?? "", on: after)); \(whatStands(on: after))")
    }

    /// The caret before the second paragraph's first letter: by a tap in the margin left of it, and where that put it
    /// elsewhere by one on the letter's own edge. It is seen by its colour, in up to six pictures, since it blinks.
    private func theCaretAtTheSecondStart() throws -> Page {
        let (page, lines) = try theLines(atLeast: 2, "two")
        let word = lines[1][0]
        let ways = [
            ((page.minX + word.minX) / 2, "in the margin left of the second paragraph's first letter"),
            (word.minX + 1, "on the left edge of the second paragraph's first letter"),
        ]
        for (x, how) in ways {
            let settled = try tapThePage(at: CGPoint(x: x, y: word.midY), how)
            var found: CGFloat?
            for _ in 1...6 where found == nil {
                let drawn = try theTopDrawn(of: page), rows = drawn.rows(from: word.minY, to: word.maxY)
                found = theCaret(of: drawn, in: rows).map { drawn.place($0, rows).midX }
                if found == nil { pause(0.1) }
            }
            guard let stands = found else {
                tell("NO CARET IS SEEN on the second line in six pictures after the tap \(how), so whether it stands before "
                    + "the first letter is not told")
                return settled
            }
            let isBefore = stands < word.minX + 3
            tell("after the tap \(how) the caret is seen at \(Int(stands)), and the first letter begins at \(Int(word.minX)); "
                + "it stands before it: \(isBefore ? "yes" : "NO")")
            if isBefore { return settled }
        }
        throw stop("THE CARET WAS NOT PUT BEFORE THE SECOND PARAGRAPH'S FIRST LETTER, by neither tap")
    }

    /// Paragraph by paragraph, for a key that takes away from the end.
    private func whatIsGone(of made: String, on page: Page) -> String {
        let now = page.paragraphs, text = page.text ?? ""
        let each = made.components(separatedBy: "\n").enumerated().map { n, was in
            n >= now.count ? "paragraph \(n + 1) is gone"
                : now[n] == was ? "paragraph \(n + 1) stands as it was"
                : "of paragraph \(n + 1) stands \(quoted(now[n])), where \(quoted(was)) stood"
        }
        return each.joined(separator: ", ") + "; letters gone: \(made.count - text.count) of \(made.count); "
            + "what stands is how the note began: \(made.hasPrefix(text) ? "yes" : "NO")"
    }

    /// What a page has where a text was typed: what stands between the words that are as before at both ends, what stood there,
    /// and which of the letters asked for are in it, in their order. Small and capital letters count as the same.
    private func counted(_ asked: String, over before: String, on page: Page) -> String {
        guard let text = page.text else { return "the page's text is unreadable, so no letter is counted" }
        let old = Array(before.utf16), new = Array(text.utf16), most = min(old.count, new.count)
        var head = 0, tail = 0
        while head < most, old[head] == new[head] { head += 1 }
        while tail < most - head, old[old.count - 1 - tail] == new[new.count - 1 - tail] { tail += 1 }
        func words(_ all: [UInt16], _ range: Range<Int>) -> String { String(decoding: all[range], as: UTF16.self) }
        let stood = words(old, head..<(old.count - tail)), stands = words(new, head..<(new.count - tail))
        let place = head == 0 ? "at the very start"
            : "behind \(head) letters, which end in \(quoted(words(new, max(0, head - 20)..<head))),"
        let said = "letters asked for: \(asked.count), \(quoted(asked)); \(place) stands \(quoted(stands)) "
            + "where \(quoted(stood)) stood; the text has \(new.count) letters and had \(old.count)"
        // Letters far apart have the whole text between them.
        guard stands.count <= 400 else { return said + "; TOO MUCH IS CHANGED for the letters to be counted in it" }
        var missing: [Character] = [], more: [Character] = []
        let wanted = Array(asked)
        for one in Array(stands.lowercased()).difference(from: Array(asked.lowercased())) {
            switch one {
            case .remove(let at, _, _): missing.insert(wanted[at], at: 0)
            case .insert(_, let letter, _): more.append(letter)
            }
        }
        return said + "; of the letters asked for it has \(asked.count - missing.count), missing: "
            + (missing.isEmpty ? "none" : quoted(String(missing)))
            + "; letters nobody asked for: \(more.isEmpty ? "none" : quoted(String(more)))"
    }

    /// The handle of the selection's end drawn into the third line, where no mark says that it came there: its round end does,
    /// which hangs under the line it belongs to. An end that stopped short of that line is drawn again further down, one that
    /// went past it less far down, up to four draws in all. The typing goes over whatever is selected then.
    /// `keyboard`: how far down the page the keyboard begins, for a page that can stand elsewhere since its lines were
    /// pictured. There the first word's end handle says where they stand before the first draw, and the page is drawn up where
    /// the keyboard is over them or leaves the finger no room under the third: by so little that they stay clear of its upper
    /// edge. The page can come along with a draw too. So after each one the lines are reckoned anew, from the handle at the
    /// selection's start, and a draw after which it is not seen is judged by nothing. Answers whether the page was drawn up.
    @discardableResult
    private func drawTheSelectionsEnd(into lines: [[CGRect]], on page: CGRect, keyboard depth: CGFloat? = nil) throws -> Bool {
        let first = lines[0][0]
        var knobs = handlesDrawn(on: page, downTo: depth)
        func theFirstWordsEnd() -> CGPoint? { knobs.filter { abs($0.x - first.maxX) < 12 }.max { $0.y < $1.y } }
        var knob = theFirstWordsEnd()
        var moved: CGFloat = 0, timesDrawnUp = 0
        if let depth {
            let room = lines[2][0].midY - first.midY + Self.fingerUnderTheLine
            func isInReach(_ knob: CGPoint?) -> Bool { knob.map { $0.y - Self.hang + room < page.minY + depth } ?? false }
            while !isInReach(knob), timesDrawnUp < 3 {
                timesDrawnUp += 1
                tell("the handle at the end of the first word is "
                    + (knob.map { "at \(Int($0.x)),\(Int($0.y)), too near to the keyboard" } ?? "NOT SEEN over the keyboard")
                    + "; the page is drawn up, time \(timesDrawnUp)")
                drawUp(page, downTo: depth, by: 0.3)
                knobs = handlesDrawn(on: page, downTo: depth)
                knob = theFirstWordsEnd()
            }
            guard let knob else {
                throw stop("NO HANDLE IS SEEN at the end of the first word, so where the lines stand since the double tap is "
                    + "not known, and nothing is drawn")
            }
            moved = knob.y - Self.hang - first.midY
            tell("the lines have moved by \(Int(moved)) points since they were pictured, down where that is more than 0, by the "
                + "handle at \(Int(knob.x)),\(Int(knob.y))")
        }
        var middles = lines.prefix(3).map { $0[0].midY + moved }, third = lines[2][0].offsetBy(dx: 0, dy: moved)
        var stands = CGPoint(x: first.maxX, y: middles[0] + Self.hang), under = Self.fingerUnderTheLine
        for n in 1...4 {
            let letGo = drawTheHandle(n, from: knob, oneOf: knobs.count, orFrom: stands, to: third, under)
            stands = CGPoint(x: third.midX, y: third.midY + Self.hang)
            // Longer than iOS's glass over the finger stands.
            pause(until: letGo.addingTimeInterval(1.5))
            // The other handle's round end stands over the first line.
            var start: CGPoint?
            func theEnds() -> CGPoint? {
                knobs = handlesDrawn(on: page, downTo: depth)
                guard depth != nil else { return knobs.filter { $0.y > middles[0] }.max { $0.y < $1.y } }
                // Both in the one picture: one alone could be either.
                start = knobs.filter { abs($0.x - first.minX) < 12 }.min { $0.y < $1.y }
                return start.flatMap { start in knobs.filter { $0.y > start.y }.max { $0.y < $1.y } }
            }
            knob = theEnds()
            if knob == nil {
                pause(1)
                knob = theEnds()
            }
            var cameAlong: CGFloat = 0
            if let depth {
                guard let start, knob != nil else {
                    let seen = knobs.map { "\(Int($0.x)),\(Int($0.y))" }
                    tell("THE SELECTION'S TWO HANDLES ARE NOT BOTH SEEN after draw \(n), between \(Int(page.minY + 2)) and "
                        + "\(Int(page.minY + 2 + depth)); seen there: \(listed(seen)). So where the lines stand is not known, draw "
                        + "\(n) is judged by nothing, and the selection is typed over as it stands")
                    shoot("the-handle-draw-\(n)-not-judged")
                    return timesDrawnUp > 0
                }
                let now = start.y + Self.rise - first.midY
                cameAlong = now - moved
                moved = now
                middles = lines.prefix(3).map { $0[0].midY + moved }
                third = lines[2][0].offsetBy(dx: 0, dy: moved)
                tell("after draw \(n) the lines stand \(Int(moved)) points from where they were pictured, by the handle at the "
                    + "selection's start, at \(Int(start.x)),\(Int(start.y)); the page came along by \(Int(cameAlong)) points "
                    + "during the draw, down where that is more than 0")
            }
            guard let end = knob else {
                tell("NO HANDLE IS SEEN under the first line after draw \(n), so where the selection ends is not told")
                shoot("the-handle-draw-\(n)-not-seen")
                return timesDrawnUp > 0
            }
            let line = end.y - Self.hang, off = line - third.midY, isThere = abs(off) < 14
            let which = isThere ? "THE THIRD" : off > 0 ? "one BELOW THE THIRD"
                : abs(line - middles[1]) < abs(line - middles[0]) ? "the second" : "the first"
            let isInTheWord = end.x > third.minX - 3 && end.x < third.maxX + 4
            let at = middles.map { "\(Int($0))" }.joined(separator: ", ")
            tell("draw \(n) left the handle's round end at \(Int(end.x)),\(Int(end.y)), so the selection ends on a line at "
                + "\(Int(line)), which is \(which), the three being at \(at); between the edges of the third line's first word: "
                + (isInTheWord ? "yes" : "NO"))
            if isThere { return timesDrawnUp > 0 }
            shoot("the-handle-draw-\(n)-missed")
            // Where the page came along, the miss says nothing of how far under the line the finger has to go.
            if abs(cameAlong) < 14 { under += off > 0 ? -14 : 14 }
        }
        tell("THE SELECTION DOES NOT END IN THE THIRD LINE after four draws, and is typed over as it stands")
        return timesDrawnUp > 0
    }

    /// The page by that share of its height, slowly and held at the end, so that it stands where the finger leaves it. At the
    /// right: the short lines, the caret and the handles stand left.
    private func drawUp(_ page: CGRect, downTo depth: CGFloat, by share: CGFloat) {
        let x = page.maxX - 60, foot = page.minY + depth * 0.85
        place(CGPoint(x: x, y: foot)).press(
            forDuration: 0.05, thenDragTo: place(CGPoint(x: x, y: foot - depth * share)), withVelocity: .slow,
            thenHoldForDuration: 0.3)
        pause(1)
    }

    // MARK: The long note

    /// `typedOverASelectionWithNoMark`'s selection and typing, then two hard flicks down the note, a short word between two
    /// spaces where the page then stands, and Back. The screen is read only for what a picture cannot say: whether the note's
    /// page stands and where, where the keys are, what the note's first letters are after each typing, and what they are when
    /// it is opened again. Each reading's own time is told. The test tool looks at the app at every touch too, and that is in
    /// the time told of a key.
    private func theStepsOnTheLongNote(in planned: String) throws {
        let title = try theLibrary(toTypeIn: planned, "the row's own steps")
        let opened = try openTheLongNote(title)
        let top = theTop(of: opened)
        guard top.count == 5, top[0].hasSuffix(Self.sittingsNote.end),
              Array(top[1...3]) == Self.sittingsNoteOfPlainLines.above + ["Gamma three"]
        else { throw stop("the page opened does not read as the list has it: \(told(top, of: opened))") }
        tell("the note is open and its top reads as the list has it: \(told(top, of: opened))")
        shoot("1-the-page-opened")

        pause(1.5)
        let made = try readTheLongNote("for where the page stands once it has slid in")
        guard let page = made.place else { throw stop("the note's page is not on the screen") }
        knownScreen = made.screen
        let lines = try theThreeShortLines(on: page)
        let tapped = Date()
        place(middle(lines[0][0])).doubleTap()
        var settled = try theKeyboardOverTheLongNote(after: tapped, "the double tap on the first short line's first word")
        // The takes button stands on the keyboard's own bar.
        let foot = ([settled.takes?.minY].compactMap { $0 } + settled.keys.values.map(\.minY)).min() ?? page.midY
        if try drawTheSelectionsEnd(into: lines, on: page, keyboard: foot - page.minY - 4) {
            settled = try readTheLongNote("for the keys once more, since a page drawn up can send the keyboard away")
        }

        let selection = picture()
        var last = try typeOut(Self.typedOver, on: settled, pausing: 0)
        keep(selection, as: "2-the-selection")
        pause(until: last.ended.addingTimeInterval(1))
        let over = try readTheLongNote("for what the page has after the typing")
        shoot("3-after-the-typing")
        tell("\(countedInTheLongNote(Self.typedOver, from: made, to: over)); \(told(theTop(of: over), of: over)); "
            + theMark(on: over))

        let flicked = flickDownTheNote(on: page, above: foot)
        let there = try aWordOnceThePageRests(on: page, after: flicked)
        let touched = Date()
        tap(at: there)
        let before = try theKeyboardOverTheLongNote(after: touched, "the tap in the text at \(Int(there.x)),\(Int(there.y))")
        tell("the page reads as after the typing, \(asFarAsRead(before)): \(before.text == over.text ? "yes" : "NO")")
        let word = " so "
        last = try typeOut(word, on: before)
        pause(until: last.ended.addingTimeInterval(1))
        let after = try readTheLongNote("for where the letters went, the last before Back")
        shoot("5-after-the-letters")
        tell("\(countedInTheLongNote(word, from: before, to: after)); \(theMark(on: after))")

        let left = try leaveTheLongNote("the first Back", title, by: after)
        let again = try openTheLongNote(title)
        tell("opened again, the page was read \(span(left, again.at)) after the first Back; "
            + "\(told(theTop(of: again), of: again)); "
            + "it reads as before that Back, \(asFarAsRead(again)): \(again.text == after.text ? "yes" : "NO")")
        shoot("6-opened-again")
        pause(until: again.at.addingTimeInterval(5))
        let later = try readTheLongNote("five seconds after the reopening")
        tell("five seconds after the reopening \(told(theTop(of: later), of: later)); "
            + "the same as at the reopening, \(asFarAsRead(later)): \(later.text == again.text ? "yes" : "NO")")
        _ = try leaveTheLongNote("the last Back", title, by: later)
        // As in `leaveForTheLastTime`.
        pause(6)
        tell("readings with the note's text in them: \(readingsOfTheLongNote.count), together "
            + "\(String(format: "%.1f", readingsOfTheLongNote.reduce(0, +))) s, the longest "
            + "\(String(format: "%.2f", readingsOfTheLongNote.max() ?? 0)) s")
    }

    private func readTheLongNote(_ why: String) throws -> Page {
        let began = Date()
        let page = try read()
        let letters = page.text?.utf16.count ?? 0
        if letters > 0 { readingsOfTheLongNote.append(page.at.timeIntervalSince(began)) }
        tell("a reading \(why): begun at \(clock(began)), took \(span(began, page.at)), "
            + (letters > 0 ? "\(letters) letters of the note's in it" : "nothing of the note's in it")
            + (isCutShort(page) ? ", its first and no more" : ""))
        return page
    }

    /// The most letters of a text that a reading of the screen holds: a longer text is cut there, with nothing that says so.
    private static let mostOfAReading = 512
    private func isCutShort(_ page: Page) -> Bool { page.text?.utf16.count == Self.mostOfAReading }
    private func asFarAsRead(_ page: Page) -> String {
        isCutShort(page) ? "in the note's first \(Self.mostOfAReading) letters, which are all that a reading holds"
            : "in the whole text"
    }

    /// `counted` for readings that hold the note's first letters alone. Two of them end at different places of the note once
    /// letters came or went between them, so they are held against each other down to the last words that both have. Where the
    /// two are the same, the letters went behind them or nowhere, and no reading says which.
    private func countedInTheLongNote(_ asked: String, from before: Page, to after: Page) -> String {
        guard isCutShort(before) || isCutShort(after), var old = before.text, var new = after.text else {
            return counted(asked, over: before.text ?? "", on: after)
        }
        let limit = "a reading holds the note's first \(Self.mostOfAReading) letters and no more"
        guard old != new else {
            return "letters asked for: \(asked.count), \(quoted(asked)); WHETHER THEY STAND IS NOT SEEN: \(limit), and those are "
                + "as they were"
        }
        var downTo = "the two readings have no last words in common"
        if let same = new.range(of: old.suffix(60), options: .backwards) {
            new = String(new[..<same.upperBound])
            downTo = "what is told here goes down to the last words that both readings have"
        } else if let same = old.range(of: new.suffix(60), options: .backwards) {
            old = String(old[..<same.upperBound])
            downTo = "what is told here goes down to the last words that both readings have"
        }
        var read = after
        read.text = new
        return "\(counted(asked, over: old, on: read)); \(limit), and \(downTo)"
    }

    /// From the tap on the note's row to the end of the first reading that has its words.
    private func openTheLongNote(_ title: String) throws -> Page {
        let row = try find(title)
        let tapped = Date()
        row.tap()
        tell("the note's row was tapped at \(clock(tapped)), and the tap took \(span(tapped, Date()))")
        while Date() < tapped.addingTimeInterval(60) {
            let page = try readTheLongNote("for whether the note's page stands")
            if page.text?.isEmpty == false {
                tell("the note's page stands with its words \(span(tapped, page.at)) after the tap on its row began")
                return page
            }
            pause(0.1)
        }
        throw stop("no page with words stood in the minute after the note's row was tapped")
    }

    /// The first five paragraphs, from the beginning of the text alone.
    private func theTop(of page: Page) -> [String] {
        let start = (page.text ?? "").prefix(20_000)
        return start.split(separator: "\n", omittingEmptySubsequences: false).prefix(5).map(String.init)
    }

    /// A long paragraph by its two ends.
    private func told(_ top: [String], of page: Page) -> String {
        let each = top.map { one in
            one.count <= 60 ? quoted(one)
                : "\(quoted(String(one.prefix(25)))) to \(quoted(String(one.suffix(25)))), \(one.count) letters"
        }
        let letters = page.text?.utf16.count ?? 0
        return "its first paragraphs: \(each.joined(separator: " | ")); "
            + (isCutShort(page) ? "\(letters) letters were read, the note's first and no more, so the last of these is cut there"
                : "\(letters) letters in all")
    }

    /// `Alpha one`, `Beta two` and `Gamma three`, wherever the long paragraph over them leaves them: three lines of two words
    /// that end in the page's left half, with a line of another kind right under them. Where the page does not show them it
    /// is drawn up, a third of its height at a time.
    private func theThreeShortLines(on page: CGRect) throws -> [[CGRect]] {
        for drawnUp in 0...3 {
            let lines = try wordsDrawn(on: page, downTo: page.height - 4)
            let isShort = lines.map { $0.count == 2 && $0[1].maxX < page.midX }
            if let under = lines.indices.first(where: { $0 >= 3 && !isShort[$0] && !isShort[($0 - 3)..<$0].contains(false) }) {
                let three = Array(lines[(under - 3)..<under])
                tell("the page is at \(whole(page)); the three short lines stand under \(under - 3) others, by their words, at "
                    + "\(drawnAt(three)); the page was drawn up \(drawnUp) times")
                return three
            }
            tell("the three short lines are NOT among the \(lines.count) lines that the page shows, whose first words stand at "
                + listed(lines.compactMap(\.first).map { whole($0) }))
            guard drawnUp < 3 else { break }
            drawUp(page, downTo: page.height, by: 0.33)
        }
        throw stop("the three short lines are not found on the page")
    }

    /// One reading six seconds after a touch, and more of them only where no keyboard stands then.
    private func theKeyboardOverTheLongNote(after touched: Date, _ what: String) throws -> Page {
        pause(until: touched.addingTimeInterval(6))
        while true {
            let page = try readTheLongNote("for the keyboard and where its keys are")
            if page.hasTheKeyboard {
                tell("\(span(touched, page.at)) after \(what) \(whatStands(on: page))")
                return page
            }
            guard page.at < touched.addingTimeInterval(20) else { throw stop("no software keyboard rose after \(what)") }
            passTheKeyboardsOwnCard()
            pause(1)
        }
    }

    /// Two of them. Answers when the second was let go.
    private func flickDownTheNote(on page: CGRect, above foot: CGFloat) -> Date {
        _ = aHardFlick(1, on: page, above: foot)
        return aHardFlick(2, on: page, above: foot)
    }

    /// The finger drawn up fast over the text and let go while it moves. Answers when it was let go, by which time the test
    /// tool has mostly waited for the page to rest.
    private func aHardFlick(_ n: Int, on page: CGRect, above foot: CGFloat) -> Date {
        let x = page.maxX - 60, from = CGPoint(x: x, y: foot - 25), to = CGPoint(x: x, y: page.minY + 15)
        let began = Date()
        place(from).press(
            forDuration: 0.05, thenDragTo: place(to), withVelocity: XCUIGestureVelocity(rawValue: 3_000),
            thenHoldForDuration: 0)
        let letGo = Date()
        tell("a hard flick down the note, number \(n): from \(Int(from.x)),\(Int(from.y)) to \(Int(to.x)),\(Int(to.y)), "
            + "begun at \(clock(began)), took \(span(began, letGo))")
        return letGo
    }

    /// A word in the middle of what the page's upper part shows, once two pictures in a row show the same.
    private func aWordOnceThePageRests(on page: CGRect, after moment: Date) throws -> CGPoint {
        var before: [[CGRect]] = []
        while Date() < moment.addingTimeInterval(15) {
            let taken = Date(), lines = try wordsDrawn(on: page)
            if !lines.isEmpty, lines == before {
                shoot("4-where-the-page-rests")
                let line = lines[lines.count / 2], aim = page.minX + page.width * 0.4
                guard let word = line.min(by: { abs($0.midX - aim) < abs($1.midX - aim) }) else { break }
                tell("the page rests, seen \(span(moment, taken)) after the second flick; its upper part shows \(lines.count) "
                    + "lines, and the word to be tapped stands at \(whole(word))")
                return middle(word)
            }
            before = lines
            pause(0.3)
        }
        throw stop("the page did not come to rest with words on it in the 15 s after the second flick")
    }

    /// Back by its place in that reading. The time told is to the first reading in which the note's page is gone, and the
    /// reading before it says since when at the earliest.
    private func leaveTheLongNote(_ what: String, _ title: String, by page: Page) throws -> Date {
        guard let back = page.back else { throw stop("the note's Back is not on the screen: \(everything(on: page))") }
        let pressed = Date()
        tap(at: middle(back))
        tell("\(what): pressed at \(clock(pressed)), by its place, \(span(page.at, pressed)) after the page was read; "
            + "the tap took \(span(pressed, Date()))")
        var still: Date?
        while true {
            let began = Date()
            let now = try readTheLongNote("for whether the Library stands")
            if now.text?.isEmpty != false {
                let isListed = now.things.contains {
                    let label = $0.label.lowercased()
                    return $0.kind == .button && (label == title.lowercased() || label.hasPrefix(title.lowercased() + ", "))
                }
                let earlier = still.map { "the page still stood in the one begun \(span(pressed, $0)) after it" }
                tell("the Library stands \(span(pressed, now.at)) after \(what), in a reading begun \(span(pressed, began)) "
                    + "after it; \(earlier ?? "it is the first one after it"); "
                    + "the note's row is on the screen: \(isListed ? "yes" : "NO")")
                return pressed
            }
            guard now.at < pressed.addingTimeInterval(60) else {
                throw stop("THE NOTE DID NOT GO with \(what): its page still stands")
            }
            still = began
            pause(0.1)
        }
    }

    // MARK: The long note's end

    /// The three ways through the long note that a finger has: hard flicks to its end, a tap on the status bar back to its
    /// top, and its scroll bar. Nothing is typed. The note may have been typed into before, so its opening is told and not
    /// held against the list. Where its page stands is read once, and everything after that is told by pictures.
    private func theWayToTheLongNotesEnd(in planned: String) throws {
        let title = try theLibrary(toTypeIn: planned, "its end is looked for and nothing is typed")
        let opened = try openTheLongNote(title)
        tell("the note is open, and may have been typed into: \(told(theTop(of: opened), of: opened))")
        pause(1.5)
        let read = try readTheLongNote("for where the page stands once it has slid in")
        guard let page = read.place else { throw stop("the note's page is not on the screen") }
        knownScreen = read.screen
        let top = try wordsDrawn(on: page, downTo: page.height - 4)
        shoot("1-the-page-opened")
        tell("the page is at \(whole(page)) and shows \(top.count) lines")

        let end = try flickToTheEnd(on: page)
        try comeBackToTheTop(top, of: title, on: page, by: read)
        try drawTheScrollBarDown(on: page, to: end)
        _ = try leaveTheLongNote("the last Back", title, by: read)
        // As in `leaveForTheLastTime`.
        pause(6)
    }

    /// Hard flicks until the pictures after two of them in a row show the same words at the same places, or forty of them, or
    /// four minutes. Answers those words, and nil where the page still moved with the last one.
    private func flickToTheEnd(on page: CGRect) throws -> [[CGRect]]? {
        let began = Date()
        var before: [[CGRect]] = [], n = 0, blank = 0, stoodStill = false, letGo = began
        var shown = XCUIScreen.main.screenshot()
        while !stoodStill, n < 40, Date() < began.addingTimeInterval(240) {
            n += 1
            letGo = aHardFlick(n, on: page, above: page.maxY)
            shown = XCUIScreen.main.screenshot()
            // A picture of the whole screen is large, and none of the ones before is needed again.
            let lines = try autoreleasepool { try wordsDrawn(on: page, downTo: page.height - 4, in: shown) }
            stoodStill = !lines.isEmpty && lines == before
            if lines.isEmpty { blank += 1 }
            before = lines
        }
        keep(shown, as: "2-after-the-last-flick")
        let why = stoodStill ? "since the pictures after the last two show the same \(before.count) lines at the same places"
            : (n == 40 ? "since FORTY WERE MADE" : "since FOUR MINUTES WERE OVER") + ", and THE PAGE STILL MOVED with the last"
        tell("hard flicks down the note: \(n), in \(span(began, letGo)) from the first one's beginning; they ended \(why); in the "
            + "picture right after the last \(told(theScrollBar(in: shown, on: page), on: page)); pictures without a word on the "
            + "page: \(blank)")
        return stoodStill ? before : nil
    }

    /// By a tap on the status bar, at its left: its middle is the island's and its right has the mark under it. Where the
    /// page rests without the note's first lines on it, the note is left and opened anew. `top`: the page as it was opened.
    private func comeBackToTheTop(_ top: [[CGRect]], of title: String, on page: CGRect, by read: Page) throws {
        let at = CGPoint(x: read.screen.minX + 75, y: read.screen.minY + 30), tapped = Date()
        tap(at: at)
        tell("a tap on the status bar, at \(Int(at.x)),\(Int(at.y)): begun at \(clock(tapped)), took \(span(tapped, Date()))")
        // The page can stand still for a moment before it moves.
        pause(until: tapped.addingTimeInterval(4))
        let (lines, shown) = try pictureOnceThePageRests(on: page, after: tapped, "that tap")
        keep(shown, as: "3-after-the-status-bar")
        if let away = howFar(top, in: lines) {
            tell("THE WAY BACK TO THE TOP: by the status bar; the note's first lines stand \(Int(away)) points from where they "
                + "stood at the opening")
            return
        }
        tell("the note's first lines ARE NOT ON THE PAGE after the tap on the status bar; the note is left and opened anew")
        _ = try leaveTheLongNote("the Back before the note is opened anew", title, by: read)
        _ = try openTheLongNote(title)
        let stood = Date()
        pause(1.5)
        let (again, shownAgain) = try pictureOnceThePageRests(on: page, after: stood, "the page stood again")
        keep(shownAgain, as: "3-opened-anew")
        tell("THE WAY BACK TO THE TOP: by opening the note anew; the note's first lines "
            + (howFar(top, in: again).map { "stand \(Int($0)) points from where they stood at the opening" }
                ?? "ARE NOT ON THE PAGE then either"))
    }

    /// One flick, so that iOS shows the scroll bar, and a finger put on it at once, before it fades. Whether the note's end
    /// shows then, two things can say: the words that the flicks ended at (`end`), where they did, and a flick more, which
    /// moves nothing at the end.
    private func drawTheScrollBarDown(on page: CGRect, to end: [[CGRect]]?) throws {
        var found: CGRect?, before = XCUIScreen.main.screenshot(), n = 0
        while found == nil, n < 3 {
            n += 1
            let letGo = aHardFlick(n, on: page, above: page.maxY), taken = Date()
            before = XCUIScreen.main.screenshot()
            found = theScrollBar(in: before, on: page)
            tell("for the scroll bar, flick \(n): in a picture taken \(span(letGo, taken)) after it \(told(found, on: page))")
        }
        guard let bar = found else {
            keep(before, as: "4-no-scroll-bar")
            tell("THE SCROLL BAR WAS NOT HELD, since no picture after \(n) flicks has it; whether it comes along with one is "
                + "not told")
            return
        }
        let from = middle(bar), to = CGPoint(x: from.x, y: page.maxY - 4), began = Date()
        place(from).press(
            forDuration: 0.6, thenDragTo: place(to), withVelocity: XCUIGestureVelocity(rawValue: 300), thenHoldForDuration: 1)
        let letGo = Date(), shown = XCUIScreen.main.screenshot(), now = theScrollBar(in: shown, on: page)
        keep(before, as: "4-before-the-bar-is-held")
        keep(shown, as: "5-after-the-bar-was-let-go")
        tell("a finger on the scroll bar at \(Int(from.x)),\(Int(from.y)), held for 0.6 s, drawn to \(Int(to.x)),\(Int(to.y)) and "
            + "held there for 1 s: begun at \(clock(began)), took \(span(began, letGo)); in a picture right after it was let go "
            + "\(told(now, on: page)); "
            + (now.map { "the bar went down by \(Int($0.midY - from.y)) points and the finger by \(Int(to.y - from.y))" }
                ?? "so whether it came along with the finger is not told by it"))
        let (lines, rests) = try pictureOnceThePageRests(on: page, after: letGo, "the scroll bar was let go")
        keep(rests, as: "6-where-the-bar-left-the-page")
        let under = lines.last.map { "the last of its \(lines.count) lines ends \(Int(page.maxY - $0[0].maxY)) points over the "
            + "page's foot" } ?? "NO WORD IS ON THE PAGE"
        tell("where the scroll bar left the page \(under); it shows the lines that the flicks ended at, at the same places: "
            + (end.map { $0 == lines ? "yes" : "NO" } ?? "NOT TO BE TOLD, since the flicks did not come to an end"))
        // Over the upper part alone: a finger that did not take hold of the bar can have brought the keyboard up.
        let more = aHardFlick(n + 1, on: page, above: page.minY + page.height * 0.45)
        let (after, last) = try pictureOnceThePageRests(on: page, after: more, "a flick more")
        keep(last, as: "7-after-a-flick-more")
        tell("after a flick more the page shows the same lines at the same places as where the scroll bar left it: "
            + (after == lines ? "yes" : "NO"))
    }

    /// The first picture that shows what the one before it showed, and its words; after fifteen seconds the last one taken.
    private func pictureOnceThePageRests(
        on page: CGRect, after moment: Date, _ what: String
    ) throws -> (lines: [[CGRect]], picture: XCUIScreenshot) {
        let began = Date()
        var before: [[CGRect]] = []
        while true {
            let taken = Date(), shown = XCUIScreen.main.screenshot()
            let lines = try wordsDrawn(on: page, downTo: page.height - 4, in: shown)
            let rests = !lines.isEmpty && lines == before
            if rests || taken > began.addingTimeInterval(15) {
                tell("\(rests ? "the page rests" : "THE PAGE WAS NOT SEEN TO REST"), in a picture \(span(moment, taken)) after "
                    + "\(what); \(told(theScrollBar(in: shown, on: page), on: page))")
                return (lines, shown)
            }
            before = lines
            pause(0.5)
        }
    }

    /// How far down from its place in the one picture a run of five lines stands in the other, and nil where it is not there.
    /// The run begins at the fourth line: the note's title goes when the page is flicked, and the page's upper edge then
    /// stands higher than it was read.
    private func howFar(_ top: [[CGRect]], in now: [[CGRect]]) -> CGFloat? {
        let run = Array(top.dropFirst(3).prefix(5))
        guard run.count == 5, now.count >= 5 else { return nil }
        func isTheSame(_ one: [CGRect], _ other: [CGRect]) -> Bool {
            one.count == other.count
                && zip(one, other).allSatisfy { abs($0.minX - $1.minX) < 1.5 && abs($0.width - $1.width) < 1.5 }
        }
        for at in 0...(now.count - 5) where zip(run, now[at...]).allSatisfy({ isTheSame($0, $1) }) {
            return now[at][0].minY - run[0][0].minY
        }
        return nil
    }

    /// iOS's scroll bar in that picture, by its grey right of the text: 3 points wide, more while a finger holds it, and 3
    /// points from the screen's edge, where the ground between a keyboard's keys goes nearer to it. It fades a moment after the
    /// page has come to rest. None where the picture cannot be read.
    private func theScrollBar(in picture: XCUIScreenshot, on page: CGRect) -> CGRect? {
        // With the note's title gone the page begins higher than it was read.
        let part = CGRect(x: page.maxX - 14, y: page.minY - 60, width: 14, height: page.height + 60)
        guard let width = knownScreen?.width, width > 0, let screen = picture.image.cgImage,
              let drawn = Drawn(screen, part, scale: CGFloat(screen.width) / width)
        else { return nil }
        func isAcross(_ row: Int) -> Range<Int>? {
            let paper = drawn.grey(0, row)
            let all = drawn.stretches(of: 0..<drawn.wide, closing: 0.5) { abs(drawn.grey($0, row) - paper) > 25 }
            guard all.count == 1, let one = all.first, CGFloat(drawn.wide - one.upperBound) / drawn.scale >= 2,
                  (2...10).contains(CGFloat(one.count) / drawn.scale)
            else { return nil }
            return one
        }
        let long = drawn.stretches(of: 0..<drawn.high, closing: 1) { isAcross($0) != nil }.max { $0.count < $1.count }
        guard let rows = long, CGFloat(rows.count) / drawn.scale >= 20 else { return nil }
        return isAcross((rows.lowerBound + rows.upperBound) / 2).map { drawn.place($0, rows) }
    }

    private func told(_ bar: CGRect?, on page: CGRect) -> String {
        bar.map {
            "the scroll bar stands from \(Int($0.minY)) to \(Int($0.maxY)), its foot \(Int(page.maxY - $0.maxY)) points over the "
                + "page's foot"
        } ?? "NO SCROLL BAR IS SEEN"
    }

    // MARK: The rows' parts

    /// What every row has around its own steps. `steps` answers when it pressed Back, and nil where the note is still open.
    private func theRow(
        _ planned: String, over note: ListsNote? = nil, fiveSecondsLaterToo: Bool = false, hasASpare: Bool = false,
        _ steps: (_ made: String) throws -> Date?
    ) throws {
        let (title, made) = try openToType(in: planned, "the row's own steps", over: note)
        let left = try steps(made) ?? leave("the first Back")
        let again = try openAgain(title, after: left, onTheLibrary: 0)
        tell("opened again, the page reads \(quoted(again.page.text))")
        if fiveSecondsLaterToo {
            pause(until: again.at.addingTimeInterval(5))
            let later = try read()
            tell("five seconds after the reopening, the page reads \(quoted(later.text)); "
                + "the same as at the reopening: \(later.text == again.page.text ? "yes" : "NO")")
        }
        try leaveForTheLastTime()
        guard hasASpare else { return }
        let page = try read()
        let isAskedFor = page.mark == Page.spare
        let answer = isAskedFor ? "yes" : page.mark == nil ? "NOT TO BE SEEN, so the record's verdict alone says it" : "no"
        tell("the note is left: the mark asks for the spare: \(answer); \(theMark(on: page))")
        if isAskedFor { shoot("3-do-the-spare") }
    }

    /// The keyboard up and settled after one tap on the page, and what the screen shows then.
    private func tapThePage(at point: CGPoint, _ place: String, settling seconds: Double = 6) throws -> Page {
        let tapped = Date()
        tap(at: point)
        try waitForTheKeyboard()
        pause(seconds)
        let page = try read()
        tell("a tap \(place), at \(Int(point.x)),\(Int(point.y)); \(span(tapped, page.at)) later \(whatStands(on: page))")
        return page
    }

    /// The caret at the first paragraph's end. `line`: where that paragraph's first word was drawn before the tap, as high as
    /// its whole line.
    private func theCaretAtTheFirstEnd() throws -> (page: CGRect, line: CGRect, settled: Page) {
        let (page, lines) = try theThreeLines()
        let line = lines[0][0]
        return (page, line, try tapThePage(at: CGPoint(x: page.maxX - 30, y: line.midY), "at the first paragraph's end"))
    }

    /// The page as it stands once it has slid in, and its lines by their words: so many lines at the least, none without a
    /// word.
    private func theThreeLines() throws -> (page: CGRect, lines: [[CGRect]]) { try theLines(atLeast: 3, "three") }
    private func theLines(atLeast count: Int, _ word: String) throws -> (page: CGRect, lines: [[CGRect]]) {
        pause(1.5)
        let page = writingPage().frame
        let lines = try wordsDrawn(on: page)
        let drawn = drawnAt(lines)
        guard lines.count >= count else { throw stop("the page is not drawn in \(word) lines; its words stand at \(drawn)") }
        tell("the page is at \(whole(page)); its words stand, line by line, at \(drawn)")
        return (page, lines)
    }
    private func drawnAt(_ lines: [[CGRect]]) -> String {
        listed(lines.map { line in line.map { whole($0) }.joined(separator: " ") })
    }

    private func typeDogAndWaitForNow() throws -> (seen: Seen, last: Tap) {
        let settled = try tapThePage(at: theVeryEnd(of: writingPage().frame), "at the note's very end")
        let last = try typeOut("\nDog", on: settled)
        let seen = try waitForTheMark(
            "Now", after: last.began, "the last key's tap began", orByTheClock: clockAfterTheKey(last, 3))
        return (seen, last)
    }

    /// When a step is made that the mark cannot give the word for. The editor's clock makes the block 2.0 s after the last
    /// key; the held writer is held from 1.5 s after it and for four seconds, in the note that is left at once for eight.
    /// So 3.0 s lies inside the hold with the block made, and 6.5 s after the writer was let go.
    private struct Clock {
        let from: Date
        let seconds: Double
        let what: String
        var at: Date { from.addingTimeInterval(seconds) }
    }

    private func clockAfterTheKey(_ last: Tap, _ seconds: Double) -> Clock {
        Clock(from: last.began, seconds: seconds, what: "the last key's tap began")
    }

    /// `clock`: set where the mark cannot be read, and then the next step waits for it.
    private struct Seen {
        let page: Page
        let came: Bool
        var clock: Clock?
    }

    private func waitForTheClock(_ clock: Clock, _ step: String) {
        pause(until: clock.at)
        tell("BY THE CLOCK: \(step) \(span(clock.from, Date())) after \(clock.what), at \(self.clock(Date()))")
    }

    /// Each key where that reading of the screen has it, and nothing read until after the last. Answers the last key's tap.
    @discardableResult
    private func typeOut(
        _ text: String, on page: Page, pausing seconds: Double = MeasuringTypedUITests.betweenTheCasesKeys
    ) throws -> Tap {
        guard page.hasTheKeyboard else {
            // The record goes to the disk a second after a line, and a stop ends the app.
            pause(2)
            throw stop("NO KEYBOARD STANDS, so \(quoted(text)) is not typed: \(whatStands(on: page))")
        }
        let names = text.map { $0 == " " ? "space" : $0 == "\n" ? "return" : $0.lowercased() }
        let taps = tapInTurn(try places(of: names, on: page), pausing: seconds, pausingAfterTheLast: false)
        tellOf(taps, names)
        guard let last = taps.last else { throw stop("there was nothing to type") }
        return last
    }

    /// Until the mark reads that word. The screen is read for nothing else meanwhile, and the last reading is answered,
    /// since the places of the next step are in it. Where the runner cannot see the mark no word is waited for: the screen
    /// is read once more, shortly before the clock's own time.
    private func waitForTheMark(
        _ word: String, atMost seconds: Double = 10, after moment: Date, _ what: String, orByTheClock clock: Clock,
        pictureIfNot: String? = nil
    ) throws -> Seen {
        let deadline = Date().addingTimeInterval(seconds)
        var readings = 0
        while true {
            let page = try read()
            readings += 1
            if !theMarkWasRead {
                // A reading and a picture take less than this.
                pause(until: clock.at.addingTimeInterval(-0.8))
                let last = try read()
                if !theMarkWasRead {
                    tell("BY THE CLOCK, since no reading of this run has a word of the mark's: \(quoted(word)) is not waited "
                        + "for, and the next step comes \(String(format: "%.1f", clock.seconds)) s after \(clock.what); "
                        + "\(span(clock.from, last.at)) after it \(whatStands(on: last))")
                    return Seen(page: last, came: false, clock: clock)
                }
                continue
            }
            if page.mark == word {
                tell("the mark reads \(quoted(word)), seen \(span(moment, page.at)) after \(what), at reading \(readings); "
                    + whatStands(on: page))
                return Seen(page: page, came: true)
            }
            guard page.at < deadline else {
                tell("THE MARK DID NOT READ \(quoted(word)) in the \(span(moment, page.at)) after \(what), at none of "
                    + "\(readings) readings; \(whatStands(on: page)); on the screen: \(everything(on: page))")
                shoot(pictureIfNot ?? "\(word.lowercased())-did-not-come")
                return Seen(page: page, came: false)
            }
            pause(0.05)
        }
    }

    private func pressTakes(
        on page: Page, _ which: String = "the takes button", orByTheClock clock: Clock? = nil
    ) throws -> Date {
        guard let button = page.takes else {
            throw stop("\(which) is not on the screen: \(whatStands(on: page)); on the screen: \(everything(on: page))")
        }
        if let clock { pause(until: clock.at) }
        let pressed = Date()
        tap(at: middle(button))
        tell("\(which): pressed at \(self.clock(pressed)), \(span(page.at, pressed)) after the reading its place is from"
            + (clock.map { ", BY THE CLOCK \(span($0.from, pressed)) after \($0.what)" } ?? ""))
        return pressed
    }

    /// Answers when Done was pressed, and nil where no sheet opened. The sheet opens in the press itself, so two seconds are
    /// enough to know that none did. A line of words from an earlier press can stand beside a new sheet.
    private func doneIfASheetOpened(after pressed: Date) throws -> Date? {
        let deadline = pressed.addingTimeInterval(2)
        var page = try read()
        while page.done == nil, page.at < deadline {
            pause(0.1)
            page = try read()
        }
        guard page.done != nil else {
            tell("no sheet stands \(span(pressed, page.at)) after the takes button; \(whatStands(on: page))"
                + (page.line == nil ? "; NOR DOES A LINE OF WORDS; on the screen: \(everything(on: page))" : ""))
            return nil
        }
        tell("a sheet stands, seen \(span(pressed, page.at)) after the takes button; \(whatStands(on: page))")
        // Found anew at the press: the sheet is laid out again as the keyboard goes down.
        let done = Date()
        try press(app.buttons.matching(identifier: Page.sheetsDone).firstMatch, "the sheet's Done")
        repeat {
            pause(0.1)
            page = try read()
        } while page.done != nil && page.at < done.addingTimeInterval(3)
        tell("Done: pressed at \(clock(done)); "
            + (page.done == nil ? "the sheet was gone, seen" : "THE SHEET STILL STANDS") + " \(span(done, page.at)) after it")
        return done
    }

    /// The word `Alpha` by a double tap, then its right-hand handle drawn down to the third line, to the middle of its first
    /// word. What is selected is not in what this process can read: the mark's "Now" comes only where a selection from the
    /// first block into the third stands still, so that word is waited for, and without it the handle is drawn again, the
    /// finger let go further down, and the last time less far down than the first. Where the mark cannot be read there is
    /// one draw, the first, and the typing waits for the clock.
    private func drawASelectionIntoTheThirdLine() throws -> Seen {
        let (page, lines, settled) = try selectTheFirstWord()
        let first = lines[0][0], third = lines[2][0]
        var seen = Seen(page: settled, came: false)

        var stands = CGPoint(x: first.maxX, y: first.midY + Self.hang)
        for (n, under) in [Self.fingerUnderTheLine, 71, 85, 43].enumerated() {
            let knobs = handlesDrawn(on: page)
            let letGo = drawTheHandle(
                n + 1, from: knobs.max { $0.y < $1.y }, oneOf: knobs.count, orFrom: stands, to: third, under)
            stands = CGPoint(x: third.midX, y: third.midY + Self.hang)
            seen = try waitForTheMark(
                "Now", atMost: 4, after: letGo, "the handle was let go",
                orByTheClock: Clock(from: letGo, seconds: 1.8, what: "the handle was let go"),
                pictureIfNot: "the-handle-draw-\(n + 1)-missed")
            if seen.came || seen.clock != nil { break }
        }
        return seen
    }

    /// The knob of a selection's end hangs this far under the middle of its line.
    private static let hang: CGFloat = 17
    /// The knob of a selection's start stands this far over the middle of its line, at the line's left edge.
    private static let rise: CGFloat = 18.7
    /// The finger that draws it goes further down: iOS sets the end higher above the finger than the knob hangs, by more than
    /// 37 points and by less than 76. The lines stand about 40 apart, so from here the end is on that line for every value
    /// between (R-B145).
    private static let fingerUnderTheLine: CGFloat = 57

    /// The word `Alpha` by a double tap. The lines are as they were drawn before it.
    private func selectTheFirstWord() throws -> (page: CGRect, lines: [[CGRect]], settled: Page) {
        let (page, lines) = try theThreeLines()
        place(middle(lines[0][0])).doubleTap()
        try waitForTheKeyboard()
        pause(6)
        let settled = try read()
        tell("six seconds after the double tap on the first word \(whatStands(on: settled))")
        return (page, lines, settled)
    }

    /// One draw of the selection's end, to `under` points under the third line's middle. Answers when the finger was let go.
    private func drawTheHandle(
        _ n: Int, from knob: CGPoint?, oneOf count: Int, orFrom stands: CGPoint, to third: CGRect, _ under: CGFloat
    ) -> Date {
        let from = knob ?? stands, to = CGPoint(x: third.midX, y: third.midY + under)
        place(from).press(
            forDuration: 0.3, thenDragTo: place(to), withVelocity: XCUIGestureVelocity(rawValue: 100),
            thenHoldForDuration: 0.2)
        let letGo = Date()
        tell("the handle, draw \(n): from \(Int(from.x)),\(Int(from.y)) "
            + (knob == nil ? "BY RECKONING, since no handle is seen" : "where it is seen, one of \(count)")
            + ", to \(Int(to.x)),\(Int(to.y)), \(Int(under)) under the third line's middle, in the middle of its first word; "
            + "let go before \(clock(letGo))")
        return letGo
    }

    // MARK: A finger on the Measuring screen

    /// The app's words by which its rows are found and its acts waited for (`MeasuringSentences`, which this process cannot
    /// reach).
    private enum Words {
        static let door = "Measuring…"
        static let make = "Make the notes", start = "Start recording", export = "Export the recording", reset = "Reset"
        static let startOver = "Start over", resetting = "Resetting."
        static let ready = "Ready. 29 notes.", notMade = "The notes could not be made."
        static let blocked = "Server requests blocked"
    }

    /// The launch says nothing of Record: its argument would stand over what Reset and "Start recording" do to the switch,
    /// and so over the switch's face and the mark's word.
    private func theScreensActs() throws {
        try launch(recordOn: nil, [], until: "its shell is up and the sitting's notes stand")
        tell("the app is ready, with Record as it is stored; \(theMark(on: try read()))")
        try openTheMeasuringScreen()
        try handOverAndCloseAgain()
        try resetByItsQuestion()
        try makeTheNotes()
        try startRecording()
    }

    private func openTheMeasuringScreen() throws {
        let gear = button("Settings")
        guard gear.exists, gear.isHittable else { throw missed("the gear, called Settings, cannot be pressed") }
        gear.tap()
        guard try waitUntil(atMost: 5, { $0.settings != nil }).came else { throw missed("Settings did not open") }
        let (door, page) = try bring(Words.door)
        let isUnder = page.settings?.lines.contains { $0.label == "Diagnostics" && $0.frame.minY < door.frame.minY }
        tell("Settings stands, and its row \(quoted(door.label)) at \(whole(door.frame)); "
            + "the heading Diagnostics is on the screen above it: \(isUnder == true ? "yes" : "NO")")

        let pressed = Date()
        tap(at: middle(door.frame))
        // Its opening reads the whole recording.
        let opened = try waitUntil(atMost: 15) { $0.measuring?.row(Words.make) != nil }
        guard opened.came else {
            throw missed("the Measuring screen does not stand \(span(pressed, opened.page.at)) after its row was pressed")
        }
        tell("the Measuring screen stands, seen \(span(pressed, opened.page.at)) after its row was pressed; "
            + theMark(on: opened.page))
        pause(1)
        let stands = try read()
        tell("on it, from its head: \(rowsAndLines(on: stands))")
        shoot("1-the-screen")
        guard stands.measuring?.row(Words.reset) == nil else { return }
        let foot = try bring(Words.reset).page
        tell("and with its foot on the screen: \(rowsAndLines(on: foot))")
        shoot("1-the-screens-foot")
    }

    /// The share sheet is opened, looked at and closed. How iOS names what is in it is not known here: it counts as standing
    /// by any of its names, and also where the Measuring screen is no longer in what the runner reads.
    private func handOverAndCloseAgain() throws {
        let (row, before) = try bring(Words.export)
        tell("the row \(quoted(row.label)) says \(quoted(row.value)); "
            + "under it: \(listed(before.measuring?.lines(under: Words.export) ?? []))")
        let pressed = Date()
        tap(at: middle(row.frame))
        let opened = try waitUntil(atMost: 10) { $0.hasAShareSheet || $0.measuring == nil }
        // What it offers comes after the sheet itself.
        pause(2)
        let page = try read()
        guard opened.came, page.hasAShareSheet || page.measuring == nil else {
            throw missed("NO SHARE SHEET STANDS \(span(pressed, page.at)) after the press on the row, which was made at "
                + "\(clock(pressed)); under it: \(listed(page.measuring?.lines(under: Words.export) ?? []))")
        }
        tell("the share sheet: asked for at \(clock(pressed)), seen \(span(pressed, opened.page.at)) later"
            + (page.hasAShareSheet ? "" : ", WITH NONE OF THE NAMES IT IS KNOWN BY: the Measuring screen is covered")
            + "; it has \(everything(on: page)); its buttons by their names: \(buttonsByName(on: page))")
        shoot("2-the-share-sheet")
        try stopIfTheSystemAsks()

        var closing = Date()
        if let out = page.wayOut {
            tap(at: middle(out.frame))
            tell("nothing in it is chosen; its button \(quoted(out.label)) (\(out.name)) was pressed at \(clock(closing))")
        } else {
            drawTheShareSheetDown(page)
            tell("nothing in it is chosen; NO BUTTON CLOSES IT, so it was drawn down, from \(clock(closing)) on")
        }
        var after = try waitUntil(atMost: 4) { !$0.hasAShareSheet && $0.measuring != nil }
        if !after.came, page.wayOut != nil {
            tell("IT STILL STANDS \(span(closing, after.page.at)) after that, and is drawn down")
            closing = Date()
            drawTheShareSheetDown(after.page)
            after = try waitUntil(atMost: 4) { !$0.hasAShareSheet && $0.measuring != nil }
        }
        guard after.came else { throw missed("THE SHARE SHEET DID NOT GO") }
        tell("the Measuring screen is back, seen \(span(closing, after.page.at)) after that")
        pause(1)
    }

    /// By its top edge, down past the screen's foot. In what it offers a drag chooses nothing.
    private func drawTheShareSheetDown(_ page: Page) {
        let top = page.things.filter { $0.isAShareSheets }.map(\.frame.minY).min() ?? app.frame.height / 2
        let from = CGPoint(x: app.frame.midX, y: max(top, 100) + 14)
        place(from).press(
            forDuration: 0.05, thenDragTo: place(CGPoint(x: from.x, y: app.frame.maxY - 10)), withVelocity: .fast,
            thenHoldForDuration: 0)
    }

    private func resetByItsQuestion() throws {
        tap(at: middle(try bring(Words.reset).row.frame))
        guard try waitUntil(atMost: 5, { $0.button(Words.startOver) != nil }).came else {
            throw missed("Reset did not ask its question")
        }
        pause(1)
        let page = try read()
        let question = page.things.last { $0.kind == .alert }?.way.last
        let words = page.things.filter { one in question.map(one.way.contains) ?? true }.map(\.label)
        tell("Reset asks\(question == nil ? ", in what the runner does not read as an alert" : ""): "
            + listed(words.reduce(into: [String]()) { if !$1.isEmpty, !$0.contains($1) { $0.append($1) } }))
        shoot("3-the-question")
        guard let yes = page.button(Words.startOver) else { throw missed("the button Start over is gone") }

        let pressed = Date()
        tap(at: middle(yes.frame))
        tell("Start over: pressed at \(clock(pressed))")
        var said: [String] = []
        while true {
            let page = try read()
            let now = page.measuring?.lines(under: Words.reset) ?? []
            if !now.isEmpty, now != said {
                tell("\(span(pressed, page.at)) after Start over, under Reset: \(listed(now)); \(theMark(on: page))")
                said = now
            }
            if !now.isEmpty, !now.contains(Words.resetting) { break }
            guard page.at.timeIntervalSince(pressed) < 60 else {
                throw missed("Reset did not say how it ended in \(span(pressed, page.at))")
            }
            // It is the last row: what comes under it can stand below the screen's foot.
            if now.isEmpty, page.measuring != nil { drawTheList(up: true) } else { pause(0.3) }
        }
        tell("the Measuring screen after it: \(rowsAndLines(on: try read()))")
    }

    private func makeTheNotes() throws {
        let (row, before) = try bring(Words.make, lookingUp: true)
        var said = before.measuring?.lines(under: Words.make) ?? []
        tell("before the press, under \(quoted(Words.make)): \(listed(said))")
        // The answer of an earlier making would be taken for this one's.
        var hasMoved = !said.contains(Words.ready)
        let pressed = Date()
        tap(at: middle(row.frame))
        tell("\(Words.make): pressed at \(clock(pressed))")
        var unread = 0
        while true {
            let began = Date()
            // The app can be too busy for one reading.
            if let page = try? read() {
                let now = page.measuring?.lines(under: Words.make) ?? []
                if now != said {
                    tell("\(span(pressed, page.at)) after the press: \(listed(now))")
                    said = now
                    hasMoved = true
                }
                if hasMoved, now.contains(Words.ready) { break }
                if now.contains(where: { $0.hasPrefix(Words.notMade) }) { throw missed("THE NOTES WERE NOT MADE") }
            } else {
                unread += 1
            }
            guard began.timeIntervalSince(pressed) < 300 else {
                throw missed("THE NOTES ARE NOT READY \(span(pressed, Date())) after the press")
            }
            pause(until: began.addingTimeInterval(1))
        }
        tell("the notes are ready; readings that failed meanwhile: \(unread)")

        // The count is read anew once the making has answered.
        pause(1)
        let lines = try bring(Words.reset).page.measuring?.lines(under: Words.export) ?? []
        tell("about the requests, word for word: \(listed(lines))"
            + (lines.contains { $0.hasPrefix(Words.blocked) } ? "" : "; NO LINE SAYS HOW MANY WERE BLOCKED"))
    }

    private func startRecording() throws {
        let row = try bring(Words.start, lookingUp: true).row
        let pressed = Date()
        tap(at: middle(row.frame))
        tell("\(Words.start): pressed at \(clock(pressed))")
        let opened = try waitUntil(atMost: 20) { $0.titlesInTheBook != nil }
        guard opened.came else {
            let said = opened.page.measuring?.lines(under: Words.start) ?? []
            throw missed("THE BOOK OF THE NOTES DOES NOT STAND \(span(pressed, opened.page.at)) after the press; under the "
                + "row: \(listed(said))")
        }
        pause(1)
        let page = try read()
        tell("the book of the notes stands, seen \(span(pressed, opened.page.at)) after the press; \(theMark(on: page)); "
            + "the first titles in it: \(listed(Array((page.titlesInTheBook ?? []).prefix(8))))")
        shoot("4-the-book")
        // The record goes to the disk a second after its first line.
        pause(6)
    }

    // MARK: The parts of it

    private func waitUntil(atMost seconds: Double, _ stands: (Page) -> Bool) throws -> (page: Page, came: Bool) {
        let deadline = Date().addingTimeInterval(seconds)
        while true {
            let page = try read()
            if stands(page) { return (page, true) }
            guard page.at < deadline else { return (page, false) }
            pause(0.2)
        }
    }

    /// A row of the sheet on top, by its whole name, once it stands clear of the sheet's head and of the screen's foot.
    /// `lookingUp`: which way the list is drawn while the row is not on the screen.
    private func bring(_ name: String, lookingUp: Bool = false) throws -> (row: Thing, page: Page) {
        let foot = app.frame.maxY - 45
        for _ in 0..<12 {
            let page = try read()
            guard let sheet = page.measuring ?? page.settings else {
                throw missed("neither Settings nor the Measuring screen stands, where the row \(quoted(name)) is looked for")
            }
            let row = sheet.row(name)
            if let row, row.frame.midY > sheet.head.maxY + 30, row.frame.midY < foot { return (row, page) }
            drawTheList(up: row.map { $0.frame.midY >= foot } ?? !lookingUp)
        }
        throw missed("the row \(quoted(name)) did not come to where a finger reaches it")
    }

    /// The list of the sheet on top, a third of the screen at a time. The drag begins in the margin, beside every switch
    /// and every choice.
    private func drawTheList(up: Bool) {
        let height = app.frame.height, margin: CGFloat = 10
        place(CGPoint(x: margin, y: height * (up ? 0.7 : 0.4))).press(
            forDuration: 0.05, thenDragTo: place(CGPoint(x: margin, y: height * (up ? 0.4 : 0.7))),
            withVelocity: .default, thenHoldForDuration: 0.1)
        pause(0.5)
    }

    /// The Measuring screen from its head down: a row by its name and what stands at its end, a switch by its state, and
    /// every other line word for word, the headings among them.
    private func rowsAndLines(on page: Page) -> String {
        guard let sheet = page.measuring else { return "THE MEASURING SCREEN IS NOT IN WHAT THE RUNNER READS" }
        let told = (sheet.rows + sheet.lines).sorted { $0.frame.midY < $1.frame.midY }.map { one in
            switch one.kind {
            case .button: "row \(quoted(one.label))" + (one.value.isEmpty ? "" : " (\(one.value))")
            case .switch: "switch \(quoted(one.label)) (\(one.value == "1" ? "on" : one.value == "0" ? "off" : one.value))"
            default: quoted(one.label)
            }
        }
        return told.isEmpty ? "nothing" : told.joined(separator: ", ")
    }

    private func buttonsByName(on page: Page) -> String {
        listed(page.things.filter { $0.kind == .button }.prefix(20).map { "\($0.label) (\($0.name))" })
    }

    /// A question of iOS's own is answered by nobody. The runner would answer it by itself at its next touch.
    private func stopIfTheSystemAsks() throws {
        let question = XCUIApplication(bundleIdentifier: Self.homeScreen).alerts.firstMatch
        guard question.exists else { return }
        throw stop("A QUESTION OF THE SYSTEM'S STANDS, and nobody answers it: \(quoted(question.label))")
    }

    private static let homeScreen = "com.apple.springboard"

    /// A step of this run that could not be made. What is on the screen is told where it is a page of this run's; of any
    /// other nothing is told, and no picture is taken.
    private func missed(_ what: String) -> MeasuringTypedStop {
        guard let page = try? read() else { return stop("\(what); the screen could not be read") }
        guard page.isOfThisRun else {
            shellIsUp = false
            return stop("\(what); ANOTHER PAGE STANDS, of which nothing is told and no picture is taken")
        }
        return stop("\(what); \(theMark(on: page)); on the screen: \(everything(on: page))")
    }

    // MARK: The app's name

    private func theAppsName() throws {
        // What the runner itself refuses is then one more failure of the run, and what was told is still kept.
        continueAfterFailure = true
        try launchOverTheSittingsNotes()
        var missing: [String] = []
        do { try theNameOnTheCard() } catch {
            tell("THE CARD WAS NOT REACHED: \(error)")
            missing.append("the card in the switcher")
        }
        // From here on it is not the app that is in front.
        shellIsUp = false
        XCUIDevice.shared.press(.home)
        tell("Home: pressed at \(clock(Date()))")
        pause(2)
        do { try theNameInTheSettingsApp() } catch {
            tell("THE SETTINGS APP'S PAGE WAS NOT REACHED: \(error)")
            missing.append("the page in the Settings app")
        }
        guard missing.isEmpty else { throw stop("not reached: \(missing.joined(separator: " and "))") }
    }

    /// The Library first, so that the card has made-up titles on it and nothing else.
    private func theNameOnTheCard() throws {
        try press(button("Library"), "the bar's Library")
        pause(1.5)
        let screen = app.frame
        tell("the app shows the Library: \(theMark(on: try read()))")
        shellIsUp = false

        let home = XCUIApplication(bundleIdentifier: Self.homeScreen)
        var there: [Thing] = [], card: Thing?
        // Let go after standing still, so that iOS opens the switcher and not the Home Screen. A second one is drawn only
        // where no card stands: a finger that draws a card up ends its app.
        for far in [0.55, 0.4] where !there.contains(where: { $0.name.hasPrefix("card:") }) && card == nil {
            let began = Date()
            place(CGPoint(x: screen.midX, y: screen.maxY - 1), on: home).press(
                forDuration: 0.05, thenDragTo: place(CGPoint(x: screen.midX, y: screen.height * far), on: home),
                withVelocity: .slow, thenHoldForDuration: 1)
            tell("a slow drag up from the screen's foot to \(Int(far * 100)) in 100 of its height, begun at \(clock(began)), "
                + "took \(span(began, Date()))")
            pause(1.5)
            there = try things(of: home, "the Home Screen's process")
            // What the app draws while it is in front can be named for it too, and is as wide as the screen.
            card = there.first { $0.name.contains(Self.identity) && $0.frame.width < screen.width * 0.95 }
        }
        guard let card, let number = card.way.last else {
            throw stop("no card named for \(Self.identity) is in what the Home Screen's process has, so NO PICTURE is taken; "
                + "it has \(byKind(there))")
        }
        let onIt = there.filter { $0.way.contains(number) }
        // Above a card stand the app's icon and its name.
        let around = card.frame.insetBy(dx: 0, dy: -60).intersection(screen)
        let beside = there.filter { !$0.way.contains(number) && $0.kind != .icon && around.contains(middle($0.frame)) }
        tell("the switcher's card: \(byKind([card])) at \(whole(card.frame)); on it: \(byKind(onIt)); "
            + "over and under it: \(byKind(beside))")
        shoot(around, of: screen, as: "1-the-card")
    }

    /// The apps have a page of their own there, behind the row "Apps"; where they stand in the first list the row is found
    /// there. The row is known by the app's name or by its identity, and both are told.
    private func theNameInTheSettingsApp() throws {
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()
        defer { settings.terminate() }
        guard settings.wait(for: .runningForeground, timeout: 15) else {
            throw stop("the Settings app is \(named(settings.state))")
        }
        pause(2)
        try stopIfTheSystemAsks()

        var row = try seek(in: settings, "the Settings app's first list") { isOurs($0) || $0.label == "Apps" }
        if !isOurs(row) {
            tell("the Settings app's row \(byKind([row])) at \(whole(row.frame)) is pressed at \(clock(Date()))")
            place(middle(row.frame), on: settings).tap()
            pause(2)
            row = try seek(in: settings, "the Settings app's list of apps", isOurs)
        }
        let list = try things(of: settings, "the Settings app")
        let inTheRow = list.filter { row.frame.contains(middle($0.frame)) }
        tell("the app's row there: \(byKind(inTheRow)), at \(whole(row.frame))")
        keep(XCUIScreen.main.screenshot(), as: "2-the-row")

        let pressed = Date()
        place(middle(row.frame), on: settings).tap()
        pause(2)
        let page = try things(of: settings, "the Settings app")
        tell("the row was pressed at \(clock(pressed)); \(span(pressed, Date())) later the page has \(byKind(page))")
        keep(XCUIScreen.main.screenshot(), as: "3-the-page")
        guard page.map(\.label) != list.map(\.label) else { throw stop("THE PAGE DID NOT OPEN: the list still stands") }
    }

    /// The first thing there that `isIt` picks, the list drawn up until it stands clear of the screen's foot, where the
    /// Settings app can have a field of its own, or until the list goes no further.
    private func seek(
        in other: XCUIApplication, _ what: String, _ isIt: (Thing) -> Bool
    ) throws -> Thing {
        var met: [String] = [], before: [CGRect] = []
        for _ in 0..<25 {
            let there = try things(of: other, what)
            for one in there where !one.label.isEmpty && !met.contains(one.label) { met.append(one.label) }
            let screen = other.frame, stands = there.map(\.frame), hasMoved = stands != before
            if let found = there.first(where: isIt), found.frame.midY < screen.height * 0.8 || !hasMoved { return found }
            guard hasMoved else { break }
            before = stands
            // In the margin, beside every row and every switch.
            place(CGPoint(x: 8, y: screen.height * 0.7), on: other).press(
                forDuration: 0.05, thenDragTo: place(CGPoint(x: 8, y: screen.height * 0.35), on: other),
                withVelocity: .default, thenHoldForDuration: 0.1)
            pause(0.7)
        }
        throw stop("NO ROW OF IT is found in \(what), which has \(listed(met))")
    }

    private static let identity = "io.lduarte.VariorumMeasuring"
    /// The app's row in the Settings app, and its icon on the Home Screen.
    private func isOurs(_ one: Thing) -> Bool {
        one.name.contains(Self.identity) || one.label == "Measuring" || one.label.hasPrefix("Measuring,")
    }

    private func place(_ point: CGPoint, on other: XCUIApplication) -> XCUICoordinate {
        other.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    /// What another process has on the screen with a word or a name, from one snapshot of it.
    private func things(of other: XCUIApplication, _ what: String) throws -> [Thing] {
        guard let root = (try? other.snapshot()) ?? (try? other.snapshot()) else { throw stop("\(what) could not be read") }
        var found: [Thing] = [], met = 0
        var waiting: [(any XCUIElementSnapshot, [Int])] = [(root, [])]
        while let (one, around) = waiting.popLast() {
            met += 1
            let way = around + [met]
            waiting.append(contentsOf: one.children.reversed().map { ($0, way) })
            guard !one.frame.isEmpty, root.frame.contains(middle(one.frame)), !one.label.isEmpty || !one.identifier.isEmpty
            else { continue }
            found.append(thing(one, way))
        }
        return found
    }

    /// Each by what it is, its word and its name.
    private func byKind(_ things: [Thing]) -> String {
        var all: [String] = []
        for one in things {
            let kind = switch one.kind {
            case .application: "app"
            case .button: "button"
            case .cell: "row"
            case .icon: "icon"
            case .image: "image"
            case .navigationBar: "bar"
            case .staticText: "words"
            case .switch: "switch"
            default: "part"
            }
            let said = "\(kind) \(quoted(one.label))" + (one.name.isEmpty || one.name == one.label ? "" : " named \(one.name)")
            if !all.contains(said) { all.append(said) }
        }
        return all.isEmpty ? "nothing" : all.prefix(80).joined(separator: ", ")
    }

    // MARK: What a row tells of the screen

    private func theMark(on page: Page) -> String {
        page.mark.map { "the mark reads \(quoted($0))" }
            ?? "NO WORD OF THE MARK'S IS IN WHAT THE RUNNER READS, and in the strip where it stands is \(listed(page.strip))"
    }

    private func whatStands(on page: Page) -> String {
        var parts = ["the page reads \(quoted(page.text))", theMark(on: page)]
        parts.append("the keyboard \(page.hasTheKeyboard ? "stands" : "DOES NOT STAND"), "
            + "its bar \(page.takes == nil ? "DOES NOT" : "stands")")
        if page.done != nil { parts.append("a sheet is open") }
        if let line = page.line { parts.append("a line of words stands, \(quoted(line))") }
        if !page.menu.isEmpty { parts.append("a menu offers \(page.menu.joined(separator: " | "))") }
        return parts.joined(separator: "; ")
    }

    /// Every word and name on the screen but the keyboard's own, for a step that missed.
    private func everything(on page: Page) -> String {
        var all: [String] = []
        for thing in page.things {
            let one = thing.label.isEmpty ? "(\(thing.name))" : thing.label
            if !all.contains(one) { all.append(one) }
        }
        return listed(Array(all.prefix(60)))
    }

    private func listed(_ words: [String]) -> String {
        words.isEmpty ? "nothing" : words.map { quoted($0) }.joined(separator: ", ")
    }

    // MARK: The parts of the case

    private func launchOverTheSittingsNotes() throws {
        try launch(recordOn: true, [], until: "its shell is up and the sitting's notes stand")
    }

    /// The app launched and its Library on the screen. Answers the title of the note to type into.
    private func theLibrary(toTypeIn planned: String, _ whatFollows: String) throws -> String {
        let title = ProcessInfo.processInfo.environment["MEASURING_NOTE"].flatMap { $0.isEmpty ? nil : $0 } ?? planned
        try launchOverTheSittingsNotes()
        tell("the app is ready; the note is \(quoted(title)); \(whatFollows)")
        try press(button("Library"), "the bar's Library")
        pause(1.5)
        return title
    }

    /// The app launched and the note open, held against the list's paragraphs. Answers its title and its words.
    private func openToType(
        in planned: String, _ whatFollows: String, over note: ListsNote? = nil
    ) throws -> (title: String, made: String) {
        let note = note ?? Self.sittingsNote
        let title = try theLibrary(toTypeIn: planned, whatFollows)
        try find(title).tap()
        let made = try pageOnceItStands().text ?? ""
        let paragraphs = made.components(separatedBy: "\n"), at = note.above.count
        guard paragraphs.count == at + 1 + note.below.count, Array(paragraphs.prefix(at)) == note.above,
              paragraphs[at].hasPrefix(note.marked), paragraphs[at].hasSuffix(note.end),
              Array(paragraphs.suffix(note.below.count)) == note.below
        else { throw stop("the page opened does not read as the list has it: \(quoted(made))") }
        tell("the note is open and reads as the list has it: \(quoted(made))")
        return (title, made)
    }

    /// Where the keys stand is read once. Nothing is read again until three seconds after the last of them.
    private func typeTheTail(under made: String, picture: String = "1-before-the-back") throws {
        let taps = tapInTurn(try keysOnceTheCaretStands(under: made), pausingAfterTheLast: true)
        tellOf(taps, Self.theCasesKeys)
        pause(until: (taps.last?.ended ?? Date()).addingTimeInterval(3))
        tell("three seconds after the last key, \(told(try read().text, over: made))")
        shoot(picture)
    }

    /// A place this far below the page's top lies under the words of a note of the sitting's, and above the keyboard.
    private static let underTheText: CGFloat = 250

    private func writingPage() -> XCUIElement {
        onscreen(app.textViews.matching(NSPredicate(format: "label !=[c] 'Quick note'")), wait: 4)
    }

    /// A tap there puts the caret at the end of the last line: that is what lies nearest to a place under the text and at
    /// the right.
    private func theVeryEnd(of page: CGRect) -> CGPoint { CGPoint(x: page.maxX - 30, y: page.minY + Self.underTheText) }

    /// The caret at the note's very end, the keyboard up, and where the case's six keys stand on it.
    private func keysOnceTheCaretStands(under made: String) throws -> [CGPoint] {
        tap(at: theVeryEnd(of: writingPage().frame))
        try waitForTheKeyboard()
        pause(6)
        let before = try read()
        tell("before the first key, \(told(before.text, over: made))")
        return try places(of: Self.theCasesKeys, on: before)
    }

    /// Where the keys of those names stand in one reading of the screen.
    private func places(of names: [String], on page: Page) throws -> [CGPoint] {
        guard let space = page.keys["space"] else { throw stop("the space key is not on the keyboard") }
        return try names.map { name in
            let key = page.keys[name]
            guard name == "return" else {
                if key == nil, name == "delete", let m = page.keys["m"] {
                    tell("Backspace's place is TAKEN FROM THE M KEY'S, right of it")
                    return CGPoint(x: (m.maxX + app.frame.maxX) / 2, y: m.midY)
                }
                guard let key else { throw stop("the \(name) key is not on the keyboard") }
                return middle(key)
            }
            tell("the Return key's place is \(key == nil ? "TAKEN FROM THE SPACE KEY'S, right of it" : "read from the keyboard")")
            return CGPoint(x: key?.midX ?? (space.maxX + app.frame.maxX) / 2, y: key?.midY ?? space.midY)
        }
    }

    private typealias Tap = (began: Date, ended: Date)

    private func tapInTurn(
        _ places: [CGPoint], pausing seconds: Double = MeasuringTypedUITests.betweenTheCasesKeys, pausingAfterTheLast: Bool
    ) -> [Tap] {
        var taps: [Tap] = []
        for (n, place) in places.enumerated() {
            let began = Date()
            tap(at: place)
            taps.append((began, Date()))
            if pausingAfterTheLast || n < places.count - 1 { pause(seconds) }
        }
        return taps
    }

    private func tellOf(_ taps: [Tap], _ names: [String]) {
        for (n, name) in names.enumerated() {
            let since = n == 0 ? "the first" : "\(span(taps[n - 1].began, taps[n].began)) after the one before it"
            tell("key \(name): its tap began at \(clock(taps[n].began)), \(since), and took \(span(taps[n].began, taps[n].ended))")
        }
        let gaps = zip(taps.dropFirst(), taps).map { $0.began.timeIntervalSince($1.began) }
        tell("the longest time between two taps: \(String(format: "%.2f", gaps.max() ?? 0)) s; "
            + "the editor's clock over an open tail is 2.00 s")
    }

    private func tellOfIt(_ again: (page: Page, at: Date), over made: String, fiveSecondsLaterToo: Bool) throws {
        tell("opened again, \(told(again.page.text, over: made))")
        shoot("2-opened-again")
        guard fiveSecondsLaterToo else { return }
        pause(until: again.at.addingTimeInterval(5))
        let later = try read()
        tell("five seconds after the reopening, \(told(later.text, over: made)); "
            + "the same as at the reopening: \(later.text == again.page.text ? "yes" : "NO")")
        shoot("3-five-seconds-later")
    }

    private func leaveForTheLastTime() throws {
        _ = try leave("the last Back")
        // The rows are read once the leaving's work is done, and the record goes to the disk a second after its first line.
        pause(6)
    }

    /// For the ways out that can fail with nothing said. Looking for the note's row scrolls what is on the screen, which has
    /// to be the Library by then and not the note.
    private func waitUntilItIsGone(_ made: String, after left: Date, _ way: String) throws {
        let deadline = Date().addingTimeInterval(3)
        while Date() < deadline {
            if try read().text?.hasPrefix(made) != true {
                tell("the note's page was gone from the screen \(span(left, Date())) after \(way) began")
                return
            }
            pause(0.1)
        }
        throw stop("THE NOTE DID NOT GO with \(way): its page still stands")
    }

    /// What a page reads below the words the note was made with, beside the six keys. The value does not say which letters
    /// are grey: whatever stands after the five typed ones is iOS's.
    private func told(_ text: String?, over made: String) -> String {
        guard let text, text.hasPrefix(made) else {
            return "THE PAGE DOES NOT BEGIN WITH THE WORDS THE NOTE WAS MADE WITH: it reads \(quoted(text))"
        }
        let below = String(text.dropFirst(made.count)), typed = "\n" + Self.letters.joined()
        guard !below.isEmpty else { return "nothing stands below the note's own words" }
        let begins = below.lowercased().hasPrefix(typed)
        let beyond = begins ? String(below.dropFirst(typed.count)) : ""
        return "below the note's own words stands \(quoted(below)); it begins with the six keys: \(begins ? "yes" : "NO"); "
            + "letters nobody typed: \(beyond.isEmpty ? "NONE" : quoted(beyond))"
    }

    /// The page is read as the last thing before the press.
    private func leave(_ what: String) throws -> Date {
        let back = onscreen(app.navigationBars.buttons, wait: 3)
        guard back.exists, back.isHittable else { throw stop("the note's Back cannot be pressed") }
        let page = try read()
        let pressed = Date()
        back.tap()
        tell("\(what): pressed at \(clock(pressed)), as the page read \(quoted(page.text))")
        return pressed
    }

    private func openAgain(
        _ title: String, after left: Date, _ way: String = "that Back", onTheLibrary seconds: Double
    ) throws -> (page: Page, at: Date) {
        if seconds > 0 { pause(until: left.addingTimeInterval(seconds)) }
        let row = try find(title)
        let at = Date()
        row.tap()
        let page = try pageOnceItStands()
        tell("the note's row was tapped \(span(left, at)) after \(way); the page was read \(span(left, Date())) after it")
        return (page, at)
    }

    private func pageOnceItStands() throws -> Page {
        let deadline = Date().addingTimeInterval(12)
        while Date() < deadline {
            let page = try read()
            if page.text?.isEmpty == false { return page }
            pause(0.1)
        }
        throw stop("no page with words stood after the note's row was tapped")
    }

    /// The Library's row of that title, scrolled to where a finger reaches it. An edited note's row goes to the head of the
    /// list, so it is looked for from there once the place it was left at does not have it.
    private func find(_ title: String) throws -> XCUIElement {
        for _ in 0..<3 {
            if let row = rowOnTheScreen(title) { return row }
            pause(0.2)
        }
        for _ in 0..<3 { app.swipeDown(velocity: .fast) }
        for _ in 0..<24 {
            if let row = rowOnTheScreen(title) { return row }
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            from.press(
                forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)),
                withVelocity: .default, thenHoldForDuration: 0.1)
        }
        throw stop("no row of the Library is called \(quoted(title))")
    }

    /// By its whole title: a row is spoken as its title and, where it has one, its day after a comma.
    private func rowOnTheScreen(_ title: String) -> XCUIElement? {
        let rows = app.buttons.matching(NSPredicate(format: "label ==[c] %@ OR label BEGINSWITH[c] %@", title, title + ", "))
        let screen = app.frame
        for n in 0..<min(rows.count, 4) {
            let one = rows.element(boundBy: n)
            if screen.contains(CGPoint(x: one.frame.midX, y: one.frame.midY)), one.isHittable { return one }
        }
        return nil
    }

    private func clock(_ date: Date) -> String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "HH:mm:ss.SSS"
        return format.string(from: date)
    }

    private func span(_ from: Date, _ to: Date) -> String { String(format: "%.2f s", to.timeIntervalSince(from)) }

    // MARK: The keys

    /// One key, pressed where the keyboard draws it, and the page read after the wait.
    private func typeKey(_ key: String) throws {
        let name = key == " " ? "space" : key
        guard let place = try read().keys[name] else { throw stop("the \(name) key is not on the keyboard") }
        let began = Date()
        if firstKeyAt == nil { firstKeyAt = began }
        tap(at: CGPoint(x: place.midX, y: place.midY))
        pause(Self.betweenKeys)
        let page = try read()
        let since = began.timeIntervalSince(firstKeyAt ?? began)
        tell("key \(name): the page reads \(quoted(page.text)) @ \(String(format: "%.1f", since)) s")
    }

    private func waitForTheKeyboard() throws {
        let deadline = Date().addingTimeInterval(12)
        while Date() < deadline {
            pause(1)
            passTheKeyboardsOwnCard()
            if try read().keys["space"] != nil { return }
        }
        throw stop("no software keyboard rose")
    }

    /// iOS's first-use card over a keyboard, by its own Continue, only while its own sentence is on the screen.
    private func passTheKeyboardsOwnCard() {
        let sentence = app.descendants(matching: .any).matching(NSPredicate(
            format: "label CONTAINS[c] 'sliding your finger' OR label CONTAINS[c] 'speed up your typing'")).firstMatch
        guard sentence.exists else { return }
        let door = app.buttons.matching(NSPredicate(format: "label ==[c] 'Continue'")).firstMatch
        if door.exists, door.isHittable {
            door.tap()
            keyboardsCardWasPassed = true
        }
    }

    private var keyboardsCardWasPassed = false

    // MARK: What is on the screen

    /// What has a word or a name on the screen and is not the keyboard's.
    private struct Thing {
        let kind: XCUIElement.ElementType
        let label: String
        let name: String
        let value: String
        let frame: CGRect
        /// The numbers of what it stands in, from the outermost to itself, as one reading met them.
        let way: [Int]

        /// iOS's names for the share sheet have this word in them, whichever process draws it.
        var isAShareSheets: Bool { name.lowercased().contains("activity") }
    }

    private func thing(_ one: any XCUIElementSnapshot, _ way: [Int]) -> Thing {
        Thing(
            kind: one.elementType, label: one.label, name: one.identifier, value: one.value as? String ?? "",
            frame: one.frame, way: way)
    }

    /// What stands under the name at the head of a sheet of the app's.
    private struct Sheet {
        let head: CGRect
        let rows: [Thing]
        /// The words that are in no row, from the top.
        let lines: [Thing]

        init(head: CGRect, _ things: [Thing]) {
            let below = things.filter { $0.frame.midY > head.maxY && !$0.label.isEmpty }
            let rows = below.filter { $0.kind == .button || $0.kind == .switch }
            self.head = head
            self.rows = rows
            lines = below.filter { line in
                line.kind == .staticText
                    && !rows.contains { $0.frame.contains(CGPoint(x: line.frame.midX, y: line.frame.midY)) }
            }.sorted { $0.frame.midY < $1.frame.midY }
        }

        func row(_ name: String) -> Thing? {
            rows.first { $0.kind == .button && $0.label.lowercased() == name.lowercased() }
        }
        /// Down to the row after it.
        func lines(under name: String) -> [String] {
            guard let row = row(name)?.frame else { return [] }
            let next = rows.map(\.frame.minY).filter { $0 >= row.maxY - 1 }.min() ?? .infinity
            return lines.filter { $0.frame.midY > row.maxY - 1 && $0.frame.midY < next }.map(\.label)
        }
    }

    private struct Page {
        var text: String?
        var keys: [String: CGRect] = [:]
        /// What the keyboard shows that is no key: its bar of words.
        var offers: [String] = []
        var things: [Thing] = []
        /// Where the note's page stands, and the screen's own size.
        var place: CGRect?
        var screen = CGRect.zero
        /// Once it was read.
        var at = Date()

        var paragraphs: [String] { (text ?? "").split(separator: "\n", omittingEmptySubsequences: false).map(String.init) }
        var hasTheKeyboard: Bool { keys["space"] != nil }

        /// The words the mark can read (`MeasuringSentences.mark`, which this process cannot reach).
        private static let marks = ["Measuring build", "Recording", "Not listening", "Now", "Again", spare]
        static let spare = "Do the spare"
        /// What stands above the note's bar, where the mark has its place in the status bar's strip.
        var strip: [String] { things.filter { !$0.label.isEmpty && $0.frame.maxY < 80 }.map(\.label) }
        var mark: String? { strip.first(where: Self.marks.contains) }

        /// The takes button over the keyboard. The badge on a block of several takes is spoken the same and has a name.
        var takes: CGRect? {
            things.first { $0.kind == .button && $0.label == "Takes" && !$0.name.hasPrefix("takes.") }?.frame ?? keys["takes"]
        }
        var back: CGRect? { things.first { $0.name == "BackButton" }?.frame }
        /// The first probe's button on the note's row of icon doors.
        var change: CGRect? { things.first { $0.kind == .button && $0.label.lowercased() == "change" }?.frame }

        static let sheetsDone = "takes.browser.done"
        var done: CGRect? { things.first { $0.name == Self.sheetsDone }?.frame }

        /// The app's own line of words, by its way out: what stands beside the button called Dismiss.
        var line: String? {
            guard let out = things.first(where: { $0.kind == .button && $0.label == "Dismiss" })?.frame else { return nil }
            var words: [String] = []
            for thing in things where thing.kind == .staticText || thing.kind == .button {
                guard thing.frame.minY <= out.midY, thing.frame.maxY >= out.midY, thing.label != "Dismiss" else { continue }
                if !thing.label.isEmpty, !words.contains(thing.label) { words.append(thing.label) }
            }
            return words.joined(separator: " | ")
        }
        /// iOS's menu over a selection.
        var menu: [String] { things.filter { $0.kind == .menuItem }.map(\.label) }

        /// Settings, and the Measuring screen over it, by the name at the sheet's head: a path that ends in its own word.
        var settings: Sheet? { sheet("settings") }
        var measuring: Sheet? { sheet("measuring") }
        /// The page under a sheet can be among the things too. So a sheet is the nearest thing around its head that has a row
        /// in it.
        private func sheet(_ last: String) -> Sheet? {
            let head = things.last { one in
                let label = one.label.lowercased()
                return one.kind == .staticText && label.contains("settings") && label.hasSuffix(last)
            }
            guard let head else { return nil }
            for around in head.way.reversed().dropFirst() {
                let sheet = Sheet(head: head.frame, things.filter { $0.way.contains(around) })
                if !sheet.rows.isEmpty { return sheet }
            }
            return Sheet(head: head.frame, [])
        }

        func button(_ label: String) -> Thing? {
            things.last { $0.kind == .button && $0.label.lowercased() == label.lowercased() }
        }
        /// The share sheet's own way out. Neither word nor name is on the Measuring screen.
        var wayOut: Thing? {
            button("Close") ?? things.last { $0.kind == .button && $0.name.lowercased().contains("close") } ?? button("Cancel")
        }
        var hasAShareSheet: Bool { wayOut != nil || things.contains(where: \.isAShareSheets) }

        private static let bar = ["Starred", "Bookcase", "Library"]
        /// The rows of the book of the notes, once its page stands with no sheet over it.
        var titlesInTheBook: [String]? {
            guard settings == nil, measuring == nil, back != nil,
                  let name = things.first(where: { $0.kind == .staticText && $0.label.lowercased() == "measuring" })?.frame
            else { return nil }
            let rows = things.filter { $0.kind == .button && $0.frame.minY >= name.maxY && !Self.bar.contains($0.label) }
            return rows.isEmpty ? nil : rows.sorted { $0.frame.minY < $1.frame.minY }.map(\.label)
        }
        /// Settings' other doors lead to pages with neither the app's bar nor one of these over them.
        var isOfThisRun: Bool {
            settings != nil || measuring != nil || hasAShareSheet || Self.bar.allSatisfy { button($0) != nil }
        }
    }

    /// The note's text, marked text included, and where the keys stand, from one snapshot of the app.
    private func read() throws -> Page {
        guard shellIsUp else { throw stop("the screen is not read before the app says that its shell is up") }
        guard let root = (try? app.snapshot()) ?? (try? app.snapshot()) else { throw stop("the screen could not be read") }
        var page = Page()
        page.screen = root.frame
        // The words over the keys can be buttons, and one of them a single letter: a key goes before a button of its name.
        var buttons: [String: CGRect] = [:]
        var waiting: [(any XCUIElementSnapshot, Bool, [Int])] = [(root, false, [])]
        var met = 0
        while let (one, below, around) = waiting.popLast() {
            let inKeyboard = below || one.elementType == .keyboard
            met += 1
            let way = around + [met]
            waiting.append(contentsOf: one.children.reversed().map { ($0, inKeyboard, way) })
            let frame = one.frame
            guard !frame.isEmpty, root.frame.contains(CGPoint(x: frame.midX, y: frame.midY)) else { continue }
            if one.elementType == .textView, one.label.lowercased() != "quick note" {
                page.text = one.value as? String
                page.place = frame
            }
            guard inKeyboard else {
                if !one.label.isEmpty || !one.identifier.isEmpty {
                    page.things.append(thing(one, way))
                }
                continue
            }
            let names = [one.label.lowercased(), one.identifier.lowercased()]
            if one.elementType == .key {
                for name in names where page.keys[name] == nil { page.keys[name] = frame }
            } else if one.elementType == .button {
                for name in names where buttons[name] == nil { buttons[name] = frame }
            } else if one.elementType != .keyboard, one.label.count > 1, !page.offers.contains(one.label) {
                page.offers.append(one.label)
            }
        }
        page.keys.merge(buttons) { key, _ in key }
        page.at = Date()
        if page.mark != nil { theMarkWasRead = true }
        return page
    }

    /// A part of the page by its pixels, four bytes each.
    private struct Drawn {
        let part: CGRect
        let scale: CGFloat
        let wide: Int
        let high: Int
        private let bytes: [UInt8]
        /// The first pixel's grey.
        private let ground: Int

        init?(_ screen: CGImage, _ part: CGRect, scale: CGFloat) {
            let cutAt = part.applying(CGAffineTransform(scaleX: scale, y: scale)).integral
            guard let cut = screen.cropping(to: cutAt), cut.width > 0, cut.height > 0 else { return nil }
            var bytes = [UInt8](repeating: 0, count: cut.width * cut.height * 4)
            let isDrawn = bytes.withUnsafeMutableBytes { memory in
                guard let paper = CGContext(
                    data: memory.baseAddress, width: cut.width, height: cut.height, bitsPerComponent: 8,
                    bytesPerRow: cut.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
                else { return false }
                paper.draw(cut, in: CGRect(x: 0, y: 0, width: cut.width, height: cut.height))
                return true
            }
            guard isDrawn else { return nil }
            self.part = part
            self.scale = scale
            wide = cut.width
            high = cut.height
            ground = (Int(bytes[0]) + Int(bytes[1]) + Int(bytes[2])) / 3
            self.bytes = bytes
        }

        private func pixel(_ x: Int, _ y: Int) -> (red: Int, green: Int, blue: Int) {
            let at = (y * wide + x) * 4
            return (Int(bytes[at]), Int(bytes[at + 1]), Int(bytes[at + 2]))
        }
        func isInked(_ x: Int, _ y: Int) -> Bool {
            let (red, green, blue) = pixel(x, y)
            return abs((red + green + blue) / 3 - ground) > 60
        }
        func grey(_ x: Int, _ y: Int) -> Int {
            let (red, green, blue) = pixel(x, y)
            return (red + green + blue) / 3
        }
        /// The rows between two heights of the screen.
        func rows(from top: CGFloat, to foot: CGFloat) -> Range<Int> {
            (Int((top - part.minY) * scale)..<Int((foot - part.minY) * scale)).clamped(to: 0..<high)
        }
        /// In a colour of its own: the letters and the paper are near grey, and the ground of a selection is a faint colour.
        func isColoured(_ x: Int, _ y: Int) -> Bool {
            let (red, green, blue) = pixel(x, y)
            return max(red, green, blue) - min(red, green, blue) > 35
        }

        /// The stretches of `all` that are filled, a gap under so many points closed.
        func stretches(of all: Range<Int>, closing points: CGFloat, where isFilled: (Int) -> Bool) -> [Range<Int>] {
            var found: [Range<Int>] = []
            for n in all where isFilled(n) {
                if let last = found.last, CGFloat(n - last.upperBound) < points * scale {
                    found[found.count - 1] = last.lowerBound..<(n + 1)
                } else {
                    found.append(n..<(n + 1))
                }
            }
            return found
        }
        func place(_ columns: Range<Int>, _ rows: Range<Int>) -> CGRect {
            CGRect(
                x: part.minX + CGFloat(columns.lowerBound) / scale, y: part.minY + CGFloat(rows.lowerBound) / scale,
                width: CGFloat(columns.count) / scale, height: CGFloat(rows.count) / scale)
        }
    }

    /// The top of the page, down to where no line of a note of three stands, or so far down. The page's margins are left out:
    /// a scroll bar can show at its edge. In a picture taken now, where none is given.
    private func theTopDrawn(
        of page: CGRect, downTo depth: CGFloat? = nil, in picture: XCUIScreenshot? = nil
    ) throws -> Drawn {
        let width = (knownScreen ?? app.frame).width
        let part = CGRect(
            x: page.minX + 10, y: page.minY + 2, width: page.width - 20, height: depth ?? Self.underTheText - 10)
        guard width > 0, let screen = (picture ?? XCUIScreen.main.screenshot()).image.cgImage,
              let drawn = Drawn(screen, part, scale: CGFloat(screen.width) / width)
        else { throw stop("no picture of the page could be read") }
        return drawn
    }

    /// The words on the page, line by line from its top, each by the rectangle its ink fills. The snapshot has the page's
    /// text and not where it stands. For a page without a caret and without handles, which are ink too.
    private func wordsDrawn(
        on page: CGRect, downTo depth: CGFloat? = nil, in picture: XCUIScreenshot? = nil
    ) throws -> [[CGRect]] {
        let drawn = try theTopDrawn(of: page, downTo: depth, in: picture)
        let columns = 0..<drawn.wide
        let lines = drawn.stretches(of: 0..<drawn.high, closing: 6) { row in columns.contains { drawn.isInked($0, row) } }
        return lines.map { rows in
            // Between two letters stands about a point, between two words about four.
            let words = drawn.stretches(of: columns, closing: 2.5) { column in rows.contains { drawn.isInked(column, $0) } }
            return words.map { drawn.place($0, rows) }
        }
    }

    /// The middles of the round ends of the selection's handles, by their colour. The caret and the stem under a handle have
    /// it too, and are two points wide. None where the picture cannot be read.
    private func handlesDrawn(on page: CGRect, downTo depth: CGFloat? = nil) -> [CGPoint] {
        guard let drawn = try? theTopDrawn(of: page, downTo: depth) else { return [] }
        func widest(_ row: Int) -> Range<Int>? {
            drawn.stretches(of: 0..<drawn.wide, closing: 0.5) { drawn.isColoured($0, row) }
                .filter { (6...20).contains(CGFloat($0.count) / drawn.scale) }.max { $0.count < $1.count }
        }
        return drawn.stretches(of: 0..<drawn.high, closing: 2) { widest($0) != nil }.compactMap { rows in
            widest((rows.lowerBound + rows.upperBound) / 2).map { middle(drawn.place($0, rows)) }
        }
    }

    /// The middle of the page's first drawn line, from a picture of its top left corner: the snapshot has the page's
    /// text and not where its lines stand.
    private func firstLine(in page: CGRect) -> CGFloat? {
        let width = app.frame.width
        guard let picture = XCUIScreen.main.screenshot().image.cgImage, width > 0 else { return nil }
        let scale = CGFloat(picture.width) / width
        let corner = CGRect(x: page.minX + 18, y: page.minY + 2, width: 120, height: 90)
            .applying(CGAffineTransform(scaleX: scale, y: scale)).integral
        guard let cut = picture.cropping(to: corner),
              let paper = CGContext(
                data: nil, width: cut.width, height: cut.height, bitsPerComponent: 8, bytesPerRow: cut.width,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
        else { return nil }
        paper.draw(cut, in: CGRect(x: 0, y: 0, width: cut.width, height: cut.height))
        guard let grey = paper.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
        let ground = Int(grey[0])
        var first: Int?
        for row in 0..<cut.height {
            let inked = (0..<cut.width).contains { abs(Int(grey[row * cut.width + $0]) - ground) > 60 }
            if inked, first == nil { first = row }
            guard !inked, let top = first else { continue }
            if CGFloat(row - top) >= 6 * scale { return (corner.minY + CGFloat(top + row) / 2) / scale }
            first = nil
        }
        return nil
    }

    // MARK: Small acts

    private func button(_ label: String) -> XCUIElement {
        onscreen(app.buttons.matching(NSPredicate(format: "label ==[c] %@", label)))
    }

    /// The first match that a finger could reach: the shell keeps its roots alive a screen's width apart.
    private func onscreen(_ query: XCUIElementQuery, wait: Double = 4) -> XCUIElement {
        let first = query.firstMatch
        _ = first.waitForExistence(timeout: wait)
        let screen = app.frame
        for n in 0..<min(query.count, 24) {
            let one = query.element(boundBy: n)
            if screen.contains(CGPoint(x: one.frame.midX, y: one.frame.midY)), one.isHittable { return one }
        }
        return first
    }

    private func press(_ element: XCUIElement, _ what: String) throws {
        guard element.exists, element.isHittable else { throw stop("\(what) cannot be pressed") }
        element.tap()
    }

    private func place(_ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y))
    }
    private func tap(at point: CGPoint) { place(point).tap() }
    private func middle(_ frame: CGRect) -> CGPoint { CGPoint(x: frame.midX, y: frame.midY) }

    private func named(_ state: XCUIApplication.State) -> String {
        switch state {
        case .notRunning: "not running"
        case .runningBackgroundSuspended: "in the background and suspended"
        case .runningBackground: "in the background and running"
        case .runningForeground: "IN FRONT"
        case .unknown: "in a state that is not known"
        @unknown default: "in a state without a name here"
        }
    }

    private func pause(_ seconds: Double) { Thread.sleep(forTimeInterval: seconds) }
    private func pause(until moment: Date) { pause(max(0, moment.timeIntervalSinceNow)) }

    // MARK: What it keeps

    private var folder: URL? {
        ProcessInfo.processInfo.environment["MEASURING_RUN_DIR"].flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0) }
    }

    private func tell(_ line: String) {
        told.append(line)
        print("TYPED \(line)")
    }

    /// The lines go into the run's result bundle whether it passed or not, and to the folder.
    private func keepWhatWasTold() {
        let text = told.joined(separator: "\n") + "\n"
        let note = XCTAttachment(string: text)
        note.name = "what the driver told"
        note.lifetime = .keepAlways
        add(note)
        if let folder { keep(Data(text.utf8), as: "driver.txt", in: folder) }
    }

    /// A picture of the made-up note, to the folder alone.
    private func shoot(_ name: String) {
        guard shellIsUp, let folder else { return }
        keep(XCUIScreen.main.screenshot().pngRepresentation, as: "\(name).png", in: folder)
    }

    /// A part of the screen alone, to the folder.
    private func shoot(_ part: CGRect, of screen: CGRect, as name: String) {
        guard let folder, screen.width > 0, let whole = XCUIScreen.main.screenshot().image.cgImage else { return }
        let scale = CGFloat(whole.width) / screen.width
        guard let cut = whole.cropping(to: part.applying(CGAffineTransform(scaleX: scale, y: scale)).integral),
              let drawn = UIImage(cgImage: cut).pngData()
        else { return }
        keep(drawn, as: "\(name).png", in: folder)
    }

    /// A picture that is written down later, for a moment after which a step follows at once: writing one takes longer than
    /// taking it.
    private func picture() -> XCUIScreenshot? { shellIsUp && folder != nil ? XCUIScreen.main.screenshot() : nil }
    private func keep(_ picture: XCUIScreenshot?, as name: String) {
        guard let picture, let folder else { return }
        keep(picture.pngRepresentation, as: "\(name).png", in: folder)
    }

    private func keep(_ data: Data, as name: String, in folder: URL) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: folder.appendingPathComponent(name))
        } catch {
            print("TYPED \(name) could not be written to the folder")
        }
    }

    /// The long note's text, and no other, is told by its beginning and its length.
    private func quoted(_ text: String?) -> String {
        guard let text else { return "unreadable" }
        let letters = text.utf16.count
        guard letters > 2_000 else { return text.debugDescription }
        return "\(String(text.prefix(80)).debugDescription) and so on, \(letters) letters"
    }
    private func whole(_ frame: CGRect) -> String {
        "\(Int(frame.minX)),\(Int(frame.minY)) \(Int(frame.width))x\(Int(frame.height))"
    }
    private func stop(_ why: String) -> MeasuringTypedStop { MeasuringTypedStop(description: why) }
}

private struct MeasuringTypedStop: Error, CustomStringConvertible, LocalizedError {
    let description: String
    var errorDescription: String? { description }
}
