import Foundation
import Testing
@testable import VariorumCore

/// The files the two sides are proven on (`notes/plans/vx-24/proof-with-the-reader.md`):
/// the Mac's own published files, each with the author's ticks as they stood
/// before anything was encoded, the result of holding the file against them,
/// and its hash.
///
/// They are made and checked on every run. `VX24_EXAMPLES_OUT=<folder>` keeps
/// them; without it they go to a folder that is removed.
/// One at a time: two of the tests write the same example into the one folder.
@Suite("The published file: the exchange files", .serialized)
struct PublishedExchangeFilesTests {
    /// Where one run writes.
    private struct Folder {
        let url: URL
        let isKept: Bool

        init() throws {
            let named = ProcessInfo.processInfo.environment["VX24_EXAMPLES_OUT"]
            isKept = named != nil
            url = named.map { URL(filePath: $0) }
                ?? FileManager.default.temporaryDirectory.appending(path: "vx24-examples-\(UUID().uuidString)")
            try FileManager.default.createDirectory(
                at: url.appending(path: "refusals"), withIntermediateDirectories: true)
        }

        func write(_ data: Data, _ name: String) throws { try data.write(to: url.appending(path: name), options: .atomic) }
        func write(_ lines: [String], _ name: String) throws {
            try write(Data((lines.joined(separator: "\n") + "\n").utf8), name)
        }
        func read(_ name: String) throws -> Data { try Data(contentsOf: url.appending(path: name)) }
        func remove() { if !isKept { try? FileManager.default.removeItem(at: url) } }
    }

