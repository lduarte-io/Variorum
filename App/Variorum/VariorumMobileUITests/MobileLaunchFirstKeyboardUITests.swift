//
//  MobileLaunchFirstKeyboardUITests.swift
//  VariorumMobileUITests
//
//  **A LAUNCH'S FIRST KEYBOARD, IN THE CAPTURE BOX AND IN A PLAIN FIELD.** A
//  launch's first keyboard waits longer before it rises than a later one does,
//  with the main thread held. This reads whether that is the box's own: the app is
//  launched again and again, each time a fresh process, and its first keyboard is
//  the capture box's in one launch and the Library's search's in the next, turn
//  about, so neither field is measured on an earlier or a later stretch than the
//  other. A field outside this app's shell is not measured.
//
//  HOW IT READS THE APP, and what it needs to run: as `MobileCaptureBoxTapUITests`
//  does, whose shared case it builds on. The clock starts at the finger's touch.
//
//  THE SAME LAUNCH FOR BOTH: one press on the bar, the tap suite's own waits, one
//  look-up that finds either field, the tap. The bar's Library door raises no
//  keyboard, and the test holds it to that. What differs besides the field is that
//  the search's launch has changed its page.
//
//  THE LEGS: `launch-box` and `launch-search`, the two series. Apart from them,
//  each one reading: `launch-boot-first`, a launch before the others that spends
//  the boot's first keyboard on the box and then, as `launch-boot-then-search`, on
//  the search, so that cost falls on neither series; and `launch-box-by-library`,
//  the box after the Library and back, to see whether the page change itself moves
//  the reading.
//
//  IT JUDGES NO NUMBER. It fails when the instrument did, as the tap suite does,
//  and when a launch was not a fresh one or reached the wrong field. A launch that
//  goes wrong costs the others nothing: the run goes on and ends red, its short
//  series named. One line a launch, beside the tap suite's lines:
//    `VM296-TAP|ui|<leg>|launch=<n>|at <when>|<the times, ms>|<how still it was>`
//  **Every duration is a simulator's**, of a Debug build, never a phone's.
//
//  WHAT IT WRITES: nothing. No key is pressed, and an empty box files nothing.
//  The record: `notes/plans/fixes/vm-296-capture-box-lags.md` §10.2.
//

import XCTest

@MainActor
final class MobileLaunchFirstKeyboardUITests: CaptureBoxTapCase {
    private enum Leg: String {
        case bootFirst = "launch-boot-first"
        case box = "launch-box"
        case search = "launch-search"
        case boxByLibrary = "launch-box-by-library"

        /// The bar's doors the launch presses before it settles. The app opens on the
        /// Bookcase, so that door alone changes no page.
        var doors: [String] {
            switch self {
            case .bootFirst, .box: ["Bookcase"]
            case .search: ["Library"]
            case .boxByLibrary: ["Library", "Bookcase"]
            }
        }
    }

    /// How many launches each series has.
    private static let aSide = 3
    /// The launches in order, numbered from 0. The first and the last are in neither
    /// series: taking either out changes nothing else.
    private static let launches: [Leg] =
        [.bootFirst] + (0..<aSide).flatMap { _ in [Leg.box, .search] } + [.boxByLibrary]

    /// What each launch and each series gives, in ms.
    private static let times: [(name: String, value: (TapRecord) -> Double?)] = [
        ("touch to caret", { $0.moments["caret"] }),
        ("caret to announced", { $0.gap("caret", "keyboardWillShow") }),
        ("touch to announced", { $0.moments["keyboardWillShow"] }),
        ("announced to up", { $0.gap("keyboardWillShow", "keyboardDidShow") }),
        ("touch to up", { $0.moments["keyboardDidShow"] }),
        ("the main thread's longest hold, touch to up", { record in
            record.moments["keyboardDidShow"].map { record.held(from: 0, to: $0).max() ?? 0 }
        }),
        ("the main thread's holds together, touch to announced", { record in
            record.moments["keyboardWillShow"].map { record.held(from: 0, to: $0).reduce(0, +) }
        }),
    ]

