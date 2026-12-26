//
//  MeasuringSittingTests.swift
//  VariorumMobileTests
//
//  VM-297 — the sitting's notes made in a library: whole; ended early and begun again;
//  and what a clean-up takes away, which is what the table names and nothing else
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, P6 and R-B44 to R-B46).
//
//  A making is ended early by its own `beforeStep`: it throws, the making writes nothing
//  more, and a new record read from the disk stands for the next launch.
//

import Foundation
import GRDB
import Testing
import UIKit
import VariorumCore
@testable import VariorumMobile

// MARK: - The library's own answers

/// A note as the library has it: each block's shown take, in the note's order.
private struct StoredNote: Equatable, Sendable {
    let id: String
    let title: String
    let texts: [String]
    let locked: [Bool]
    let segmentation: String?
}

/// The notes standing in a book, in its order.
private func notes(in book: String, _ database: AppDatabase) async throws -> [StoredNote] {
    try await database.read { db in
        let rows = try Row.fetchAll(
            db,
            sql: """
                SELECT c.id, c.title, c.segmentation_default FROM reading_post rp
                JOIN reading r ON r.id = rp.reading_id AND r.deleted_at IS NULL
                JOIN container c ON c.id = rp.post_id AND c.deleted_at IS NULL
                WHERE rp.reading_id = ? AND rp.deleted_at IS NULL AND rp.status = 'member'
                ORDER BY rp.position, rp.id
                """,
            arguments: [book])
        return try rows.map { row -> StoredNote in
            let id: String = row["id"]
            let takes = try Row.fetchAll(
                db,
                sql: """
                    SELECT v.working_text, v.locked FROM container_block cb
                    JOIN variant v ON v.id = cb.chosen_variant_id AND v.deleted_at IS NULL
                    WHERE cb.container_id = ? AND cb.deleted_at IS NULL
                    ORDER BY cb.position, cb.id
                    """,
                arguments: [id])
            return StoredNote(
                id: id, title: row["title"], texts: takes.map { $0["working_text"] }, locked: takes.map { $0["locked"] },
                segmentation: row["segmentation_default"])
        }
    }
}

/// The ids the statement answers.
private func ids(_ sql: String, _ database: AppDatabase) async throws -> Set<String> {
    try await database.read { db in try String.fetchSet(db, sql: sql) }
}

private let booksStanding = "SELECT id FROM reading WHERE deleted_at IS NULL"
private let booksInTheTrash = "SELECT id FROM reading WHERE deleted_at IS NOT NULL"
private let notesStanding = "SELECT id FROM container WHERE deleted_at IS NULL"
private let notesInTheTrash = "SELECT id FROM container WHERE deleted_at IS NOT NULL"

/// Every row of a book with one note in it, as the library has them.
private func rows(of book: String, with note: String, _ database: AppDatabase) async throws -> [String] {
    try await database.read { db in
        let asked = [
            ("SELECT * FROM reading WHERE id = ?", book),
            ("SELECT * FROM reading_post WHERE post_id = ?", note),
            ("SELECT * FROM container WHERE id = ?", note),
            ("SELECT * FROM container_block WHERE container_id = ?", note),
            ("SELECT v.* FROM variant v JOIN container_block cb ON cb.block_id = v.block_id WHERE cb.container_id = ?", note),
        ]
        return try asked.flatMap { sql, id in try Row.fetchAll(db, sql: sql, arguments: [id]).map(\.description) }
    }
}

// MARK: - Two files for a person to read

/// Kept in the host's Documents folder, where the turn's script finds it.
private func keepForReading(_ lines: [String], as name: String) throws {
    let kept = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("\(name)-\(Int(Date().timeIntervalSince1970)).txt")
    try Data((lines.joined(separator: "\n") + "\n").utf8).write(to: kept)
    for line in lines { print("\(name): \(line)") }
}

/// Every note of the table as the library holds it, block by block with every take, beside what the table says of it; and
/// the table's own file under them. A note of many blocks is told by its first five, its last and its counts.
@MainActor
private func theNotesAsStored(_ world: MeasuringWorld) async throws -> [String] {
    let table = world.own.record.table
    var told = ["the table: \(table.state.rawValue) · \(table.notes.count) notes · markers used \(table.markersUsed)"]
    for (place, note) in table.notes.enumerated() {
        let blocks = try await world.database.read { db in
            try Row.fetchAll(
                db,
                sql: """
                    SELECT v.working_text, v.locked, v.id IS cb.chosen_variant_id AS shown, cb.id AS slot
                    FROM container_block cb
                    JOIN container c ON c.id = cb.container_id AND c.deleted_at IS NULL
                    JOIN variant v ON v.block_id = cb.block_id AND v.deleted_at IS NULL
                    WHERE cb.container_id = ? AND cb.deleted_at IS NULL
                    ORDER BY cb.position, cb.id, v.fan_position, v.id
                    """,
                arguments: [note.id]
            ).map { row -> (slot: String, text: String, isLocked: Bool, isShown: Bool) in
                (row["slot"], row["working_text"], row["locked"], row["shown"])
            }
        }
        let title = try await world.database.read { db in
            try String.fetchOne(db, sql: "SELECT title FROM container WHERE id = ?", arguments: [note.id])
        }
        let slots = Set(blocks.map(\.slot)).count
        let words = blocks.reduce(0) { $0 + $1.text.split(whereSeparator: \.isWhitespace).count }
        told.append("")
        told.append("== \(place + 1) · \"\(title ?? "NO TITLE")\" · \(slots) blocks · \(blocks.count) takes · \(words) words ==")
        let copy = note.copy.map { " · copy \($0)" } ?? ""
        told.append(
            "  the table: \"\(note.title)\" · row \(note.row)\(copy)\(note.isSpare ? " · a spare" : "") · marker \(note.marker) · "
                + "\(note.probe?.rawValue ?? "no probe") · cue: \(note.cue?.rawValue ?? "none") · "
                + "change: \(note.change?.rawValue ?? "none")")
        for (number, block) in blocks.enumerated() where blocks.count <= 12 || number < 5 || number == blocks.count - 1 {
            let marks = (block.isLocked ? " · LOCKED" : "") + (block.isShown ? "" : " · not the shown take")
            told.append("  \(number + 1)\(marks) · \(block.text.debugDescription)")
        }
    }
    told += ["", "== the table's file =="]
    told += try String(contentsOf: world.tableURL, encoding: .utf8).components(separatedBy: "\n")
    return told
}