    /// One example, written: the ticks first, from the note and the choices;
    /// then the file; then the file as it was read back from disk, held against
    /// the ticks.
    private func write(_ example: PublishingExample, to folder: Folder) throws {
        let ticks = PublishingTicks(example.note, example.choices)
        try folder.write(Data(ticks.markdown(name: example.name).utf8), "\(example.name).ticks.md")

        try folder.write(try example.data(), "\(example.name).json")
        let data = try folder.read("\(example.name).json")
        try folder.write(["\(data.sha256)  \(example.name).json"], "\(example.name).sha256")

        let findings = try ticks.held(against: data, around: PublishingExample.aroundTheNote)
        for finding in findings { #expect(finding.holds, "\(example.name): \(finding.says)") }
        #expect(ticks.readings.filter(\.ticked).map { .init(name: $0.name, texts: $0.texts) } == example.reads)
        var lines = [
            "# \(example.name): the file held against the author's ticks", "",
            """
            The file `\(example.name).json`, \(data.count) bytes, SHA-256 `\(data.sha256)`, read back from disk, \
            decoded as a browser decodes it, and held against `\(example.name).ticks.md` item by item. The words \
            searched for were looked for in the bytes and in every string of the decoded file.
            """, "",
        ]
        for finding in findings { lines.append("- \(finding.holds ? "holds" : "DOES NOT HOLD"): \(finding.says)") }
        let whole = findings.allSatisfy(\.holds)
        lines += ["", whole ? "All \(findings.count) items hold." : "NOT ALL ITEMS HOLD.", ""]
        lines.append("the preview: not checked, it does not exist yet")
        try folder.write(lines, "\(example.name).check.md")
    }

    @Test func eachExampleIsWrittenWithItsTicksItsCheckAndItsHash() throws {
        let folder = try Folder()
        defer { folder.remove() }
        for number in 1...4 {
            try withLibrary(seed: 140) { ops, db, _ in
                let example = try PublishingExample(number, ops, db)
                try write(example, to: folder)
                for kind in ["json", "ticks.md", "check.md", "sha256"] {
                    #expect(try !folder.read("\(example.name).\(kind)").isEmpty)
                }
                let check = String(decoding: try folder.read("\(example.name).check.md"), as: UTF8.self)
                #expect(check.hasSuffix("\nthe preview: not checked, it does not exist yet\n"))
                #expect(!check.contains("DOES NOT HOLD"))
                // The ticks say what stays private in words, a blank take and
                // an archived one named as what they are.
                let ticks = String(decoding: try folder.read("\(example.name).ticks.md"), as: UTF8.self)
                if number < 4 {
                    for line in [
                        "- unticked: take 1, “\(PlatformPoem.setAside)”",
                        "- unticked: take 3, an archived take, not offered: “\(PlatformPoem.archivedEnding)”",
                        "- unticked: take 5, a blank take", "- unticked: “Old”, a Lens",
                    ] { #expect(ticks.contains(line), "\(example.name).ticks.md has no line: \(line)") }
                }
                // The ticks name each callout frame among what goes out, and
                // the check holds the file to the same words.
                let frame = "passage 2's callout: kind “callout”, colour “blue”, emoji “💡”"
                let goesOut = ticks.components(separatedBy: "\n## ").filter { $0.hasPrefix("In the file") }.joined()
                #expect(goesOut.contains("\n- \(frame)\n") == (number < 4), "\(example.name).ticks.md")
                #expect(check.contains("\n- holds: \(frame): found\n") == (number < 4), "\(example.name).check.md")
                if number == 4 { #expect(!ticks.contains("callout")) }
            }
        }
    }

    @Test func theCheckFindsWhatDoesNotHold() throws {
        // The check is worth what it catches: a file that breaks one tick.
        try withLibrary(seed: 141) { ops, db, _ in
            let example = try PublishingExample(2, ops, db)
            let ticks = PublishingTicks(example.note, example.choices)
            func broken(_ change: (inout VariorumFile.Published) -> Void) throws -> [String] {
                var file = try example.file()
                change(&file)
                return try ticks.held(against: try VariorumFile.data(for: file), around: PublishingExample.aroundTheNote)
                    .filter { !$0.holds }.map(\.says)
            }
            #expect(try broken { _ in }.isEmpty)
            for (change, says): ((inout VariorumFile.Published) -> Void, String) in [
                ({ $0.passages[2].takes.append(.init(id: "p3c", text: PlatformPoem.setAside)) }, "ORCHARD-PRIVATE-73”: searched for"),
                ({ $0.passages[2].takes.append(.init(id: "p3c", text: "")) }, "unticked, a blank take"),
                ({ $0.passages[0].takes[0].text += " " }, "take 1, ticked, “A moth rests on the timetable.”"),
                ({ $0.passages[0].takes.swapAt(0, 1) }, "take 1, ticked, “A moth rests on the timetable.”"),
                ({ $0.passages[1].callout = nil }, "passage 2's callout"),
                ({ $0.passages[1].callout?.color = "sand" }, "passage 2's callout"),
                ({ $0.passages[0].callout = BlockPresentation() }, "passage 1 has no callout"),
                ({ $0.readings[1].picks["p1"] = "p1a" }, "the reading “Night”, ticked"),
                ({ $0.opening = "r2" }, "the file opens on “Morning”"),
                ({ $0.readings[1].name = "Old" }, "the reading “Old”, unticked"),
                ({ $0.title = "Platform \(PublishingExample.takeLabel)" }, "take labels"),
                ({ $0.title = "Platform, 2026-12-24" }, "a library's id or a date"),
                ({ $0.passages[1].takes[0].id = "t4" }, "every id in it"),
            ] {
                let found = try broken(change)
                #expect(found.contains { $0.contains(says) }, "\(says) was not caught: \(found)")
            }
        }
    }

    @Test func anEditAfterPublishingMakesANewFileAndLeavesTheFirst() throws {
        let folder = try Folder()
        defer { folder.remove() }
        try withLibrary(seed: 140) { ops, db, _ in
            let first = try PublishingExample(2, ops, db)
            try write(first, to: folder)
            let published = try folder.read("\(first.name).json")

            let edited = try PublishingExample.secondEdited(first, ops, db)
            try write(edited, to: folder)

            // The first file as it stands on disk after the edit.
            let after = try folder.read("\(first.name).json")
            #expect(after == published && after.sha256 == published.sha256)
            let again = try folder.read("\(edited.name).json")
            #expect(again != published)

            func reads(_ data: Data) throws -> [PublishingExample.Read] {
                var page = try ReaderPage(data)
                return try page.readings.map {
                    try page.go(to: $0.name)
                    return .init(name: $0.name, texts: page.reads)
                }
            }
            let (firstReads, secondReads) = (try reads(after), try reads(again))
            #expect(firstReads == first.reads && secondReads == edited.reads)
            func line(_ read: PublishingExample.Read) -> String {
                "- \(PublishingTicks.quoted(read.name)): " + read.texts.map(PublishingTicks.quoted).joined(separator: " · ")
            }
            let (old, new) = (try ReaderPage(after), try ReaderPage(again))
            func quoted(_ takes: [(id: String, text: String)]) -> String {
                takes.map { PublishingTicks.quoted($0.text) }.joined(separator: " · ")
            }
            typealias P = PublishingExample
            let (was, became) = (PublishingTicks.quoted(P.a), PublishingTicks.quoted("A moth sleeps on the timetable."))
            var lines = [
                "# Example 2, edited and published again", "",
                """
                `\(first.name).json` was published first. Then three things were changed in the note, and it was \
                published again as `\(edited.name).json`, with everything ticked as it is when a note is first published.
                """,
                "", "## What was edited in the note", "",
                "- the opening the note reads: it was \(was), and is now \(PublishingTicks.quoted(P.b))",
                "- the opening the Lens “Night” picks: it was \(PublishingTicks.quoted(P.b)), and is now the first take",
                "- the first take's words: \(was) became \(became)",
                "", "## What was ticked differently", "",
                """
                The first time, the line set aside as a take and the Lens “Old” were unticked. The second time nothing \
                was, so both are in the second file. The blank take is in neither, since it starts unticked.
                """,
                "", "## Where the two files differ", "", "The readings, as the first file has them:", "",
            ]
            for read in firstReads { lines.append(line(read)) }
            lines += ["", "The readings, as the second file has them:", ""]
            for read in secondReads { lines.append(line(read)) }
            lines += ["", "The takes a reader can choose:", ""]
            for place in old.passages.indices {
                let (one, two) = (quoted(old.passages[place].takes), quoted(new.passages[place].takes))
                if one != two { lines.append("- passage \(place + 1) held \(one); it holds \(two)") }
            }
            lines += [
                "", "## The first file, after the edit", "",
                "Its SHA-256 when it was published: `\(published.sha256)`", "",
                "Its SHA-256 read again from disk after the edit and the second publication: `\(after.sha256)`", "",
                "The second file's SHA-256: `\(again.sha256)`",
            ]
            try folder.write(lines, "\(edited.name).what-changed.md")
        }
    }

    @Test func theRefusedFilesAreWrittenWithWhatTheMacDid() throws {
        let folder = try Folder()
        defer { folder.remove() }
        try withLibrary(seed: 142) { ops, db, _ in
            var lines = [
                "# Three made-up files, and what the Mac did with each", "",
                "Each has a mark in its title and in its takes that stands nowhere else in the library it was offered to.", "",
            ]
            for file in RefusedFile.all + [.working] {
                try folder.write(file.data, "refusals/\(file.name).json")
                let data = try folder.read("refusals/\(file.name).json"), before = try db.fetchInt("SELECT total_changes()")
                var did = ""
                do {
                    switch try VariorumFile.open(data) {
                    case .working(let note):
                        let copy = try ops.importWorkingCopy(note)
                        #expect(file.kind == "working" && copy.post.title?.contains(file.mark) == true)
                        #expect(throws: file.failure) { try VariorumFile.published(from: data) }
                        did = "imported as a working copy, which is what the door is for; the published file's own check refuses it"
                    case .published:
                        Issue.record("\(file.name) opened as a published file")
                        did = "OPENED"
                    }
                } catch let failure as VariorumFile.Failure {
                    #expect(failure == file.failure)
                    #expect(try db.fetchInt("SELECT total_changes()") == before)
                    did = "refused, nothing written: \(failure.importRefusal(fileNamed: "\(file.name).json"))"
                }
                lines.append("- `\(file.name).json`, mark `\(file.mark)`, SHA-256 `\(data.sha256)`: \(did)")
            }
            try folder.write(lines, "refusals/what-the-mac-did.md")
        }
    }
}
