//
//  MeasuringListeningTests.swift
//  VariorumMobileTests
//
//  VM-297 — THREE RIGS, THE SAME EDITS: which way of hearing each replacement the
//  editor's text storage receives is only an observer
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, session B1a, piece 1).
//
//  · stock: nothing listens;
//  · way 1: the storage the view already has takes a listening subclass of its own
//    class (`MeasuringListening`);
//  · way 2: a storage of our own (`MeasuringTextStorage`) is handed to the content
//    storage while `MobileEditorTextView.make()` builds the view.
//
//  A candidate is an observer only if it is HARMLESS (everything the editor was
//  told and everything it did is what the stock rig's was) and it HEARS (two
//  replacements of one editing pass, apart and in order).
//
//  WHAT A GREEN RUN SAYS, AND WHAT IT DOES NOT. This is an experiment, so a
//  candidate that fails is an answer and not a red. The expectations hold the
//  experiment itself: the stock rig gives one reading every time, the comparison
//  can see a difference, the edits landed. THE VERDICTS ARE THE PRINTED LINES that
//  begin with "rig:", which are also in `measuring-rigs.txt` in the host's
//  Documents folder.
//

import Dependencies
import Foundation
import ObjectiveC
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The rigs and the edits

private enum Rig: String, CaseIterable {
    case stock
    case way1 = "way 1"
    case way2 = "way 2"
}

/// The edit sets of the brief: (a) the typed script, (b) the two histories, (c) the view's own replace; and the other
/// calls UIKit makes of a text view, for the question whether one of them can pass a listener by.
enum RigEdits: String, CaseIterable, Sendable, CustomTestStringConvertible {
    case typed = "(a) typed"
    case historyUInThreeBlocks = "(b) U, three blocks"
    case historyVInThreeBlocks = "(b) V, three blocks"
    case historyUInOneBlock = "(b) U, one block"
    case historyVInOneBlock = "(b) V, one block"
    case viewReplace = "(c) the view's replace"
    case inputCalls = "(d) UIKit's input calls"

    var testDescription: String { rawValue }

    var blocks: [String] {
        switch self {
        case .historyUInThreeBlocks, .historyVInThreeBlocks: ["ax", "pB", "cy"]
        case .historyUInOneBlock, .historyVInOneBlock: ["ax\npB\ncy"]
        case .typed, .viewReplace, .inputCalls: ["Alpha beta.", "Second block prose."]
        }
    }

    /// What a listener has to have heard of a history, in order: the range, what stood there, what came.
    var history: [MeasuringHeard]? {
        func said(_ location: Int, _ length: Int, _ old: String, _ new: String) -> MeasuringHeard {
            MeasuringHeard(range: NSRange(location: location, length: length), old: old, new: new, call: "")
        }
        switch self {
        case .historyUInThreeBlocks, .historyUInOneBlock: return [said(4, 3, "B\nc", "Z"), said(1, 1, "x", "X")]
        case .historyVInThreeBlocks, .historyVInOneBlock: return [said(6, 1, "c", "pZ"), said(1, 4, "x\npB", "X")]
        case .typed, .viewReplace, .inputCalls: return nil
        }
    }
}

// MARK: - What a run is read by

/// Everything the editor was told and did in one run, as lines, by what they are about. Two runs are the same when all of
/// it is.
private struct RigReading: Equatable {
    var parts: [(name: String, lines: [String])] = []

    static func == (one: RigReading, other: RigReading) -> Bool { one.firstDifference(from: other) == nil }

    /// Where two readings part, or nil.
    func firstDifference(from other: RigReading) -> String? {
        for (mine, theirs) in zip(parts, other.parts) where mine.lines != theirs.lines {
            for i in 0..<max(mine.lines.count, theirs.lines.count) {
                let here = i < mine.lines.count ? mine.lines[i] : "nothing"
                let there = i < theirs.lines.count ? theirs.lines[i] : "nothing"
                if here != there { return "\(mine.name), line \(i + 1): \(here), where the stock rig has \(there)" }
            }
        }
        return nil
    }
}

private struct RigRun {
    var reading = RigReading()
    /// The passes that changed characters while the edits were made, and what the listener heard in each.
    var heard: [[MeasuringHeard]] = []
    /// Changes of the page that what was heard does not account for.
    var misses: [String] = []
    /// How often the listening object was still the view's storage and the content storage's, and still of its class, of
    /// how often it was asked.
    var stillOurs = 0
    var asked = 0
    var canaryFired = false
}

