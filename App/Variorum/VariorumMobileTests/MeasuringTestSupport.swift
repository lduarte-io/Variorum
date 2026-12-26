//
//  MeasuringTestSupport.swift
//  VariorumMobileTests
//
//  VM-297 — what the measuring build's suites share: the keyboard's road, the
//  posture a phone types in, and a record of a suite's own.
//

import Foundation
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The keyboard's road (the flight-fence suite's shape)

/// The gate asked first, the key inserted only on a yes.
@MainActor
@discardableResult
func measuringKey(_ textView: UITextView, _ text: String) -> Bool {
    guard textView.delegate?.textView?(
        textView, shouldChangeTextIn: textView.selectedRange, replacementText: text) ?? true
    else { return false }
    textView.insertText(text)
    return true
}

@MainActor
@discardableResult
func measuringBackspace(_ textView: UITextView) -> Bool {
    let caret = textView.selectedRange
    guard caret.length == 0, caret.location > 0 else { return false }
    let span = (textView.textStorage.string as NSString).rangeOfComposedCharacterSequence(at: caret.location - 1)
    guard textView.delegate?.textView?(textView, shouldChangeTextIn: span, replacementText: "") ?? true
    else { return false }
    textView.deleteBackward()
    return true
}

/// The posture a phone types in: the foreground scene's key window, the text view holding the keyboard.
@MainActor
func measuringHost(_ surface: MobileWriteSurfaceView) throws -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = try #require(
        scenes.first { $0.activationState == .foregroundActive } ?? scenes.first, "a window scene to type in")
    let window = UIWindow(windowScene: scene)
    window.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
    let controller = UIViewController()
    controller.view.addSubview(surface)
    window.rootViewController = controller
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    window.makeKeyAndVisible()
    _ = surface.textView.becomeFirstResponder()
    return window
}

// MARK: - A record of a suite's own

/// A record with its own stored switch and its own file, both gone with `discard()`.
@MainActor
struct MeasuringTestRecord {
    let record: MeasuringRecord
    let suite: String
    let folder: URL

    init(
        on: Bool = true, hearing: MeasuringRecord.Hearing = .init(),
        clock: @escaping @Sendable () -> UInt64 = MeasuringClock.now,
        inputLanguage: @escaping @MainActor (UITextView) -> String? = MeasuringRecord.inputLanguage(of:),
        notices: NotificationCenter = .default
    ) throws {
        suite = "measuring-\(UUID().uuidString)"
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite, isDirectory: true)
        record = MeasuringRecord(
            defaults: try #require(UserDefaults(suiteName: suite)),
            file: MeasuringRecordFile(url: folder.appendingPathComponent("record.txt")), hearing: hearing,
            clock: clock, inputLanguage: inputLanguage, notices: notices)
        if on { record.isOn = true }
    }

    /// The lines on the disk, everything appended so far among them.
    var lines: [String] { record.file.contents().split(separator: "\n").map(String.init) }

    /// The lines on the disk as they stand, nothing asked to be written.
    var linesOnTheDisk: [String] {
        ((try? String(contentsOf: record.file.url, encoding: .utf8)) ?? "").split(separator: "\n").map(String.init)
    }

    func discard() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: folder)
    }
}

extension MeasuringSeededNote {
    static let forATest = MeasuringSeededNote(row: "a test", marker: "ochre")
}
