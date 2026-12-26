//
//  MeasuringSitting.swift
//  VariorumMobile
//
//  VM-297 — THE SITTING'S NOTES, MADE AND TAKEN AWAY. This file is compiled into the
//  measuring build only (`MEASURING_BUILD`, the phone target's Debug configuration on
//  the measuring branch).
//
//  Everything goes through the operations the app has, in turns of the session's own
//  runner, on a facade with no undo stack: nothing of it lands on the undo list.
//
//  A MAKING, IN ITS ORDER (R-B46):
//  1. what an earlier making left half done is taken away;
//  2. every id is chosen, and the table on the disk names the book and each note, "under
//     way", before any of them is made;
//  3. the library's own starter work is done with. It would otherwise begin under the
//     sitting, at the first stray tap on a new note; and it comes before the book because
//     the starter Journal is not made in a library that already has one;
//  4. the book; the notes, the long one last;
//  5. the table says "ready", and only then are the notes recorded.
//  An app that ends anywhere in it leaves a table that names all that may stand.
//
//  WHAT IS TAKEN AWAY (R-B45): what the table names, by its id, and nothing else. A book is
//  never known by its name.
//
//  A RESET, IN ITS ORDER (R-B46), one act that asks nothing:
//  1. a making in progress is stopped, and waited for;
//  2. the open visits end, their recorders are taken off their editors, and what they still
//     had to write is written; Record and the probes' switches go off; the table says "under
//     way", so that no opening of a note is recorded any more;
//  3. what the table names is taken away;
//  4. the record file is kept under a number of its own, and an export made of it goes;
//  5. the table is emptied, all but the count of the markers used up.
//  Every step finds nothing to do where it was done before, so a Reset that was refused or
//  cut short goes on when it is asked again; a making begun instead clears up by the table.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P6, R-B44 to R-B46.)
//

#if MEASURING_BUILD

import Dependencies
import Foundation
import GRDB
import Observation
import VariorumCore

/// How far the sitting's notes are: what a screen watches.
nonisolated enum MeasuringProgress: Equatable, Sendable {
    /// None stands whole, and none is being made.
    case notMade
    /// The same, and the table's file is there and cannot be read: a book of an earlier making may stand, and nothing says
    /// which. A making goes ahead and writes another table.
    case tableUnreadable
    /// What an earlier making left is being taken away.
    case clearing
    case starterWork
    /// The first number is the note being made, counted from one.
    case note(Int, of: Int)
    /// So many paragraphs of the long note are stored.
    case longNote(paragraphs: Int, of: Int)
    case ready
    /// The making or the Reset stopped, and why, in the words the app's own doors refuse with. What a making had made is
    /// taken away as the next one begins, or by a Reset.
    case failed(String)
    case resetting(MeasuringResetStep)
}

/// What a Reset is about to do.
nonisolated enum MeasuringResetStep: CaseIterable, Sendable {
    case stoppingTheMaking
    case closingTheVisits
    case takingTheNotesAway
    case keepingTheRecord
    case emptyingTheTable
}

/// What the start of recording answers.
nonisolated enum MeasuringStartAnswer: Equatable, Sendable {
    /// Record and the three probes' switches are on. The id is the book's, for a screen to open.
    case recording(book: String)
    /// Nothing was turned on, and why, for a person.
    case refused(String)
}

/// How a Reset ended.
nonisolated enum MeasuringResetAnswer: Equatable, Sendable {
    /// Nothing the table named stands, every switch is off, and the record so far is kept under this name, nil where there
    /// was none. `notesStood`: whether the table named a book as the Reset began.
    case done(notesStood: Bool, keptAs: String?)
    /// The table's file could not be read, so no note is known and none was taken away, and the file is as it was. Every
    /// switch is off, and the record so far is kept under this name, nil where there was none.
    case tableUnreadable(keptAs: String?)
    /// A step was refused, and why, in the words the app's own doors refuse with. The steps before it stand; asked again, a
    /// Reset goes on from there.
    case refused(String)

    /// For a person.
    var sentence: String {
        switch self {
        case .done(let notesStood, let record): MeasuringSentences.reset(notesStood, recordingIsKept: record != nil)
        case .tableUnreadable(let record): MeasuringSentences.resetOverAnUnreadableTable(recordingIsKept: record != nil)
        case .refused(let why): MeasuringSentences.resetStopped(why)
        }
    }
}

