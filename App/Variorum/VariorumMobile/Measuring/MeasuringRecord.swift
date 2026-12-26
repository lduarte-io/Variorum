//
//  MeasuringRecord.swift
//  VariorumMobile
//
//  VM-297 — THE RECORD: WHETHER IT IS ON, WHICH NOTES IT IS OF, AND WHO WRITES IT.
//  This file is compiled into the measuring build only (`MEASURING_BUILD`, the
//  phone target's Debug configuration on the measuring branch).
//
//  · RECORD is a stored switch of this app's own: off at install, and then as it
//    was left, across a relaunch (D-10, B-6). It takes effect at the next opening
//    of a note.
//  · THE SEEDED NOTES are the ones this build made and may write about: those of the
//    table on the disk (`MeasuringTable`), and in a rehearsal those a launch adds by
//    hand, which stay in memory. A note that is among neither gets no recorder and no
//    listener, and nothing of it is written.
//  · THE RECORDER of one opening (`MeasuringRecorder`) is made here and held by that
//    note's editor.
//
//  In a test runner's host the app's own record has an empty table, so no editor of
//  a suite's is recorded; a suite that wants one binds a record of its own.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P1, P2 and P8.)
//

#if MEASURING_BUILD

import Dependencies
import UIKit
import VariorumCore

/// A note this build made, and what for.
nonisolated struct MeasuringSeededNote: Codable, Equatable, Sendable {
    /// The row it serves, as the sitting names it: "1c · 3".
    let row: String
    /// The word that tells this copy from the others.
    let marker: String
    /// The probe it was made for, by its name; nil for none.
    var probe: String?
    var cue: MeasuringCue?
    var change: MeasuringSmallChange?
    /// The one more copy of its row that stands ready for a pass that does not count.
    var isSpare = false
}

/// Whether a visit's note has its probe armed: Record is on, the probe's own switch is on, and the note was made for it.
nonisolated enum MeasuringArming: Equatable, Sendable {
    case armed(MeasuringProbe)
    /// Made for it, and its switch is off.
    case switchIsOff(MeasuringProbe)
    case madeForNone

    var words: String {
        switch self {
        case .armed(let probe): "armed: \(probe.rawValue)"
        case .switchIsOff(let probe): "made for \(probe.rawValue), its switch is off"
        case .madeForNone: "armed: no probe"
        }
    }
}

/// "Is this note seeded, and for what?" Filled at the launch from the table on the disk, and by a making as it ends.
@MainActor
struct MeasuringSeeds {
    private(set) var notes: [String: MeasuringSeededNote] = [:]

    subscript(postID: String) -> MeasuringSeededNote? { notes[postID] }

    mutating func add(_ note: MeasuringSeededNote, postID: String) { notes[postID] = note }
    mutating func remove(postID: String) { notes[postID] = nil }
    mutating func removeAll() { notes = [:] }
}

@MainActor
final class MeasuringRecord {
    /// The app's own.
    static let shared = MeasuringRecord(
        defaults: .standard,
        file: MeasuringRecordFile(url: FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("measuring-record.txt")),
        tableFile: MeasuringTableFile(url: URL.applicationSupportDirectory
            .appendingPathComponent("Measuring/seeded-notes.json")),
        mark: { MeasuringMark.read($0) })

    /// TESTS ONLY, never bound in the app: a suite's own record, seen by its task and by nothing running beside it.
    @TaskLocal static var inATest: MeasuringRecord?

    static var current: MeasuringRecord { inATest ?? shared }

    /// What is listened to beside the replacements. Each is a call of a system object's that this build hears, so each
    /// has its own test that hearing it changes nothing (`MeasuringRecorderTests`).
    struct Hearing: Equatable {
        /// The storage's calls that write attributes: how the editor's own writes are counted.
        var attributeWrites = true
        /// The text view's three calls about marked text. Without them the names of the attributes a replacement wears
        /// are kept instead.
        var marks = true
    }

    /// One for every record: a screen draws its button in no suite's task, and from its own editor's recorder.
    static let visitsWithTheButton = MeasuringVisitsWithTheButton()

