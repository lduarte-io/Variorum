//
//  MeasuringScreenTests.swift
//  VariorumMobileTests
//
//  VM-297 — the Measuring screen: what stands on it, what each row does and what it says
//  under itself, over a library, a record and files of a test's own
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-62's pieces 5 and 6, R-B63).
//
//  The acts that write into the library are pressed through the screen's model, in the
//  test's own task, where the test's clock and ids are; the others are pressed on the
//  screen. No test opens the system's share sheet: a press that has files to hand over is
//  made with no screen up.
//

import Foundation
import SwiftUI
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

/// What a test does at a step of a making or a Reset, beside being told of it.
@MainActor
private final class Hands {
    var steps: [MeasuringProgress] = []
    /// Whose lines are read at each step.
    weak var model: MeasuringScreenModel?
    /// What stood under "Make the notes", and under "Reset", at each step.
    var underMaking: [[String]] = []
    var underReset: [[String]] = []
    var at: @MainActor (MeasuringProgress) throws -> Void = { _ in }
}

/// The books the screen asked to be opened.
@MainActor
private final class Opened {
    var books: [String] = []
}

/// Whether the fence has met the launch's own check, as a test has it.
@MainActor
private final class Fence {
    var isChecked = false
}

@MainActor
private func aSitting(in world: MeasuringWorld, hands: Hands) -> MeasuringSitting {
    MeasuringSitting(
        session: world.session, record: world.own.record, list: .sitting(longWords: 1_000),
        starterWork: { "nothing to do" },
        beforeStep: { step in
            hands.steps.append(step)
            if let model = hands.model {
                hands.underMaking.append(model.underMakeTheNotes)
                hands.underReset.append(model.underReset)
            }
            try hands.at(step)
        })
}

/// A screen's answers over `sitting`, nil for no open library.
@MainActor
private func aModel(of sitting: MeasuringSitting?, in world: MeasuringWorld) -> MeasuringScreenModel {
    MeasuringScreenModel(
        sitting: { sitting }, record: world.own.record, fence: { (blocked: 0, isChecked: true) })
}

@MainActor
private func screen(_ model: MeasuringScreenModel, opened: Opened = Opened()) -> MeasuringScreen {
    MeasuringScreen(tokens: .studyLight, model: model) { opened.books.append($0) }
}

@MainActor
private func say(_ line: String, in record: MeasuringRecord) {
    record.file.append(MeasuringRecordEntry(at: nil, event: .lines([line])))
}

@MainActor
@Suite("VM-297 — the Measuring screen", .serialized)
struct MeasuringScreenTests {
    private static let stay = "Stay in the app until this says Ready."
    private static let beforeTheReset = "This is from before the Reset."
    private static let starting =
        "Starts the recording, turns on three measuring aids, and opens the notes. Each aid works only in the notes made for it."

    /// A refusal the app has a sentence of its own for, and that sentence.
    private static let worded = OperationError.readingSealed(id: "a book")
    private static var theAppsOwn: String { OpsRefusalCopy.sentence(for: worded, roads: .phone) }

    // MARK: What stands on it

    /// Every word on it before anything is pressed, letter for letter and from top to bottom.
    @Test func fromTopToBottom() async throws {
        try await withAMeasuringWorld { world in
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            try await withHostedSurface(screen(model)) { surface in
                await surface.settle(10)
                let labels = surface.visibleLabels
                var top = -CGFloat.infinity
                for words in [
                    "Settings · measuring",
                    "Sitting",
                    "Make the notes", "The notes are not made yet.", Self.stay,
                    "Start recording", Self.starting,
                    "Switches",
                    "Recording", "Aid 1: a small change to the page", "Aid 2: keyboard back after Takes",
                    "Aid 3: a busy library",
                    "An aid works only in a note made for it. You do not need to touch these.",
                    "Recording",
                    "Export the recording", "There is no recording yet.",
                    "Server requests blocked: 0",
                    "Reset",
                ] {
                    // "Recording" names a switch and a group, so each is looked for below the one before it.
                    let below = surface.visibleElements
                        .filter { $0.accessibilityLabel == words }.map(\.accessibilityFrame.minY).filter { $0 > top }
                    top = try #require(below.min(), "\"\(words)\" in its place; labels were \(labels)")
                }
                #expect(labels.contains("Done"))
                #expect(!labels.contains { $0.localizedCaseInsensitiveContains("probe") || $0.contains(".txt") })
            }
        }
    }