@MainActor
@Observable
final class MeasuringSitting {
    private(set) var progress: MeasuringProgress

    private let session: AppSession
    private let record: MeasuringRecord
    private let list: MeasuringList
    /// The library's own first-write work, finished when it returns, and what it did, for the record.
    private let starterWork: @MainActor () async -> String
    /// TESTS ONLY: asked before each step. A making or a Reset ends where this throws a `CancellationError`, and writes
    /// nothing more on its way out, so the library and the disk stand as they would had the app ended there.
    private let beforeStep: @MainActor (MeasuringProgress) throws -> Void
    /// One act at a time: a making waits for the Reset that runs, and a Reset stops the making that does. Each answers how
    /// it ended.
    @ObservationIgnored private var making: Task<MeasuringProgress, Never>?
    @ObservationIgnored private var resetting: Task<MeasuringResetAnswer, Never>?

    init(
        session: AppSession, record: MeasuringRecord = .current, list: MeasuringList = .sitting(),
        starterWork: @escaping @MainActor () async -> String,
        beforeStep: @escaping @MainActor (MeasuringProgress) throws -> Void = { _ in }
    ) {
        self.session = session
        self.record = record
        self.list = list
        self.starterWork = starterWork
        self.beforeStep = beforeStep
        progress = Self.byTheTable(record)
    }

    /// How far the notes are where no act runs, as the table says it.
    private static func byTheTable(_ record: MeasuringRecord) -> MeasuringProgress {
        if record.tableIsUnreadable { return .tableUnreadable }
        return record.table.state == .ready ? .ready : .notMade
    }

    /// How far the notes are, for a person.
    var progressSentence: String { MeasuringSentences.progress(progress, notes: record.table.notes.count) }

    func isOf(_ session: AppSession) -> Bool { self.session === session }

    /// A making in progress ends before its next step, and leaves the table naming what stands.
    func stopMaking() { making?.cancel() }

    // MARK: Making

    /// Makes the notes, and answers how it ended. Asked while a making runs, it waits for that one; asked while a Reset
    /// runs, it waits for its end and makes them then; asked when the table says that the notes stand, it makes nothing.
    @discardableResult
    func make() async -> MeasuringProgress {
        while let resetting { _ = await resetting.value }
        guard making != nil || record.table.state != .ready else {
            progress = .ready
            return progress
        }
        let running = making ?? Task { await self.makeAll() }
        making = running
        return await running.value
    }

    /// A refusal, a cancelled task and an app that ends all leave the table as it was last written: naming all that stands.
    /// A refusal also leaves its reason in the record, which is handed over where the log is not.
    private func makeAll() async -> MeasuringProgress {
        defer { making = nil }
        do {
            if record.table.state == .underWay {
                try reach(.clearing)
                try await takeAwayWhatTheTableNames()
            }
            let (book, chosen) = choose()
            var table = chosen
            try record.keep(table)
            try await doTheStarterWork()
            try await turn { operations in
                try Self.born(as: book) { try operations.createReading(name: Self.bookName, kind: .book).id }
            }
            for (place, (planned, note)) in zip(list.notes, table.notes).enumerated() {
                try reach(.note(place + 1, of: table.notes.count))
                if case .long = planned.body {
                    try await makeTheLongNote(planned, as: note, in: book)
                } else {
                    try await makeAShortNote(planned, as: note, in: book)
                }
            }
            table.state = .ready
            try record.keep(table)
            MeasuringLog.say("making: \(table.notes.count) notes, ready")
            return makingEnded(.ready)
        } catch is CancellationError {
            MeasuringLog.say("making: ended at \(progress)")
            return makingEnded(.notMade)
        } catch {
            let reason = Self.reason(of: error)
            let sentence = OpsRefusalCopy.sentence(for: error, roads: .phone)
            MeasuringLog.say("making: refused at \(progress) · \(reason)")
            record.writeHeader()
            record.file.append(MeasuringRecordEntry(at: nil, event: .lines(
                ["== the making was refused · at \(progress) · \(reason) · \(sentence) =="])))
            return makingEnded(.failed(sentence))
        }
    }

