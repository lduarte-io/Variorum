//
//  MobileOtherAppKeyboardUITests.swift
//  VariorumMobileUITests
//
//  **THE SAME TAP IN THIS APP AND IN ANOTHER.** From a finger's touch, how soon
//  does the keyboard start to move, and when does it stand: in the capture box, in
//  the Library's search, in a bare field on the app's window, and in the search
//  field of an app of Apple's (Contacts, or Settings in its place). The record is
//  `notes/plans/fixes/vm-296-capture-box-lags.md` §10.18 (the rulings) and §10.19.
//
//  IT MEASURES NOTHING BY ITSELF. The app's probe cannot hear another app, so every
//  field is read by one method, the simulator's own log, in which the system writes
//  when a finger touches, when a keyboard is announced, starts to move and stands,
//  whichever app is in front. This makes the taps and prints one line for each, with
//  its clock time; `notes/plans/fixes/vm-296-keyboard-log.py` finds each tap in the
//  log and makes the tables, the checks and the outcome. For the app's own fields
//  the line has the probe's numbers too, which the reader lays beside the log's.
//    `VM296-KEY|<run>|tap=<n>|<field>|<kind>|epoch=<seconds>|bundle=<app>|<the probe's>`
//
//  A TAP: five seconds of rest, the finger, a second and a half untouched, the probe
//  read (as long a wait in the other app), the keyboard put away. The place of every
//  field and door is found before the rounds, and the finger goes to that point, so
//  no look-up stands between a rest and its tap.
//
//  THE KINDS: `launch`, a process's first keyboard; `first`, a field's first in a
//  process that has had one; `back`, the first after the app is brought back from the
//  Home screen; and `later`, all others. Only `later` is a series. The others are set
//  apart, alike in both apps.
//
//  THE SWITCHES, from the run's environment (`TEST_RUNNER_<name>` on xcodebuild's
//  line; the first printed line says what arrived):
//    VM296_RUN     the run's name in its lines; "unnamed" says that none arrived
//    VM296_ROUNDS  how many rounds, 3 when none is given
//    VM296_OTHER   `contacts` (when none is given), `settings`, or `both`
//    VM296_FIRST   `ours` (when none is given) or `other`: who opens each round
//    VM296_CLOSE   the label of the button that closes the other app's search, for a
//                  label this does not find by itself
//    VM296_LOOK    with any value: prints the other app's elements and keeps a
//                  picture of each keyboard
//
//  WHAT IT WRITES: nothing, in either app. No key is pressed. It needs what the tap
//  suite needs (`MobileCaptureBoxTapUITests`): the software keyboard, a dedicated
//  simulator, a Debug build. It is not part of the unit targets' whole-run gates.
//

import XCTest

@MainActor
final class MobileOtherAppKeyboardUITests: CaptureBoxTapCase {
    private enum Kind: String { case launch, first, back, later }

    /// A field, and where the finger goes for it and for putting its keyboard away.
    private struct Place {
        var name: String
        var bundle: String
        var field: CGPoint
        var away: CGPoint
    }

    /// An app of Apple's whose search field is tapped.
    private struct Other {
        var name: String
        var bundle: String

        static let contacts = Other(name: "contacts", bundle: "com.apple.MobileAddressBook")
        static let settings = Other(name: "settings", bundle: "com.apple.Preferences")
    }

    private static let ours = "io.lduarte.VariorumMobile"
    private static let rest: TimeInterval = 5

    private let environment = ProcessInfo.processInfo.environment
    private var run: String { environment["VM296_RUN"] ?? "unnamed" }
    private var rounds: Int { environment["VM296_ROUNDS"].flatMap(Int.init) ?? 3 }
    private var looks: Bool { environment["VM296_LOOK"] != nil }
    private var others: [Other] {
        switch environment["VM296_OTHER"] {
        case "settings": [.settings]
        case "both": [.contacts, .settings]
        default: [.contacts]
        }
    }

    private var apps: [String: XCUIApplication] = [:]
    private var places: [String: Place] = [:]
    private var doors: [String: CGPoint] = [:]
    /// The bar's page that is showing.
    private var page = "Bookcase"
    /// When the last act was made that a rest is counted from.
    private var lastAct = Date.distantPast
    private var tapsMade = 0