/// The record's folder at a moment: the four switches, each file with its first lines and its last.
@MainActor
private func theFolder(of world: MeasuringWorld, _ moment: String) throws -> [String] {
    let record = world.own.record
    record.file.flush(waiting: true)
    let probes = MeasuringProbe.allCases.map { "\($0.rawValue) \(record.switchIsOn($0) ? "on" : "off")" }
    var told = ["", "== \(moment) ==", "  " + (["Record \(record.isOn ? "on" : "off")"] + probes).joined(separator: " · ")]
    for name in try FileManager.default.contentsOfDirectory(atPath: world.own.folder.path).sorted() where name != "library" {
        let all = try String(contentsOf: world.own.folder.appendingPathComponent(name), encoding: .utf8)
            .split(separator: "\n").map(String.init)
        told.append("  \(name) · \(all.count) lines")
        told += all.prefix(16).map { "    | \($0)" }
        if all.count > 16 { told += ["    | …"] + all.dropFirst(16).suffix(3).map { "    | \($0)" } }
    }
    return told
}

// MARK: - A making, watched

@MainActor
private final class Watched {
    var steps: [MeasuringProgress] = []
    /// How many books stood at each start of the starter work.
    var booksAtTheStarterWork: [Int] = []
}

/// Where a test ends a making.
struct MeasuringEarlyEnd: Sendable, CustomTestStringConvertible {
    let testDescription: String
    /// How many of the sitting's notes stand there.
    let notesMade: Int
    let isHere: @Sendable (MeasuringProgress) -> Bool

    static let beforeTheFirstNote = Self(testDescription: "before the first note", notesMade: 0) {
        $0 == .note(1, of: 29)
    }
    static let inTheMiddle = Self(testDescription: "in the middle", notesMade: 11) { $0 == .note(12, of: 29) }
    static let insideTheLongNote = Self(testDescription: "inside the long note", notesMade: 29) {
        if case .longNote(paragraphs: 100, of: _) = $0 { true } else { false }
    }
}

/// `longWords`: a long note of a few lots unless the test is about the real one.
@MainActor
private func aSitting(
    in world: MeasuringWorld, record: MeasuringRecord? = nil, longWords: Int = 10_000, watched: Watched = Watched(),
    ending end: MeasuringEarlyEnd? = nil
) -> MeasuringSitting {
    MeasuringSitting(
        session: world.session, record: record ?? world.own.record, list: .sitting(longWords: longWords),
        starterWork: {
            let books = try? await ids(booksStanding, world.database)
            watched.booksAtTheStarterWork.append(books?.count ?? -1)
            return "nothing to do"
        },
        beforeStep: { step in
            watched.steps.append(step)
            if end?.isHere(step) == true { throw CancellationError() }
        })
}

@MainActor
@Suite("VM-297 — the sitting's notes, made and taken away", .serialized)
struct MeasuringSittingTests {

    /// Once, with the real long note.
    @Test func aWholeMaking() async throws {
        try await withAMeasuringWorld { world in
            // Somebody's own book of the same name, with a note of the same title.
            let theirs = try await world.session.runner.run { _ -> [String] in
                let quiet = Operations(undoStack: nil)
                let book = try quiet.createReading(name: "Measuring", kind: .book).id
                let note = try quiet.newPostInReading(book, title: "S").id
                try quiet.newBlock(in: note, text: "Somebody's own words.")
                return [book, note]
            }
            let before = try await rows(of: theirs[0], with: theirs[1], world.database)
            #expect(before.count == 5)

            let watched = Watched()
            let sitting = aSitting(in: world, longWords: 100_000, watched: watched)
            #expect(sitting.progress == .notMade)
            #expect(await sitting.make() == .ready)
            try keepForReading(try await theNotesAsStored(world), as: "measuring-notes")

            // The table, in the memory and on the disk.
            let record = world.own.record
            let table = record.table
            #expect(table.state == .ready && table.markersUsed == 29)
            #expect(try world.relaunched().table == table)
            #expect(Set(record.seeds.notes.keys) == Set(table.notes.map(\.id)))
            #expect(!record.isOn, "a making turns nothing on")

            // The book, note by note, under the ids that were chosen for them.
            let list = MeasuringList.sitting()
            let made = try await notes(in: try #require(table.book), world.database)
            try #require(made.count == 29)
            #expect(made.map(\.id) == table.notes.map(\.id))
            #expect(made.map(\.title) == list.notes.map(\.title))
            for (place, note) in made.enumerated() {
                let planned = list.notes[place].paragraphs(marker: table.notes[place].marker)
                #expect(note.texts == planned, "\(list.notes[place].title)")
                #expect(note.segmentation == nil, "\(list.notes[place].title)")
            }

            // One take in all of it is locked, and only that one begins with a savepoint, the quiet one that locking keeps.
            #expect(made.filter { $0.locked.contains(true) }.map(\.title) == ["1f · 2"])
            #expect(made.first { $0.title == "1f · 2" }?.locked == [true, false])
            let savepoints = try await world.database.read { db in
                try String.fetchAll(db, sql: "SELECT kind FROM commit_point")
            }
            #expect(savepoints == ["auto"])

            // The long one.
            let long = try #require(made.last)
            #expect(long.title == "long" && Array(long.texts[1...3]) == ["Alpha one", "Beta two", "Gamma three"])
            #expect(long.texts.count > 1_000)
            let words = long.texts.reduce(0) { $0 + $1.split(separator: " ").count }
            #expect(words >= 100_000 && words < 101_000, "\(words)")

            // What a screen was told on the way.
            var steps = [MeasuringProgress.starterWork]
            for place in 1...29 { steps.append(.note(place, of: 29)) }
            for stored in stride(from: 0, to: long.texts.count, by: 50) {
                steps.append(.longNote(paragraphs: stored, of: long.texts.count))
            }
            #expect(watched.steps == steps)

            // The starter work ran once, before the book, and the record says so; nothing else of the making is in it.
            #expect(watched.booksAtTheStarterWork == [1], "somebody's own alone")
            let told = world.own.lines.filter { $0.contains("starter work") }
            #expect(told.count == 1 && world.own.lines.last == told.first)
            #expect(told.first?.hasPrefix("== the library's starter work · began ") == true)
            #expect(told.first?.hasSuffix(" · nothing to do ==") == true)

            #expect(world.session.undoStack.depth == 0 && world.session.undoStack.redoDepth == 0)
            #expect(try await rows(of: theirs[0], with: theirs[1], world.database) == before, "theirs is untouched")

            // Asked again, it makes nothing.
            #expect(await sitting.make() == .ready)
            #expect(record.table == table && watched.booksAtTheStarterWork.count == 1)
            #expect(try await ids(notesStanding, world.database).count == 30)
        }
    }

    @Test(arguments: [MeasuringEarlyEnd.beforeTheFirstNote, .inTheMiddle, .insideTheLongNote])
    func endedEarlyAndBegunAgain(_ end: MeasuringEarlyEnd) async throws {
        try await withAMeasuringWorld { world in
            #expect(await aSitting(in: world, ending: end).make() == .notMade)
            let left = world.own.record.table
            let halfMade = try #require(left.book)
            #expect(left.state == .underWay)
            #expect(try await ids(booksStanding, world.database) == [halfMade])
            let standing = try await ids(notesStanding, world.database)
            #expect(standing == Set(left.notes.prefix(end.notesMade).map(\.id)))

            let launched = try world.relaunched()
            #expect(launched.table == left, "all that may stand is named on the disk")
            let watched = Watched()
            let again = aSitting(in: world, record: launched, watched: watched)
            #expect(again.progress == .notMade)
            #expect(await again.make() == .ready)
            #expect(watched.steps.prefix(3) == [.clearing, .starterWork, .note(1, of: 29)])

            // One book stands with its notes, and nothing of the half-made one does: it is in the Trash.
            let table = launched.table
            let book = try #require(table.book)
            #expect(table.state == .ready && book != halfMade)
            #expect(try world.relaunched().table == table)
            #expect(try await ids(booksStanding, world.database) == [book])
            #expect(try await ids(booksInTheTrash, world.database) == [halfMade])
            #expect(try await ids(notesStanding, world.database) == Set(table.notes.map(\.id)))
            #expect(try await ids(notesInTheTrash, world.database) == standing)
            #expect(
                try await notes(in: book, world.database).map(\.title) == MeasuringList.sitting().notes.map(\.title))
            #expect(Set(table.notes.map(\.marker)).isDisjoint(with: left.notes.map(\.marker)))
            #expect(world.session.undoStack.depth == 0)
        }
    }