    /// What refused, by its domain and its number: neither carries an id or a word of anybody's.
    private static func reason(of error: any Error) -> String {
        let told = error as NSError
        return "\(told.domain) \(told.code)"
    }

    /// A making that a Reset stopped leaves the progress to the Reset.
    private func makingEnded(_ how: MeasuringProgress) -> MeasuringProgress {
        if resetting == nil { progress = how }
        return how
    }

    /// Between two turns of the runner: where a cancelled making ends.
    private func reach(_ step: MeasuringProgress) throws {
        try Task.checkCancellation()
        progress = step
        try beforeStep(step)
    }

    /// The book's name on the shelf.
    nonisolated static let bookName = "Measuring"

    /// The ids and the markers of a making, none of it made yet. The markers count as used from here on, whatever becomes
    /// of the making.
    private func choose() -> (book: String, table: MeasuringTable) {
        @Dependency(\.uuid) var uuid
        let book = uuid().uuidString
        let used = record.table.markersUsed
        return (book, MeasuringTable(
            state: .underWay, book: book, notes: list.entries(markersUsed: used) { uuid().uuidString },
            markersUsed: used + list.notes.count))
    }

    private func doTheStarterWork() async throws {
        try reach(.starterWork)
        let began = MeasuringWords.moment(record.calendar())
        let did = await starterWork()
        let ended = MeasuringWords.moment(record.calendar())
        record.writeHeader()
        record.file.append(MeasuringRecordEntry(at: nil, event: .lines(
            ["== the library's starter work · began \(began) · ended \(ended) · \(did) =="])))
    }

    private func makeAShortNote(
        _ planned: MeasuringPlannedNote, as note: MeasuringTable.Note, in book: String
    ) async throws {
        let paragraphs = planned.paragraphs(marker: note.marker)
        let locksTheFirst = if case .lockedAbove = planned.body { true } else { false }
        try await turn { operations in
            try Self.makeEmpty(note, in: book, with: operations)
            for (place, text) in paragraphs.enumerated() {
                let made = try operations.newBlock(in: note.id, text: text)
                if locksTheFirst, place == 0 { try operations.lockVariant(made.variant.id) }
            }
        }
    }

    // MARK: The long note

    /// One transaction stores so many paragraphs. The runner is free between two of them, for the pause and for whoever
    /// waits.
    nonisolated private static let lot = 50
    nonisolated private static let pause = Duration.milliseconds(20)

    /// `importBlocks` cuts by the note's own segmentation, else by the library's. The note says "paragraphs" while its words
    /// are stored, so that each is a block of its own whatever the library is set to, and afterwards says nothing, like
    /// every other note.
    private func makeTheLongNote(
        _ planned: MeasuringPlannedNote, as note: MeasuringTable.Note, in book: String
    ) async throws {
        let paragraphs = await Task.detached(priority: .userInitiated) { planned.paragraphs(marker: note.marker) }.value
        try await turn { operations in
            try Self.makeEmpty(note, in: book, with: operations)
            try operations.setSegmentationDefault(note.id, segmentation: .paragraph)
        }
        for start in stride(from: 0, to: paragraphs.count, by: Self.lot) {
            try reach(.longNote(paragraphs: start, of: paragraphs.count))
            let text = paragraphs[start...].prefix(Self.lot).joined(separator: "\n")
            try await turn { operations in _ = try operations.importBlocks(into: note.id, text: text) }
            try await Task.sleep(for: Self.pause)
        }
        try await turn { operations in try operations.setSegmentationDefault(note.id, segmentation: nil) }
    }