    func testTheKeyboardInThisAppAndInAnother() throws {
        continueAfterFailure = true
        say("start|rounds=\(rounds)|other=\(others.map(\.name).joined(separator: "+"))"
            + "|first=\(environment["VM296_FIRST"] ?? "ours")|look=\(looks)")

        // Every app launched, its places found, and its fields' first taps spent. An app of
        // Apple's that cannot be read is named and left out: the others' taps still stand.
        let oursFirst = environment["VM296_FIRST"] != "other"
        var read: [Other] = []
        if oursFirst { try openOurs() }
        for other in others {
            do {
                try open(other)
                read.append(other)
            } catch {
                XCTFail("\(other.name): not read (\(error))")
            }
        }
        if !oursFirst { try openOurs() }

        for round in 0..<rounds {
            if oursFirst { try visitOurs(round) }
            for other in read { try visit(other) }
            if !oursFirst { try visitOurs(round) }
        }
        say("end|taps=\(tapsMade)")
        for other in read { apps[other.bundle]?.terminate() }
        app.terminate()
    }

    // MARK: - The rounds

    /// The box, the bare field, the box, and the Library's search, their order changed
    /// each round, after the first tap since the app came back.
    private func visitOurs(_ round: Int) throws {
        try comeBack(to: Self.ours)
        goTo("Bookcase")
        try tap("box", .back)
        let shelf = [["box", "bare", "box"], ["bare", "box", "box"], ["box", "box", "bare"]][round % 3]
        for name in round % 2 == 0 ? shelf + ["search"] : ["search"] + shelf {
            goTo(name == "search" ? "Library" : "Bookcase")
            try tap(name, .later)
        }
    }

    private func visit(_ other: Other) throws {
        try comeBack(to: other.bundle)
        try tap(other.name, .back)
        for _ in 0..<2 { try tap(other.name, .later) }
    }