    /// A note somebody put into the book stays in the library; one somebody took out of it goes, because the table names
    /// it.
    @Test func whatHandsMovedInAndOutOfAHalfMadeBook() async throws {
        try await withAMeasuringWorld { world in
            #expect(await aSitting(in: world, ending: .inTheMiddle).make() == .notMade)
            let left = world.own.record.table
            let halfMade = try #require(left.book)
            let takenOut = left.notes[1].id
            let theirs = try await world.session.runner.run { _ -> String in
                let quiet = Operations(undoStack: nil)
                try quiet.removePostFromReading(takenOut, from: halfMade)
                let note = try quiet.newPostInReading(halfMade, title: "S").id
                try quiet.newBlock(in: note, text: "Somebody's own words.")
                return note
            }

            let launched = try world.relaunched()
            #expect(await aSitting(in: world, record: launched).make() == .ready)
            #expect(
                try await ids(notesStanding, world.database) == Set(launched.table.notes.map(\.id)).union([theirs]))
            #expect(try await ids(notesInTheTrash, world.database) == Set(left.notes.prefix(11).map(\.id)))
            let words = try await world.database.read { db in try Queries.renderedText(db, containerID: theirs) }
            #expect(words == "Somebody's own words.")
            let itsBooks = try await ids(
                "SELECT reading_id FROM reading_post WHERE post_id = '\(theirs)' AND deleted_at IS NULL", world.database)
            #expect(itsBooks.isEmpty)
        }
    }

    @Test func theBookAloneWasDeleted() async throws {
        try await withAMeasuringWorld { world in
            #expect(await aSitting(in: world, ending: .inTheMiddle).make() == .notMade)
            let left = world.own.record.table
            let halfMade = try #require(left.book)
            _ = try await world.session.runner.run { _ in try Operations(undoStack: nil).deleteReading(halfMade) }
            #expect(try await ids(notesStanding, world.database).count == 11, "its notes stand without it")

            let launched = try world.relaunched()
            #expect(await aSitting(in: world, record: launched).make() == .ready)
            #expect(try await ids(notesStanding, world.database) == Set(launched.table.notes.map(\.id)))
            #expect(try await ids(notesInTheTrash, world.database) == Set(left.notes.prefix(11).map(\.id)))
            let book = try #require(launched.table.book)
            #expect(try await ids(booksStanding, world.database) == [book])
        }
    }

    /// A finished book gives up no note. With somebody's own in it the clean-up is refused before anything goes to the
    /// Trash, and the next making is refused with it, in the words the app has for it; with the book open again it goes on.
    @Test func aFinishedBookWithSomebodysNoteInItIsLeftWhole() async throws {
        try await withAMeasuringWorld { world in
            #expect(await aSitting(in: world, ending: .inTheMiddle).make() == .notMade)
            let left = world.own.record.table
            let halfMade = try #require(left.book)
            let theirs = try await world.session.runner.run { _ -> String in
                let quiet = Operations(undoStack: nil)
                let note = try quiet.newPostInReading(halfMade, title: "S").id
                try quiet.lockReading(halfMade)
                return note
            }
            let standing = try await ids(notesStanding, world.database)

            let sitting = aSitting(in: world)
            let refusal = OpsRefusalCopy.sentence(for: OperationError.lockedReading(id: halfMade), roads: .phone)
            #expect(await sitting.make() == .failed(refusal))
            #expect(world.own.record.table == left, "the table still names what stands")
            #expect(try await ids(notesStanding, world.database) == standing)
            #expect(try await ids(booksStanding, world.database) == [halfMade])

            try await world.session.runner.run { _ in try Operations(undoStack: nil).unlockReading(halfMade) }
            #expect(await sitting.make() == .ready)
            #expect(try await ids(notesStanding, world.database).contains(theirs))
            #expect(try await ids(booksInTheTrash, world.database) == [halfMade])
        }
    }

    /// A whole book taken away by its table, and another made: its notes have the next words for markers, so that none is
    /// taken for a note of the first.
    @Test func aSecondMakingHasOtherMarkers() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = aSitting(in: world, longWords: 1_000)
            #expect(await sitting.make() == .ready)
            let first = record.table
            #expect(first.notes.map(\.marker) == Array(MeasuringList.markers[0..<29]))

            try await sitting.takeAwayWhatTheTableNames()
            #expect(record.table == first, "taking away writes no table")
            #expect(try await ids(notesStanding, world.database).isEmpty)
            #expect(try await ids(booksStanding, world.database).isEmpty)
            #expect(try await ids(notesInTheTrash, world.database) == Set(first.notes.map(\.id)))
            // With all of it gone already, asking again is no refusal.
            try await sitting.takeAwayWhatTheTableNames()

            try record.keep(first.emptied)
            #expect(await sitting.make() == .ready)
            #expect(record.table.notes.map(\.marker) == Array(MeasuringList.markers[29..<58]))
            #expect(record.table.markersUsed == 58)
        }
    }

    /// The library set to one block a paste gives the same notes, and keeps its setting.
    @Test func theLibrarysOwnSegmentationChangesNothing() async throws {
        try await withAMeasuringWorld { world in
            try await world.session.runner.run { _ in
                try Operations(undoStack: nil).setDefaultSegmentation(.oneBlock)
            }
            #expect(await aSitting(in: world).make() == .ready)
            let table = world.own.record.table
            let list = MeasuringList.sitting(longWords: 10_000)
            let made = try await notes(in: try #require(table.book), world.database)
            #expect(made.map(\.texts) == zip(list.notes, table.notes).map { $0.paragraphs(marker: $1.marker) })
            #expect(made.allSatisfy { $0.segmentation == nil })
            let setting = try await world.database.read { db in
                try String.fetchOne(db, sql: "SELECT value FROM setting WHERE key = 'default_segmentation'")
            }
            #expect(setting == Segmentation.oneBlock.rawValue)
        }
    }

    @Test func askedTwiceItMakesOnce() async throws {
        try await withAMeasuringWorld { world in
            let watched = Watched()
            let sitting = aSitting(in: world, longWords: 1_000, watched: watched)
            async let one = sitting.make()
            async let other = sitting.make()
            let answers = await [one, other]
            #expect(answers == [.ready, .ready])
            #expect(watched.booksAtTheStarterWork == [0])
            #expect(watched.steps.filter { $0 == .note(1, of: 29) }.count == 1)
            let books = try await ids(booksStanding, world.database)
            let standing = try await ids(notesStanding, world.database)
            #expect(books.count == 1)
            #expect(standing.count == 29)
        }
    }

    /// Nothing is made that the disk does not name first. The recording says that the making was refused.
    @Test func whereTheDiskRefusesTheTableNothingIsMade() async throws {
        try await withAMeasuringWorld { world in
            // A folder stands where the table's file should.
            try FileManager.default.createDirectory(at: world.tableURL, withIntermediateDirectories: true)
            let watched = Watched()
            #expect(await aSitting(in: world, watched: watched).make() == .failed(OpsRefusalCopy.unexpectedFailure))
            #expect(watched.steps.isEmpty)
            #expect(try await ids(booksStanding, world.database).isEmpty)
            #expect(try await ids(notesStanding, world.database).isEmpty)
            let told = world.own.lines
            #expect(told.first?.hasPrefix("RECORD format ") == true)
            #expect(told.contains { $0.hasPrefix("== the making was refused · at ") })
        }
    }
}

