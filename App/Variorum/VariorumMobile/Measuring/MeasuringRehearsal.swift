//
//  MeasuringRehearsal.swift
//  VariorumMobile
//
//  VM-297 — WHAT A SIMULATOR RUN OF THE MEASURING BUILD NEEDS AND A PHONE DOES
//  NOT. This file is compiled into the measuring build for a SIMULATOR only, so
//  nothing in it, its launch arguments included, is in a build for a phone. The
//  runs are driven from a command line, with no finger on the screen:
//
//  · it SAYS WHAT THE APP'S ROOT SHOWS, by name, as each comes up. The run ends
//    the app when the once-shown words card is up and takes no picture until a
//    later launch has said "shell". The name is all it says of that card;
//  · `-MeasuringNote` makes one made-up note through the app's own operations,
//    or, in a library that already holds it, says whether it is word for word
//    what was made: a note's way of showing it outlived a kill;
//  · `-MeasuringKeyboard` puts the cursor in the home page's own box, and
//    `-MeasuringSheet` presents a plain sheet over the page with a text box that
//    takes the keyboard. Each then says how the mark stands beside them. The
//    sheet is this file's and not one of the app's; both are presented in the
//    app's own window, which is what the mark is above;
//  · `-MeasuringStop <where>` fires the editor's Debug stop once from the place
//    named (`StopPlace`) and says, two seconds later, whether the app still runs;
//  · `-MeasuringTyped <title>` makes a note of three short paragraphs for a test
//    runner to type into on the simulator's software keyboard, enters it in the
//    table of seeded notes, and writes down at the end what the app's own edit
//    trace held and what the library stored. Two such launches, one with Record on
//    and one with it off, are the comparison of the editor with and without the
//    listener;
//  · `-MeasuringLibraryStands` says that a library stands already. Where none does,
//    the app ends before it makes one.
//
//  All of it but the last waits for the shell, which a library that has just been
//  made never reaches by itself.
//

#if MEASURING_BUILD && targetEnvironment(simulator)

import Foundation
import GRDB
import Observation
import SwiftUI
import UIKit
import VariorumCore
import notify

@MainActor
enum MeasuringRehearsal {
    nonisolated private static let noteArgument = "-MeasuringNote"
    nonisolated private static let keyboardArgument = "-MeasuringKeyboard"
    nonisolated private static let sheetArgument = "-MeasuringSheet"
    nonisolated private static let stopArgument = "-MeasuringStop"
    nonisolated private static let typedArgument = "-MeasuringTyped"
    nonisolated private static let standsArgument = "-MeasuringLibraryStands"

    private static var isFollowing = false
    private static var reachedTheShell = false

    // MARK: What the root shows

    /// Says each root as it comes up, and starts what the launch asked for at the first shell. The change callback runs
    /// before the change lands, so the next reading hops onto the main actor and runs after it.
    static func follow(_ bootstrap: AppBootstrap) {
        if !isFollowing {
            isFollowing = true
            endWhereNoLibraryStands()
        }
        let root = withObservationTracking {
            name(of: bootstrap.state)
        } onChange: {
            Task { @MainActor in follow(bootstrap) }
        }
        MeasuringLog.say("root: \(root)")
        guard case .ready(let session) = bootstrap.state, !reachedTheShell else { return }
        reachedTheShell = true
        Task { await rehearse(in: session) }
    }

    /// A test runner may be recording the screen from before the app is up, so a launch it makes may never make a library:
    /// a new library's first root is its words card. With no store in its place, the process ends here with a status of
    /// its own, which is no fault. It is early enough: the bootstrap opens the library from a main-actor task, and none
    /// can run before the start that called this has returned.
    private static func endWhereNoLibraryStands() {
        guard ProcessInfo.processInfo.arguments.contains(standsArgument) else { return }
        let store = try? AppDatabase.defaultStoreURL(variant: .dev)
        if let store, FileManager.default.fileExists(atPath: store.path) {
            MeasuringLog.say("library: one stands here")
        } else {
            MeasuringLog.shout("library: none stands here, and this launch may not make one")
            _exit(EXIT_FAILURE)
        }
    }

    private static func name(of state: AppBootstrap.State) -> String {
        switch state {
        case .opening: "opening"
        case .newLibraryWords: "words card"
        case .ready: "shell"
        case .roadLobby: "lobby"
        case .roadInterlude: "interlude"
        case .libraryMissing: "library missing"
        case .failed: "open failed"
        case .hostingTests: "a test runner's host"
        }
    }

