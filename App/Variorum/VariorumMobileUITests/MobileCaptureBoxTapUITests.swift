//
//  MobileCaptureBoxTapUITests.swift
//  VariorumMobileUITests
//
//  **ONE TAP INTO THE CAPTURE BOX, WITH A REAL SOFTWARE KEYBOARD** — what it sets
//  off in the app, and how long each part takes; and the same tap in the
//  Library's search field as the control. The record is
//  `notes/plans/fixes/vm-296-capture-box-lags.md` (§3.4 the road as traced by
//  reading; §10.2 this instrument and the commands that run it).
//
//  HOW IT READS THE APP: it launches the app with `VARIORUM_TAP_PROBE=1`, which
//  turns on the Debug build's `MobileTapProbe` and puts one accessibility element
//  in the app's window. Its value is the last tap's record as JSON, written when
//  it is asked for. The test taps, waits with no query in flight, then reads it
//  once — so nothing the test does falls inside what it measures.
//
//  IT JUDGES NO NUMBER. It fails only when the instrument did: no readout, a tap
//  that gave the field no caret, no software keyboard, a printed series with
//  fewer samples than the taps it stands for (every line is out first; the
//  failure names the short ones). The numbers come out as greppable lines, and
//  each tap's record is kept as an attachment:
//    `VM296-TAP|ui|<leg>|<series>|n=<taps>|median=…|min=…|max=…|<ms|count>`
//    `VM296-TAP|ui|<leg>|timeline|tap=<n>|<moments>|<every run>|<the rest of the record>`
//  **Every duration is a simulator's**, of a Debug build: it is compared with
//  another run of this test, never with a phone.
//
//  THE LEGS: `first` — the launch's first keyboard, kept apart; `box` — the box,
//  with the app settled between taps; `search` — the Library's search field, the
//  same way. Between taps a page change takes the keyboard down.
//
//  WHAT IT WRITES: nothing. No key is pressed, and an empty box files nothing.
//
//  It needs the SOFTWARE keyboard, which it asks for itself, and a DEDICATED
//  simulator, never the shared suite device; it runs on the `TK2SpikeUITests`
//  scheme's road, as `MobileKeyboardRevealUITests` does (whose header has the
//  commands' shape). It is not part of the unit targets' whole-run gates.
//
//  `CaptureBoxTapCase` holds what any test of these taps needs (the launch, a tap
//  and its record, the lines), for this file and for the others that build on it.
//

import XCTest

/// The counts and the times.
@MainActor
final class MobileCaptureBoxTapUITests: CaptureBoxTapCase {
    private static let taps = 7

    func testWhatATapSetsOff() throws {
        continueAfterFailure = false
        try launchSettled()

        // THE CONTROL: the app untouched, so a count that grows by itself is seen as such.
        let before = try record()
        pause(3)
        let after = try record()
        for site in after.totals.keys.sorted() {
            let ran = (after.totals[site] ?? 0) - (before.totals[site] ?? 0)
            line("untouched-3s", site, [Double(ran)], "count", of: 1)
        }

        try legs("first", field: fieldOnThePage, taps: 1, restingOn: "Bookcase", leavingTo: "Library")
        try legs("box", field: fieldOnThePage, taps: Self.taps, restingOn: "Bookcase", leavingTo: "Library")
        try searchLeg(taps: Self.taps)
        noSeriesRanShort()
    }
}

/// The control alone, after the launch's first keyboard: a class of its own, so a
/// run can take it again without the box's taps.
@MainActor
final class MobileLibrarySearchTapUITests: CaptureBoxTapCase {
    func testWhatATapOnTheSearchSetsOff() throws {
        continueAfterFailure = false
        try launchSettled()
        try legs("search-first", field: fieldOnThePage, taps: 1, restingOn: "Bookcase", leavingTo: "Library")
        try searchLeg(taps: 7)
        noSeriesRanShort()
    }
}