// MARK: - A Reset, watched

/// What a test does at a step, beside being told of it.
@MainActor
private final class Hands {
    weak var sitting: MeasuringSitting?
    var steps: [MeasuringProgress] = []
    var at: @MainActor (MeasuringProgress) throws -> Void = { _ in }
    var reset: Task<MeasuringResetAnswer, Never>?
    var makingAskedMeanwhile: Task<MeasuringProgress, Never>?
    var starts: [Task<MeasuringStartAnswer, Never>] = []

    func askToRecord() { starts.append(Task { await sitting?.startRecording() ?? .refused("no sitting") }) }
}

@MainActor
private func aSitting(in world: MeasuringWorld, record: MeasuringRecord? = nil, hands: Hands) -> MeasuringSitting {
    let sitting = MeasuringSitting(
        session: world.session, record: record ?? world.own.record, list: .sitting(longWords: 1_000),
        starterWork: { "nothing to do" },
        beforeStep: { step in
            hands.steps.append(step)
            try hands.at(step)
        })
    hands.sitting = sitting
    return sitting
}

private let theWholeReset = MeasuringResetStep.allCases.map { MeasuringProgress.resetting($0) }

/// The record files of a world, by name: the one written into and those kept.
@MainActor
private func recordFiles(_ world: MeasuringWorld) throws -> [String] {
    try FileManager.default.contentsOfDirectory(atPath: world.own.folder.path).filter { $0.hasSuffix(".txt") }.sorted()
}

@MainActor
private func lines(of name: String, _ world: MeasuringWorld) throws -> [String] {
    try String(contentsOf: world.own.folder.appendingPathComponent(name), encoding: .utf8)
        .split(separator: "\n").map(String.init)
}

/// What stands after a whole Reset of `made`, in this record and in what the next launch finds.
@MainActor
private func expectAllOfItReset(_ made: MeasuringTable, _ record: MeasuringRecord, _ world: MeasuringWorld) async throws {
    let book = try #require(made.book)
    #expect(try await ids(booksStanding, world.database).isEmpty)
    #expect(try await ids(notesStanding, world.database).isEmpty)
    #expect(try await ids(booksInTheTrash, world.database) == [book])
    #expect(try await ids(notesInTheTrash, world.database) == Set(made.notes.map(\.id)))
    for one in [record, try world.relaunched()] {
        #expect(one.table == MeasuringTable(markersUsed: made.markersUsed), "the words used up are remembered")
        #expect(one.seeds.notes.isEmpty)
        #expect(!one.isOn && MeasuringProbe.allCases.allSatisfy { !one.switchIsOn($0) })
    }
}