    // MARK: A thing born with the id chosen for it

    nonisolated private struct AnotherID: Error {}

    /// Runs `make`, which answers the id of what it made, so that the first id asked for in it is `id`; each later one comes
    /// from where ids always come from. An operation asks for its new row's own id first (`createReading`,
    /// `newPostInReading`). One that did not would leave a thing no table names, so the making stops there; the thing is left
    /// where it is, because nothing the table does not name is ever taken away.
    nonisolated private static func born(as id: String, _ make: () throws -> String) throws {
        @Dependency(\.uuid) var uuid
        let others = uuid
        let first = LockIsolated(UUID(uuidString: id))
        let given = try withDependencies {
            $0.uuid = UUIDGenerator {
                let mine = first.withValue { held -> UUID? in
                    defer { held = nil }
                    return held
                }
                return mine ?? others()
            }
        } operation: {
            try make()
        }
        guard given == id else { throw AnotherID() }
    }

    nonisolated private static func makeEmpty(
        _ note: MeasuringTable.Note, in book: String, with operations: Operations
    ) throws {
        try born(as: note.id) {
            try operations.newPostInReading(book, title: note.title, profile: .generic).id
        }
    }

    // MARK: Starting to record

    /// Turns Record and the three probes' switches on and answers with the book, once it has looked: the book stands, and
    /// each of the table's notes in it. A note of somebody's own in the book is no hindrance; it is not recorded.
    func startRecording() async -> MeasuringStartAnswer {
        if let why = notReady { return .refused(why) }
        guard let book = record.table.book else { return .refused(MeasuringSentences.notMade) }
        let members: [String]?
        do {
            members = try await session.database.read { db in try Self.members(of: book, db) }
        } catch {
            return .refused(OpsRefusalCopy.sentence(for: error, roads: .phone))
        }
        // A making or a Reset may have begun while the library was asked.
        if let why = notReady { return .refused(why) }
        guard let members, Set(record.table.notes.map(\.id)).isSubset(of: members) else {
            return .refused(MeasuringSentences.notWhole)
        }
        // The header a making brings says "Record off". The visits from here on stand under one that says "on".
        record.oweTheHeader()
        record.turnAll(on: true)
        MeasuringLog.say("recording: on, with the three probes' switches")
        return .recording(book: book)
    }

    /// Why recording cannot start, as far as the table and the two acts say; nil where they say that the notes stand.
    private var notReady: String? {
        if resetting != nil { return MeasuringSentences.beingReset }
        if making != nil { return MeasuringSentences.beingMade }
        return switch record.table.state {
        case .nothing: MeasuringSentences.notMade
        case .underWay: MeasuringSentences.notFinished
        case .ready: nil
        }
    }

    // MARK: Reset

    /// Takes the sitting's notes away and closes its record, and answers how it ended. Asked while a Reset runs, it waits
    /// for that one. No task that asks can cancel it.
    @discardableResult
    func reset() async -> MeasuringResetAnswer {
        let running = resetting ?? Task { await self.resetAll() }
        resetting = running
        return await running.value
    }