    var seeds = MeasuringSeeds()
    /// The table as the disk has it: read at the launch, and changed only together with the file (`keep`).
    private(set) var table = MeasuringTable()
    /// The launch found the table's file and could not read it: so until a table is next kept.
    private(set) var tableIsUnreadable = false
    private let tableFile: MeasuringTableFile
    let file: MeasuringRecordFile
    let hearing: Hearing
    let clock: @Sendable () -> UInt64
    /// The trace on the library's writer: one for all visits, since the connection takes one.
    let writer: MeasuringWriter
    /// The third probe's hold on that writer: one for all visits, and one at a time.
    let hold: MeasuringHold
    let calendar: () -> Date
    /// What a text view tells of its input language: a value here, so that a test can say when it is told.
    let inputLanguage: @MainActor (UITextView) -> String?
    /// How a visit waits for a stretch of time to pass: a value here, so that a test can say when it is over.
    let sleep: @Sendable (Duration) async throws -> Void
    /// Where the notices of the scene, the keyboard and the page are heard: the app's own center, or a test's.
    let notices: NotificationCenter
    private let defaults: UserDefaults
    /// What is told each word the mark on the screen is to read: the app's own mark, or a test.
    private let mark: @MainActor (MeasuringMarkWord) -> Void
    private var awayEar: MeasuringAwayEar?
    private var visits = 0
    private var headerIsWritten = false
    private var background: (any NSObjectProtocol)?

    private struct Open {
        weak var recorder: MeasuringRecorder?
        /// Whose editor holds the recorder.
        weak var model: MobileEditorViewModel?
    }
    private var open: [Open] = []

    private struct Reader {
        weak var rows: MeasuringRowsReader?
    }
    /// What reads the rows for each visit, the ended ones too for as long as a reading of theirs is under way or to come.
    private var readers: [Reader] = []

    private struct Unrecorded {
        weak var model: MobileEditorViewModel?
        let note: MeasuringSeededNote
    }
    /// Seeded notes that were opened while Record was off.
    private var unrecorded: [Unrecorded] = []

    /// `tableFile`: beside the record's own file where none is named, so a record of a test's never meets the app's.
    init(
        defaults: UserDefaults, file: MeasuringRecordFile, tableFile: MeasuringTableFile? = nil,
        hearing: Hearing = Hearing(),
        clock: @escaping @Sendable () -> UInt64 = MeasuringClock.now, calendar: @escaping () -> Date = { Date() },
        inputLanguage: @escaping @MainActor (UITextView) -> String? = MeasuringRecord.inputLanguage(of:),
        sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        holdTimes: MeasuringHoldTimes = MeasuringHoldTimes(),
        notices: NotificationCenter = .default, mark: @escaping @MainActor (MeasuringMarkWord) -> Void = { _ in }
    ) {
        self.defaults = defaults
        self.file = file
        self.tableFile = tableFile ?? MeasuringTableFile(
            url: file.url.deletingLastPathComponent().appendingPathComponent("seeded-notes.json"))
        self.hearing = hearing
        self.clock = clock
        writer = MeasuringWriter(clock: clock)
        hold = MeasuringHold(times: holdTimes, clock: clock)
        self.calendar = calendar
        self.inputLanguage = inputLanguage
        self.sleep = sleep
        self.notices = notices
        self.mark = mark
    }

    /// The language of the input mode iOS gives the view; nil when it gives none.
    static func inputLanguage(of view: UITextView) -> String? { view.textInputMode?.primaryLanguage }

    // MARK: Record

    static let recordKey = "VariorumMeasuringRecord"

    /// A launch argument of the same name (`-VariorumMeasuringRecord YES`) stands over the stored answer for that launch.
    var isOn: Bool {
        get { defaults.bool(forKey: Self.recordKey) }
        set {
            let was = isOn
            defaults.set(newValue, forKey: Self.recordKey)
            // The header a making brings says "Record off". The visits from the switch on stand under one that says "on",
            // whoever turned it. What counts is the answer that is read: where a launch argument stands over the switch,
            // it is the same afterwards and nothing is owed.
            if isOn != was { oweTheHeader() }
            tellTheMark()
            if was, !isOn { hold.letGo(because: .recordWentOff) }
            guard newValue else { return }
            for one in unrecorded where one.model?.textView?.window != nil {
                writeHeader()
                file.append(MeasuringRecordEntry(at: nil, event: .lines(
                    ["== row \(one.note.row) · marker \(one.note.marker) · opened before Record was on: nothing of it is here =="])))
            }
            unrecorded = []
        }
    }

    // MARK: The mark on the screen