    /// The rows are the phone's own: whole-row targets at least the menu row's 44, none greyed out before there are notes.
    @Test func everyRowAnswersAcrossTheSheetAndNoneIsGreyedOut() async throws {
        try await withAMeasuringWorld { world in
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            try await withHostedSurface(screen(model), size: CGSize(width: 402, height: 852)) { surface in
                await surface.settle(10)
                for title in ["Make the notes", "Start recording", "Export the recording", "Reset"] {
                    let row = try #require(surface.element(labeled: title), "labels were \(surface.visibleLabels)")
                    #expect(row.accessibilityFrame.height >= 43.5, "\(title): \(row.accessibilityFrame)")
                    #expect(row.accessibilityFrame.width >= 402 - 1, "\(title): \(row.accessibilityFrame)")
                    #expect(!row.accessibilityTraits.contains(.notEnabled), "\(title)")
                }
            }
        }
    }

    // MARK: Make the notes

    @Test func aMakingIsFollowedToItsEnd() async throws {
        try await withAMeasuringWorld { world in
            let hands = Hands()
            let model = aModel(of: aSitting(in: world, hands: hands), in: world)
            hands.model = model
            await withHostedSurface(screen(model)) { surface in
                await model.makeTheNotes()
                await surface.settle(10)
                #expect(hands.underMaking.first == ["Getting the library ready.", Self.stay])
                #expect(hands.underMaking.contains(["Making the notes, 14 of 29.", Self.stay]))
                #expect(hands.underMaking.allSatisfy { $0.count == 2 && $0.last == Self.stay }, "at every step")
                #expect(model.underMakeTheNotes == ["Ready. 29 notes."])
                let labels = surface.visibleLabels
                #expect(labels.contains("Ready. 29 notes."), "labels were \(labels)")
                #expect(!labels.contains(Self.stay) && !labels.contains("The notes are not made yet."))
                #expect(!model.recordingIsOn && model.aidsOn.isEmpty, "a making turns nothing on")
            }
        }
    }

    /// Said from the making's own answer: with the app's sentence where it has one, without its plain fallback, and only on
    /// the screen that has the answer. What another row said meanwhile goes with the next making.
    @Test func aMakingThatFailedIsSaidUnderItsRow() async throws {
        try await withAMeasuringWorld { world in
            let ours = "The notes could not be made. Tap Make the notes to try again."
            let hands = Hands()
            let sitting = aSitting(in: world, hands: hands)
            let model = aModel(of: sitting, in: world)
            await withHostedSurface(screen(model)) { surface in
                hands.at = { if $0 == .note(2, of: 29) { throw Self.worded } }
                await model.makeTheNotes()
                await surface.settle(10)
                #expect(Self.theAppsOwn != OpsRefusalCopy.unexpectedFailure, "the case is one the app has words for")
                #expect(model.underMakeTheNotes == ["\(ours) \(Self.theAppsOwn)", Self.stay])
                #expect(surface.visibleLabels.contains("\(ours) \(Self.theAppsOwn)"))
                #expect(model.underReset.isEmpty)
                #expect(aModel(of: sitting, in: world).underMakeTheNotes == ["The notes are not made yet.", Self.stay])

                let book = await model.startRecording()
                #expect(book == nil)
                #expect(model.underStartRecording == ["The notes were not finished. Make them again, then start recording."])

                hands.at = { if $0 == .note(2, of: 29) { throw CocoaError(.fileWriteOutOfSpace) } }
                await model.makeTheNotes()
                #expect(model.underMakeTheNotes == [ours, Self.stay])
                #expect(model.underStartRecording == [Self.starting])

                hands.at = { _ in }
                await model.makeTheNotes()
                await surface.settle(10)
                #expect(surface.visibleLabels.contains("Ready. 29 notes."))
                #expect(!surface.visibleLabels.contains(ours))
            }
        }
    }