/// Stands between the storage and the model's own observer: notes each report, passes it on unchanged, and at the end of
/// each pass holds the listener against the page. The same in all three rigs.
@MainActor
private final class RigFollower: NSObject, NSTextStorageDelegate {
    private let inner: MobileStorageObserver
    private let textView: UITextView
    private let storage: NSTextStorage
    private let kind: AnyClass?
    private let ear: MeasuringEar?
    /// The page as the heard replacements make it.
    private let page: NSMutableString
    private(set) var reports: [String] = []
    private(set) var run = RigRun()

    init?(_ textView: UITextView, ear: MeasuringEar?) {
        guard let inner = textView.textStorage.delegate as? MobileStorageObserver else { return nil }
        self.inner = inner
        self.textView = textView
        self.storage = textView.textStorage
        self.kind = object_getClass(textView.textStorage)
        self.ear = ear
        self.page = NSMutableString(string: textView.textStorage.string)
        super.init()
        _ = ear?.take()
        storage.delegate = self
    }

    nonisolated func textStorage(
        _ textStorage: NSTextStorage, willProcessEditing editedMask: NSTextStorage.EditActions,
        range editedRange: NSRange, changeInLength delta: Int
    ) {
        let inner = MainActor.assumeIsolated {
            note("first", editedMask, editedRange, delta)
            return self.inner
        }
        inner.textStorage(textStorage, willProcessEditing: editedMask, range: editedRange, changeInLength: delta)
    }

    nonisolated func textStorage(
        _ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorage.EditActions,
        range editedRange: NSRange, changeInLength delta: Int
    ) {
        let inner = MainActor.assumeIsolated {
            note("final", editedMask, editedRange, delta)
            if editedMask.contains(.editedCharacters) { holdAgainstThePage(at: "a pass") }
            return self.inner
        }
        inner.textStorage(textStorage, didProcessEditing: editedMask, range: editedRange, changeInLength: delta)
        MainActor.assumeIsolated { askWhoseItIs() }
    }

    private func note(_ which: String, _ mask: NSTextStorage.EditActions, _ range: NSRange, _ delta: Int) {
        let what = (mask.contains(.editedCharacters) ? "characters" : "")
            + (mask.contains(.editedAttributes) ? " attributes" : "")
        reports.append("\(which) {\(range.location), \(range.length)} change \(delta),\(what.isEmpty ? " neither" : " " + what)")
    }

    private func askWhoseItIs() {
        run.asked += 1
        let content = textView.textLayoutManager?.textContentManager as? NSTextContentStorage
        if textView.textStorage === storage, content?.textStorage === storage, object_getClass(storage) === kind {
            run.stillOurs += 1
        }
    }

    /// Makes the heard replacements on the copy of the page and compares. Called at the end of each pass that changed
    /// characters, and again after each edit, for a change that made no report.
    private func holdAgainstThePage(at place: String) {
        guard let ear else { return }
        let heard = ear.take()
        if !heard.isEmpty { run.heard.append(heard) }
        for one in heard where one.range.upperBound <= page.length {
            page.replaceCharacters(in: one.range, with: one.new)
        }
        guard !page.isEqual(to: storage.string) else { return }
        run.misses.append("at \(place): the page is \(storage.string.debugDescription), as heard it is \((page as String).debugDescription)")
        page.setString(storage.string)
    }

    func editEnded(_ name: String) {
        holdAgainstThePage(at: "the end of '\(name)'")
        askWhoseItIs()
    }

    func detach() { storage.delegate = nil }
}

// MARK: - The keyboard's road (the flight-fence suite's shape)

@MainActor
private func key(_ textView: UITextView, _ text: String) -> Bool {
    guard textView.delegate?.textView?(
        textView, shouldChangeTextIn: textView.selectedRange, replacementText: text) ?? true
    else { return false }
    textView.insertText(text)
    return true
}