@MainActor
@Suite("VM-297 — Reset: the notes taken away, the record kept, the switches off", .serialized)
struct MeasuringResetTests {

    /// The visit is closed and says why; the editor that is still there is heard no more; the next recording has a file and
    /// a header of its own, and the kept one is not touched again.
    @Test func withANoteOnTheScreen() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let hands = Hands()
            let sitting = aSitting(in: world, hands: hands)
            #expect(await sitting.make() == .ready)
            let made = record.table
            record.turnAll(on: true)
            #expect(record.isOn && MeasuringProbe.allCases.allSatisfy { record.switchIsOn($0) })
            let opening = try await Opening(world.session, postID: made.notes[1].id)
            #expect(opening.model.measuring != nil)
            opening.caret(3)
            try await opening.act("a letter") { measuringKey(opening.textView, "x") }
            await opening.model.autosave.flushNow()

            var told: [String] = []
            defer { try? keepForReading(told, as: "measuring-reset") }
            told += try theFolder(of: world, "before the Reset")
            hands.steps = []
            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            told += try theFolder(of: world, "after it")
            #expect(sitting.progress == .notMade)
            #expect(hands.steps == theWholeReset)
            try await expectAllOfItReset(made, record, world)
            #expect(try recordFiles(world) == ["record-1.txt"])
            let kept = try lines(of: "record-1.txt", world)
            #expect(kept.first?.hasPrefix("RECORD format ") == true)
            #expect(kept.contains { $0.hasPrefix("== visit 1 · row \(made.notes[1].title) · marker ") })
            #expect(kept.contains { $0.contains("visit 1, as the note opened") })
            #expect(kept.contains { $0.hasPrefix("== end of visit 1 ") && $0.contains(" · the notes were reset · ") })

            // The editor goes on over a note that is in the Trash, and nothing of it is written.
            #expect(opening.model.measuring == nil)
            try await opening.act("a letter") { measuringKey(opening.textView, "y") }
            await opening.model.autosave.flushNow()
            await opening.leave(asTheScreenDoes: world.session)
            #expect(try record.file.contents().isEmpty)
            #expect(try recordFiles(world) == ["record-1.txt"])

