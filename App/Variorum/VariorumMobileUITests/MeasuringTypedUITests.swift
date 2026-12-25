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
//  WHAT A LAUNCH MADE HERE MAY NEVER SHOW is a new library's words card, since the
//  runner may be recording the screen. So the app is launched over a library that a
//  launch without a runner has opened, with the argument that ends it where none
//  stands; and nothing here reads the screen before the app has said that its shell
//  is up and the note is made. (`MeasuringRehearsal`;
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

    /// The words the app makes the note of (`MeasuringRehearsal.typedParagraphs`).
    private static let paragraphs = ["The boat leaves", "A blue door stands open", "Rain fell on the roof"]
    /// After each key: long enough for the keyboard's own answer to it to stand.
    private static let betweenKeys = 2.0

    func testTypedWithRecordOn() throws { try drive(recordOn: true) }
    func testTypedWithRecordOff() throws { try drive(recordOn: false) }

    private func drive(recordOn: Bool) throws {
        continueAfterFailure = false
        app = XCUIApplication(bundleIdentifier: "io.lduarte.VariorumMeasuring")
        defer {
            app.terminate()
            keepWhatWasTold()
        }
        do {
            try launch(recordOn: recordOn)
            try typeTheScript()
            try leaveAndHaveItWrittenDown()
            tell("done")
        } catch {
            tell("STOPPED: \(error)")
            shoot("stopped")
            throw error
        }
    }

    // MARK: The three parts

    /// The app's own word is waited for with nothing asked of the screen.
    private func launch(recordOn: Bool) throws {
        MobileKeyboardRevealUITests.setHardwareKeyboard(attached: false)
        let clock = Calendar.current.dateComponents([.hour, .minute, .second], from: Date())
        let title = String(
            format: "Typed %@ %02d%02d%02d", recordOn ? "on" : "off", clock.hour ?? 0, clock.minute ?? 0, clock.second ?? 0)
        // An argument with no value stands last: the system reads what follows a dashed word as its value.
        app.launchArguments = [
            "-VariorumMeasuringRecord", recordOn ? "YES" : "NO", "-VariorumMobileEditTraceArmed", "YES",
            "-MeasuringTyped", title, "-MeasuringLibraryStands",
        ]
        let ready = XCTDarwinNotificationExpectation(notificationName: "io.lduarte.VariorumMeasuring.typed.ready")
        app.launch()
        guard XCTWaiter().wait(for: [ready], timeout: 90) == .completed else {
            throw stop("the app never said that its shell is up and the note is made")
        }
        shellIsUp = true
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

    private func typeTheScript() throws {
        let page = onscreen(
            app.textViews.matching(NSPredicate(format: "label !=[c] 'Quick note'")), wait: 4).frame
        let line = firstLine(in: page)
        tell("the page is at \(whole(page)); its first line is drawn at \(line.map { "\(Int($0))" } ?? "a place not found")")
        tap(at: CGPoint(x: page.maxX - 30, y: line ?? page.minY + 21))
        try waitForTheKeyboard()
        pause(6)  // a keyboard that has just risen reads its words from the disk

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
        if door.exists, door.isHittable { door.tap() }
    }

    // MARK: What is on the screen

    private struct Page {
        var text: String?
        var keys: [String: CGRect] = [:]
        /// What the keyboard shows that is no key: its bar of words.
        var offers: [String] = []

        var paragraphs: [String] { (text ?? "").split(separator: "\n", omittingEmptySubsequences: false).map(String.init) }
    }

    /// The note's text, marked text included, and where the keys stand, from one snapshot of the app.
    private func read() throws -> Page {
        guard shellIsUp else { throw stop("the screen is not read before the app says that its shell is up") }
        guard let root = (try? app.snapshot()) ?? (try? app.snapshot()) else { throw stop("the screen could not be read") }
        var page = Page()
        var waiting: [(any XCUIElementSnapshot, Bool)] = [(root, false)]
        while let (one, below) = waiting.popLast() {
            let inKeyboard = below || one.elementType == .keyboard
            waiting.append(contentsOf: one.children.reversed().map { ($0, inKeyboard) })
            let frame = one.frame
            guard !frame.isEmpty, root.frame.contains(CGPoint(x: frame.midX, y: frame.midY)) else { continue }
            if one.elementType == .textView, one.label.lowercased() != "quick note" { page.text = one.value as? String }
            guard inKeyboard else { continue }
            if one.elementType == .key || one.elementType == .button {
                for name in [one.label.lowercased(), one.identifier.lowercased()] where page.keys[name] == nil {
                    page.keys[name] = frame
                }
            } else if one.elementType != .keyboard, one.label.count > 1, !page.offers.contains(one.label) {
                page.offers.append(one.label)
            }
        }
        return page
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

    private func tap(at point: CGPoint) {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y)).tap()
    }

    private func pause(_ seconds: Double) { Thread.sleep(forTimeInterval: seconds) }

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

    private func keep(_ data: Data, as name: String, in folder: URL) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: folder.appendingPathComponent(name))
        } catch {
            print("TYPED \(name) could not be written to the folder")
        }
    }

    private func quoted(_ text: String?) -> String { text.map(\.debugDescription) ?? "unreadable" }
    private func whole(_ frame: CGRect) -> String {
        "\(Int(frame.minX)),\(Int(frame.minY)) \(Int(frame.width))x\(Int(frame.height))"
    }
    private func stop(_ why: String) -> MeasuringTypedStop { MeasuringTypedStop(description: why) }
}

private struct MeasuringTypedStop: Error, CustomStringConvertible, LocalizedError {
    let description: String
    var errorDescription: String? { description }
}