/// One tap on the box after a still stretch, for a screen recording taken from
/// outside (`simctl io … recordVideo`): the launch's first keyboard is spent
/// before it, so the LAST rise in the recording is the one to look at. A class of
/// its own, so a run names it without naming a method.
@MainActor
final class MobileCaptureBoxTapClipUITests: CaptureBoxTapCase {
    func testOneTapForTheRecording() throws {
        continueAfterFailure = false
        try launchSettled()
        try legs("clip-first", field: fieldOnThePage, taps: 1, restingOn: "Bookcase", leavingTo: "Library")
        pause(3)
        let box = fieldOnThePage()
        print("VM296-TAP|ui|clip|the tap follows|\(Date().formatted(.iso8601))")
        let tap = try tapAndRead(box, leg: "clip", number: 1)
        report("clip", 1, tap)
        pause(2)
        goTab("Library")
        goTab("Bookcase")
        noSeriesRanShort()
    }
}

/// What the two share: the launch, a tap and its record, the lines. It holds no
/// test of its own.
@MainActor
class CaptureBoxTapCase: XCTestCase {
    var app: XCUIApplication!

    // MARK: - A leg

    fileprivate func searchLeg(taps: Int) throws {
        goTab("Library")
        try legs("search", field: fieldOnThePage, taps: taps, restingOn: "Library", leavingTo: "Bookcase",
                 returnKeyFirst: true)
        goTab("Bookcase")
    }

