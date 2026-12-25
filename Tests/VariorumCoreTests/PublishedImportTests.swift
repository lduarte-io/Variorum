import Foundation
import GRDB
import Testing
@testable import VariorumCore

private let readersFolder = ProcessInfo.processInfo.environment["VX24_READER_FIXTURES"]

/// A published file imported (`Operations.importPublished`): an ordinary note
/// that reads each named reading as the file did, by the working copy's import
/// and its one undo. And what a refused file leaves behind, which is nothing.
@Suite("A published file: import")
struct PublishedImportTests {
    private typealias File = VariorumFile

    private func texts(_ db: AppDatabase, _ postID: String, through lens: String? = nil) throws -> [String?] {
        try db.read { try Queries.renderPost($0, containerID: postID, throughLens: lens).map(\.text) }
    }

    /// The imported note against the piece it came from: every reading, by its
    /// name, and each Lens holding only where it differs from the opening one.
    private func expectReadsAsPublished(
        _ copy: Operations.WorkingCopyImport, _ data: Data, _ db: AppDatabase, _ location: SourceLocation = #_sourceLocation
    ) throws {
        var page = try ReaderPage(data)
        let opens = page.reads, openingPicks = page.picks
        #expect(try texts(db, copy.post.id) == opens, sourceLocation: location)
        #expect(copy.post.title == page.title, sourceLocation: location)
        let opening = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])["opening"] as? String
        let others = page.readings.filter { $0.id != opening }
        let lenses = try db.read { try Queries.lenses($0, post: copy.post.id) }
        #expect(lenses.map(\.name) == others.map(\.name), sourceLocation: location)
        for (lens, reading) in zip(lenses, others) {
            try page.go(to: reading.name)
            #expect(try texts(db, copy.post.id, through: lens.id) == page.reads, "\(reading.name)", sourceLocation: location)
            let differs = page.passages.filter { $0.takes.count > 1 && reading.picks[$0.id] != openingPicks[$0.id] }.count
            #expect(try db.read { try Queries.lensChoices($0, lens: lens.id) }.count == differs, sourceLocation: location)
        }
        // Its blocks and their takes, in order, and nothing else in the note.
        let fans = try db.read { db in try copy.blockIDs.map { try Queries.blockFan(db, blockID: $0) } }
        #expect(fans.map { $0.map(\.workingText) } == page.passages.map { $0.takes.map(\.text) }, sourceLocation: location)
        // What the note reads is each block's default too, as for any import.
        let shown = try db.read { try Queries.renderPost($0, containerID: copy.post.id).map(\.variantID) }
        let defaults = try db.read { db in try copy.blockIDs.map { try Block.fetchOne(db, key: $0)?.defaultVariantId } }
        #expect(defaults == shown, sourceLocation: location)
    }

    // MARK: - The examples

    @Test(arguments: 1...4)
    func anExampleLandsReadingEachReadingAsTheFileDoes(number: Int) throws {
        let data = try withLibrary(seed: 120) { ops, db, _ in try PublishingExample(number, ops, db).data() }
        try withLibrary(seed: 121) { ops, db, _ in
            let copy = try ops.importPublished(try File.published(from: data))
            try expectReadsAsPublished(copy, data, db)
        }
    }

    @Test func itLandsAsAnOrdinaryNoteWithNothingAddedToIt() throws {
        let data = try withLibrary(seed: 122) { ops, db, _ in try PublishingExample(3, ops, db).data() }
        try withLibrary(seed: 123) { ops, db, _ in
            let copy = try ops.importPublished(try File.published(from: data))
            let post = copy.post
            #expect(post.entryDate == nil && post.profile == nil && post.segmentationDefault == nil && post.wordTarget == nil)
            #expect(post.floatingNotes == nil && !post.locked && post.archivedAt == nil)
            #expect(copy.tagIDs.isEmpty && copy.versionIDs.isEmpty)
            #expect(copy.archivedBlockIDs.isEmpty && copy.leftBehindBlockIDs.isEmpty)
            let rows = try db.rows(ofNote: post.id)
            for table in ["commit_point", "block_comment", "block_tag", "post_tag", "edge", "reading_post", "reference"] {
                #expect(rows[table]?.isEmpty == true, "\(table)")
            }
            let blocks = try db.read { db in try copy.blockIDs.map { try #require(try Block.fetchOne(db, key: $0)) } }
            #expect(blocks.map(\.name) == [nil, nil, nil])
            #expect(blocks.map(\.blockPresentation) == [nil, BlockPresentation(color: "blue", emoji: "💡"), nil])
            for take in try #require(rows["variant"]).values {
                #expect(take["label"] == DatabaseValue.null && take["locked"] == 0.databaseValue)
                #expect(take["status"] == "active".databaseValue && take["parent_variant_id"] == DatabaseValue.null)
            }
            // The Lenses are as new as the import.
            let lenses = try db.read { try Queries.lenses($0, post: post.id) }
            #expect(lenses.allSatisfy { abs($0.createdAt.timeIntervalSince(post.createdAt)) < 60 })
        }
    }

    @Test(arguments: 1...4)
    func importedAndPublishedAgainItGivesTheSameReadings(number: Int) throws {
        let example = try withLibrary(seed: 124) { ops, db, _ in try PublishingExample(number, ops, db) }
        try withLibrary(seed: 125) { ops, db, _ in
            let file = try example.file()
            let copy = try ops.importPublished(file)
            let note = try db.wholeCopy(copy.post.id)
            var choices = Publishing.defaults(for: note)
            choices.noteReadingName = example.choices.noteReadingName
            let again = try Publishing.publish(note, choices)
            #expect(again.notices.isEmpty)
            #expect(again.file == file)
        }
    }

    @Test func aPieceThatWasNeverNamedLandsWithNoName() throws {
        try withLibrary(seed: 126) { ops, db, _ in
            for title in [nil, "", "  "] {
                let copy = try ops.importPublished(File.Published(
                    title: title, opening: "r1", passages: [.init(id: "p1", takes: [.init(id: "p1a", text: "One.")])],
                    readings: [.init(id: "r1", name: "Original", picks: [:])]))
                #expect(copy.post.title == nil && copy.post.entryDate == nil)
            }
        }
    }

    @Test func aReadingsNameLandsTrimmedAsEveryLensNameIs() throws {
        try withLibrary(seed: 127) { ops, db, _ in
            let copy = try ops.importPublished(File.Published(
                opening: "r1", passages: [.init(id: "p1", takes: [.init(id: "p1a", text: "One."), .init(id: "p1b", text: "Two.")])],
                readings: [.init(id: "r1", name: "Original", picks: ["p1": "p1a"]), .init(id: "r2", name: " Night\n", picks: ["p1": "p1b"])]))
            #expect(try db.read { try Queries.lenses($0, post: copy.post.id) }.map(\.name) == ["Night"])
        }
    }

    // MARK: - One act, one undo

    @Test func undoTakesItBackInOneEntryAndRedoReturnsTheSameRows() throws {
        try withLibrary(seed: 128) { ops, db, stack in
            let example = try PublishingExample(3, ops, db)
            let source = try db.rows(ofNote: example.post)
            let depth = stack.depth
            let copy = try ops.importPublished(try example.file())
            #expect(stack.depth == depth + 1 && stack.topLabel == "Import")
            let landed = try db.rows(ofNote: copy.post.id)
            #expect(landed.ids.isDisjoint(with: source.ids))
            for _ in 0..<2 {
                #expect(try stack.undo(with: ops) == "Import")
                #expect(try db.deletedAt("container", copy.post.id) != nil)
                #expect(try stack.redo(with: ops) == "Import")
                #expect(try db.rows(ofNote: copy.post.id).dropping(["updated_at"]) == landed.dropping(["updated_at"]))
            }
            #expect(try db.rows(ofNote: example.post) == source)
        }
    }

    @Test func aGestureOfAWorkingCopyAPublishedFileAndATextFileIsOneEntry() throws {
        try withLibrary(seed: 129) { ops, db, stack in
            let example = try PublishingExample(2, ops, db)
            let files = [try db.workingCopy(example.post), try example.data()]
            let text = try db.read { try Queries.variorumDocumentText($0, postID: example.post) }
            let depth = stack.depth, before = try db.fetchInt("SELECT COUNT(*) FROM container WHERE deleted_at IS NULL")
            let ids = try stack.withCompound(label: Operations.importUndoLabel, operations: ops) {
                var ids = try files.map { data in
                    switch try File.open(data) {
                    case .working(let note): try ops.importWorkingCopy(note).post.id
                    case .published(let file): try ops.importPublished(file).post.id
                    }
                }
                ids.append(try ops.importDocument(try VariorumDocumentFolder.note(named: "Platform.md", contents: text)).post.id)
                return ids
            }
            #expect(stack.depth == depth + 1)
            // Each as what it is: the working copy with its comments, the
            // published piece without.
            #expect(try db.rows(ofNote: ids[0])["block_comment"]?.count == 2)
            #expect(try db.rows(ofNote: ids[1])["block_comment"]?.count == 0)
            #expect(try stack.undo(with: ops) == "Import")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM container WHERE deleted_at IS NULL") == before)
            #expect(try stack.redo(with: ops) == "Import")
            for id in ids { #expect(try db.deletedAt("container", id) == nil) }
        }
    }

    @Test func itLandsInTheWingItIsGiven() throws {
        try withLibrary(seed: 130) { ops, db, _ in
            let file = try PublishingExample(1, ops, db).file()
            let wing = try ops.createWing(name: "Elsewhere")
            #expect(try ops.importPublished(file, wingId: wing.id).post.wingId == wing.id)
            #expect(throws: OperationError.wingNotFound(id: "gone")) { try ops.importPublished(file, wingId: "gone") }
        }
    }

    // MARK: - The reader's own two files

    /// A file the browser reader's lead made, as text, with the hash its bytes
    /// must have.
    private struct ReadersFile {
        let text: String
        let sha256: String
        var data: Data { Data(text.utf8) }
    }

    /// Opens on a reading that is not the first listed, its ids follow no
    /// pattern, and one take is published empty.
    private static let crossing = ReadersFile(
        text: """
            {
              "variorum": 1,
              "kind": "published",
              "title": "Crossing",
              "opening": "r7",
              "passages": [
                { "id": "p9", "takes": [ { "id": "t4", "text": "The ferry waits." }, { "id": "t1", "text": "The ferry has gone." } ] },
                { "id": "p2", "takes": [ { "id": "t8", "text": "Gulls argue on the rail.\\n\\nThe rope is still wet." }, { "id": "t3", "text": "" } ] },
                { "id": "p5", "takes": [ { "id": "t2", "text": "We cross at noon." }, { "id": "t6", "text": "We do not cross." } ] }
              ],
              "readings": [
                { "id": "r3", "name": "Noon", "picks": { "p9": "t4", "p2": "t8", "p5": "t2" } },
                { "id": "r7", "name": "Shore", "picks": { "p9": "t1", "p2": "t8", "p5": "t6" } },
                { "id": "r1", "name": "Bare", "picks": { "p9": "t4", "p2": "t3", "p5": "t6" } }
              ]
            }

            """,
        sha256: "f81bbcc9a442ced59edd453e80122f469c0771313897a2498b811848710dd18f")

    /// Its passage ids are two words that are also a working copy's fields.
    private static let fieldNames = ReadersFile(
        text: """
            {
              "variorum": 1,
              "kind": "published",
              "title": "Two plain words",
              "opening": "r1",
              "passages": [
                {
                  "id": "default",
                  "takes": [
                    { "id": "t1", "text": "The kettle is on." },
                    { "id": "t2", "text": "The kettle is cold." }
                  ]
                },
                {
                  "id": "chosen",
                  "takes": [
                    { "id": "t3", "text": "Someone is home." },
                    { "id": "t4", "text": "No one is home." }
                  ]
                }
              ],
              "readings": [
                { "id": "r1", "name": "Warm", "picks": { "default": "t1", "chosen": "t3" } },
                { "id": "r2", "name": "Cold", "picks": { "default": "t2", "chosen": "t4" } }
              ]
            }

            """,
        sha256: "dc664368f20e96415a53af4a09ca3b02e02c92ba21147e4f43112741b02a54a7")

    /// Each reading's name and what it reads.
    private func readings(_ data: Data) throws -> [PublishingExample.Read] {
        var page = try ReaderPage(data)
        return try page.readings.map {
            try page.go(to: $0.name)
            return .init(name: $0.name, texts: page.reads)
        }
    }

    @Test func theReadersTwoFilesAreAcceptedAndReadTheSameWrittenAgain() throws {
        for file in [Self.crossing, Self.fieldNames] {
            #expect(file.data.sha256 == file.sha256, "not the reader's bytes")
            let published = try File.published(from: file.data)
            #expect(try File.open(file.data) == .published(published))
            let again = try File.data(for: published)
            #expect(try readings(again) == readings(file.data))
            #expect(try ReaderPage(again).reads == ReaderPage(file.data).reads, "it opens on the same reading")
            #expect(try File.published(from: again) == published)
        }
    }

    @Test func theReadersTwoFilesLandReadingAsTheyDo() throws {
        try withLibrary(seed: 131) { ops, db, _ in
            let crossing = try ops.importPublished(try File.published(from: Self.crossing.data))
            try expectReadsAsPublished(crossing, Self.crossing.data, db)
            // Shore opens; Noon and Bare can each be returned to.
            let id = crossing.post.id, gulls = "Gulls argue on the rail.\n\nThe rope is still wet."
            #expect(try texts(db, id) == ["The ferry has gone.", gulls, "We do not cross."])
            #expect(try texts(db, id, through: crossing.lensIDs[0]) == ["The ferry waits.", gulls, "We cross at noon."])
            #expect(try texts(db, id, through: crossing.lensIDs[1]) == ["The ferry waits.", "", "We do not cross."])
            #expect(try db.read { try Queries.lenses($0, post: id) }.map(\.name) == ["Noon", "Bare"])
            // The two paragraphs are one block, and the empty take is a take.
            #expect(crossing.blockIDs.count == 3)
            let middle = try db.read { try Queries.blockFan($0, blockID: crossing.blockIDs[1]) }
            #expect(middle.map(\.workingText) == [gulls, ""])
            // Published again with everything ticked, the empty take too, it
            // gives the same three readings, the note's own listed first.
            let note = try db.wholeCopy(id)
            var choices = Publishing.defaults(for: note)
            choices.noteReadingName = "Shore"
            choices.takes = Set(note.blocks.flatMap(\.takes).map(\.id))
            let again = try readings(try File.data(for: try Publishing.publish(note, choices).file))
            let there = try readings(Self.crossing.data)
            #expect(again.sorted { $0.name < $1.name } == there.sorted { $0.name < $1.name })
            #expect(again.first?.name == "Shore")

            let words = try ops.importPublished(try File.published(from: Self.fieldNames.data))
            try expectReadsAsPublished(words, Self.fieldNames.data, db)
        }
    }

    // MARK: - Every file in the reader's folder

    /// The reader's lead's own outcome for each of its files: refused, or
    /// opened. A file this check answers differently is for the two leads to
    /// settle, never for this test.
    private static let readersOutcomes: [String: Bool] = [
        "refused-working": false, "refused-kind": false, "refused-number": false, "refused-belt-top": false,
        "refused-belt-passage": false, "refused-belt-take": false, "refused-belt-reading": false, "refused-callout": false,
        "1-second-opening-private": true, "2-both-openings-both-endings": true,
        "3-a-third-ending-no-reading-picks": true, "4-the-same-sentence-twice": true, "5-out-of-order": true,
        "ids-that-are-field-names": true, "unknown-fields": true, "markup": true, "formatted-poem": true, "callouts": true,
    ]

    /// Runs where `VX24_READER_FIXTURES` names the folder, which is in the
    /// site's repo: its files are read there and never copied here.
    @Test(.enabled(if: readersFolder != nil, "VX24_READER_FIXTURES names no folder"))
    func theCheckAnswersEveryFileOfTheReadersAsTheReaderDoes() throws {
        let folder = URL(filePath: try #require(readersFolder))
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".json") }.map { String($0.dropLast(5)) }.sorted()
        #expect(Set(names) == Set(Self.readersOutcomes.keys), "the folder has changed")
        try withLibrary(seed: 132) { ops, db, _ in
            for name in names {
                let data = try Data(contentsOf: folder.appending(path: name + ".json"))
                let file: File.Published
                do {
                    file = try File.published(from: data)
                } catch {
                    #expect(Self.readersOutcomes[name] == false, "\(name): refused here and opened by the reader")
                    print("reader's file | \(name) | \(data.sha256) | refused: \(error)")
                    continue
                }
                #expect(Self.readersOutcomes[name] == true, "\(name): opened here and refused by the reader")
                // Text is stored as it stands, markup included.
                try expectReadsAsPublished(try ops.importPublished(file), data, db)
                print("reader's file | \(name) | \(data.sha256) | opens, imports and reads as it does there")
            }
        }
    }

    // MARK: - The cases both sides hold

    /// One row of the shared table: a file, and whether both sides open it.
    private struct SharedCase {
        let name: String
        let opens: Bool
        let says: String
        let sha256: String

        /// `README.md`'s rows, each one `| file | refuse it or open it | what it is | hash |`.
        static func all(in table: String) -> [SharedCase] {
            table.split(separator: "\n").compactMap { line in
                let cells = line.split(separator: "|").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " `")) }
                guard cells.count == 4, cells[0].hasSuffix(".json"), ["refuse it", "open it"].contains(cells[1]) else { return nil }
                return SharedCase(name: cells[0], opens: cells[1] == "open it", says: cells[2], sha256: cells[3])
            }
        }
    }

    /// The rows this check answers otherwise than the table, each by a ruling:
    /// its decoder stops at 512 levels and a browser does not (P-24-S-3,
    /// `notes/plans/vx-24-execution-plan.md` §6k).
    private static let answeredOtherwise: Set<String> = ["s4-opens-600-deep.json"]

    /// The files of `shared/` in the reader's folder, one for each case the
    /// seven shared rules settle (`agreed-with-the-reader.md` §8), read by their
    /// bytes. Each is refused by both roads or opened by both, as the table has
    /// it, and one that opens reads as a reader has it.
    @Test(.enabled(if: readersFolder != nil, "VX24_READER_FIXTURES names no folder"))
    func theCheckAnswersEverySharedCaseAsTheTableDoes() throws {
        let folder = URL(filePath: try #require(readersFolder)).appending(path: "shared")
        let cases = SharedCase.all(in: try String(contentsOf: folder.appending(path: "README.md"), encoding: .utf8))
        let names = try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".json") }
        #expect(cases.map(\.name).sorted() == names.sorted(), "the table and the folder do not name the same files")
        #expect(cases.count == 104 && cases.count(where: \.opens) == 25, "the table has changed")

        func answer(_ read: () throws(File.Failure) -> File.Published?) -> (says: String, file: File.Published?) {
            do throws(File.Failure) {
                guard let file = try read() else { return ("opens as a working copy", nil) }
                return ("opens", file)
            } catch {
                return ("refused: \(error)", nil)
            }
        }
        var differ: [String] = []
        for shared in cases {
            let data = try Data(contentsOf: folder.appending(path: shared.name))
            #expect(data.sha256 == shared.sha256, "\(shared.name): not the bytes the table names")
            let published = answer { () throws(File.Failure) in try File.published(from: data) }
            let opened = answer { () throws(File.Failure) in
                if case .published(let file) = try File.open(data) { file } else { nil }
            }
            #expect(published.file == opened.file, "\(shared.name): one road opens it")
            print("shared case | \(shared.name) | \(shared.opens ? "open" : "refuse") | \(published.says)"
                + (opened.says == published.says ? "" : " | by its kind, \(opened.says)"))
            if (published.file != nil) != shared.opens { differ.append(shared.name) }
            guard shared.opens, let file = published.file, let opening = file.readings.first(where: { $0.id == file.opening })
            else { continue }
            let page = try ReaderPage(data)
            #expect(file.takes(in: opening).map(\.text) == page.reads, "\(shared.name)")
            #expect(file.title == (shared.says.hasSuffix("there is no title") ? nil : page.title), "\(shared.name)")
        }
        print("shared cases | \(cases.count) | answered as the table does but for \(differ.count): \(differ.joined(separator: ", "))")
        #expect(Set(differ) == Self.answeredOtherwise)
    }

    // MARK: - A refused file leaves nothing behind

    /// Every column of every table that holds `mark` anywhere in the library,
    /// the search index and the outbox among them.
    private func places(holding mark: String, in db: AppDatabase) throws -> [String] {
        try db.read { db in
            var found: [String] = []
            for table in try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type IN ('table', 'view') ORDER BY name") {
                for column in try Row.fetchAll(db, sql: "SELECT name FROM pragma_table_info(?)", arguments: [table]) {
                    let name: String = column["name"]
                    let count = try Int.fetchOne(
                        db, sql: "SELECT COUNT(*) FROM \"\(table)\" WHERE instr(CAST(\"\(name)\" AS TEXT), ?) > 0", arguments: [mark])
                    if count != 0 { found.append("\(table).\(name)") }
                }
            }
            return found
        }
    }

    @Test func aRefusedFileLeavesNoneOfItselfInTheLibrary() throws {
        try withLibrary(seed: 133) { ops, db, stack in
            _ = try PublishingExample(2, ops, db)
            for file in RefusedFile.all {
                let changes = try db.fetchInt("SELECT total_changes()"), depth = stack.depth
                // The door's own road: read by its bytes, then landed.
                let failure = try #require(throws: File.Failure.self) {
                    switch try File.open(file.data) {
                    case .working(let note): try ops.importWorkingCopy(note)
                    case .published(let piece): try ops.importPublished(piece)
                    }
                }
                #expect(failure == file.failure)
                #expect(throws: file.failure) { try File.published(from: file.data) }
                #expect(throws: file.failure) { try File.workingCopy(from: file.data) }
                #expect(try places(holding: file.mark, in: db) == [], "\(file.name)")
                #expect(try db.fetchInt("SELECT total_changes()") == changes, "a row was written")
                #expect(stack.depth == depth)
                let says = failure.importRefusal(fileNamed: file.name + ".json")
                #expect(!says.contains(file.mark) && !says.contains(file.kind), "\(says)")
            }
            // The search finds a mark that is there: a working copy is what
            // this door opens, and the published kind's own check refuses it.
            let working = RefusedFile.working
            #expect(throws: working.failure) { try File.published(from: working.data) }
            #expect(try places(holding: working.mark, in: db) == [])
            guard case .working(let note) = try File.open(working.data) else {
                Issue.record("a working copy did not open as one")
                return
            }
            try ops.importWorkingCopy(note)
            let held = try places(holding: working.mark, in: db)
            #expect(held.contains("container.title") && held.contains("variant.working_text"), "\(held)")
        }
    }
}

