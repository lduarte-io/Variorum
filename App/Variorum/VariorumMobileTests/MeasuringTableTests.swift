//
//  MeasuringTableTests.swift
//  VariorumMobileTests
//
//  VM-297 — the table of the notes the build made: written, read back as a launch reads
//  it, and what is recorded by it (`notes/plans/vm-297-phone-editor-measuring-build.md`,
//  P6 and R-B44).
//

import Foundation
import Testing
import VariorumCore
@testable import VariorumMobile

private extension MeasuringTable.Note {
    static func aCopy(id: String) -> Self {
        Self(
            id: id, title: "1c · 4 spare", row: "1c", copy: 4, isSpare: true, marker: "ochre", probe: .heldWriter,
            cue: .idleClockThenRelease, change: nil)
    }

    static func aChange(id: String) -> Self {
        Self(
            id: id, title: "1e · 2", row: "1e", copy: 2, isSpare: false, marker: "walnut", probe: .smallChange, cue: nil,
            change: .longerAbove)
    }
}

@MainActor
@Suite("VM-297 — the table of the seeded notes, on the disk and at a launch", .serialized)
struct MeasuringTableTests {
    /// Opens the note as the app opens one, with `record` as the app's; answers whether the opening is recorded.
    private func isRecorded(_ postID: String, by record: MeasuringRecord, in world: MeasuringWorld) async throws -> Bool {
        try await MeasuringRecord.$inATest.withValue(record) {
            let (model, surface) = await makeSurfaceEditor(world.session, postID: postID)
            let answer = model.measuring != nil
            await model.teardown()
            withExtendedLifetime(surface) {}
            await record.writer.ordersHaveRun()
            return answer
        }
    }

    @Test func aRelaunchRecordsTheNotesOfTheTable() async throws {
        try await withAMeasuringWorld { world in
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            let table = MeasuringTable(
                state: .ready, book: "A book", notes: [.aCopy(id: postID), .aChange(id: "another")], markersUsed: 29)
            world.own.record.isOn = true
            world.own.record.turn(.heldWriter, on: true)
            try world.own.record.keep(table)

            let launched = try world.relaunched()
            #expect(launched.table == table, "read back as it was written")
            #expect(launched.isOn, "and the switch with it")
            #expect(launched.seeds["another"] == MeasuringSeededNote(
                row: "1e · 2", marker: "walnut", probe: "probe 1", cue: nil, change: .longerAbove))
            #expect(launched.seeds.notes.count == 2)
            #expect(launched.seeds[postID]?.isSpare == true && launched.seeds["another"]?.isSpare == false)

            #expect(try await isRecorded(postID, by: launched, in: world))
            let lines = try launched.file.contents().split(separator: "\n").map(String.init)
            #expect(lines.contains {
                $0.hasPrefix("== visit 1 · row 1c · 4 spare · marker ochre · armed: probe 3 · opened ")
            })
            #expect(lines.contains { $0.hasPrefix("== end of visit 1 ") })
        }
    }

    /// A book that was being made or taken away as the app ended: the table is kept, so that it can be cleaned up, and
    /// none of its notes is recorded.
    @Test func ofABookUnderWayNothingIsRecorded() async throws {
        try await withAMeasuringWorld { world in
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            world.own.record.isOn = true
            try world.own.record.keep(MeasuringTable(
                state: .underWay, book: "A book", notes: [.aCopy(id: postID)], markersUsed: 29))
            let launched = try world.relaunched()
            #expect(launched.table.book == "A book" && launched.table.state == .underWay)
            #expect(launched.seeds.notes.isEmpty)
            #expect(try await !isRecorded(postID, by: launched, in: world))
            #expect(try launched.file.contents().isEmpty)
        }
    }

    /// No table, bytes that are none, and one that names no book: nothing ends, nothing is recorded, and the memory is an
    /// empty table.
    @Test func aMissingAndABrokenTableRecordNothing() async throws {
        try await withAMeasuringWorld { world in
            let postID = try await makePost(world.session, blocks: ["Alpha beta."])
            world.own.record.isOn = true
            let file = MeasuringTableFile(url: world.tableURL)
            #expect(file.read() == .missing)

            for broken in [nil, "{ not a table", "", #"{"markersUsed":29,"notes":[],"state":"ready"}"#] {
                if let broken {
                    try Data(broken.utf8).write(to: world.tableURL)
                    #expect(file.read() == .unreadable, "\(broken)")
                }
                let launched = try world.relaunched()
                #expect(launched.table == MeasuringTable())
                #expect(launched.seeds.notes.isEmpty)
                #expect(try await !isRecorded(postID, by: launched, in: world))
                #expect(try launched.file.contents().isEmpty)
            }
        }
    }

    /// What a rehearsal adds by hand is recorded beside the table's notes, outlives a change of the table, and is not in
    /// the file.
    @Test func aNoteAddedByHandStaysInMemory() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            record.seeds.add(.forATest, postID: "by hand")
            try record.keep(MeasuringTable(
                state: .ready, book: "A book", notes: [.aCopy(id: "one"), .aChange(id: "two")], markersUsed: 29))
            #expect(Set(record.seeds.notes.keys) == ["by hand", "one", "two"])
            #expect(try !String(contentsOf: world.tableURL, encoding: .utf8).contains("by hand"))
            #expect(Set(try world.relaunched().seeds.notes.keys) == ["one", "two"])

            try record.keep(record.table.emptied)
            #expect(Set(record.seeds.notes.keys) == ["by hand"])
            #expect(record.table == MeasuringTable(markersUsed: 29), "the words used up are remembered")
            #expect(try world.relaunched().table == record.table)
        }
    }

    /// Where the disk refuses, the memory is as it was: nothing is recorded, or left unrecorded, on the strength of a table
    /// the next launch would not find.
    @Test func aTableTheDiskRefusesIsNotTakenInMemoryEither() async throws {
        try await withAMeasuringWorld { world in
            // A folder stands where the file should.
            try FileManager.default.createDirectory(at: world.tableURL, withIntermediateDirectories: true)
            let table = MeasuringTable(state: .ready, book: "A book", notes: [.aCopy(id: "one")], markersUsed: 29)
            #expect(throws: (any Error).self) { try world.own.record.keep(table) }
            #expect(world.own.record.table == MeasuringTable())
            #expect(world.own.record.seeds.notes.isEmpty)
        }
    }
}