    private func resetAll() async -> MeasuringResetAnswer {
        defer { resetting = nil }
        do {
            try reachReset(.stoppingTheMaking)
            // It ends before its next step. The library's starter work is waited out, since that is the library's own.
            if let making {
                stopMaking()
                _ = await making.value
            }

            try reachReset(.closingTheVisits)
            await record.endEveryVisit(why: "the notes were reset")
            // Nothing is awaited from here to the table's word, so no opening comes between them.
            record.turnAll(on: false)
            let notesStood = record.table.book != nil
            if notesStood {
                var table = record.table
                table.state = .underWay
                try record.keep(table)
            }

            try reachReset(.takingTheNotesAway)
            try await takeAwayWhatTheTableNames()

            try reachReset(.keepingTheRecord)
            let kept = try record.beginAnotherFile()

            try reachReset(.emptyingTheTable)
            // A library this build made nothing in gets no table, and a file that could not be read is left as it is.
            if notesStood { try record.keep(record.table.emptied) }
            progress = Self.byTheTable(record)
            MeasuringLog.say("reset: done, the record kept as \(kept ?? "nothing")")
            return record.tableIsUnreadable ? .tableUnreadable(keptAs: kept) : .done(notesStood: notesStood, keptAs: kept)
        } catch {
            // In the log alone: a line in the record would begin a new file after the old one was kept.
            MeasuringLog.say("reset: refused at \(progress) · \(Self.reason(of: error))")
            let why = OpsRefusalCopy.sentence(for: error, roads: .phone)
            progress = .failed(why)
            return .refused(why)
        }
    }

    private func reachReset(_ step: MeasuringResetStep) throws {
        progress = .resetting(step)
        try beforeStep(.resetting(step))
    }

    // MARK: Taking away

    /// The whole of what a clean-up and a Reset take away (R-B45), in one turn of the runner, so that nothing of the app's
    /// comes between the looking and the taking:
    /// 1. a note standing in the book that the table does not name is taken OUT of the book, and so stays in the library;
    /// 2. the book and its notes go to the Trash. A book that is gone already is no refusal;
    /// 3. a note the table names that still stands (taken out of the book by hand, or left when the book alone was deleted)
    ///    goes to the Trash.
    ///
    /// The table is read and not written: whoever calls says beforehand that it is under way, and afterwards what it is.
    /// Where a step is refused the ones before it stand, and asking again goes on from there. A finished book gives up no
    /// note, so one that holds a note of somebody else's refuses at the first step, with nothing gone to the Trash.
    func takeAwayWhatTheTableNames() async throws {
        guard let book = record.table.book else { return }
        let notes = record.table.notes.map(\.id)
        let database = session.database
        try await turn { operations in
            if let members = try database.read({ db in try Self.members(of: book, db) }) {
                for note in members where !notes.contains(note) {
                    try operations.removePostFromReading(note, from: book)
                }
                try operations.deleteReadingWithNotes(book)
            }
            for note in try database.read({ db in try Self.standing(notes, db) }) {
                try operations.deleteContainer(note)
            }
        }
    }

    /// The notes standing in the book; nil where the book itself does not stand. An arrival is none of them: it is not in
    /// the book yet, and the book's going leaves it where it is.
    nonisolated private static func members(of book: String, _ db: Database) throws -> [String]? {
        let stands = try Bool.fetchOne(
            db, sql: "SELECT EXISTS (SELECT 1 FROM reading WHERE id = ? AND deleted_at IS NULL)", arguments: [book])
        guard stands == true else { return nil }
        return try String.fetchAll(
            db,
            sql: """
                SELECT rp.post_id FROM reading_post rp
                JOIN container c ON c.id = rp.post_id AND c.deleted_at IS NULL
                WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member'
                ORDER BY rp.position, rp.id
                """,
            arguments: [book])
    }

    nonisolated private static func standing(_ notes: [String], _ db: Database) throws -> [String] {
        try notes.filter { note in
            try Bool.fetchOne(
                db, sql: "SELECT EXISTS (SELECT 1 FROM container WHERE id = ? AND deleted_at IS NULL)",
                arguments: [note]) == true
        }
    }

    // MARK: A turn

    /// One turn of the session's runner, on a facade with no undo stack.
    private func turn(_ body: @escaping @Sendable (Operations) throws -> Void) async throws {
        try await session.runner.run { _ in try body(Operations(undoStack: nil)) }
    }
}

#endif