@MainActor
private func backspace(_ textView: UITextView) -> Bool {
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
private func host(_ surface: MobileWriteSurfaceView) throws -> UIWindow {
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

/// Runs `build` with every content storage it makes given `storage` before its layout manager is attached, so
/// `MobileEditorTextView.make()` builds today's view, untouched, over a storage it did not choose. The one method is
/// exchanged for the length of one synchronous call on the main thread and put back.
@MainActor
private func handing<T>(_ storage: NSTextStorage, to build: () -> T) throws -> T {
    let selector = #selector(NSTextContentManager.addTextLayoutManager(_:))
    let method = try #require(class_getInstanceMethod(NSTextContentStorage.self, selector))
    typealias Call = @convention(c) (NSTextContentManager, Selector, NSTextLayoutManager) -> Void
    let stock = method_getImplementation(method)
    let own = unsafeBitCast(stock, to: Call.self)
    let handed: @convention(block) (NSTextContentManager, NSTextLayoutManager) -> Void = { manager, layout in
        (manager as? NSTextContentStorage)?.textStorage = storage
        own(manager, selector, layout)
    }
    method_setImplementation(method, imp_implementationWithBlock(handed))
    defer { method_setImplementation(method, stock) }
    return build()
}

// MARK: - The suite

@MainActor
@Suite("VM-297 — three rigs, the same edits", .serialized)
struct MeasuringListeningTests {
    private static let repeats = 3

    /// All three, or the ones named in `MEASURING_RIGS` (a comma between them), so that a run can go on without a rig that
    /// ends the host.
    private static let rigs: [Rig] = {
        guard let named = ProcessInfo.processInfo.environment["MEASURING_RIGS"] else { return Rig.allCases }
        let names = named.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        return Rig.allCases.filter { $0 == .stock || names.contains($0.rawValue) }
    }()

    // MARK: The experiment

    /// One edit set through the three rigs, three times each, turn about, so that what one run leaves in the process is
    /// before every rig alike. The table's three rows for the set are printed.
    @Test(arguments: RigEdits.allCases)
    func theThreeRigsTakeTheSameEdits(_ edits: RigEdits) async throws {
        var runs: [Rig: [RigRun]] = [:]
        for turn in 1...Self.repeats {
            for rig in Self.rigs {
                Self.keep("now: \(edits.rawValue) | \(rig.rawValue) | \(turn) of \(Self.repeats)")
                if let run = try await Self.run(edits, in: rig) { runs[rig, default: []].append(run) }
            }
        }
        let stock = try #require(runs[.stock]?.first)
        for again in runs[.stock] ?? [] {
            #expect(again.reading.firstDifference(from: stock.reading) == nil,
                    "the stock rig gives one reading every time, or nothing can be compared with it")
        }
        for rig in Self.rigs {
            guard let mine = runs[rig], let first = mine.first else {
                Self.say("\(edits.rawValue) | \(rig.rawValue) | COULD NOT BE MADE")
                continue
            }
            Self.say(row(edits, rig, mine, against: stock.reading))
            if rig == .stock {
                for line in first.reading.parts.first(where: { $0.name == "reports" })?.lines ?? [] {
                    Self.say("    \(edits.rawValue) | stock | report: \(line)")
                }
                for name in ["index", "page", "saved", "stops", "counters"] {
                    let lines = first.reading.parts.first { $0.name == name }?.lines ?? []
                    Self.say("    \(edits.rawValue) | stock | \(name): \(lines.joined(separator: " ; "))")
                }
            } else {
                for (n, pass) in first.heard.enumerated() {
                    let told = pass.map { "\(Self.told($0)) [\($0.call)]" }.joined(separator: "; then ")
                    Self.say("    \(edits.rawValue) | \(rig.rawValue) | heard, pass \(n + 1): \(told)")
                }
                for miss in first.misses { Self.say("    \(edits.rawValue) | \(rig.rawValue) | MISS \(miss)") }
            }
        }
    }

    /// The delegate cannot tell the two histories apart: why a listener has to stand at the calls themselves. And the
    /// comparison can see a difference: one attribute write more in a stock run is named.
    @Test func theControls() async throws {
        for (u, v) in [(RigEdits.historyUInThreeBlocks, RigEdits.historyVInThreeBlocks),
                       (.historyUInOneBlock, .historyVInOneBlock)] {
            let one = try #require(try await Self.run(u, in: .stock)).reading.parts.first { $0.name == "reports" }?.lines.prefix(2)
            let other = try #require(try await Self.run(v, in: .stock)).reading.parts.first { $0.name == "reports" }?.lines.prefix(2)
            Self.say("control | the storage's own two reports of \(u.rawValue) and of \(v.rawValue) are "
                + (one == other ? "the same: \(one.map { $0.joined(separator: ", ") } ?? "none")" : "different"))
        }
        let plain = try #require(try await Self.run(.typed, in: .stock))
        let disturbed = try #require(try await Self.run(.typed, in: .stock, oneWriteMore: true))
        let difference = disturbed.reading.firstDifference(from: plain.reading)
        Self.say("control | one attribute write more in a stock run is seen: \(difference ?? "NO")")
        #expect(difference != nil, "the comparison can see a difference")
    }

    /// What the storage behind the view is, and what each listener is made of.
    @Test func whatTheStorageIs() throws {
        let view = MobileEditorTextView.make()
        let storage = view.textStorage
        var chain: [String] = []
        var kind: AnyClass? = object_getClass(storage)
        while let one = kind { chain.append(NSStringFromClass(one)); kind = class_getSuperclass(one) }
        Self.say("class | stock: \(chain.joined(separator: " < ")); fixes attributes lazily \(storage.fixesAttributesLazily)")
        let made = MeasuringListening.listen(on: storage, MeasuringEar())
        Self.say("class | way 1: a listening subclass was \(made ? "made and taken" : "NOT made"); the object is now "
            + "\(object_getClass(storage).map(NSStringFromClass) ?? "?"); fixes attributes lazily \(storage.fixesAttributesLazily)")
        MeasuringListening.stopListening(on: storage)
        Self.say("class | way 1, taken off: \(object_getClass(storage).map(NSStringFromClass) ?? "?")")
        #expect(object_getClass(storage).map(NSStringFromClass) == chain.first, "the storage has its own class back")

        let own = MeasuringTextStorage()
        let handed = try handing(own) { MobileEditorTextView.make() }
        let content = handed.textLayoutManager?.textContentManager as? NSTextContentStorage
        Self.say("class | way 2: the view hands out our storage \(handed.textStorage === own), the content storage holds it "
            + "\(content?.textStorage === own); fixes attributes lazily \(own.fixesAttributesLazily)")
        #expect(MobileEditorTextView.make().textStorage !== own, "the exchange was put back")
    }

    // MARK: One run

    /// Opens a made-up note in `rig`, makes the edits, leaves the note, and reads everything. nil when the rig cannot be
    /// made.
    private static func run(_ edits: RigEdits, in rig: Rig, oneWriteMore: Bool = false) async throws -> RigRun? {
        let stop: @Sendable @MainActor (String, StaticString, UInt) -> Void = { message, _, _ in
            Self.stopsOfThisRun.append(message)
        }
        Self.stopsOfThisRun = []
        return try await EditorAssertionSeam.$handler.withValue(stop) {
            try await MobileEditTrace.$testRecorder.withValue(MobileEditTrace.Recorder(armed: true)) {
                try await withEditorWorld { session, db in
                    let postID = try await makePost(session, blocks: edits.blocks)
                    let surface: MobileWriteSurfaceView
                    var ear: MeasuringEar?
                    switch rig {
                    case .stock:
                        surface = MobileWriteSurfaceView()
                    case .way1:
                        surface = MobileWriteSurfaceView()
                        let fresh = MeasuringEar()
                        guard MeasuringListening.listen(on: surface.textView.textStorage, fresh) else { return nil }
                        ear = fresh
                    case .way2:
                        let own = MeasuringTextStorage()
                        surface = try handing(own) { MobileWriteSurfaceView() }
                        guard surface.textView.textStorage === own else { return nil }
                        ear = own.ear
                    }
                    let textView = surface.textView
                    let model = MobileEditorViewModel(
                        session: session, postID: postID, sleep: { _ in throw CancellationError() })
                    model.tailIdleSleep = { _ in throw CancellationError() }
                    surface.frame = CGRect(x: 0, y: 0, width: 393, height: 700)
                    model.attach(textView: textView)
                    await model.loadOnce()
                    let window = try host(surface)
                    // UIKit's own work as the view takes the keyboard is over before the first edit: the width of a
                    // report can depend on it (TEXTKIT2_NOTES section 3, the VM-78 finding).
                    try await Task.sleep(for: .milliseconds(400))
                    let follower = try #require(RigFollower(textView, ear: ear))
                    MobileEditTrace.clear()
                    let answers = try await make(edits, textView, follower)
                    if oneWriteMore {
                        textView.textStorage.addAttribute(
                            NSAttributedString.Key("measuring-control"), value: 1, range: NSRange(location: 0, length: 1))
                    }
                    // A desync's heal reads the library in a task of its own; the leaving then lands everything.
                    try await Task.sleep(for: .milliseconds(150))
                    await model.teardown()
                    follower.editEnded("the leaving")

                    var run = follower.run
                    run.canaryFired = textView.canaryFired
                    let index = model.index
                    let saved = try await storedBlockTexts(db, postID: postID)
                    run.reading.parts = [
                        ("reports", follower.reports),
                        ("index", index.entries.map {
                            "\($0.blockID.suffix(4)) take \($0.variantID?.suffix(4) ?? "none") length \($0.length)"
                        } + ["tail \(index.tailLength.map(String.init) ?? "closed")"]),
                        ("page", [textView.textStorage.string.debugDescription]),
                        ("caret", ["\(textView.selectedRange)"]),
                        ("saved", saved.map(\.debugDescription)),
                        ("trace", MobileEditTrace.events.map(MobileEditTrace.line(for:))
                            + MobileEditTrace.headline().split(separator: "\n").map(String.init)),
                        ("counters", [
                            "answers \(answers)", "desync recoveries \(model.desyncRecoveryCount)",
                            "audit failures \(model.identityAuditFailures)", "face resets \(model.typedFaceResets)",
                            "full renders \(model.fullRenderCount)",
                        ]),
                        ("stops", Self.stopsOfThisRun),
                    ]

                    // Nothing of this run is left in the process for the next one to meet.
                    follower.detach()
                    MeasuringListening.stopListening(on: textView.textStorage)
                    _ = textView.resignFirstResponder()
                    window.isHidden = true
                    window.rootViewController = nil
                    textView.delegate = nil
                    return run
                }
            }
        }
    }

    /// The editor's Debug stops during the run under way: noted and passed, so that a change which crosses a block is
    /// read to its end in every rig.
    private static var stopsOfThisRun: [String] = []

    /// Makes the edits of one set. Answers what the gate said to each key.
    private static func make(
        _ edits: RigEdits, _ textView: MobileEditorTextView, _ follower: RigFollower
    ) async throws -> String {
        let storage = textView.textStorage
        var answers = ""
        func edit(_ name: String, _ act: () throws -> Bool) async throws {
            answers += try act() ? "y" : "n"
            follower.editEnded(name)
            try await Task.sleep(for: .milliseconds(20))
        }
        func caret(_ location: Int) { textView.selectedRange = NSRange(location: location, length: 0) }
        /// As the system's own rewrites arrive: a run with a font and no paragraph style, so that fixing has the
        /// paragraph's to write over it and the final report is widened every time.
        func written(_ text: String) -> NSAttributedString {
            NSAttributedString(string: text, attributes: [.font: MobileEditorStyle.baseFont])
        }
        func inOnePass(_ first: (NSRange, String), _ second: (NSRange, String)) {
            storage.beginEditing()
            storage.replaceCharacters(in: first.0, with: written(first.1))
            storage.replaceCharacters(in: second.0, with: written(second.1))
            storage.endEditing()
        }
        func range(_ location: Int, _ length: Int) -> NSRange { NSRange(location: location, length: length) }

        switch edits {
        case .typed:
            caret(5)
            for letter in ["x", "y"] { try await edit("a letter inside a block") { key(textView, letter) } }
            try await edit("a Backspace inside a block") { backspace(textView) }
            caret((storage.string as NSString).range(of: "\n").location)
            for letter in ["!", "s"] { try await edit("a letter at a block's end") { key(textView, letter) } }
            caret(storage.length)
            try await edit("a Return at the note's end") { key(textView, "\n") }
            for letter in ["D", "o", "g"] { try await edit("a letter in the open tail") { key(textView, letter) } }
            try await edit("a Backspace in the open tail") { backspace(textView) }
            #expect(storage.string == "Alphax beta.!s\nSecond block prose.\nDo", "the typed script landed")
        case .historyUInThreeBlocks, .historyUInOneBlock:
            try await edit("history U") { inOnePass((range(4, 3), "Z"), (range(1, 1), "X")); return true }
        case .historyVInThreeBlocks, .historyVInOneBlock:
            try await edit("history V") { inOnePass((range(6, 1), "pZ"), (range(1, 4), "X")); return true }
        case .viewReplace:
            try await edit("the view's replace") { try replace(textView, 6, 4, "gamma") }
            #expect(storage.string == "Alpha gamma.\nSecond block prose.", "the replacement landed")
        case .inputCalls:
            let input: any UITextInput = textView
            caret(5)
            try await edit("a bare insertText") { textView.insertText("k"); return true }
            try await edit("a bare deleteBackward") { textView.deleteBackward(); return true }
            try await edit("a replace") { try replace(textView, 0, 5, "Omega") }
            caret(5)
            try await edit("marked text, two letters") {
                textView.setMarkedText("te", selectedRange: range(2, 0)); return true
            }
            try await edit("marked text, three letters") {
                textView.setMarkedText("ten", selectedRange: range(3, 0)); return true
            }
            try await edit("the marked text settled") { textView.unmarkText(); return true }
            try await edit("an insert with alternatives") {
                input.insertText?("z", alternatives: ["s"], style: .none); return true
            }
            try await edit("an attributed insert") { input.insertAttributedText?(written("q")); return true }
            try await edit("an undo") { textView.undoManager?.undo(); return true }
            try await edit("a redo") { textView.undoManager?.redo(); return true }
            Self.say("    (d) | the page after the input calls: \(storage.string.debugDescription)")
        }
        return answers
    }

    private static func replace(
        _ textView: UITextView, _ location: Int, _ length: Int, _ text: String
    ) throws -> Bool {
        let start = try #require(textView.position(from: textView.beginningOfDocument, offset: location))
        let end = try #require(textView.position(from: start, offset: length))
        textView.replace(try #require(textView.textRange(from: start, to: end)), withText: text)
        return true
    }

    // MARK: The table

    private func row(_ edits: RigEdits, _ rig: Rig, _ runs: [RigRun], against stock: RigReading) -> String {
        let same = runs.filter { $0.reading.firstDifference(from: stock) == nil }.count
        let difference = runs.lazy.compactMap { $0.reading.firstDifference(from: stock) }.first
        let ours = runs.map(\.stillOurs).reduce(0, +), asked = runs.map(\.asked).reduce(0, +)
        let canary = runs.contains(where: \.canaryFired)
        let harmless = same == runs.count && ours == asked && !canary
        var cells = [
            edits.rawValue, rig.rawValue, "identical to the stock rig \(same) of \(runs.count)",
            "still ours \(ours) of \(asked)", "canary \(canary ? "FIRED" : "quiet")",
        ]
        if rig != .stock {
            let misses = runs.map(\.misses.count).reduce(0, +)
            let heard = runs.first?.heard.map(\.count).reduce(0, +) ?? 0
            cells.append("heard \(heard) in \(runs.first?.heard.count ?? 0) passes, misses \(misses) in all runs")
            cells.append(harmless ? "HARMLESS" : "NOT HARMLESS")
            if let history = edits.history {
                let hears = runs.allSatisfy { run in
                    guard let pass = run.heard.first, pass.count == history.count else { return false }
                    return zip(pass, history).allSatisfy { $0.range == $1.range && $0.old == $1.old && $0.new == $1.new }
                }
                cells.append(hears ? "HEARS both, in order" : "DOES NOT HEAR both in order")
            }
        }
        if let difference { cells.append("first difference: \(difference)") }
        return cells.joined(separator: " | ")
    }

    private static func told(_ one: MeasuringHeard) -> String {
        "(\(one.range.location),\(one.range.length)) \(one.old.debugDescription) to \(one.new.debugDescription)"
    }

    /// One line, printed and kept.
    private static func say(_ line: String) {
        print("rig: \(line)")
        keep("rig: \(line)")
    }

    /// One line in the host's Documents folder: it is there whatever ends the run, and its last "now:" names the rig a
    /// host died in.
    private static func keep(_ line: String) {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let file = folder.appendingPathComponent("measuring-rigs.txt")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if !FileManager.default.fileExists(atPath: file.path) { FileManager.default.createFile(atPath: file.path, contents: nil) }
        guard let handle = try? FileHandle(forWritingTo: file) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data((line + "\n").utf8))
    }
}
