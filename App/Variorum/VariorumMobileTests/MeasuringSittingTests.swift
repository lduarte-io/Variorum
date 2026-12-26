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
            #expect(try await ids(booksStanding, world.database).count == 1)
            #expect(try await ids(notesStanding, world.database).count == 29)
        }
    }

    /// Nothing is made that the disk does not name first.
    @Test func whereTheDiskRefusesTheTableNothingIsMade() async throws {
        try await withAMeasuringWorld { world in
            // A folder stands where the table's file should.
            try FileManager.default.createDirectory(at: world.tableURL, withIntermediateDirectories: true)
            let watched = Watched()
            #expect(await aSitting(in: world, watched: watched).make() == .failed(OpsRefusalCopy.unexpectedFailure))
            #expect(watched.steps.isEmpty)
            #expect(try await ids(booksStanding, world.database).isEmpty)
            #expect(try await ids(notesStanding, world.database).isEmpty)
        }
    }
}