            #expect(await sitting.make() == .ready)
            #expect(Set(record.table.notes.map(\.marker)).isDisjoint(with: made.notes.map(\.marker)))
            record.turnAll(on: true)
            let next = try await Opening(world.session, postID: record.table.notes[1].id)
            let rows = next.model.measuring?.rows
            await next.leave(asTheScreenDoes: world.session)
            await rows?.allAnswered()
            told += try theFolder(of: world, "after the next notes and one visit")
            let after = world.own.lines
            #expect(after.first?.hasPrefix("RECORD format ") == true)
            #expect(after.contains { $0.contains(" · marker \(record.table.notes[1].marker) · ") })
            #expect(!after.contains { $0.contains(made.notes[1].marker) })
            #expect(try lines(of: "record-1.txt", world) == kept)
        }
    }

    /// The screen's own leaving is not over as the Reset comes: its last reading would stand at the head of the next file,
    /// under no header. It is not asked for, and the kept file says so.
    @Test func withANoteStillBeingLeft() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = aSitting(in: world, hands: Hands())
            #expect(await sitting.make() == .ready)
            record.turnAll(on: true)
            let (model, surface) = await makeSurfaceEditor(world.session, postID: record.table.notes[1].id)
            #expect(model.measuring != nil)
            await model.teardown()
            #expect(model.measuring == nil)

            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            MeasuringRecord.leavingIsDone(of: model)
            withExtendedLifetime(surface) {}
            try await Task.sleep(for: .milliseconds(200))
            #expect(try record.file.contents().isEmpty)
            let kept = try lines(of: "record-1.txt", world)
            #expect(kept.contains { $0.hasPrefix("== end of visit 1 ") && $0.contains(" · left · ") })
            #expect(kept.contains { $0.contains("its rows after the leaving are not here") })
        }
    }

    /// The making ends at its next step and says that nothing is made; one asked for while the Reset runs waits for it and
    /// then makes, with the next words.
    @Test func inTheMiddleOfAMaking() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let hands = Hands()
            let sitting = aSitting(in: world, hands: hands)
            hands.at = { [unowned hands] step in
                if step == .note(12, of: 29), hands.reset == nil {
                    hands.reset = Task { await hands.sitting?.reset() ?? .refused("no sitting") }
                }
                if step == .resetting(.stoppingTheMaking) {
                    hands.makingAskedMeanwhile = Task { await hands.sitting?.make() ?? .failed("no sitting") }
                }
            }
            #expect(await sitting.make() == .notMade)
            #expect(await hands.reset?.value == .done(notesStood: true, keptAs: "record-1.txt"))
            #expect(await hands.makingAskedMeanwhile?.value == .ready)
            #expect(sitting.progress == .ready)

            let begun = try #require(hands.steps.firstIndex(of: .resetting(.stoppingTheMaking)))
            #expect(hands.steps[..<begun].last == .note(12, of: 29))
            #expect(Array(hands.steps[begun...].prefix(5)) == theWholeReset)
            #expect(Array(hands.steps[(begun + 5)...].prefix(2)) == [.starterWork, .note(1, of: 29)])

            #expect(record.table.notes.map(\.marker) == Array(MeasuringList.markers[29..<58]))
            #expect(try await ids(notesStanding, world.database) == Set(record.table.notes.map(\.id)))
            let book = try #require(record.table.book)
            #expect(try await ids(booksStanding, world.database) == [book])
            #expect(try await ids(booksInTheTrash, world.database).count == 1)
            #expect((11...12).contains(try await ids(notesInTheTrash, world.database).count))
        }
    }

    /// The app ends before a step; the next launch's Reset goes on from what the disk says.
    @Test(arguments: MeasuringResetStep.allCases)
    func cutShortAndAskedAgainAtTheNextLaunch(_ step: MeasuringResetStep) async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let hands = Hands()
            let sitting = aSitting(in: world, hands: hands)
            #expect(await sitting.make() == .ready)
            let made = record.table
            record.turnAll(on: true)
            hands.at = { if $0 == .resetting(step) { throw CancellationError() } }
            let why = OpsRefusalCopy.sentence(for: CancellationError(), roads: .phone)
            #expect(await sitting.reset() == .refused(why))
            #expect(sitting.progress == .failed(why))
            // What stands in the memory is on the disk before the next launch reads it.
            record.file.flush(waiting: true)

            let launched = try world.relaunched()
            #expect(launched.table.book == made.book && launched.table.notes == made.notes, "all of it is named still")
            let nothingIsDone = step == .stoppingTheMaking || step == .closingTheVisits
            #expect(launched.table.state == (nothingIsDone ? .ready : .underWay))
            #expect(launched.isOn == nothingIsDone)

            let isKept = step == .emptyingTheTable
            #expect(
                await aSitting(in: world, record: launched, hands: Hands()).reset()
                    == .done(notesStood: true, keptAs: isKept ? nil : "record-1.txt"))
            try await expectAllOfItReset(made, launched, world)
            #expect(try recordFiles(world) == ["record-1.txt"], "kept once")
        }
    }

    /// The library refuses: nothing has gone, the table names all of it, the record is not put aside. Asked again when the
    /// library lets it, it goes on, and somebody's own note stays.
    @Test func aFinishedBookWithSomebodysNoteInItStopsIt() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = aSitting(in: world, hands: Hands())
            #expect(await sitting.make() == .ready)
            let made = record.table
            let book = try #require(made.book)
            record.turnAll(on: true)
            let theirs = try await world.session.runner.run { _ -> String in
                let quiet = Operations(undoStack: nil)
                let note = try quiet.newPostInReading(book, title: "S").id
                try quiet.lockReading(book)
                return note
            }

            let why = OpsRefusalCopy.sentence(for: OperationError.lockedReading(id: book), roads: .phone)
            let refused = await sitting.reset()
            #expect(refused == .refused(why))
            #expect(refused.sentence == "\(why) The reset is not finished. Reset again to go on with it.")
            #expect(record.table.state == .underWay && record.table.notes == made.notes && !record.isOn)
            #expect(try await ids(notesInTheTrash, world.database).isEmpty)
            #expect(world.own.lines.isEmpty == false && FileManager.default.fileExists(atPath: record.file.url.path))

            try await world.session.runner.run { _ in try Operations(undoStack: nil).unlockReading(book) }
            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            #expect(try await ids(notesStanding, world.database) == [theirs])
            #expect(try await ids(notesInTheTrash, world.database) == Set(made.notes.map(\.id)))
        }
    }

    @Test func askedTwiceItIsOne() async throws {
        try await withAMeasuringWorld { world in
            let hands = Hands()
            let sitting = aSitting(in: world, hands: hands)
            #expect(await sitting.make() == .ready)
            let made = world.own.record.table
            hands.steps = []
            async let one = sitting.reset()
            async let other = sitting.reset()
            let answers = await [one, other]
            #expect(answers == Array(repeating: .done(notesStood: true, keptAs: "record-1.txt"), count: 2))
            #expect(hands.steps == theWholeReset)
            try await expectAllOfItReset(made, world.own.record, world)

            // And once more, with nothing left: no refusal, and nothing changes.
            #expect(await sitting.reset() == .done(notesStood: false, keptAs: nil))
            try await expectAllOfItReset(made, world.own.record, world)
            #expect(try recordFiles(world) == ["record-1.txt"])
        }
    }

    @Test func whereNothingWasMadeNothingIsWritten() async throws {
        try await withAMeasuringWorld { world in
            let theirs = try await makePost(world.session, blocks: ["Somebody's own words."])
            let answer = await aSitting(in: world, hands: Hands()).reset()
            #expect(answer == .done(notesStood: false, keptAs: nil))
            #expect(answer.sentence == "There was nothing to reset. Recording is off.")
            #expect(MeasuringTableFile(url: world.tableURL).read() == .missing)
            #expect(try recordFiles(world).isEmpty)
            #expect(try await ids(notesStanding, world.database) == [theirs])
        }
    }

    /// The table's file is there and cannot be read. A launch says so and a Reset does, and neither touches the file; what a
    /// Reset can still do it does. A making writes a whole table in its place, and it is said no more.
    @Test func aTableThatCannotBeReadIsSaidUntilTheNextMaking() async throws {
        try await withAMeasuringWorld { world in
            let theirs = try await makePost(world.session, blocks: ["Somebody's own words."])
            let broken = Data("{ not a table".utf8)
            try broken.write(to: world.tableURL)
            let launched = try world.relaunched()
            let sitting = aSitting(in: world, record: launched, hands: Hands())
            #expect(sitting.progress == .tableUnreadable)
            #expect(sitting.progressSentence == MeasuringSentences.tableUnreadable)

            let first = await sitting.reset()
            #expect(first == .tableUnreadable(keptAs: nil))
            #expect(first.sentence == "\(MeasuringSentences.tableUnreadable) Recording is off.")
            launched.turnAll(on: true)
            launched.file.append(MeasuringRecordEntry(at: nil, event: .lines(["one"])))
            let second = await sitting.reset()
            #expect(second == .tableUnreadable(keptAs: "record-1.txt"))
            #expect(second.sentence == "\(MeasuringSentences.tableUnreadable) Recording is off. "
                + "The recording so far is kept. Export hands it over too.")
            #expect(!launched.isOn && MeasuringProbe.allCases.allSatisfy { !launched.switchIsOn($0) })
            #expect(sitting.progress == .tableUnreadable, "a Reset makes it no better")
            #expect(try Data(contentsOf: world.tableURL) == broken)
            #expect(try await ids(notesStanding, world.database) == [theirs])

            #expect(await sitting.make() == .ready)
            #expect(sitting.progressSentence == "Ready. 29 notes.")
            #expect(MeasuringTableFile(url: world.tableURL).read() == .table(launched.table))
            #expect(launched.table.notes.count == 29)
            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-2.txt"))
            #expect(sitting.progress == .notMade)
            let next = try world.relaunched()
            #expect(aSitting(in: world, record: next, hands: Hands()).progress == .notMade)
        }
    }

    /// One past the highest number there, never a name that is taken.
    @Test func aRecordIsKeptUnderTheNextNumber() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        let file = own.record.file
        #expect(try file.putAside() == nil, "there is no file yet")
        try FileManager.default.createDirectory(at: own.folder, withIntermediateDirectories: true)
        let earlier = own.folder.appendingPathComponent("record-4.txt")
        try Data("earlier\n".utf8).write(to: earlier)

        file.append(MeasuringRecordEntry(at: nil, event: .lines(["one"])))
        let kept = try #require(try file.putAside())
        #expect(kept.lastPathComponent == "record-5.txt")
        #expect(try String(contentsOf: kept, encoding: .utf8) == "one\n", "what was pending is in it")
        #expect(!FileManager.default.fileExists(atPath: file.url.path))
        file.append(MeasuringRecordEntry(at: nil, event: .lines(["two"])))
        #expect(try file.contents() == "two\n")
        #expect(try String(contentsOf: kept, encoding: .utf8) == "one\n")
        #expect(try String(contentsOf: earlier, encoding: .utf8) == "earlier\n")
    }
}