    private static func rehearse(in session: AppSession) async {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains(noteArgument) { await makeOrFindTheNote(in: session) }
        if arguments.contains(keyboardArgument) {
            await pose(onASheet: false)
        } else if arguments.contains(sheetArgument) {
            await pose(onASheet: true)
        }
        if let asked = arguments.firstIndex(of: stopArgument) {
            let name = arguments.dropFirst(asked + 1).first ?? ""
            if let place = StopPlace(rawValue: name) {
                fireTheStop(from: place, in: session)
            } else {
                MeasuringLog.say("stop check: no place is called '\(name)'")
            }
        }
        if let asked = arguments.firstIndex(of: typedArgument), let title = arguments.dropFirst(asked + 1).first {
            await makeTheNoteToTypeInto(called: title, in: session)
        }
    }

    // MARK: The editor's Debug stop, fired once from one place

    /// The kinds of place code can stand in on the main thread, as far as a task-local can tell them apart.
    private enum StopPlace: String {
        /// A callback of the run loop, with no task running: a timer, a touch, a storage's report of a typed key.
        case timer
        /// A task made on the main actor from such a callback.
        case task
        /// A detached task that hops to the main actor.
        case detached
        /// A main-actor task made on another thread.
        case offMain
        /// SwiftUI's own `.task`: where a note's screen arrives.
        case screen
        /// The delivery of a database observation that a write set off, in a task group inside SwiftUI's `.task`: the
        /// shape of the editor's live updates.
        case delivery
    }

    /// Every place but the two of SwiftUI's is reached from a timer, so that this function's own task is not the one that
    /// is asked. The line that says the app still runs is a timer's too. Three seconds first, so that the fence has said
    /// its line and the shell stands before a stop that may end the app.
    private static func fireTheStop(from place: StopPlace, in session: AppSession) {
        MeasuringLog.say("stop check, \(place.rawValue): asked for")
        soon(3) {
            switch place {
            case .timer: fire(from: place)
            case .task: Task { fire(from: place) }
            case .detached: Task.detached { await MainActor.run { fire(from: place) } }
            case .offMain: DispatchQueue.global().async { Task { @MainActor in fire(from: place) } }
            case .screen: show { fire(from: place) }
            case .delivery:
                show {
                    await withTaskGroup(of: Void.self) { group in
                        group.addTask { await fireAtADelivery(in: session) }
                    }
                }
            }
        }
    }

    private static func fire(from place: StopPlace) {
        let before = MeasuringStop.counts.all
        let inATask = withUnsafeCurrentTask { $0 != nil }
        MeasuringLog.say(
            "stop check, \(place.rawValue): firing; main thread \(Thread.isMainThread), a task is running \(inATask), the "
                + "handler bound at the start reaches here \(MeasuringStop.reachesHere)")
        soon(2) {
            MeasuringLog.say(
                "stop check, \(place.rawValue): the app is still running; stops counted "
                    + "\(MeasuringStop.counts.all - before)")
        }
        EditorAssertionSeam.fire("the stop's own check, from \(place.rawValue)")
    }

    private static func soon(_ seconds: TimeInterval, _ act: @escaping @MainActor () -> Void) {
        _ = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { _ in
            // A timer made on the main thread fires on it.
            MainActor.assumeIsolated { act() }
        }
    }