    /// The last visit that began with its listener on, and the last that ended without one, by their numbers.
    private var lastThatListened = 0
    private var lastThatDidNot = 0
    /// The cue that stands, or is to stand from the main thread's next turn, and the visit whose it is: a leaving can end
    /// after the next note is open.
    private var cue: (word: MeasuringMarkWord, visit: Int)?
    /// What the mark was last told; nil before the first time.
    private var toldTheMark: MeasuringMarkWord?

    /// Tells the mark what it is to read, where that is another word than it was last told: asked as Record changes, as a
    /// visit begins and as one ends, after a cue has come or gone, as a pass turns out not to count, and once at the launch,
    /// which may find Record on. A cue's word and the spare's stand over "Recording" alone.
    func tellTheMark() {
        let word = wordOfTheMark
        guard word != toldTheMark else { return }
        toldTheMark = word
        mark(word)
    }

    private var wordOfTheMark: MeasuringMarkWord {
        if !isOn { return .build }
        if lastThatDidNot > lastThatListened { return .notListening }
        if let cue { return cue.word }
        return spareIsDueFor != nil && !open.contains(where: { $0.recorder != nil }) ? .spare : .recording
    }

    /// The note whose last pass does not count and that has a spare, by its id in the library: from its verdict until a note
    /// other than it is opened. The mark says so while no note is open. Kept in memory alone.
    private var spareIsDueFor: String?

    /// A visit's cue. The mark is told on the main thread's NEXT turn, so that the hook this comes from only asks and the
    /// editor's own work of the same moment is done first. `told`: what the mark then reads, which is another word where
    /// one stands before a cue's, or where the cue is over already.
    func show(_ word: MeasuringMarkWord, for visit: Int, told: @escaping @MainActor (MeasuringMarkWord) -> Void) {
        cue = (word, visit)
        Task {
            tellTheMark()
            told(wordOfTheMark)
        }
    }

    /// The visit's cue is over, if one stands. Asked at every key, where it is one comparison; what is written is written
    /// on the next turn here too.
    func takeDownTheCue(of visit: Int) {
        guard cue?.visit == visit else { return }
        cue = nil
        Task { tellTheMark() }
    }

    // MARK: The probes' switches

    /// Each is stored beside Record's under a key of its own: off at install, and then as it was left, across a relaunch.
    func switchIsOn(_ probe: MeasuringProbe) -> Bool { defaults.bool(forKey: probe.switchKey) }

    /// The header names each switch, so one is owed by the rule `isOn` has: where the answer that is read has changed.
    func turn(_ probe: MeasuringProbe, on isOn: Bool) {
        let was = switchIsOn(probe)
        defaults.set(isOn, forKey: probe.switchKey)
        if switchIsOn(probe) != was { oweTheHeader() }
    }

    /// Asked once for a visit, as it begins, which is only while Record is on. Whatever a probe does goes by the visit's
    /// answer (`MeasuringRecorder.arming`): nothing that acts asks a switch.
    func arming(of note: MeasuringSeededNote) -> MeasuringArming {
        guard let probe = note.probe.flatMap(MeasuringProbe.init(rawValue:)) else { return .madeForNone }
        return switchIsOn(probe) ? .armed(probe) : .switchIsOff(probe)
    }

    /// Record and the three probes' switches. Record comes last: where a note stands open it writes the header at once, and
    /// that header is to name all four as this act leaves them.
    func turnAll(on isOn: Bool) {
        for probe in MeasuringProbe.allCases { turn(probe, on: isOn) }
        self.isOn = isOn
    }

    // MARK: The table

    /// Once, at the launch, before a note can be opened. Only a book that was made whole is recorded: of one that was being
    /// made or taken away as the app ended, nothing is.
    func readTheTable() {
        switch tableFile.read() {
        case .missing:
            MeasuringLog.say("table: none, so no note is recorded")
        case .unreadable:
            tableIsUnreadable = true
            MeasuringLog.say("table: THE FILE IS THERE AND CANNOT BE READ, so no note is recorded")
        case .table(let found):
            take(found)
            MeasuringLog.say("table: \(found.notes.count) notes, \(found.state.rawValue)")
        }
    }

    /// The disk first, then the memory: where the disk refuses, both are as they were.
    func keep(_ changed: MeasuringTable) throws {
        try tableFile.write(changed)
        take(changed)
    }

