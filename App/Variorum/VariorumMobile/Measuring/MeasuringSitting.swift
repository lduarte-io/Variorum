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
    /// What an earlier making left is being taken away.
    case clearing
    case starterWork
    /// The first number is the note being made, counted from one.
    case note(Int, of: Int)
    /// So many paragraphs of the long note are stored.
    case longNote(paragraphs: Int, of: Int)
    case ready
    /// The making stopped, and why, in the words the app's own doors refuse with. What it had made is taken away as the
    /// next one begins.
    case failed(String)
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
    /// TESTS ONLY: asked before each step. A making ends where this throws, and writes nothing more on its way out, so the
    /// library and the disk stand as they would had the app ended there.
    private let beforeStep: @MainActor (MeasuringProgress) throws -> Void
    @ObservationIgnored private var making: Task<Void, Never>?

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
        progress = record.table.state == .ready ? .ready : .notMade
    }

    // MARK: Making

    /// Makes the notes, and answers how it ended. Asked while a making runs, it waits for that one; asked when the table
    /// says that the notes stand, it makes nothing.
    @discardableResult
    func make() async -> MeasuringProgress {
        guard making != nil || record.table.state != .ready else {
            progress = .ready
            return progress
        }
        let running = making ?? Task { await self.makeAll() }
        making = running
        await running.value
        return progress
    }

    /// A refusal, a cancelled task and an app that ends all leave the table as it was last written: naming all that stands.
    private func makeAll() async {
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
            progress = .ready
            MeasuringLog.say("making: \(table.notes.count) notes, ready")
        } catch is CancellationError {
            MeasuringLog.say("making: ended at \(progress)")
            progress = .notMade
        } catch {
            MeasuringLog.say("making: refused at \(progress)")
            progress = .failed(OpsRefusalCopy.sentence(for: error, roads: .phone))
        }
    }

    /// Between two turns of the runner: where a cancelled making ends.
    private func reach(_ step: MeasuringProgress) throws {
        try Task.checkCancellation()
        progress = step
        try beforeStep(step)
    }

    nonisolated private static let bookName = "Measuring"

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