    func testALaunchsFirstKeyboard() throws {
        var records: [Leg: [TapRecord]] = [:]
        for (number, leg) in Self.launches.enumerated() {
            // The launch before the series proves the instrument: a failure there ends the run.
            continueAfterFailure = leg != .bootFirst
            do {
                records[leg, default: []].append(try firstKeyboard(leg, launch: number))
                if leg == .bootFirst { try thenTheSearch(launch: number) }
                putTheKeyboardDown()
            } catch {
                XCTFail("\(leg.rawValue), launch \(number): no reading (\(error))")
            }
            endTheApp()
        }

        // Series by series, the search's under the box's.
        let sides = [Leg.box, .search].map { (leg: $0.rawValue, records: records[$0] ?? []) }
        for (name, value) in Self.times {
            for (leg, records) in sides { line(leg, name, records.compactMap(value), "ms", of: Self.aSide) }
        }
        counts(sides, of: Self.aSide)
        noSeriesRanShort()
    }

    /// One launch, settled, and the one tap that raises its first keyboard.
    private func firstKeyboard(_ leg: Leg, launch number: Int) throws -> TapRecord {
        try launchSettled(pressing: leg.doors)
        pause(3)
        let field = fieldOnThePage()
        let isTheBox = field.label.caseInsensitiveCompare("Quick note") == .orderedSame
        XCTAssertEqual(isTheBox, leg != .search,
                       "PREMISE: the field found is this launch's own (\(leg.rawValue), \(number))")

        let tap = try tapAndRead(field, leg: leg.rawValue, number: number)
        report(leg.rawValue, number, tap)
        reportLaunch(leg.rawValue, number, tap)

        // The probe numbers its records from the process's start: the start's own, then one a touch. The launch
        // before the series may have pressed a fresh library's once-shown cards too.
        let before = try XCTUnwrap(beforeTheTap)
        if leg != .bootFirst {
            XCTAssertEqual(before.tap, 1 + leg.doors.count, """
                INCONCLUSIVE: not a fresh process with its doors pressed and nothing else (\(leg.rawValue), \(number))
                """)
        }
        XCTAssertFalse(before.keyboard.contains { ["keyboardWillShow", "keyboardDidShow"].contains($0.name) },
                       "INCONCLUSIVE: a keyboard rose before the field was tapped (\(leg.rawValue), \(number))")
        return tap
    }

    /// The boot's first keyboard spent on the search too, in the launch that spent it
    /// on the box.
    private func thenTheSearch(launch number: Int) throws {
        putTheKeyboardDown()
        goTab("Library")
        let tap = try tapAndRead(fieldOnThePage(), leg: "launch-boot-then-search", number: number)
        report("launch-boot-then-search", number, tap)
        reportLaunch("launch-boot-then-search", number, tap)
    }

    /// The one text field a finger could reach: the box on the Bookcase, the search on
    /// the Library. One look-up for both, so what the test asks of the app's main
    /// thread before a tap is the same whichever field it taps.
    private func fieldOnThePage() -> XCUIElement { onScreen(app.textFields) }

    /// The launch in one line. How still it was is read two seconds before the tap.
    private func reportLaunch(_ leg: String, _ number: Int, _ tap: TapRecord) {
        var parts: [String] = ["VM296-TAP|ui|\(leg)|launch=\(number)"]
        parts.append("at \(tappedAt.formatted(Date.ISO8601FormatStyle(timeZone: .current)))")
        for (name, value) in Self.times {
            parts.append("\(name) " + (value(tap).map { String(format: "%.1f", $0) } ?? "none"))
        }
        let still = beforeTheTap?.quietMS ?? 0
        parts.append((still < 1000 ? "NOT SETTLED: " : "")
            + String(format: "nothing counted had run for %.1f s", still / 1000))
        print(parts.joined(separator: "|"))
    }

    /// The keyboard down by the probe's own element, the same act for either field, so
    /// no launch follows an app that ended with a keyboard up.
    private func putTheKeyboardDown() {
        passKeyboardCard()
        app.descendants(matching: .any).matching(identifier: "tap-probe-keyboard-away").firstMatch
            .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        if !app.keyboards.firstMatch.waitForNonExistence(timeout: 4) {
            print("VM296-TAP|ui|launch|the keyboard stood after it was put away")
        }
    }

    private func endTheApp() {
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 10), "the app ended, so the next launch is a fresh process")
        pause(2)
    }
}