// MARK: - The start of recording

/// What hands did to a book that was made whole.
struct MeasuringHandsOnTheBook: Sendable, CustomTestStringConvertible {
    let testDescription: String
    let act: @Sendable (Operations, MeasuringTable, String) throws -> Void

    static let all = [
        Self(testDescription: "a note deleted") { quiet, table, _ in try quiet.deleteContainer(table.notes[3].id) },
        Self(testDescription: "a note taken out of the book") { quiet, table, book in
            try quiet.removePostFromReading(table.notes[3].id, from: book)
        },
        Self(testDescription: "the book deleted") { quiet, _, book in _ = try quiet.deleteReading(book) },
    ]
}

@MainActor
@Suite("VM-297 — the start of recording", .serialized)
struct MeasuringStartTests {
    private func everythingIsOff(_ record: MeasuringRecord) -> Bool {
        !record.isOn && MeasuringProbe.allCases.allSatisfy { !record.switchIsOn($0) }
    }

    /// Each header in the file with what stands under it, the first one first.
    private func headers(of record: MeasuringRecord) throws -> [String] {
        Array(try record.file.contents().components(separatedBy: "RECORD format ").dropFirst())
    }

    /// The switch alone, as a person turns it, and then what an opening asks first. One header is owed for all the changes
    /// since the last one was written.
    @Test func aSwitchTurnedByHandOwesOneHeader() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            #expect(await aSitting(in: world, hands: Hands()).make() == .ready)
            record.isOn = true
            record.writeHeader()
            let two = try headers(of: record)
            try #require(two.count == 2, "the making's and the switch's")
            #expect(two[0].contains("\n  Record off · "))
            #expect(two[1].contains("\n  Record on · "))

            record.isOn = true
            record.writeHeader()
            let still = try headers(of: record)
            #expect(still == two, "the same answer owes none")