    private func take(_ changed: MeasuringTable) {
        for note in table.notes { seeds.remove(postID: note.id) }
        table = changed
        tableIsUnreadable = false
        guard changed.state == .ready else { return }
        for note in changed.notes { seeds.add(MeasuringSeededNote(note), postID: note.id) }
    }

    // MARK: A launch

    /// Called once in the app's own process, at its start: what is pending is written as the app leaves the screen.
    func watchTheAppLeave() {
        guard background == nil else { return }
        background = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil
        ) { [file] _ in file.flush(waiting: true) }
    }

    /// The header, asked for ahead of what is to stand under it: at a launch that finds Record on, as a making writes, and
    /// as an opening is recorded. It is written once, until another is owed (`oweTheHeader`).
    func writeHeader() {
        guard !headerIsWritten else { return }
        headerIsWritten = true
        file.append(MeasuringRecordEntry(at: nil, event: .lines(MeasuringHeader.lines(record: self))))
    }

    /// The header is written again before the next thing that is recorded: a switch it names has changed, or the file it
    /// stands in is another by then. However many change before that, one header is owed.
    private func oweTheHeader() { headerIsWritten = false }

    // MARK: A visit

    /// The recorder of this opening of the note, or nil: Record is off, or the build did not seed the note.
    func begin(for model: MobileEditorViewModel, in textView: MobileEditorTextView) -> MeasuringRecorder? {
        model.measuring?.end(why: "the note was given another page")
        // Any note takes the word away, whether or not this build made it and whether or not Record is on.
        if let due = spareIsDueFor, due != model.postID {
            spareIsDueFor = nil
            tellTheMark()
        }
        guard let note = seeds[model.postID] else { return nil }
        guard isOn else {
            unrecorded.removeAll { $0.model == nil || $0.model === model }
            unrecorded.append(Unrecorded(model: model, note: note))
            return nil
        }
        writeHeader()
        if awayEar == nil {
            awayEar = MeasuringAwayEar(on: notices) { [weak self] move, scene in self?.appMoved(move, scene) }
        }
        visits += 1
        let recorder = MeasuringRecorder(of: model, in: textView, note: note, visit: visits, record: self)
        if recorder.isListening { lastThatListened = visits }
        open.removeAll { $0.recorder == nil }
        open.append(Open(recorder: recorder, model: model))
        tellTheMark()
        // The app installs its library as the ambient one before any screen of it exists, and a suite binds its own.
        @Dependency(\.database) var database
        writer.visitOpened(on: database) { [weak recorder] standing in recorder?.writerTold(standing) }
        recorder.readTheRows(of: database)
        if let standing = hold.standing { recorder.opensInside(standing) }
        if recorder.arming == .armed(.heldWriter) {
            let held = MeasuringHeldVisit(
                visits, of: note, post: model.postID, opened: recorder.opened, on: writer
            ) { [weak self] in self?.judge($0) }
            heldVisits.append(held)
            recorder.heldVisit = held
        }
        readers.removeAll { $0.rows == nil }
        readers.append(Reader(rows: recorder.rows))
        if recorder.hasTheButton { Self.visitsWithTheButton.oneBeganOrEnded() }
        return recorder
    }

    func ended(_ recorder: MeasuringRecorder) {
        let wasOpen = !open.isEmpty
        open.removeAll { $0.recorder == nil || $0.recorder === recorder }
        if wasOpen, open.isEmpty { writer.lastVisitEnded() }
        if recorder.arming == .armed(.smallChange) { Self.visitsWithTheButton.oneBeganOrEnded() }
        if !recorder.isListening { lastThatDidNot = max(lastThatDidNot, recorder.number) }
        tellTheMark()
    }

    /// Ends every open visit, takes its recorder off its editor, and waits until all that the visits have asked of the
    /// library is written. A page shown meanwhile begins a visit, which is ended in its turn: on return none is open, and
    /// nothing is still to come that would write into the file.
    func endEveryVisit(why: String) async {
        // The notes go, and their spares with them: nothing says to do one, now or as a verdict comes in here.
        isEndingEveryVisit = true
        defer { isEndingEveryVisit = false }
        spareIsDueFor = nil
        tellTheMark()
        while !open.isEmpty || !readers.isEmpty {
            hold.letGo(because: .theNotesAreReset)
            for one in open {
                one.recorder?.end(why: why)
                // An editor that goes on being used would tell its recorder more, under a visit that is over.
                if let model = one.model, model.measuring === one.recorder { model.measuring = nil }
            }
            open = []
            let asked = readers.compactMap(\.rows)
            readers = []
            let before = Self.left.count
            Self.left.removeAll { one in asked.contains { $0 === one.rows } }
            if Self.left.count < before {
                file.append(MeasuringRecordEntry(at: nil, event: .lines(
                    ["== a note was still being left as its visits were closed: its rows after the leaving are not here =="])))
            }
            // The readings that waited for the writer's release are asked for as the hold is told to be over.
            await hold.hasComeBack()
            for rows in asked { await rows.allAnswered() }
        }
        // One that waited for the app's return has said so in the file, and is not asked for any more.
        owing = []
        // What a visit asked for and has not landed by now is not waited for, and its landing writes nothing later.
        for one in heldVisits { close(one) }
    }

    private var isEndingEveryVisit = false

    /// The record so far is kept beside the next one, which begins with a header of its own. Answers the name it is kept
    /// under; nil where there was no record. An export that stands is of the record so far, so it goes, and goes first:
    /// where it cannot, nothing has moved.
    func beginAnotherFile() throws -> String? {
        if FileManager.default.fileExists(atPath: exportURL.path) { try FileManager.default.removeItem(at: exportURL) }
        let kept = try file.putAside()
        oweTheHeader()
        unrecorded = []
        return kept?.lastPathComponent
    }

    // MARK: The rows after a leaving

    private struct Left {
        weak var model: MobileEditorViewModel?
        let rows: MeasuringRowsReader
    }
    /// Visits ended by a leaving whose last act, the quiet savepoint, is still to come. Every record's together: a screen's
    /// leaving runs in no suite's task, and the reader knows its own record.
    private static var left: [Left] = []

    static func leavingEnds(of model: MobileEditorViewModel, _ rows: MeasuringRowsReader) {
        left.removeAll { $0.model == nil }
        left.append(Left(model: model, rows: rows))
    }

    /// The leaving's work is done, its savepoint included: what the library then holds is read for the visit that was
    /// left. Nothing where the note was not recorded, or its page was shown again before the visit ended.
    static func leavingIsDone(of model: MobileEditorViewModel) {
        guard let at = left.firstIndex(where: { $0.model === model }) else { return }
        left.remove(at: at).rows.read(.left)
    }

    // MARK: The library asked for nothing

    /// Why nothing is asked of the library just now, the trace's own orders included; nil where it may be asked. A held
    /// writer lets go as the app leaves the screen, so where both stand it is the app's return that is waited for.
    var quiet: MeasuringQuiet? { isAway ? .away : hold.standing != nil ? .heldWriter : nil }

    /// Readers with a reading that waits, their visits ended or not.
    private var owing: [MeasuringRowsReader] = []

    /// One of the two has ended. What fell due goes on, unless the other still stands.
    private func goOnAsking(after ended: MeasuringQuiet) {
        guard quiet == nil else { return }
        writer.releaseOrders()
        let due = owing
        owing = []
        for rows in due { rows.goOn(after: ended) }
    }

    // MARK: The held writer

    /// A visit whose note has the third probe armed asks for its hold. The line says what became of the asking, and from
    /// it to the release nothing of this build's is asked of the library.
    func holdTheWriter(of database: AppDatabase, for visit: Int, opened: UInt64, milliseconds: Int) {
        func say(_ said: MeasuringHoldSaid, at time: UInt64) {
            file.append(MeasuringRecordEntry(at: time - opened, event: .hold(said)))
        }
        if let standing = hold.standing {
            say(.notAsked(visit: visit, .oneStands(visit: standing.visit)), at: clock())
        } else if !isOnTheScreen {
            say(.notAsked(visit: visit, .theAppIsOffTheScreen), at: clock())
        } else if !isOn {
            say(.notAsked(visit: visit, .recordIsOff), at: clock())
        } else {
            writer.holdOrders()
            let held = hold.ask(for: visit, opened: opened, on: database, milliseconds: milliseconds) { [weak self] in
                self?.holdIsOver($0)
            }
            if let held { say(.asked(held), at: held.asked) }
        }
    }

    /// The writer is free again, or it could not be entered. Its visit can be over by now, and another one open.
    private func holdIsOver(_ held: MeasuringHeld) {
        file.append(MeasuringRecordEntry(at: (held.returned ?? held.asked) - held.opened, event: .hold(.isOver(held))))
        for visit in open.compactMap(\.recorder) {
            visit.anotherHoldIsOver(held)
            // Which notes wait for a release is the table's to say (`MeasuringCue.waits`).
            if visit.number == held.visit, held.lettingGo != nil { visit.cue(.writerLetGo) }
        }
        for one in heldVisits where one.number == held.visit { judge(one) }
        goOnAsking(after: .heldWriter)
        writeIfAway()
    }

    /// The visits with the third probe armed whose verdict is still to come, over or not.
    private var heldVisits: [MeasuringHeldVisit] = []

    /// Asked as the hold is over, as what was to wait lands and as the visit ends: whichever comes last writes it.
    private func judge(_ one: MeasuringHeldVisit) {
        guard one.isDue(itsHoldStands: hold.standing?.visit == one.number) else { return }
        close(one)
    }

    /// Writes the verdict, once.
    private func close(_ one: MeasuringHeldVisit) {
        guard let at = heldVisits.firstIndex(where: { $0 === one }) else { return }
        heldVisits.remove(at: at)
        let verdict = one.verdict(against: hold.of(visit: one.number))
        file.append(MeasuringRecordEntry(at: clock() - one.opened, event: .verdict(verdict)))
        writeIfAway()
        guard !verdict.spoiled.isEmpty, !one.isSpare, !isEndingEveryVisit else { return }
        spareIsDueFor = one.post
        tellTheMark()
    }

    // MARK: The app put away

    /// Whether the app is put away, from iOS's word that it is to its word that it is coming back.
    private(set) var isAway = false
    /// From iOS's word that the app is about to leave the screen, which can come without a putting away, to its word that
    /// the app is back.
    private var isOnTheScreen = true

    func owes(_ rows: MeasuringRowsReader) {
        if !owing.contains(where: { $0 === rows }) { owing.append(rows) }
    }

    func writeIfAway() { if isAway { file.flush(waiting: true) } }

    /// A notice of the scene's; `scene` is nil where the notice is the whole app's.
    private func appMoved(_ move: MeasuringAppMove, _ scene: UIScene?) {
        let visits = open.compactMap(\.recorder)
        let concerned = visits.filter { visit in scene.map { visit.isShown(in: $0) } ?? true }
        // With no note open there is no page to ask whose scene it is, and the phone has one.
        guard visits.isEmpty || !concerned.isEmpty else { return }
        for visit in concerned { visit.appMoved(move) }
        switch move {
        case .leavingTheScreen:
            isOnTheScreen = false
            hold.letGo(because: .theAppLeavesTheScreen)
        case .putAway:
            isAway = true
            writer.holdOrders()
        case .comingBack:
            isAway = false
            goOnAsking(after: .away)
        case .back: isOnTheScreen = true
        case .filesGoOutOfReach: break
        }
        if !concerned.isEmpty { file.flush(waiting: isAway) }
    }

    // MARK: Each save

    private var saves = 0

    /// The open visits whose editor holds this very coordinator. One as a rule; two while a leaving still lands as its
    /// note is opened again.
    private func followers(of coordinator: AutosaveCoordinator) -> [MeasuringRecorder] {
        guard !open.isEmpty else { return [] }
        return open.compactMap(\.recorder).filter { $0.records(into: coordinator) }
    }

    /// The coordinator's half-second clock has run out, before the flush it asks for: the batch that flush takes is the
    /// next one it counts.
    func pauseRanOut(in coordinator: AutosaveCoordinator) {
        guard !coordinator.pending.isEmpty else { return }
        for visit in followers(of: coordinator) {
            visit.pauseRanOut(batch: coordinator.flushCount + 1, takes: coordinator.pending.count)
        }
    }

    /// One take of the coordinator's batch is about to go to the library. nil when no open visit is of its note.
    func saveAsked(
        by coordinator: AutosaveCoordinator, take: String, _ entry: AutosaveCoordinator.Pending
    ) -> MeasuringLibraryAsk? {
        let visits = followers(of: coordinator)
        guard !visits.isEmpty else { return nil }
        saves += 1
        let number = saves
        let reason = MeasuringSaveReason.of(
            batch: coordinator.flushCount, pause: visits.compactMap(\.pauseBatch).max(),
            isLeaving: visits.contains { $0.isBeingLeft }, isAway: isAway)
        for visit in visits {
            visit.saveAsked(number, take: take, entry, reason: reason, sharedBy: visits.map(\.number))
        }
        // Held weakly: a page that goes meanwhile closes its visit then, not when the library has answered.
        let held = visits.map { Open(recorder: $0, model: nil) }
        return MeasuringLibraryAsk(on: writer, transactions: 1) { refusal, times in
            for one in held { one.recorder?.saveEnded(number, take: take, refusal: refusal, times) }
        }
    }

    // MARK: A stop

    /// Writes a stop into the visit it stands in, before the stop is passed: the one that is answering a question or a
    /// report, else every open one, since the stop's handler is not told whose it is.
    func stopped(_ kind: MeasuringStopped.Kind, at place: String) {
        let recorders = open.compactMap(\.recorder)
        let answering = recorders.filter(\.isAnswering)
        for recorder in answering.isEmpty ? recorders : answering {
            recorder.stopped(kind, at: place, openVisits: recorders.count)
        }
        if !recorders.isEmpty { file.flush(waiting: true) }
    }

    /// The same for the fallback canary, which knows its view: the visits whose page it is.
    func fellBack(_ place: String) {
        let recorders = open.compactMap(\.recorder).filter(\.hasFallenBack)
        for recorder in recorders { recorder.stopped(.fallback, at: place, openVisits: recorders.count) }
        if !recorders.isEmpty { file.flush(waiting: true) }
    }

    // MARK: An export

    /// A file to hand over, and its size as it stands.
    nonisolated struct ExportedFile: Equatable, Sendable {
        let url: URL
        let bytes: Int
    }

    /// Every record there is, as files: first the export of the one being written, made new at each asking, then the ones a
    /// Reset kept, the first one first. Where nothing has been recorded since the last Reset there are the kept ones alone,
    /// and with none kept the answer is empty.
    func exportFiles() throws -> [ExportedFile] {
        let written = try file.contents()
        var found = try file.kept()
        if !written.isEmpty {
            try Data(export(of: written).utf8).write(to: exportURL, options: .atomic)
            found.insert(exportURL, at: 0)
        }
        return try found.map { url in
            let size = try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? NSNumber
            return ExportedFile(url: url, bytes: size?.intValue ?? 0)
        }
    }

    /// Whether all of an asking's answer is from before a Reset: files that were kept, and nothing recorded since. What a
    /// making writes is recorded too, so the next one ends it, though the kept files are still handed over.
    func isAllFromBeforeAReset(_ files: [ExportedFile]) -> Bool {
        !files.isEmpty && !files.contains { $0.url == exportURL }
    }

    /// Beside the record's own file, in the app's Documents. Its name is none a kept record can have.
    private var exportURL: URL {
        file.url.deletingLastPathComponent().appendingPathComponent("measuring-export.txt")
    }

    /// The record as one text: a header of the moment with the whole file's totals, then what is written in the file.
    private func export(of written: String) -> String {
        (MeasuringHeader.exportLines(record: self, totals: Self.totals(of: written)) + ["", written])
            .joined(separator: "\n")
    }

    nonisolated struct Totals: Equatable, Sendable {
        var opened = 0
        var ended = 0
        var bindingMisses = 0
        var bindingReads = 0
        /// Stops passed and fallbacks, together.
        var stops = 0
        /// Letters that could not be read whole, each a U+FFFD in the text.
        var unreadable = 0
    }

    /// Added up from the file's own lines, so that a relaunch in the middle of a sitting loses none of it. A visit that
    /// never closed (the app ended in it) has no closing lines: `opened` less `ended` says how many.
    nonisolated static func totals(of written: String) -> Totals {
        var totals = Totals()
        totals.unreadable = written.unicodeScalars.count(where: { $0 == "\u{FFFD}" })
        for line in written.split(separator: "\n") {
            if line.hasPrefix("== visit ") { totals.opened += 1 }
            if line.hasPrefix("== end of visit ") { totals.ended += 1 }
            if line.firstMatch(of: #/^ *[0-9.]+ STOP /#) != nil { totals.stops += 1 }
            if let found = line.firstMatch(of: /the first binding did not reach (\d+) of (\d+) questions and reports/),
               line.hasPrefix("  questions ") {
                totals.bindingMisses += Int(found.1) ?? 0
                totals.bindingReads += Int(found.2) ?? 0
            }
        }
        return totals
    }
}

#endif