/// A made-up file with a mark that stands nowhere else, in its title and in a
/// take's text.
struct RefusedFile {
    let name: String
    let kind: String
    let mark: String
    /// What the published kind's own check says of it.
    let failure: VariorumFile.Failure
    let text: String
    var data: Data { Data(text.utf8) }

    /// Refused at every door on the Mac.
    static let all = [
        published(name: "unknown-kind", number: 1, kind: "almanac", mark: "MAC-KIND-3391", .unsupportedKind("almanac")),
        published(name: "unknown-number", number: 7, kind: "published", mark: "MAC-NUMBER-5527", .unsupportedVersion(7)),
    ]

    static let working = RefusedFile(
        name: "working-copy", kind: "working", mark: "MAC-WORKING-7714", failure: .unsupportedKind("working"),
        text: """
            {
              "variorum": 1,
              "kind": "working",
              "title": "MAC-WORKING-7714 a working copy",
              "blocks": [
                { "id": "b1", "chosen": "t1", "default": "t1",
                  "takes": [ { "id": "t1", "text": "MAC-WORKING-7714 the first take." }, { "id": "t2", "text": "MAC-WORKING-7714 the second take." } ] }
              ]
            }

            """)

    /// A file with nothing wrong in it but its header.
    private static func published(
        name: String, number: Int, kind: String, mark: String, _ failure: VariorumFile.Failure
    ) -> RefusedFile {
        RefusedFile(
            name: name, kind: kind, mark: mark, failure: failure,
            text: """
                {
                  "variorum": \(number),
                  "kind": "\(kind)",
                  "title": "\(mark) a file to refuse",
                  "opening": "r1",
                  "passages": [
                    { "id": "p1", "takes": [ { "id": "p1a", "text": "\(mark) the first take." }, { "id": "p1b", "text": "\(mark) the second take." } ] }
                  ],
                  "readings": [ { "id": "r1", "name": "\(mark) a reading", "picks": { "p1": "p1a" } } ]
                }

                """)
    }
}