    /// `returnKeyFirst`: the keyboard put down by the field's own return key before
    /// the page is left. The Library's search needs it: left by a page change alone
    /// it stands with the keyboard up again when its page is back. Never for the
    /// box, whose return key is an Open.
    fileprivate func legs(
        _ leg: String, field: () -> XCUIElement, taps: Int, restingOn page: String, leavingTo other: String,
        returnKeyFirst: Bool = false
    ) throws {
        var records: [TapRecord] = []
        for number in 1...taps {
            let record = try tapAndRead(field(), leg: leg, number: number)
            records.append(record)
            report(leg, number, record)
            if number == 1 {
                let keyboard = app.keyboards.firstMatch
                print("VM296-TAP|ui|\(leg)|the keyboard|\(keyboard.exists ? "\(keyboard.frame)" : "none")")
            }
            passKeyboardCard()
            if returnKeyFirst {
                field().typeText("\n")
                pause(1)
            }
            goTab(other)
            goTab(page)
            XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 4),
                          "PREMISE: a page change takes the keyboard down (\(leg), tap \(number))")
        }

        func ms(_ name: String, _ value: (TapRecord) -> Double?) {
            line(leg, name, records.compactMap(value), "ms", of: taps)
        }
        ms("finger down to handled") { $0.moments["touchDownHandled"] }
        ms("finger down to caret") { $0.moments["caret"] }
        ms("finger up to caret") { record in record.gap("touchUp", "caret") }
        ms("caret to keyboard announced") { $0.gap("caret", "keyboardWillShow") }
        ms("caret to keyboard up") { $0.gap("caret", "keyboardDidShow") }
        ms("keyboard up to the last run") { record in
            guard let up = record.moments["keyboardDidShow"], let last = record.runs.last?.ms else { return nil }
            return max(0, last - up)
        }
        // The app's own span exists for the box alone, which is the Bookcase's field.
        if page == "Bookcase" {
            ms("the app's own box-to-keyboard span") { $0.appSpans["boxTapToKeyboard"] }
        }

        counts([(leg, records)], of: taps)
    }

    /// How many times each counted site ran, from the caret to rest and stage by
    /// stage: a leg's taps in a line, and each leg's under the one before it.
    func counts(_ legs: [(leg: String, records: [TapRecord])], of taps: Int) {
        let stages = ["caret", "rise", "settle"]
        for site in Set(legs.flatMap { $0.records.flatMap(\.counts.keys) }).sorted() {
            // A record without the site or the stage gives no sample: never a 0 that nothing counted.
            func ran(_ record: TapRecord, _ stages: [String]) -> Double? {
                let counted = stages.compactMap { record.counts[site]?[$0] }
                return counted.count == stages.count ? Double(counted.reduce(0, +)) : nil
            }
            var asks: [(String, [String])] = [("caret-to-rest", stages)]
            for stage in ["beforeCaret"] + stages { asks.append((stage, [stage])) }
            for (name, asked) in asks {
                for (leg, records) in legs {
                    line(leg, "\(site) \(name)", records.compactMap { ran($0, asked) }, "count", of: taps)
                }
            }
        }
    }

    /// The record read just before the last tap: what there had been since the touch
    /// before it, and for how long nothing counted had run.
    private(set) var beforeTheTap: TapRecord?
    /// When the last tap was made.
    private(set) var tappedAt = Date.distantPast

    /// A tap with the app at rest before it and unwatched after it, then its
    /// record. `finger` is a point in the field, from its top left corner, pressed in
    /// place of the element's own tap, which leaves the caret before any words there.
    func tapAndRead(
        _ field: XCUIElement, at finger: CGVector? = nil, leg: String, number: Int
    ) throws -> TapRecord {
        XCTAssertTrue(field.waitForExistence(timeout: 5), "the field is on the screen (\(leg), tap \(number))")
        XCTAssertEqual(app.keyboards.count, 0, "PREMISE: no keyboard is up before the tap (\(leg), tap \(number))")
        let before = try record()
        beforeTheTap = before
        pause(2)
        tappedAt = Date()
        if let finger {
            field.coordinate(withNormalizedOffset: .zero).withOffset(finger).tap()
        } else {
            field.tap()
        }
        // No query in here: each one walks the app's whole tree on its main thread.
        pause(2.5)
        let tap = try record()
        XCTAssertEqual(tap.tap, before.tap + 1,
                       "INCONCLUSIVE: the record is not this one tap's (\(leg), tap \(number))")
        XCTAssertNotNil(tap.moments["caret"], "INCONCLUSIVE: the tap gave no field the caret (\(leg), tap \(number))")
        XCTAssertNotNil(tap.moments["keyboardDidShow"], """
            INCONCLUSIVE: no software keyboard rose (\(leg), tap \(number)) — this test needs one
            """)
        theHoldsWereHeard(tap, leg, number)
        if tap.quietMS < 500 {
            print("VM296-TAP|ui|\(leg)|tap=\(number)|NOT AT REST: something ran \(Int(tap.quietMS)) ms before the reading")
        }
        return tap
    }

    // MARK: - The readout

    /// `MobileTapSnapshot`'s shape, as the app encodes it.
    struct TapRecord: Decodable {
        struct Run: Decodable {
            var site: String
            var ms: Double
            var value: Double?
        }

        struct KeyboardNotice: Decodable {
            var name: String
            var ms: Double
            var top: Double?
        }

        struct Hold: Decodable {
            var ms: Double
            var length: Double
        }

        var tap: Int
        var moments: [String: Double]
        var counts: [String: [String: Int]]
        var runs: [Run]
        var keyboard: [KeyboardNotice]
        var held: [Hold]
        var quietMS: Double
        var appSpans: [String: Double]
        var editorsBuilt: Int
        var totals: [String: Int]

        func gap(_ from: String, _ to: String) -> Double? {
            guard let start = moments[from], let end = moments[to] else { return nil }
            return end - start
        }

        /// The parts of the main thread's holds that fall between two moments.
        func held(from start: Double, to end: Double) -> [Double] {
            held.map { min($0.ms + $0.length, end) - max($0.ms, start) }.filter { $0 > 0 }
        }
    }

    /// Fails the reading whose record holds no hold at all. A tap always keeps the main
    /// thread for longer than a frame, so an empty series is a watch that died, and every
    /// time made from it would read 0.
    func theHoldsWereHeard(_ record: TapRecord, _ leg: String, _ number: Int) {
        XCTAssertFalse(record.held.isEmpty,
                       "INCONCLUSIVE: the main thread's watch heard no hold (\(leg), \(number))")
    }

    /// Whether a keyboard rose in a record, which begins at a touch and ends at the next.
    func aKeyboardRose(in record: TapRecord) -> Bool {
        record.keyboard.contains { ["keyboardWillShow", "keyboardDidShow"].contains($0.name) }
    }

    func record() throws -> TapRecord {
        let readout = app.descendants(matching: .any).matching(identifier: "tap-probe").firstMatch
        XCTAssertTrue(readout.waitForExistence(timeout: 5),
                      "INCONCLUSIVE: no tap probe in the app — it needs a Debug build launched with VARIORUM_TAP_PROBE")
        let text = try XCTUnwrap(readout.value as? String, "the tap probe has a value")
        return try JSONDecoder().decode(TapRecord.self, from: Data(text.utf8))
    }

    // MARK: - The lines

    /// The series printed with fewer samples than they stand for, by name.
    private var ranShort: [String] = []

    /// Fails the test on every series that ran short, by name. Called last, so a
    /// short one costs none of the lines after it.
    func noSeriesRanShort() {
        XCTAssertTrue(ranShort.isEmpty, "INCONCLUSIVE: series short of their samples — "
            + ranShort.joined(separator: " · "))
    }

    /// One series, printed. `expected` is how many samples it stands for: the leg's
    /// taps, or 0 where the leg has nothing to sample.
    func line(_ leg: String, _ series: String, _ samples: [Double], _ unit: String, of expected: Int) {
        if samples.count < expected { ranShort.append("\(leg), \(series): \(samples.count) of \(expected)") }
        guard !samples.isEmpty else {
            print("VM296-TAP|ui|\(leg)|\(series)|n=0|none|\(unit)")
            return
        }
        let sorted = samples.sorted()
        let middle = sorted.count / 2
        let median = sorted.count % 2 == 1 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2
        func form(_ value: Double) -> String { String(format: unit == "ms" ? "%.1f" : "%g", value) }
        print("VM296-TAP|ui|\(leg)|\(series)|n=\(samples.count)|median=\(form(median))"
            + "|min=\(form(sorted[0]))|max=\(form(sorted[sorted.count - 1]))|\(unit)")
    }

    func report(_ leg: String, _ number: Int, _ tap: TapRecord) {
        let moments = tap.moments.sorted { $0.value < $1.value }
            .map { "\($0.key) \(String(format: "%.1f", $0.value))" }
        let runs = tap.runs.map { run in
            "\(String(format: "%.1f", run.ms)) \(run.site)" + (run.value.map { String(format: "(%.0f)", $0) } ?? "")
        }
        let keyboard = tap.keyboard.map { notice in
            let top = notice.top.map { String(format: "(top %.0f)", $0) } ?? ""
            return "\(String(format: "%.1f", notice.ms)) \(notice.name)\(top)"
        }
        let held = tap.held.map { String(format: "%.1f+%.1f", $0.ms, $0.length) }
        let spans = tap.appSpans.sorted { $0.key < $1.key }.map { "\($0.key) \(String(format: "%.1f", $0.value))" }
        let parts: [String] = [
            "VM296-TAP|ui|\(leg)|timeline|tap=\(number)",
            moments.joined(separator: ", "),
            runs.joined(separator: ", "),
            "keyboard: " + keyboard.joined(separator: ", "),
            "held, start+length: " + held.joined(separator: ", "),
            "the app's own: " + spans.joined(separator: ", "),
            "editors built \(tap.editorsBuilt)",
        ]
        let text = parts.joined(separator: "|")
        print(text)
        let kept = XCTAttachment(string: text)
        kept.name = "\(leg) tap \(number)"
        kept.lifetime = .keepAlways
        add(kept)
    }

    // MARK: - The app and its doors

    /// The app up with a software keyboard to raise, the bar's `doors` pressed in
    /// turn, and nothing of the launch still under way. `probe` is the value the app's
    /// probe is asked for with (`MobileTapProbe.launchKey`).
    func launchSettled(pressing doors: [String] = ["Bookcase"], probe: String = "1") throws {
        MobileKeyboardRevealUITests.setHardwareKeyboard(attached: false)
        app = XCUIApplication()
        app.launchEnvironment["VARIORUM_TAP_PROBE"] = probe
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20), "the app came up")
        passLobby()
        XCTAssertTrue(door("Bookcase").waitForExistence(timeout: 10), "the shell is up (its bar's Bookcase door)")
        for name in doors {
            goTab(name)
            // Asked at each press: the next touch begins the record again.
            XCTAssertFalse(aKeyboardRose(in: try record()),
                           "INCONCLUSIVE: the bar's \(name) door raised a keyboard as the app settled")
        }
        pause(10)
    }

    /// The one text field a finger could reach: the box on the Bookcase, the search on
    /// the Library. SwiftUI's wrapping field reads as a text field here, as the plain one
    /// does, so one look-up finds either, and what the test asks of the app's main thread
    /// before a tap is the same whichever field it taps.
    func fieldOnThePage() -> XCUIElement { onScreen(app.textFields) }

    /// The element that puts the keyboard away, pressed: the field gives up the caret, and
    /// nothing is filed and no page changes (`TapKeyboardAway` in the app's probe).
    func pressKeyboardAway() {
        app.descendants(matching: .any).matching(identifier: "tap-probe-keyboard-away").firstMatch
            .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    func door(_ label: String) -> XCUIElement {
        onScreen(app.buttons.matching(NSPredicate(format: "label ==[c] %@", label)))
    }

    func goTab(_ label: String) {
        let tab = door(label)
        XCTAssertTrue(tab.waitForExistence(timeout: 5), "the bar's \(label) door")
        tab.tap()
        pause(1)
    }

    /// The first match a finger could reach: the shell keeps its three pages
    /// alive side by side, two of them off the screen.
    func onScreen(_ query: XCUIElementQuery) -> XCUIElement {
        let first = query.firstMatch
        _ = first.waitForExistence(timeout: 3)
        return query.allElementsBoundByIndex.first { $0.isHittable } ?? first
    }

    /// Before the shell: a fresh library's once-shown cards, pressed through
    /// (the words are never read or captured).
    private func passLobby() {
        let shell = app.buttons.matching(NSPredicate(format: "label ==[c] %@", "Bookcase")).firstMatch
        let answers = NSPredicate(format: """
            label CONTAINS[c] 'written them down' OR label ==[c] 'Not now' OR label ==[c] 'Always ask instead' \
            OR label ==[c] 'OK'
            """)
        let deadline = Date().addingTimeInterval(40)
        while !shell.exists, Date() < deadline {
            let answer = app.buttons.matching(answers).firstMatch
            if answer.exists, answer.isHittable { answer.tap() }
            pause(1)
        }
    }

    /// iOS's first-use keyboard card, pressed through while its sentence shows.
    func passKeyboardCard() {
        let sentence = app.descendants(matching: .any).matching(NSPredicate(
            format: "label CONTAINS[c] 'sliding your finger' OR label CONTAINS[c] 'speed up your typing'")).firstMatch
        guard sentence.exists else { return }
        let go = app.descendants(matching: .button).matching(NSPredicate(format: "label ==[c] 'Continue'")).firstMatch
        if go.exists, go.isHittable { go.tap(); pause(1) }
    }

    func pause(_ seconds: Double) { Thread.sleep(forTimeInterval: seconds) }
}