    /// Runs `act` in the `.task` of a small view put into the app's own window.
    private static func show(_ act: @escaping @MainActor () async -> Void) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let root = scenes.compactMap(\.keyWindow).first?.rootViewController else {
            MeasuringLog.say("stop check: the app's window was not found")
            return
        }
        let page = UIHostingController(rootView: ProgressView().task { await act() })
        page.view.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        root.addChild(page)
        root.view.addSubview(page.view)
        page.didMove(toParent: root)
    }

    /// Watches the library the way an open note does and fires at the first value a write brings.
    private static func fireAtADelivery(in session: AppSession) async {
        var updates = session.database.observe { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM container") ?? 0
        }.makeAsyncIterator()
        do {
            _ = try await updates.next(isolation: #isolation)
            Task {
                _ = try? await session.runner.run { _ in
                    try Operations(undoStack: nil).createPost(title: "Measuring delivery", profile: .generic)
                }
            }
            _ = try await updates.next(isolation: #isolation)
            fire(from: .delivery)
        } catch {
            MeasuringLog.say("stop check, delivery: the library could not be watched")
        }
    }

    // MARK: The made-up note

    nonisolated private static let noteTitle = "Measuring note"
    nonisolated private static let noteText = "A made-up note for the measuring build."

    /// Made through the ambient database, the one the start installed, and read through the session's.
    private static func makeOrFindTheNote(in session: AppSession) async {
        do {
            let standing = try await session.database.read { db -> String? in
                guard let id = try String.fetchOne(
                    db, sql: "SELECT id FROM container WHERE title = ? AND deleted_at IS NULL", arguments: [noteTitle])
                else { return nil }
                return try Queries.renderedText(db, containerID: id)
            }
            if let standing {
                if standing == noteText {
                    MeasuringLog.say("note: here, word for word")
                } else {
                    MeasuringLog.shout("note: here, and not as it was made")
                }
                return
            }
            try await session.runner.run { _ in
                let quiet = Operations(undoStack: nil)
                let note = try quiet.createPost(title: noteTitle, profile: .generic)
                try quiet.newBlock(in: note.id, text: noteText)
            }
            MeasuringLog.say("note: made")
        } catch {
            MeasuringLog.shout("note: could not be made or read")
        }
    }

    // MARK: The note a test runner types into

    /// The words the driver (`MeasuringTypedUITests`) holds the page against before it types.
    nonisolated private static let typedParagraphs = [
        "The boat leaves for the island", "A blue door stands open", "Rain fell on the harbour",
    ]
    /// The three words the app and the runner say to each other, as the system's own notifications between processes. The
    /// app does nothing for this comparison between the first and the second, so nothing of it runs while a key is typed.
    nonisolated private static let readyWord = "io.lduarte.VariorumMeasuring.typed.ready"
    nonisolated private static let writeWord = "io.lduarte.VariorumMeasuring.typed.write"
    nonisolated private static let writtenWord = "io.lduarte.VariorumMeasuring.typed.written"

    private static var writeToken: Int32 = 0

    private static var typedFile: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("measuring-typed.txt")
    }

    /// Every launch makes its own, so each run types into a note of the same words that nobody has typed into. The runner
    /// opens no note before it hears "ready", so the table knows this one before a page of it can be attached.
    private static func makeTheNoteToTypeInto(called title: String, in session: AppSession) async {
        putTheHardwareKeyboardAway()
        try? FileManager.default.removeItem(at: typedFile)
        do {
            let postID = try await session.runner.run { _ in
                let quiet = Operations(undoStack: nil)
                let note = try quiet.createPost(title: title, profile: .generic)
                for paragraph in typedParagraphs { try quiet.newBlock(in: note.id, text: paragraph) }
                return note.id
            }
            MeasuringRecord.shared.seeds.add(MeasuringSeededNote(row: "typed", marker: title), postID: postID)
            let listening = notify_register_dispatch(writeWord, &writeToken, DispatchQueue.main) { _ in
                MainActor.assumeIsolated {
                    _ = Task { await writeDownWhatWasTyped(into: postID, called: title, in: session) }
                }
            }
            guard listening == UInt32(NOTIFY_STATUS_OK) else {
                MeasuringLog.shout("typed: the runner's word cannot be heard")
                return
            }
            MeasuringLog.say(
                "typed: the note is made and in the table; the edit trace is armed \(MobileEditTrace.isArmed); Record is on "
                    + "\(MeasuringRecord.shared.isOn)")
            notify_post(readyWord)
        } catch {
            MeasuringLog.shout("typed: the note could not be made")
        }
    }

    /// After the note was left: the edit trace's own counters and event lines as its readout has them, each event's bare
    /// numbers beside it (the readout leaves some out), and the note's blocks read fresh. Below the launch's own part no
    /// line holds a time or an id, so two launches can be compared line for line.
    private static func writeDownWhatWasTyped(into postID: String, called title: String, in session: AppSession) async {
        var lines = [
            "== the launch ==", "note \(title)", "Record on \(MeasuringRecord.shared.isOn)",
            "edit trace armed \(MobileEditTrace.isArmed)", "== the edit trace's counters ==",
        ]
        lines += MobileEditTrace.headline().split(separator: "\n").map(String.init)
        lines.append("== the edit trace's events, oldest first ==")
        lines += MobileEditTrace.events.map { event in
            let numbers = [
                event.location, event.length, event.value, event.consultsBefore, Int(event.flags.rawValue),
                event.changedLocation, event.changedLength,
            ]
            return "\(MobileEditTrace.line(for: event)) | \(event.kind) \(numbers.map(String.init).joined(separator: " "))"
        }
        lines.append("== the note as it is stored ==")
        do {
            let blocks = try await session.database.read { db in try Queries.renderPost(db, containerID: postID) }
            lines += blocks.enumerated().map { n, block in
                "block \(n + 1), takes \(block.liveVariantCount), \(((block.text ?? "") as NSString).length) long: "
                    + (block.text ?? "").debugDescription
            }
            lines.append("== end ==")
            try Data((lines.joined(separator: "\n") + "\n").utf8).write(to: typedFile, options: .atomic)
            MeasuringLog.say("typed: written, \(MobileEditTrace.events.count) events and \(blocks.count) blocks")
            notify_post(writtenWord)
        } catch {
            MeasuringLog.shout("typed: what was typed could not be read or written")
        }
    }

    // MARK: The mark beside a keyboard and a sheet

    private static var keyboardHeight: CGFloat = 0
    private static var keyboardWatch: (any NSObjectProtocol)?

    private static func pose(onASheet: Bool) async {
        keyboardWatch = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardDidShowNotification, object: nil, queue: nil
        ) { note in
            // UIKit posts it on the main thread, and with no queue the observer runs on the posting thread.
            let height = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height ?? 0
            MainActor.assumeIsolated { keyboardHeight = height }
        }
        putTheHardwareKeyboardAway()
        try? await Task.sleep(for: .seconds(3))
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.compactMap(\.keyWindow).first, let root = window.rootViewController else {
            MeasuringLog.say("pose: the app's window was not found")
            return
        }
        let found: UIView? = onASheet ? boxOnASheet(over: root) : boxOnThePage(in: window, of: window)
        guard let box = found else {
            MeasuringLog.say("pose: no text box was found on the page")
            return
        }
        // A sheet's box takes the keyboard only once the sheet is in the window.
        try? await Task.sleep(for: .seconds(1))
        box.becomeFirstResponder()
        try? await Task.sleep(for: .seconds(3))
        describe(box, onASheet: onASheet, window: window)
    }

    private static func boxOnASheet(over root: UIViewController) -> UIView {
        let look = MobileLookChoice.remembered(.standard).over(MobileShellRouter.placeholder)
        let tokens = VoiceTokens.resolve(settings: look, dark: root.traitCollection.userInterfaceStyle == .dark)
        let page = UIViewController()
        page.view.backgroundColor = UIColor(tokens.room)
        let box = UITextField(frame: CGRect(x: 24, y: 48, width: 240, height: 44))
        box.placeholder = "A plain sheet"
        page.view.addSubview(box)
        var top = root
        while let above = top.presentedViewController { top = above }
        top.present(page, animated: false)
        return box
    }

    /// The first text box a person could tap: in the page's own tree, with its middle on the screen.
    private static func boxOnThePage(in view: UIView, of window: UIWindow) -> UIView? {
        guard !view.isHidden, view.alpha > 0 else { return nil }
        if view is UITextField || view is UITextView {
            let place = view.convert(view.bounds, to: window)
            return window.bounds.contains(CGPoint(x: place.midX, y: place.midY)) ? view : nil
        }
        for child in view.subviews {
            if let found = boxOnThePage(in: child, of: window) { return found }
        }
        return nil
    }

    private static func describe(_ box: UIView, onASheet: Bool, window: UIWindow) {
        guard let mark = MeasuringMark.standing, let plate = mark.rootViewController?.view.subviews.first?.frame else {
            MeasuringLog.shout("pose: the mark is not up")
            return
        }
        let others = (window.windowScene?.windows ?? []).filter { $0 !== mark }.map(\.windowLevel.rawValue).max() ?? 0
        let taken = mark.hitTest(CGPoint(x: plate.midX, y: plate.midY), with: nil) != nil
        MeasuringLog.say(
            "pose: \(onASheet ? "sheet" : "page"); keyboard \(Int(keyboardHeight)) pt high; the text box holds it "
                + "\(box.isFirstResponder); mark showing \(!mark.isHidden), at \(Int(plate.minX)),\(Int(plate.minY)) "
                + "\(Int(plate.width))x\(Int(plate.height)), level \(Int(mark.windowLevel.rawValue)) over \(Int(others)), "
                + "key window \(mark.isKeyWindow), takes a touch \(taken); the page's top inset "
                + "\(Int(window.safeAreaInsets.top))")
    }

    /// A simulator with a Mac's keyboard attached raises none of its own. The system's switch for that has no public
    /// name, which is one more reason this file is in no build for a phone.
    private static func putTheHardwareKeyboardAway() {
        typealias Setter = @convention(c) (Bool, Int32) -> Void
        let framework = "/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices"
        guard let handle = dlopen(framework, RTLD_NOW),
              let symbol = dlsym(handle, "GSEventSetHardwareKeyboardAttached")
        else {
            MeasuringLog.say("pose: the simulator's hardware keyboard could not be put away")
            return
        }
        unsafeBitCast(symbol, to: Setter.self)(false, 0)
    }
}

#endif