    // MARK: Start recording

    /// Pressed on the screen. Before there are notes it says why under itself and turns nothing on; afterwards two quick
    /// presses hand the book to the door once.
    @Test func startSaysWhyOrOpensTheBookOnce() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            let opened = Opened()
            try await withHostedSurface(screen(model, opened: opened)) { surface in
                #expect(surface.activate("Start recording"), "labels were \(surface.visibleLabels)")
                await surface.settle(10)
                let refused = "The notes are not made yet. Make them first, then start recording."
                #expect(surface.visibleLabels.contains(refused), "labels were \(surface.visibleLabels)")
                #expect(!surface.visibleLabels.contains(Self.starting))
                #expect(opened.books.isEmpty && !record.isOn && !model.recordingIsOn)

                await model.makeTheNotes()
                await surface.settle(10)
                #expect(surface.visibleLabels.contains(Self.starting) && !surface.visibleLabels.contains(refused))
                let book = try #require(record.table.book)

                #expect(surface.activate("Start recording"))
                #expect(surface.activate("Start recording"))
                for _ in 0..<50 where opened.books.isEmpty { await surface.settle(2) }
                await surface.settle(20)
                #expect(opened.books == [book])
                #expect(record.isOn && MeasuringProbe.allCases.allSatisfy { record.switchIsOn($0) })
                #expect(model.recordingIsOn && model.aidsOn == Set(MeasuringProbe.allCases), "read again after the act")
            }
        }
    }

    /// The notes stand and the block is not confirmed: the press says so under itself. The same screen starts once it is.
    @Test func startWaitsUntilTheBlockIsConfirmed() async throws {
        try await withAMeasuringWorld { world in
            let notYet = "Not confirmed yet. If this still stands when the notes are ready, stop and say so."
            let record = world.own.record
            let sitting = aSitting(in: world, hands: Hands())
            let fence = Fence()
            let model = MeasuringScreenModel(
                sitting: { sitting }, record: record, fence: { (blocked: 0, isChecked: fence.isChecked) })
            await model.makeTheNotes()
            try #require(model.underMakeTheNotes == ["Ready. 29 notes."])
            let book = try #require(record.table.book)

            let none = await model.startRecording()
            #expect(none == nil)
            #expect(model.underStartRecording == [notYet])
            #expect(model.requestsBlocked == ["Server requests blocked: 0", notYet])
            #expect(!model.recordingIsOn && model.aidsOn.isEmpty)
            let launched = try world.relaunched()
            #expect(!launched.isOn && MeasuringProbe.allCases.allSatisfy { !launched.switchIsOn($0) })

            fence.isChecked = true
            let given = await model.startRecording()
            #expect(given == book)
            #expect(model.underStartRecording == [Self.starting])
            #expect(model.requestsBlocked == ["Server requests blocked: 0"])
            #expect(record.isOn && MeasuringProbe.allCases.allSatisfy { record.switchIsOn($0) })
        }
    }

    // MARK: The switches

    @Test func eachSwitchTurnsItsOwnAndIsReadAgain() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            for aid in MeasuringProbe.allCases {
                model.turn(aid, on: true)
                #expect(model.aidsOn == [aid] && record.switchIsOn(aid) && !record.isOn)
                model.turn(aid, on: false)
                #expect(model.aidsOn.isEmpty && !record.switchIsOn(aid))
            }
            model.turnRecording(on: true)
            #expect(model.recordingIsOn && record.isOn && model.aidsOn.isEmpty)
            let launched = try world.relaunched()
            #expect(launched.isOn)
            let another = aModel(of: nil, in: world)
            #expect(another.recordingIsOn, "a screen opens with the switches as they stand")
            // What a Reset said is that recording is off.
            await model.startOver()
            try #require(!model.underReset.isEmpty)
            model.turnRecording(on: true)
            #expect(model.underReset.isEmpty)
        }
    }

    /// On one line at the default type size, as the row above it is. The two are held against each other as they stand on the
    /// screen. A row's least height has room for a second line, though, so the words are measured by themselves too, in the
    /// room that the row's switch leaves them.
    @Test func theSecondAidStandsOnOneLine() async throws {
        try await withAMeasuringWorld { world in
            let size = CGSize(width: 402, height: 852)
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            let first = MeasuringSentences.aid(.smallChange), second = MeasuringSentences.aid(.keyboardBack)
            try await withHostedSurface(screen(model).dynamicTypeSize(.large), size: size) { surface in
                await surface.settle(10)
                let above = try #require(
                    surface.element(labeled: first)?.accessibilityFrame, "labels were \(surface.visibleLabels)")
                let row = try #require(surface.element(labeled: second)?.accessibilityFrame)
                #expect(abs(row.height - above.height) < 0.5, "\(row) under \(above)")
            }

            let tokens = VoiceTokens.studyLight
            @MainActor func height(of words: String, in width: CGFloat) -> CGFloat {
                let alone = Text(tokens.chromeLabel(words)).phoneType(.control, tokens).dynamicTypeSize(.large)
                return UIHostingController(rootView: alone)
                    .sizeThatFits(in: CGSize(width: width, height: UIView.layoutFittingExpandedSize.height)).height
            }
            let room = size.width - 2 * PhoneMetrics.gutter - UISwitch().intrinsicContentSize.width - PhoneMetrics.Space.s8
            #expect(height(of: second, in: room) == height(of: first, in: room))
            #expect(height(of: second, in: room / 2) > height(of: second, in: room), "the measure sees a second line")
        }
    }

    // MARK: The export

    /// The files are asked for as the screen opens, after a Reset and at the press (and as a making ends, below); what is
    /// handed over is what that press answered, and the size is of all of it.
    @Test func theExportHandsOverWhatThePressAnswered() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            #expect(model.underExport.isEmpty && model.size == nil, "nothing is asked before the screen opens")
            model.opened()
            #expect(model.underExport == ["There is no recording yet."] && model.size == nil)
            model.exportTheRecording()
            #expect(!model.handsOver && model.underExport == ["There is no recording yet."])

            say("one", in: record)
            model.exportTheRecording()
            #expect(model.handsOver && model.underExport.isEmpty)
            try #require(model.files.map(\.lastPathComponent) == ["measuring-export.txt"])
            let first = try Data(contentsOf: model.files[0])
            #expect(String(decoding: first, as: UTF8.self).hasSuffix("\none\n"), "what was recorded up to the press is in it")
            #expect(model.size == MeasuringSentences.size(bytes: first.count))

            model.handsOver = false
            await model.startOver()
            #expect(!model.handsOver, "a Reset asks for the files and hands nothing over")
            #expect(model.files.map(\.lastPathComponent) == ["record-1.txt"])
            #expect(model.size == MeasuringSentences.size(bytes: 4))
            #expect(model.underExport == [Self.beforeTheReset])

            say("two", in: record)
            model.exportTheRecording()
            #expect(model.handsOver)
            try #require(model.files.map(\.lastPathComponent) == ["measuring-export.txt", "record-1.txt"])
            let second = try Data(contentsOf: model.files[0])
            #expect(model.size == MeasuringSentences.size(bytes: second.count + 4), "all the files added up")
            #expect(model.underExport.isEmpty, "something was recorded since, and the kept one goes with it")
        }
    }

    /// The screen opened before there was a recording. A making writes into one, and why it was refused where it was.
    @Test(arguments: [true, false])
    func aMakingLeavesARecordingToHandOver(isRefused: Bool) async throws {
        try await withAMeasuringWorld { world in
            let hands = Hands()
            let model = aModel(of: aSitting(in: world, hands: hands), in: world)
            model.opened()
            #expect(model.underExport == ["There is no recording yet."] && model.size == nil)

            hands.at = { if isRefused, $0 == .note(2, of: 29) { throw Self.worded } }
            await model.makeTheNotes()
            let ended = isRefused ? "The notes could not be made. " : "Ready. "
            #expect(model.underMakeTheNotes.first?.hasPrefix(ended) == true)
            #expect(model.underExport.isEmpty)
            #expect(model.size != nil && !model.handsOver)
            let export = try Data(contentsOf: world.own.folder.appendingPathComponent("measuring-export.txt"))
            #expect(model.size == MeasuringSentences.size(bytes: export.count))
            #expect(String(decoding: export, as: UTF8.self).contains("\n== the making was refused · ") == isRefused)
        }
    }

    /// The asking writes the export, so a redraw that asked would write it again.
    @Test func theSizeStandsOnTheRowAndNoRedrawAsksForTheFiles() async throws {
        try await withAMeasuringWorld { world in
            say("one", in: world.own.record)
            let export = world.own.folder.appendingPathComponent("measuring-export.txt")
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            try await withHostedSurface(screen(model)) { surface in
                await surface.settle(10)
                let size = try #require(model.size)
                #expect(surface.element(labeled: "Export the recording")?.accessibilityValue == size)
                try FileManager.default.removeItem(at: export)
                for isOn in [true, false] {
                    model.turnRecording(on: isOn)
                    await surface.settle(5)
                }
                _ = await model.startRecording()
                await surface.settle(5)
                #expect(!FileManager.default.fileExists(atPath: export.path))
            }
        }
    }

    /// A folder under the recording's name is there and cannot be read as a file.
    @Test func aRecordingThatCannotBeReadIsNeverSaidToBeNone() async throws {
        try await withAMeasuringWorld { world in
            try FileManager.default.createDirectory(at: world.own.record.file.url, withIntermediateDirectories: true)
            let refused = "The recording could not be exported. It is still on this phone. Try again."
            let model = aModel(of: aSitting(in: world, hands: Hands()), in: world)
            await withHostedSurface(screen(model)) { surface in
                await surface.settle(10)
                #expect(surface.visibleLabels.contains(refused), "as it opens; labels were \(surface.visibleLabels)")
                #expect(surface.activate("Export the recording"))
                await surface.settle(10)
                #expect(surface.visibleLabels.contains(refused), "at the press; labels were \(surface.visibleLabels)")
                #expect(!surface.visibleLabels.contains("There is no recording yet."))
                #expect(!model.handsOver && model.size == nil)
            }
        }
    }

    // MARK: Reset

    /// Pressed on the screen, the question's own buttons too. The first press asks and Cancel leaves all as it was; the
    /// question's yes resets.
    @Test func resetAsksOnce() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            record.turnAll(on: true)
            say("one", in: record)
            let kept = world.own.folder.appendingPathComponent("record-1.txt")
            let hands = Hands()
            let model = aModel(of: aSitting(in: world, hands: hands), in: world)
            hands.model = model
            @MainActor func nothingIsReset() -> Bool {
                hands.steps.isEmpty && record.isOn && !FileManager.default.fileExists(atPath: kept.path)
            }
            try await withHostedSurface(screen(model)) { surface in
                #expect(surface.activate("Reset"), "labels were \(surface.visibleLabels)")
                await surface.settle(40)
                let question = try #require(surface.presentedAlert, "the first press asks")
                #expect(question.title == "Delete the made-up notes and start over?")
                #expect(question.message == "The recording so far is kept.")
                #expect(Set(surface.alertActionTitles) == ["Start over", "Cancel"])
                #expect(nothingIsReset())
                #expect(surface.tapAlertAction("Cancel", writeBack: { model.asksToStartOver = false }))
                await surface.settle(40)
                #expect(surface.presentedAlert == nil)
                #expect(nothingIsReset() && model.underReset.isEmpty)

                #expect(surface.activate("Reset"))
                await surface.settle(40)
                #expect(surface.tapAlertAction("Start over", writeBack: { model.asksToStartOver = false }))
                for _ in 0..<50 where hands.steps.count < MeasuringResetStep.allCases.count { await surface.settle(2) }
                await surface.settle(40)
                #expect(hands.steps == MeasuringResetStep.allCases.map { MeasuringProgress.resetting($0) })
                #expect(hands.underReset.allSatisfy { $0 == ["Resetting."] })
                let ended = "Recording is off. The recording so far is kept. Export hands it over too."
                #expect(surface.visibleLabels.contains(ended), "labels were \(surface.visibleLabels)")
                #expect(surface.visibleLabels.contains(Self.beforeTheReset))
                #expect(!model.recordingIsOn && model.aidsOn.isEmpty, "read again after the act")
                #expect(FileManager.default.fileExists(atPath: kept.path))
            }
        }
    }

    /// The app's sentence for it stands under Reset and nowhere else. Asked again it goes on.
    @Test func aResetThatWasRefusedIsSaidUnderReset() async throws {
        try await withAMeasuringWorld { world in
            let hands = Hands()
            let model = aModel(of: aSitting(in: world, hands: hands), in: world)
            await model.makeTheNotes()
            try #require(model.underMakeTheNotes == ["Ready. 29 notes."])
            await withHostedSurface(screen(model)) { surface in
                hands.at = { if $0 == .resetting(.takingTheNotesAway) { throw Self.worded } }
                await model.startOver()
                await surface.settle(10)
                let refused = "\(Self.theAppsOwn) The reset is not finished. Reset again to go on with it."
                #expect(model.underReset == [refused])
                #expect(model.underMakeTheNotes == ["The notes are not made yet.", Self.stay])
                let said = Set(surface.visibleLabels.filter { $0.contains(Self.theAppsOwn) })
                #expect(said == [refused])

                hands.at = { _ in }
                await model.startOver()
                await surface.settle(10)
                let ended = "The notes are in the Trash and recording is off. The recording so far is kept. "
                    + "Export hands it over too."
                #expect(surface.visibleLabels.contains(ended), "labels were \(surface.visibleLabels)")
                #expect(!surface.visibleLabels.contains(refused))

                // The next making takes it down: the notes are not in the Trash any more. It writes into a recording of its
                // own, so what there is to hand over is no longer all from before the Reset.
                #expect(model.underExport == [Self.beforeTheReset])
                await model.makeTheNotes()
                #expect(model.underReset.isEmpty && model.underMakeTheNotes == ["Ready. 29 notes."])
                #expect(model.underExport.isEmpty)
            }
        }
    }

    // MARK: No library, and the door

    @Test func withNoLibraryOpenEachRowSaysSo() async throws {
        try await withAMeasuringWorld { world in
            let notOpen = ["The library is not open yet."]
            let model = aModel(of: nil, in: world)
            #expect(model.underMakeTheNotes == notOpen)
            await model.makeTheNotes()
            #expect(model.underMakeTheNotes == notOpen)
            let book = await model.startRecording()
            #expect(book == nil && model.underStartRecording == notOpen)
            await model.startOver()
            #expect(model.underReset == notOpen)
        }
    }

    /// At the foot of Diagnostics, a whole row like the ones above it. The screen it opens is the app's own, and in a test
    /// runner's host no library of the app's is open.
    @Test func theRowInSettingsOpensIt() async throws {
        try await withAMeasuringWorld { world in
            let defaults = try #require(UserDefaults(suiteName: world.own.suite))
            let router = MobileShellRouter(
                appearance: MobileAppearanceController(defaults: defaults, windows: { [] }))
            let settings = MobileSettingsView(session: world.session, router: router, services: nil)
            try await withHostedSurface(settings, size: CGSize(width: 402, height: 852)) { surface in
                await surface.settle(30)
                let above = try #require(surface.element(labeled: "Open the timing readout")?.accessibilityFrame)
                let row = try #require(
                    surface.element(labeled: "Measuring…")?.accessibilityFrame, "labels were \(surface.visibleLabels)")
                #expect(row.height >= 43.5 && row.width >= 402 - 1, "\(row)")
                #expect(row.minY >= above.maxY - 1, "\(row) under \(above)")
                #expect(surface.activate("Measuring…"))
                await surface.settle(40)
                #expect(surface.visibleLabels.contains("Make the notes"), "labels were \(surface.visibleLabels)")
                #expect(surface.visibleLabels.contains("The library is not open yet."))
            }
        }
    }
}
