//
//  MeasuringTestSupport.swift
//  VariorumMobileTests
//
//  VM-297 — what the measuring build's suites share: the keyboard's road, the
//  posture a phone types in, a record of a suite's own with its waits in the test's
//  hand, and that record beside a library on the disk.
//

import Dependencies
import Foundation
import Synchronization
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

/// The waits a record asks for, in the test's hand: each goes on until the test says that its time is up, or until what
/// asked for it calls it off.
nonisolated final class MeasuringWaits: Sendable {
    private struct State {
        var asked: [Duration] = []
        var timesUp = 0
        var calledOff = 0
    }
    private let state = Mutex(State())

    /// How long each was asked for, the first one first.
    var asked: [Duration] { state.withLock { $0.asked } }
    var calledOff: Int { state.withLock { $0.calledOff } }

    /// The time of one wait is up: of one under way, or else of the next one asked for.
    func timeIsUp() { state.withLock { $0.timesUp += 1 } }

    func sleep(_ length: Duration) async throws {
        state.withLock { $0.asked.append(length) }
        while true {
            if Task.isCancelled {
                state.withLock { $0.calledOff += 1 }
                throw CancellationError()
            }
            let isUp = state.withLock { state -> Bool in
                guard state.timesUp > 0 else { return false }
                state.timesUp -= 1
                return true
            }
            if isUp { return }
            try? await Task.sleep(for: .milliseconds(2))
        }
    }
}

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
        sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        holdTimes: MeasuringHoldTimes = MeasuringHoldTimes(),
        notices: NotificationCenter = .default, mark: @escaping @MainActor (MeasuringMarkWord) -> Void = { _ in }
    ) throws {
        suite = "measuring-\(UUID().uuidString)"
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite, isDirectory: true)
        record = MeasuringRecord(
            defaults: try #require(UserDefaults(suiteName: suite)),
            file: MeasuringRecordFile(url: folder.appendingPathComponent("record.txt")), hearing: hearing,
            clock: clock, inputLanguage: inputLanguage, sleep: sleep, holdTimes: holdTimes, notices: notices, mark: mark)
        if on { record.isOn = true }
    }

    /// The lines on the disk, everything appended so far among them.
    var lines: [String] { ((try? record.file.contents()) ?? "").split(separator: "\n").map(String.init) }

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

// MARK: - A library, a record and a table of a test's own

/// A library on the disk with a pool, as the app has one, and beside it a record with its own stored switches, its own
/// file and its own table.
@MainActor
struct MeasuringWorld {
    let session: AppSession
    let database: AppDatabase
    let own: MeasuringTestRecord

    /// What a launch finds: another record over the same switches and the same files, its table read and its mark told as
    /// the app's start does it.
    func relaunched(mark: @escaping @MainActor (MeasuringMarkWord) -> Void = { _ in }) throws -> MeasuringRecord {
        let record = MeasuringRecord(
            defaults: try #require(UserDefaults(suiteName: own.suite)),
            file: MeasuringRecordFile(url: own.record.file.url), mark: mark)
        record.readTheTable()
        record.tellTheMark()
        return record
    }

    var tableURL: URL { own.folder.appendingPathComponent("seeded-notes.json") }
}

/// Runs `body` in a world of its own, its record bound for the task; all of it is gone afterwards. `given`: the record,
/// where it is to be another than one that is off and as the app has it.
@MainActor
func withAMeasuringWorld<T>(
    on given: MeasuringTestRecord? = nil, _ body: @MainActor (MeasuringWorld) async throws -> T
) async throws -> T {
    MobileEditorStyle.adopt(Queries.ThemeSettings())
    let own = try given ?? MeasuringTestRecord(on: false)
    defer { own.discard() }
    let folder = own.folder.appendingPathComponent("library", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    let database = try AppDatabase.onDisk(url: folder.appendingPathComponent("library.sqlite"), key: nil)
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = database
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 11))
    } operation: { @MainActor in
        try await MeasuringRecord.$inATest.withValue(own.record) {
            let session = AppSession(database: database)
            session.status.dismissAfter = .seconds(120)
            let answer = try await body(MeasuringWorld(session: session, database: database, own: own))
            // A trace is off before its library goes.
            await own.record.writer.ordersHaveRun()
            return answer
        }
    }
}