            record.isOn = false
            record.isOn = true
            record.writeHeader()
            record.writeHeader()
            let three = try headers(of: record)
            #expect(three.count == 3, "off and on again owes one")
            #expect(three.last?.contains("\n  Record on · ") == true)
        }
    }

    /// A probe's switch by the rule Record's has, and the four together: one header is owed for however many changed, and
    /// it names each.
    @Test func theProbesSwitchesOweOneHeaderAndItNamesThem() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        let record = own.record
        /// Asked for twice, as two openings would, and answers the headers that then stand in the file.
        func afterTwoAskings() throws -> [String] {
            record.writeHeader()
            record.writeHeader()
            return try headers(of: record)
        }
        #expect(try afterTwoAskings().count == 1)

        record.turn(.keyboardBack, on: true)
        let two = try afterTwoAskings()
        try #require(two.count == 2, "a switch turned owes one")
        #expect(two[0].contains("\n  Record off · the probes' switches: probe 1 off, probe 2 off, probe 3 off\n"))
        #expect(two[1].contains("\n  Record off · the probes' switches: probe 1 off, probe 2 on, probe 3 off\n"))

        record.turn(.keyboardBack, on: true)
        #expect(try afterTwoAskings().count == 2, "the same answer owes none")

        record.turnAll(on: true)
        let three = try afterTwoAskings()
        try #require(three.count == 3, "the four together owe one")
        #expect(three[2].contains("\n  Record on · the probes' switches: probe 1 on, probe 2 on, probe 3 on\n"))
        record.turnAll(on: true)
        #expect(try afterTwoAskings().count == 3)
        record.turnAll(on: false)
        #expect(try afterTwoAskings().count == 4)
    }

    /// Record turned on over a note that stands open writes the header at once: with the four turned on by one act that
    /// header has them all on, and no second one follows it.
    @Test func turnedOnOverAnOpenNoteTheHeaderHasAllFourOn() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            record.seeds.add(.forATest, postID: postID)
            let (model, surface) = await makeSurfaceEditor(world.session, postID: postID)
            let window = try measuringHost(surface)
            try #require(model.measuring == nil, "opened while Record was off")

            record.turnAll(on: true)
            record.writeHeader()
            let written = try headers(of: record)
            #expect(written.count == 1)
            #expect(written.first?.contains("\n  Record on · the probes' switches: probe 1 on, probe 2 on, probe 3 on\n") == true)
            #expect(written.first?.contains(" · opened before Record was on: ") == true, "it was written at once")

            await model.teardown()
            _ = surface.textView.resignFirstResponder()
            window.isHidden = true
            window.rootViewController = nil
        }
    }

    /// A note of somebody's own in the book hinders nothing. The visits stand under a header that says "Record on", and the
    /// switches are as they were left at the next launch.
    @Test func theSwitchesAndTheHeader() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = aSitting(in: world, hands: Hands())
            #expect(await sitting.make() == .ready)
            #expect(everythingIsOff(record))
            let made = record.table
            let book = try #require(made.book)
            _ = try await world.session.runner.run { _ in
                try Operations(undoStack: nil).newPostInReading(book, title: "S").id
            }

            #expect(await sitting.startRecording() == .recording(book: book))
            #expect(await sitting.startRecording() == .recording(book: book), "asked twice, the same")
            for one in [record, try world.relaunched()] {
                #expect(one.isOn && MeasuringProbe.allCases.allSatisfy { one.switchIsOn($0) })
            }
            #expect(record.table == made)

            let (model, surface) = await makeSurfaceEditor(world.session, postID: made.notes[1].id)
            #expect(model.measuring != nil)
            await model.teardown()
            withExtendedLifetime(surface) {}
            let lines = world.own.lines
            let headers = lines.indices.filter { lines[$0].hasPrefix("RECORD format ") }
            let visit = try #require(lines.firstIndex { $0.hasPrefix("== visit 1 ") })
            try #require(headers.count == 2, "the making's and the recording's")
            #expect(headers[1] < visit)
            #expect(lines[headers[0]..<headers[1]].contains { $0.hasPrefix("  Record off · ") })
            #expect(lines[headers[1]..<visit].contains { $0.hasPrefix("  Record on · ") })
        }
    }

    /// Each refusal in its own words, and nothing turned on by any of them.
    @Test func refusedUntilTheNotesAreReady() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            #expect(
                await aSitting(in: world, hands: Hands()).startRecording() == .refused(MeasuringSentences.notMade))

            // While they are being made, and after a making that ended early.
            let hands = Hands()
            let half = aSitting(in: world, hands: hands)
            hands.at = { [unowned hands] step in
                if step == .note(2, of: 29) { hands.askToRecord() }
                if step == .note(12, of: 29) { throw CancellationError() }
            }
            #expect(await half.make() == .notMade)
            #expect(await half.startRecording() == .refused(MeasuringSentences.notFinished))

            // While they are being taken away, and after that.
            hands.at = { [unowned hands] step in
                if step == .resetting(.takingTheNotesAway) { hands.askToRecord() }
            }
            #expect(await half.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            #expect(await half.startRecording() == .refused(MeasuringSentences.notMade))

            try #require(hands.starts.count == 2)
            #expect(await hands.starts[0].value == .refused(MeasuringSentences.beingMade))
            #expect(await hands.starts[1].value == .refused(MeasuringSentences.beingReset))
            #expect(everythingIsOff(record))
            let launched = try world.relaunched()
            #expect(everythingIsOff(launched))
        }
    }

    /// The table says "ready" and the library does not hold it any more: nothing is turned on, and a Reset makes room.
    @Test(arguments: MeasuringHandsOnTheBook.all)
    func refusedWhereTheNotesAreNoLongerWhole(_ hands: MeasuringHandsOnTheBook) async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = aSitting(in: world, hands: Hands())
            #expect(await sitting.make() == .ready)
            let made = record.table
            let book = try #require(made.book)
            try await world.session.runner.run { _ in try hands.act(Operations(undoStack: nil), made, book) }

            #expect(await sitting.startRecording() == .refused(MeasuringSentences.notWhole))
            #expect(everythingIsOff(record))
            #expect(record.table == made)

            #expect(await sitting.reset() == .done(notesStood: true, keptAs: "record-1.txt"))
            #expect(try await ids(notesInTheTrash, world.database) == Set(made.notes.map(\.id)))
            #expect(await sitting.make() == .ready)
            let next = try #require(record.table.book)
            #expect(await sitting.startRecording() == .recording(book: next))
        }
    }
}

// MARK: - The app's one sitting

@MainActor
@Suite("VM-297 — the sitting a screen finds, and the starter work in words", .serialized)
struct MeasuringSittingsTests {
    /// The same session told again has the same sitting; another session has another, and a making of the first goes no
    /// further.
    @Test func oneSittingForOneSession() async throws {
        try await withAMeasuringWorld { world in
            let sittings = MeasuringSittings()
            #expect(sittings.current == nil)
            let watched = Watched()
            let (goOn, letItGo) = AsyncStream.makeStream(of: Void.self)
            sittings.opened(world.session) {
                watched.booksAtTheStarterWork.append(0)
                for await _ in goOn { break }
                return "nothing to do"
            }
            let first = try #require(sittings.current)
            sittings.opened(world.session) { "another" }
            #expect(sittings.current === first)

            let making = Task { await first.make() }
            await settleEditor(until: { !watched.booksAtTheStarterWork.isEmpty })
            try #require(!watched.booksAtTheStarterWork.isEmpty, "the starter work is under way")
            sittings.opened(AppSession(database: world.database)) { "nothing to do" }
            let second = try #require(sittings.current)
            #expect(second !== first)
            letItGo.yield()
            letItGo.finish()
            #expect(await making.value == .notMade)
            #expect(world.own.record.table.state == .underWay)
            #expect(try await ids(notesStanding, world.database).isEmpty)
            #expect(second.progress == .notMade)
        }
    }

    /// Every kind has words, and what an outcome carries is not among them.
    @Test func theStarterWorkIsToldByItsKindAlone() {
        let journals: [MobileStarterJournal.Outcome?] = [
            nil, .alreadySeeded, .storeNotNew, .accountOwned, .seeded(readingID: "carried"), .refused("carried"),
        ]
        let samples: [SampleLibrarySeeder.Outcome] = [
            .alreadySeeded, .alreadyPresent, .deletedByTheReader, .awaitingFirstSync,
            .seeded(readingID: "carried", stories: 13), .existingStore, .freshnessUntaken, .refused("carried"),
        ]
        var told = [MeasuringStarterWork.words(for: .alreadyRan), MeasuringStarterWork.words(for: .accountOwned)]
        for journal in journals {
            for sample in samples { told.append(MeasuringStarterWork.words(for: .ran(journal: journal, sample: sample))) }
        }
        #expect(told.count == 50)
        #expect(told.allSatisfy { !$0.isEmpty && !$0.contains("carried") && !$0.contains("\n") })
        #expect(told.contains("the starter Journal made · the sample library made, 13 stories"))
    }
}