    /// From the Home screen, so that a return is the same act for either app whichever
    /// was in front before it.
    private func comeBack(to bundle: String) throws {
        let app = try XCTUnwrap(apps[bundle])
        pause(0.6)
        XCUIDevice.shared.press(.home)
        pause(1)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10), "\(bundle) came back to the front")
        lastAct = Date()
    }

    private func goTo(_ door: String) {
        guard page != door, let at = doors[door] else { return }
        pause(0.6)
        press(at, in: app)
        page = door
        lastAct = Date()
    }

    // MARK: - A tap

    private func tap(_ name: String, _ kind: Kind) throws {
        let place = try XCTUnwrap(places[name], "the place of \(name) was found")
        try finger(place, kind)
        lookAtTheKeyboard(place, kind)
        putAway(place)
    }

    /// The rest, the finger, the stillness after it, and the line.
    private func finger(_ place: Place, _ kind: Kind) throws {
        let app = try XCTUnwrap(apps[place.bundle])
        pause(max(0, Self.rest - Date().timeIntervalSince(lastAct)))
        let at = Date().timeIntervalSince1970
        press(place.field, in: app)
        pause(1.5)
        tapsMade += 1
        var parts = ["tap=\(tapsMade)", place.name, kind.rawValue, String(format: "epoch=%.3f", at), "bundle=\(place.bundle)"]
        if place.bundle == Self.ours {
            // A tap the probe cannot tell of costs the others nothing: its line says so.
            let heard = try? readNow()
            for (name, moment) in [("announced", "keyboardWillShow"), ("up", "keyboardDidShow")] {
                let value = heard?.moments[moment]
                XCTAssertNotNil(value, "INCONCLUSIVE: the probe heard no keyboard \(name) (\(place.name), tap \(tapsMade))")
                parts.append("\(name)=" + (value.map { String(format: "%.2f", $0) } ?? "none"))
            }
        } else {
            pause(0.2)
        }
        say(parts.joined(separator: "|"))
    }

    private func putAway(_ place: Place) {
        guard let app = apps[place.bundle] else { return }
        press(place.away, in: app)
        lastAct = Date()
    }

    /// The finger at a point of the screen.
    private func press(_ point: CGPoint, in app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y)).tap()
    }

    /// The probe's record, with one look-up and no waiting for the element to exist.
    private func readNow() throws -> TapRecord {
        let readout = app.descendants(matching: .any).matching(identifier: "tap-probe").firstMatch
        let text = try XCTUnwrap(readout.value as? String, "the tap probe has a value")
        return try JSONDecoder().decode(TapRecord.self, from: Data(text.utf8))
    }

    // MARK: - Opening the apps

    /// This app settled, its four places and two doors found, and its three fields'
    /// first taps spent: the box's is the process's first keyboard.
    private func openOurs() throws {
        try launchSettled(probe: "bare-field")
        apps[Self.ours] = app
        page = "Bookcase"
        for name in ["Bookcase", "Library"] { doors[name] = middle(of: door(name)) }
        let away = middle(of: app.descendants(matching: .any)
            .matching(identifier: "tap-probe-keyboard-away").firstMatch)
        func found(_ name: String, _ field: XCUIElement) throws {
            XCTAssertTrue(field.exists && field.isHittable, "PREMISE: \(name) is on the page")
            say("\(name)|at rest|\(field.frame)|\(field.label)")
            places[name] = Place(name: name, bundle: Self.ours, field: middle(of: field), away: away)
        }
        try found("box", onScreen(app.textFields.matching(NSPredicate(format: "label ==[c] 'Quick note'"))))
        try found("bare", app.textFields["tap-probe-bare-field"])
        lastAct = Date()
        try tap("box", .launch)
        try tap("bare", .first)
        goTo("Library")
        pause(1)
        try found("search", onScreen(app.textFields.matching(NSPredicate(
            format: "identifier != 'tap-probe-bare-field' AND label !=[c] 'Quick note'"))))
        lastAct = Date()
        try tap("search", .first)
    }

    private struct NotRead: Error, CustomStringConvertible {
        var description: String
    }

    /// The other app launched and settled as long as this one, its search field found and
    /// tapped once, and the button that closes the search found while it is there.
    private func open(_ other: Other) throws {
        let app = XCUIApplication(bundleIdentifier: other.bundle)
        app.launch()
        guard app.wait(for: .runningForeground, timeout: 20) else { throw NotRead(description: "it did not come up") }
        apps[other.bundle] = app
        pause(10)
        let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        say("\(other.name)|sheets|alerts=\(app.alerts.count)|sheets=\(app.sheets.count)|the system's alerts=\(home.alerts.count)")
        if looks { say("\(other.name)|elements at rest|\n\(app.debugDescription)\n|end of elements") }
        guard let field = searchField(in: app) else { throw NotRead(description: "no search field a finger could reach") }
        say("\(other.name)|at rest|\(field.frame)|type \(field.elementType.rawValue)|\(field.label)")
        var place = Place(name: other.name, bundle: other.bundle, field: middle(of: field), away: .zero)

        lastAct = Date()
        try finger(place, .launch)
        lookAtTheKeyboard(place, .launch)
        if looks { say("\(other.name)|elements with the keyboard|\n\(app.debugDescription)\n|end of elements") }
        guard let close = closeButton(in: app) else { throw NotRead(description: "no button that closes the search") }
        say("\(other.name)|closed by|\(close.frame)|\(close.label)|\(close.identifier)")
        place.away = middle(of: close)
        putAway(place)
        guard app.keyboards.firstMatch.waitForNonExistence(timeout: 4) else {
            throw NotRead(description: "the keyboard stood after its search was closed")
        }
        pause(1)
        let again = searchField(in: app).map { middle(of: $0) }
        if again != place.field { say("\(other.name)|the field moved|from \(place.field) to \(again.map { "\($0)" } ?? "none")") }
        place.field = again ?? place.field
        places[other.name] = place
        lastAct = Date()
    }

    /// A search field if there is one, else a text field, else a button that opens one.
    private func searchField(in app: XCUIApplication) -> XCUIElement? {
        let button = app.buttons.matching(NSPredicate(format: "label ==[c] 'Search' OR identifier ==[c] 'Search'"))
        for query in [app.searchFields, app.textFields, button] {
            if let found = query.allElementsBoundByIndex.first(where: { $0.isHittable }) { return found }
        }
        return nil
    }

    /// By its label; else the last button on the field's own row, at its right.
    private func closeButton(in app: XCUIApplication) -> XCUIElement? {
        let buttons = app.buttons.allElementsBoundByIndex.filter { $0.isHittable }
        let named = environment["VM296_CLOSE"].map { [$0] } ?? ["Cancel", "Close"]
        for name in named {
            if let found = buttons.first(where: {
                $0.label.caseInsensitiveCompare(name) == .orderedSame
                    || $0.identifier.caseInsensitiveCompare(name) == .orderedSame
            }) { return found }
        }
        guard let field = app.searchFields.allElementsBoundByIndex.first(where: { $0.isHittable }) else { return nil }
        let row = field.frame
        return buttons.filter { abs($0.frame.midY - row.midY) < 30 && $0.frame.midX > row.midX }
            .max { $0.frame.midX < $1.frame.midX }
    }

    // MARK: - What is kept

    /// Where the keyboard stands, once a field and with the clock no longer running; and
    /// its picture when the run asks for one.
    private func lookAtTheKeyboard(_ place: Place, _ kind: Kind) {
        guard kind == .launch || kind == .first, let app = apps[place.bundle] else { return }
        let keyboard = app.keyboards.firstMatch
        say("\(place.name)|the keyboard|\(keyboard.exists ? "\(keyboard.frame)" : "none")")
        guard looks else { return }
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = "\(run) \(place.name)"
        picture.lifetime = .keepAlways
        add(picture)
    }

    private func middle(of element: XCUIElement) -> CGPoint {
        CGPoint(x: element.frame.midX, y: element.frame.midY)
    }

    private func say(_ text: String) { print("VM296-KEY|\(run)|\(text)") }
}
