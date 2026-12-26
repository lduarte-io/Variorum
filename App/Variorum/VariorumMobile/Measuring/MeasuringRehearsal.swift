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
//  · `-MeasuringDo <act>[,<act>…]` does what a finger would, in that order: `settings`,
//    `screen` (the Measuring screen, through Settings), `make`, `start`, `wait` (eight
//    seconds, for a picture), `open:<title>` (a note of the table's, without the
//    keyboard), `away` (waits until the app was put away and is back), `leave` (the page
//    on top), `export`, `reset` (without the screen's question). Each says how it ended,
//    in lines that begin "act 3, open:" with its place in the list; after one that was
//    refused or did not come to its end no other is done, and the last line of all
//    begins "acts:". No act opens Protection or presses anything;
//  · `-MeasuringLibraryStands` says that a library stands already. Where none does,
//    the app ends before it makes one. Where nothing else is asked for beside it, the
//    launch is a test runner's over the sitting's notes: once the shell is up and the
//    table names them, the runner is given the same word that `-MeasuringTyped` gives.
//
//  All of it but that ending waits for the shell, which a library that has just been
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
    nonisolated private static let doArgument = "-MeasuringDo"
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
        if let asked = arguments.firstIndex(of: doArgument) {
            await doTheActs(in: arguments.dropFirst(asked + 1).first ?? "")
        }
        if isForTheSittingsNotes(arguments) { await tellTheRunnerThatTheNotesStand() }
    }

    /// Whether the runner of these arguments waits to open notes that stand, and not one that the launch makes.
    nonisolated static func isForTheSittingsNotes(_ arguments: [String]) -> Bool {
        let others = [noteArgument, keyboardArgument, sheetArgument, stopArgument, typedArgument, doArgument]
        return arguments.contains(standsArgument) && !others.contains { arguments.contains($0) }
    }

    // MARK: The acts of a launch with no finger on the screen

    /// One act of `-MeasuringDo`. The title is the note's in the table, and `open`'s alone.
    nonisolated struct Asked: Equatable, Sendable {
        nonisolated enum Act: String, Sendable {
            case settings, screen, make, start, wait, open, away, leave, export, reset
        }
        let act: Act
        var title: String?
    }

    /// The argument's acts in their order, and what in it is none. A title may hold anything but a comma.
    nonisolated static func acts(in list: String) -> (acts: [Asked], strange: [String]) {
        var found: [Asked] = []
        var strange: [String] = []
        for word in list.split(separator: ",", omittingEmptySubsequences: false) {
            let parts = word.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            let title: String? = parts.count > 1 ? parts[1] : nil
            if let act = Asked.Act(rawValue: parts[0]), (act == .open) == (title != nil), title != "" {
                found.append(Asked(act: act, title: title))
            } else {
                strange.append(String(word))
            }
        }
        return (acts: found, strange: strange)
    }

    /// What only the shell can do, its pages being its own. It hands these over as it comes up (`MobileShellView`), and
    /// each reads which page is showing as it is called.
    struct ShellActs {
        let openSettings: @MainActor () -> Void
        /// Settings goes, with every sheet over it, and the book is pushed.
        let openBook: @MainActor (String) -> Void
        /// Without the keyboard.
        let openNote: @MainActor (String) -> Void
        /// Takes the page on top off. False where none stands over the root.
        let leaveTheTop: @MainActor () -> Bool
    }

    private static var shell: ShellActs?
    /// The Settings sheet's own, handed over as it comes up (`MobileSettingsView`): asks it for the Measuring screen.
    private static var askForTheScreen: (@MainActor () -> Void)?
    /// What a line of the act under way begins with. No two acts of a launch share it.
    private static var saying = ""

    nonisolated private static let asksForActs = ProcessInfo.processInfo.arguments.contains(doArgument)

    /// Kept in a launch that asks for acts and in no other: what is handed over holds the view's session, and a test
    /// runner's host puts up many shells.
    static func shellIsUp(_ acts: ShellActs) {
        if asksForActs { shell = acts }
    }

    static func settingsIsUp(_ ask: @escaping @MainActor () -> Void) {
        if asksForActs { askForTheScreen = ask }
    }

    /// A list with a word in it that is no act is not begun: done in part, it would pass for a turn that went wrong.
    private static func doTheActs(in list: String) async {
        let (asked, strange) = acts(in: list)
        if let word = strange.first {
            MeasuringLog.say("acts: none is called '\(word)', so nothing is done")
            return
        }
        MeasuringLog.say("acts: \(asked.count) asked for")
        guard await until(.seconds(30), { shell != nil }), let hands = shell else {
            MeasuringLog.say("acts: the shell did not come up in 30 seconds, so nothing is done")
            return
        }
        for (before, one) in asked.enumerated() {
            saying = "act \(before + 1), \(one.act.rawValue)"
            guard await carryOut(one, by: hands) else {
                MeasuringLog.say("acts: stopped at \(saying); not done after it: \(asked.count - before - 1)")
                return
            }
        }
        MeasuringLog.say("acts: all \(asked.count) done")
    }

    /// False where the act was refused or did not come to its end. Its own line has said so by then.
    private static func carryOut(_ one: Asked, by shell: ShellActs) async -> Bool {
        switch one.act {
        case .settings: return await openSettings(by: shell)
        case .screen: return await openTheScreen(by: shell)
        case .make: return await make()
        case .start: return await start(by: shell)
        case .wait: return await waitForAPicture()
        case .open: return await openTheNote(called: one.title ?? "", by: shell)
        case .away: return await waitForAnAbsence()
        case .leave: return await leave(by: shell)
        case .export: return export()
        case .reset: return await reset()
        }
    }

    private static func tell(_ words: String) { MeasuringLog.say("\(saying): \(words)") }

    // MARK: The sheets

    private static func openSettings(by shell: ShellActs) async -> Bool {
        guard await settingsStands(by: shell) else { return false }
        guard let list = sheets().first.flatMap({ longestList(in: $0.view) }) else {
            tell("Settings stands; no list was found in it to scroll")
            return true
        }
        let inset = list.adjustedContentInset
        let foot = max(-inset.top, list.contentSize.height + inset.bottom - list.bounds.height)
        list.setContentOffset(CGPoint(x: list.contentOffset.x, y: foot), animated: false)
        let isThere = await until(.seconds(2), looks: 5) { abs(list.contentOffset.y - foot) < 1 }
        tell(isThere ? "Settings stands, at its foot" : "Settings stands; its list did not stay at its foot")
        return true
    }

    /// Through Settings, as a finger goes, so that a picture is of what a person sees. The system can drop a sheet that is
    /// asked for while another is still coming up, so it is asked for once Settings stands.
    private static func openTheScreen(by shell: ShellActs) async -> Bool {
        guard await settingsStands(by: shell) else { return false }
        askForTheScreen?()
        let stands = await until(.seconds(10), looks: 5) { sheets().count > 1 && !aSheetMoves }
        tell(stands ? "the Measuring screen stands" : "the Measuring screen did not come up in 10 seconds")
        return stands
    }

    /// Opens Settings where no sheet stands. An earlier sheet's own asking is let go of first, so that the one waited for is
    /// this sheet's.
    private static func settingsStands(by shell: ShellActs) async -> Bool {
        if sheets().isEmpty {
            askForTheScreen = nil
            shell.openSettings()
        }
        let stands = await until(.seconds(10), looks: 5) {
            askForTheScreen != nil && !sheets().isEmpty && !aSheetMoves
        }
        if !stands { tell("Settings did not come up in 10 seconds") }
        return stands
    }

    /// The app's own window, not the message line's or the mark's: those stand at higher levels and are never key.
    private static var appWindow: UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.compactMap(\.keyWindow).first ?? scenes.flatMap(\.windows).first { $0.windowLevel == .normal }
    }

    /// What is presented over the shell, the lowest first.
    private static func sheets() -> [UIViewController] {
        var found: [UIViewController] = []
        while let next = (found.last ?? appWindow?.rootViewController)?.presentedViewController { found.append(next) }
        return found
    }

    private static var aSheetMoves: Bool {
        let standing = sheets()
        guard let top = standing.last else { return false }
        return top.viewIfLoaded?.window == nil || standing.contains { $0.isBeingPresented || $0.isBeingDismissed }
    }

    /// How many sheets stand once a second has passed in which none came, went or moved, and after about five seconds in
    /// any case.
    private static func sheetsOnceNothingMoves() async -> Int {
        var last = sheets().count
        var stillLooks = 0
        for _ in 0..<50 {
            if stillLooks == 10 { break }
            try? await Task.sleep(for: .milliseconds(100))
            let now = sheets().count
            stillLooks = now == last && !aSheetMoves ? stillLooks + 1 : 0
            last = now
        }
        return last
    }

    private static func longestList(in view: UIView) -> UIScrollView? {
        var longest = view as? UIScrollView
        for child in view.subviews {
            guard let found = longestList(in: child) else { continue }
            if found.contentSize.height > longest?.contentSize.height ?? 0 { longest = found }
        }
        return longest
    }

    // MARK: The sitting's own acts

    /// It comes a moment after the shell, once what the launch had to read of the library is read.
    private static func theSitting() async -> MeasuringSitting? {
        guard await until(.seconds(30), { MeasuringSittings.app.current != nil }) else {
            tell("no sitting came in 30 seconds")
            return nil
        }
        return MeasuringSittings.app.current
    }

    /// Why a making or a Reset was refused stands in the sitting's own line, by its domain and its number: the sentence
    /// that the answer carries is for a person.
    private static func make() async -> Bool {
        guard let sitting = await theSitting() else { return false }
        let stoodAlready = MeasuringRecord.shared.table.state == .ready
        let watch = MakingWatch(of: sitting)
        watch.look()
        let answer = await sitting.make()
        watch.stop()
        let took = seconds(since: watch.began)
        switch answer {
        case .ready:
            tell(stoodAlready
                ? "ended · the notes stood already, none was made"
                : "ended · \(MeasuringRecord.shared.table.notes.count) notes stand · \(took)")
            return true
        case .failed:
            tell("refused · \(took)")
            return false
        default:
            tell("ended before the notes were made · \(took)")
            return false
        }
    }

    /// Says each step of a making as the sitting comes to it.
    @MainActor
    private final class MakingWatch {
        let began = ContinuousClock.now
        private let sitting: MeasuringSitting
        private var last: MeasuringProgress
        private var isOver = false

        init(of sitting: MeasuringSitting) {
            self.sitting = sitting
            last = sitting.progress
        }

        /// The change callback runs before the change lands, so the next look hops onto the main actor and runs after it.
        func look() {
            guard !isOver else { return }
            let now = withObservationTracking {
                sitting.progress
            } onChange: {
                Task { @MainActor in self.look() }
            }
            guard now != last else { return }
            last = now
            // A refusal is the answer's to say, and carries a sentence.
            if case .failed = now { return }
            MeasuringRehearsal.tell("at \(now) · \(MeasuringRehearsal.seconds(since: began))")
        }

        /// What was not told yet is told, and nothing after it.
        func stop() {
            look()
            isOver = true
        }
    }

    /// The sitting's act and not the screen's row, which waits for the fence's check: so the line says whether that had
    /// passed. A sheet that is left standing over the book is a fault of the screen's, and nothing is done over it.
    private static func start(by shell: ShellActs) async -> Bool {
        guard let sitting = await theSitting() else { return false }
        let fence = MeasuringFence.launchCheckPassed
            ? "the fence's check had passed" : "THE FENCE'S CHECK HAD NOT PASSED"
        switch await sitting.startRecording() {
        case .refused(let why):
            tell("refused · \(why) · \(fence)")
            return false
        case .recording(let book):
            shell.openBook(book)
            let standing = await sheetsOnceNothingMoves()
            tell("recording, the book is opened; sheets standing \(standing) · \(fence)")
            return standing == 0
        }
    }

    private static func reset() async -> Bool {
        guard let sitting = await theSitting() else { return false }
        func words(_ kept: String?) -> String { kept.map { "kept as \($0)" } ?? "there was no record to keep" }
        switch await sitting.reset() {
        case .done(let notesStood, let kept):
            tell("ended · the table named \(notesStood ? "a" : "no") book as it began · \(words(kept))")
            return true
        case .tableUnreadable(let kept):
            tell("ended · the table could not be read, so no note was taken away · \(words(kept))")
            return true
        case .refused:
            tell("refused")
            return false
        }
    }

    private static func export() -> Bool {
        do {
            let files = try MeasuringRecord.shared.exportFiles()
            for file in files { tell("\(file.url.lastPathComponent) · \(file.bytes) bytes") }
            tell("ended · files \(files.count)" + (files.isEmpty ? ", there is nothing to hand over" : ""))
            return true
        } catch {
            tell("refused · \(MeasuringLog.reason(of: error))")
            return false
        }
    }

    // MARK: The pages

    /// Ends once the note's words stand on the page and, where it is recorded, the reading of its rows that belongs to the
    /// opening is in the record's file.
    private static func openTheNote(called title: String, by shell: ShellActs) async -> Bool {
        let table = MeasuringRecord.shared.table
        guard table.state == .ready, let note = table.notes.first(where: { $0.title == title }) else {
            tell("refused · a table that is ready names no note '\(title)'")
            return false
        }
        let id = note.id
        let before = await recordLength()
        shell.openNote(id)
        guard await until(.seconds(30), { editorOnTop()?.editorModel?.postID == id && editorOnTop()?.hasText == true })
        else {
            tell("'\(title)' did not come up in 30 seconds")
            return false
        }
        guard let visit = editorOnTop()?.editorModel?.measuring?.number else {
            tell("'\(title)' stands · not recorded")
            return true
        }
        let isRead = await until(.seconds(30)) {
            await isWritten(.opening(editorHasRead: true), of: visit, past: before)
        }
        let opening = isRead ? "its opening is read" : "its opening was not read in 30 seconds"
        tell("'\(title)' stands · visit \(visit), \(opening)")
        return isRead
    }

    /// The visit's last line in the file is the reading of its rows once the leaving's savepoint has landed.
    private static func leave(by shell: ShellActs) async -> Bool {
        let visit = editorOnTop()?.editorModel?.measuring?.number
        let before = await recordLength()
        guard shell.leaveTheTop() else {
            tell("refused · no page stands over the root")
            return false
        }
        guard let visit else {
            // There is no line to wait for: time for the page to be gone from the screen.
            try? await Task.sleep(for: .seconds(1))
            tell("the page is off · no visit was open")
            return true
        }
        let hasEnded = await until(.seconds(30)) { await isWritten(.left, of: visit, past: before) }
        let lastLine = hasEnded ? "is written" : "was not written in 30 seconds"
        tell("the page is off · visit \(visit)'s last line \(lastLine)")
        return hasEnded
    }

    private static func editorOnTop() -> MobileEditorTextView? { appWindow.flatMap { editor(in: $0) } }

    private static func editor(in view: UIView) -> MobileEditorTextView? {
        if let page = view as? MobileEditorTextView { return page }
        for child in view.subviews.reversed() {
            if let found = editor(in: child) { return found }
        }
        return nil
    }

    /// How long the record's file is, everything appended so far in it. A visit's number begins again with each launch, so
    /// an act looks for a visit's line only past what stood there as it began.
    private static func recordLength() async -> Int {
        let file = MeasuringRecord.shared.file
        return await Task.detached { ((try? file.contents()) ?? "").utf8.count }.value
    }

    /// Whether a reading of this moment stands in the file, answered. One that waits for the app's return has a line of the
    /// same words that says so, and is not it.
    private static func isWritten(_ moment: MeasuringRowsMoment, of visit: Int, past before: Int) async -> Bool {
        let file = MeasuringRecord.shared.file
        let words = moment.words(visit: visit)
        return await Task.detached {
            let text = (try? file.contents()) ?? ""
            let added = String(decoding: text.utf8.dropFirst(before), as: UTF8.self)
            return added.split(separator: "\n").contains { $0.contains(words) && $0.contains(" · answered ") }
        }.value
    }

    // MARK: Waiting

    private static func waitForAPicture() async -> Bool {
        tell("began, 8 seconds")
        try? await Task.sleep(for: .seconds(8))
        tell("ended")
        return true
    }

    private static var leftAt: ContinuousClock.Instant?
    private static var cameBack = false

    /// The scene's two notices, as the record hears them. The line of the leaving is said inside its notice, since iOS may
    /// stop the process soon after it. The leaving has sixty seconds to come; an absence that did not happen is this act's
    /// answer and not a refusal, so the acts after it are done. The return is waited for without an end, because the time
    /// of a process that iOS has stopped says nothing.
    private static func waitForAnAbsence() async -> Bool {
        leftAt = nil
        cameBack = false
        let notices = NotificationCenter.default
        // UIKit posts both on the main thread, and with no queue an observer runs on the posting thread.
        let ears: [any NSObjectProtocol] = [
            notices.addObserver(forName: UIScene.didEnterBackgroundNotification, object: nil, queue: nil) { _ in
                MainActor.assumeIsolated {
                    leftAt = ContinuousClock.now
                    tell("the app has left the screen")
                }
            },
            notices.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: nil) { _ in
                MainActor.assumeIsolated { if leftAt != nil { cameBack = true } }
            },
        ]
        defer { for ear in ears { notices.removeObserver(ear) } }
        tell("waiting for the app to leave the screen")
        guard await until(.seconds(60), { leftAt != nil }), let left = leftAt else {
            tell("it did not happen in 60 seconds")
            return true
        }
        while !cameBack { try? await Task.sleep(for: .milliseconds(100)) }
        tell("the app is back · \(seconds(since: left)) away")
        return true
    }

    /// Looks ten times a second until `isSo` has been true for so many looks on end. False where the time ran out first.
    private static func until(
        _ most: Duration, looks: Int = 1, _ isSo: @MainActor () async -> Bool
    ) async -> Bool {
        let end = ContinuousClock.now + most
        var onEnd = 0
        while true {
            onEnd = await isSo() ? onEnd + 1 : 0
            if onEnd >= looks { return true }
            guard ContinuousClock.now < end else { return false }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }

    private static func seconds(since began: ContinuousClock.Instant) -> String {
        let passed: Double = (ContinuousClock.now - began) / Duration.seconds(1)
        return String(format: "%.1f s", passed)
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
        "The boat leaves", "A blue door stands open", "Rain fell on the roof",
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

    /// The runner reads no screen before it hears this, and a note opened before the table is read would go unrecorded.
    /// Without notes that stand it hears nothing, and stops.
    private static func tellTheRunnerThatTheNotesStand() async {
        putTheHardwareKeyboardAway()
        guard await until(.seconds(30), { MeasuringSittings.app.current != nil }) else {
            MeasuringLog.say("runner: no sitting came in 30 seconds, so it is not told to begin")
            return
        }
        let table = MeasuringRecord.shared.table
        guard table.state == .ready else {
            MeasuringLog.say("runner: the table names no notes that stand, so it is not told to begin")
            return
        }
        MeasuringLog.say(
            "runner: \(table.notes.count) notes stand; the edit trace is armed \(MobileEditTrace.isArmed); Record is on "
                + "\(MeasuringRecord.shared.isOn)")
        notify_post(readyWord)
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
