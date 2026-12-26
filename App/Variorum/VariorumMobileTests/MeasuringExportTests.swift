//
//  MeasuringExportTests.swift
//  VariorumMobileTests
//
//  VM-297 — the export as files: the record being written and every one a Reset kept
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, D-62's R-B56).
//

import Foundation
import Testing
import VariorumCore
@testable import VariorumMobile

@MainActor
@Suite("VM-297 — the export as files", .serialized)
struct MeasuringExportTests {
    private func say(_ line: String, in record: MeasuringRecord) {
        record.file.append(MeasuringRecordEntry(at: nil, event: .lines([line])))
    }

    private func names(_ files: [MeasuringRecord.ExportedFile]) -> [String] { files.map(\.url.lastPathComponent) }

    private func text(of file: MeasuringRecord.ExportedFile) throws -> String {
        try String(contentsOf: file.url, encoding: .utf8)
    }

    private func textFiles(in folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".txt") }.sorted()
    }

    @Test func withNoneTheAnswerIsEmptyAndNothingIsWritten() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        #expect(try own.record.exportFiles().isEmpty)
        #expect(!own.record.isAllFromBeforeAReset([]), "there is nothing it could be said of")
        #expect(!FileManager.default.fileExists(atPath: own.folder.path))
        // The same with the folder there, as the app's own is.
        try FileManager.default.createDirectory(at: own.folder, withIntermediateDirectories: true)
        #expect(try own.record.exportFiles().isEmpty)
        #expect(try textFiles(in: own.folder).isEmpty)
    }

    /// The second is the whole record again with what came since, in the first one's place.
    @Test func withOneAndTwiceInARow() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        let record = own.record
        say("one", in: record)
        let first = try record.exportFiles()
        try #require(names(first) == ["measuring-export.txt"])
        let before = try text(of: first[0])
        #expect(before.hasPrefix("EXPORT format "))
        #expect(before.hasSuffix("\none\n"), "what was pending is in it")
        #expect(first[0].bytes == before.utf8.count)

        say("two", in: record)
        let second = try record.exportFiles()
        try #require(names(second) == ["measuring-export.txt"])
        let after = try text(of: second[0])
        #expect(after.hasPrefix("EXPORT format "))
        #expect(after.components(separatedBy: "EXPORT format ").count == 2, "one header")
        #expect(after.hasSuffix("\none\ntwo\n"))
        #expect(!after.contains("COULD NOT BE READ WHOLE"), "a whole recording has no such line")
        #expect(second[0].bytes == after.utf8.count)
        #expect(try record.file.contents() == "one\ntwo\n", "the record itself is as it was")
        #expect(try textFiles(in: own.folder) == ["measuring-export.txt", "record.txt"])
    }

    /// A Reset takes the export that stands away and leaves the kept ones alone; they are handed over from then on, after
    /// the export of what is recorded next.
    @Test func afterAReset() async throws {
        try await withAMeasuringWorld { world in
            let record = world.own.record
            let sitting = MeasuringSitting(
                session: world.session, record: record, list: .sitting(longWords: 1_000), starterWork: { "nothing to do" })
            say("one", in: record)
            let before = try record.exportFiles()
            #expect(names(before) == ["measuring-export.txt"] && !record.isAllFromBeforeAReset(before))
            #expect(await sitting.reset() == .done(notesStood: false, keptAs: "record-1.txt"))
            #expect(try textFiles(in: world.own.folder) == ["record-1.txt"])

            let kept = try record.exportFiles()
            try #require(names(kept) == ["record-1.txt"], "nothing is recorded since, so there is no export")
            #expect(record.isAllFromBeforeAReset(kept))
            #expect(try text(of: kept[0]) == "one\n")
            #expect(kept[0].bytes == 4)

            say("two", in: record)
            let both = try record.exportFiles()
            try #require(names(both) == ["measuring-export.txt", "record-1.txt"])
            #expect(!record.isAllFromBeforeAReset(both), "though the kept one is still among them")
            let export = try text(of: both[0])
            #expect(export.hasSuffix("\ntwo\n") && !export.contains("\none\n"))
            #expect(await sitting.reset() == .done(notesStood: false, keptAs: "record-2.txt"))
            #expect(names(try record.exportFiles()) == ["record-1.txt", "record-2.txt"])
        }
    }

    /// By their numbers, and no other file of the folder among them.
    @Test func theKeptOnesInTheirOrder() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        try FileManager.default.createDirectory(at: own.folder, withIntermediateDirectories: true)
        for name in ["record-10.txt", "record-9.txt", "record-2.txt", "record-x.txt", "other-1.txt", "record-3.log"] {
            try Data("\(name)\n".utf8).write(to: own.folder.appendingPathComponent(name))
        }
        #expect(names(try own.record.exportFiles()) == ["record-2.txt", "record-9.txt", "record-10.txt"])
        say("one", in: own.record)
        #expect(try own.record.beginAnotherFile() == "record-11.txt")
        let files = try own.record.exportFiles()
        #expect(names(files) == ["record-2.txt", "record-9.txt", "record-10.txt", "record-11.txt"])
        for file in files.dropLast() {
            let whole = try text(of: file)
            #expect(whole == "\(file.url.lastPathComponent)\n", "left alone")
        }
    }

    /// A write that was cut in the middle of a letter costs that letter: every word before it is handed over, the header
    /// says how many letters are broken, and the recording keeps its bytes.
    @Test func aLetterCutInTheMiddleCostsNoWord() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        let record = own.record
        say("one", in: record)
        record.file.flush(waiting: true)
        var cut = try Data(contentsOf: record.file.url)
        cut.append(contentsOf: Data("caf".utf8))
        cut.append(0xC3)  // the first of the two bytes of U+00E9
        try cut.write(to: record.file.url)

        let files = try record.exportFiles()
        try #require(names(files) == ["measuring-export.txt"], "the recording is not left out")
        let export = try text(of: files[0])
        #expect(export.hasPrefix("EXPORT format "))
        #expect(export.hasSuffix("\none\ncaf\u{FFFD}"))
        #expect(export.contains("\n  LETTERS THAT COULD NOT BE READ WHOLE: 1, each standing below as U+FFFD\n"))
        #expect(export.components(separatedBy: "\u{FFFD}").count == 2, "the character stands in the broken place alone")
        #expect(files[0].bytes == export.utf8.count)
        #expect(try Data(contentsOf: record.file.url) == cut, "the recording itself is as it was")
    }

    /// A recording that is there and that the disk does not give is an error, and never the answer for "no recording". A
    /// folder under its name is there and cannot be read as a file.
    @Test func aRecordingThatCannotBeReadIsAnError() throws {
        let own = try MeasuringTestRecord(on: false)
        defer { own.discard() }
        try FileManager.default.createDirectory(at: own.record.file.url, withIntermediateDirectories: true)
        #expect(throws: (any Error).self) { try own.record.exportFiles() }
        #expect(try textFiles(in: own.folder) == ["record.txt"], "no export is written")
    }
}
