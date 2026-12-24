//
//  VariorumFileImportTests.swift
//  VariorumTests
//
//  File ▸ Import… reading a Variorum file: a working copy, or a published
//  file. The format and the two import operations are core-pinned
//  (`VariorumFileCodecTests`, `PublishedFileCodecTests`, `WorkingCopyTests`,
//  `PublishedImportTests`). Here: the door over real files on disk — that a
//  file is told by its bytes and never by its name, what each kind becomes,
//  what the door says, and that a gesture lands whole, as one undo entry, or
//  not at all. The text format's half of the door is `DocumentImportDoorTests`.
//

import Dependencies
import Foundation
import GRDB
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

@MainActor
private func withDoorSession<T>(
    _ body: @MainActor (AppSession) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        $0.uuid = .incrementing
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 24))
    } operation: { @MainActor in
        try await body(AppSession(database: db))
    }
}

@MainActor
@Suite("Import… reads a Variorum file")
struct VariorumFileImportTests {
    // MARK: - The files

    private static let made = Date(timeIntervalSince1970: 1_780_000_000)

    /// The poem the screens are drawn with, and the counts its receipt says:
    /// three blocks, seven takes, one Lens, one comment, two saved Versions. An
    /// archived take, a block set aside with a take and a comment of its own, and
    /// a commit come with it and are counted nowhere.
    private static func platform(title: String? = "Platform", tags: [String] = []) -> VariorumFile.Note {
        func block(_ id: String, _ takes: [VariorumFile.Take], comments: [String] = []) -> VariorumFile.Block {
            VariorumFile.Block(
                id: id, chosenTake: takes[0].id, defaultTake: takes[0].id, takes: takes,
                comments: comments.enumerated().map { .init(id: "\(id)m\($0)", text: $1, written: made) })
        }
        func version(_ id: String) -> VariorumFile.Version {
            VariorumFile.Version(id: id, saved: made, title: title, blocks: [
                block("\(id)b", [.init(id: "\(id)t", text: "A moth.")]),
            ])
        }
        return VariorumFile.Note(
            title: title, tagPaths: tags, entryDate: title == nil ? "2026-12-20" : nil,
            blocks: [
                block("b1", [
                    .init(id: "t1", text: "A moth rests on the timetable.", commits: [
                        .init(id: "c1", text: "A moth rests.", kind: .manual, made: made),
                    ]),
                    .init(id: "t2", text: "The timetable flutters."),
                    .init(id: "t3", text: "The board flickers.", archived: true),
                ]),
                block("b2", [.init(id: "t4", text: "The porter has gone home.\n\nOne blue lamp remains.")]),
                block("b3", [
                    .init(id: "t5", text: "Your train is early."), .init(id: "t6", text: "I am late.", label: "night"),
                    .init(id: "t7", text: "Nobody meets the last train."), .init(id: "t8", text: ""),
                ], comments: ["Too quiet?"]),
            ],
            archivedBlocks: [
                .init(block: block("b4", [.init(id: "t9", text: "A cold bench.")], comments: ["Keep this?"]), left: made, place: 1),
            ],
            lineage: ["v1", "v2"].map { .init(block: "\($0)b", from: "b1", kind: .version, act: "manual", made: made) },
            lenses: [.init(id: "l1", name: "Night", made: made, picks: ["b3": "t6"])],
            versions: [version("v1"), version("v2")])
    }

    /// The same poem as a reader gets it, opening on its second reading.
    private static let edition = VariorumFile.Published(
        title: "Platform", opening: "r2",
        passages: [
            .init(id: "p1", takes: [
                .init(id: "p1a", text: "A moth rests on the timetable."), .init(id: "p1b", text: "The timetable flutters."),
            ]),
            .init(id: "p2", takes: [.init(id: "p2a", text: "The porter has gone home.\n\nOne blue lamp remains.")]),
            .init(id: "p3", takes: [
                .init(id: "p3a", text: "Your train is early."), .init(id: "p3b", text: "I am late."),
                .init(id: "p3c", text: "Nobody meets the last train."),
            ]),
        ],
        readings: [
            .init(id: "r1", name: "Original", picks: ["p1": "p1a", "p3": "p3a"]),
            .init(id: "r2", name: "Night", picks: ["p1": "p1a", "p3": "p3b"]),
        ])

    private static func bytes(_ note: VariorumFile.Note) throws -> Data { try VariorumFile.data(for: note) }
    private static func bytes(_ piece: VariorumFile.Published) throws -> Data { try VariorumFile.data(for: piece) }

    /// A folder of files on disk, gone when `body` returns.
    private func withFiles<T>(
        _ files: [String: Data], _ body: (URL) async throws -> T
    ) async throws -> T {
        let scratch = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-file-\(UUID().uuidString)", isDirectory: true)
        let root = scratch.appendingPathComponent("picked", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: scratch) }
        for (path, contents) in files {
            let url = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try contents.write(to: url)
        }
        return try await body(root)
    }

    private func text(_ words: String) -> Data { Data(words.utf8) }

    /// Runs `gesture`, which has to refuse, and holds the library to what it was:
    /// no row written, nothing to undo, nothing opened.
    private func refusal(
        _ session: AppSession, _ location: SourceLocation = #_sourceLocation,
        _ gesture: () async -> DocumentImportSpeech
    ) async throws -> String {
        func written() async throws -> Int {
            try await session.database.write { try Int.fetchOne($0, sql: "SELECT total_changes()") ?? -1 }
        }
        let before = try await written(), depth = session.undoStack.depth
        let speech = await gesture()
        #expect(speech.kind == .refusal, "\(speech.text)", sourceLocation: location)
        #expect(speech.opens == nil, sourceLocation: location)
        #expect(try await written() == before, "a row was written", sourceLocation: location)
        #expect(session.undoStack.depth == depth, sourceLocation: location)
        return speech.text
    }

    /// The live notes, by title.
    private func notes(_ session: AppSession) async throws -> [String] {
        try await session.database.read {
            try String.fetchAll($0, sql: """
                SELECT COALESCE(title, '(untitled)') FROM container
                WHERE kind = 'post' AND deleted_at IS NULL AND archived_at IS NULL ORDER BY 1
                """)
        }
    }

    private func contents(_ session: AppSession, of speech: DocumentImportSpeech) async throws -> VariorumFile.Note? {
        guard case .post(let postID)? = speech.opens else { return nil }
        return try await session.database.read { try Queries.workingCopy($0, postID: postID) }
    }

    // MARK: - Each kind lands as what it is

    @Test func aWorkingCopyLandsWholeAndOpens() async throws {
        try await withDoorSession { session in
            try await withFiles(["Platform.variorum": Self.bytes(Self.platform())]) { root in
                let speech = await DocumentImporter.importURLs(
                    [root.appendingPathComponent("Platform.variorum")], session: session)
                #expect(speech.kind == .receipt)
                #expect(speech.text == "Imported “Platform”: 3 blocks, 7 takes, 1 Lens, 1 comment, 2 saved Versions · ⌥⌘Z undoes")
                let sent = Self.platform(), landed = try #require(try await contents(session, of: speech))
                #expect(landed.title == "Platform")
                #expect(landed.blocks.map { $0.takes.map(\.text) } == sent.blocks.map { $0.takes.map(\.text) })
                #expect(landed.blocks.map { $0.shownTake?.text } == sent.blocks.map { $0.shownTake?.text })
                #expect(landed.blocks[2].comments.map(\.text) == ["Too quiet?"])
                #expect(landed.lenses.map(\.name) == ["Night"])
                // What the receipt does not count came too.
                #expect(landed.blocks[0].takes.map(\.archived) == [false, false, true])
                #expect(landed.blocks[0].takes[0].commits.map(\.text) == ["A moth rests."])
                #expect(landed.archivedBlocks.map { $0.block.takes[0].text } == ["A cold bench."])
                #expect(landed.versions.count == 2)
                #expect(session.undoStack.depth == 1)
            }
        }
    }

    @Test func aPublishedFileLandsAsAnOrdinaryNoteAndOpens() async throws {
        try await withDoorSession { session in
            try await withFiles(["Platform.edition.json": Self.bytes(Self.edition)]) { root in
                let speech = await DocumentImporter.importURLs(
                    [root.appendingPathComponent("Platform.edition.json")], session: session)
                #expect(speech.kind == .receipt)
                #expect(speech.text == "Imported the edition “Platform”: 3 blocks, 6 takes, 1 Lens · ⌥⌘Z undoes")
                let landed = try #require(try await contents(session, of: speech))
                #expect(landed.blocks.map { $0.shownTake?.text } == [
                    "A moth rests on the timetable.", "The porter has gone home.\n\nOne blue lamp remains.", "I am late.",
                ])
                #expect(landed.lenses.map(\.name) == ["Original"])
                #expect(session.undoStack.depth == 1)
            }
        }
    }

    /// Every import's receipt ends the same way, and what it says is so.
    @Test func eachReceiptSaysOnePressUndoesItAndOneDoes() async throws {
        try await withDoorSession { session in
            let stack = session.undoStack
            for bytes in [try Self.bytes(Self.platform()), try Self.bytes(Self.edition)] {
                try await withFiles(["Platform.variorum": bytes]) { root in
                    let speech = await DocumentImporter.importURLs([root.appendingPathComponent("Platform.variorum")], session: session)
                    #expect(speech.text.hasSuffix(DocumentImportCopy.undoHint), "\(speech.text)")
                    #expect(try await notes(session) == ["Platform"])
                    _ = try await session.runner.run { ops in try stack.undo(with: ops) }
                    #expect(try await notes(session) == [])
                }
            }
        }
    }

    /// A note she never named is called by its day, as the app calls it.
    @Test func aNoteWithNoTitleIsNamedByItsDay() async throws {
        try await withDoorSession { session in
            try await withFiles(["copy.variorum": Self.bytes(Self.platform(title: nil))]) { root in
                let speech = await DocumentImporter.importURLs([root.appendingPathComponent("copy.variorum")], session: session)
                #expect(speech.text.hasPrefix("Imported “2026-12-20”: 3 blocks"), "\(speech.text)")
            }
        }
    }

    // MARK: - Told by its bytes

    @Test func aVariorumFileIsReadAsOneWhateverItIsNamed() async throws {
        try await withDoorSession { session in
            let names = ["Platform.md", "Platform.json", "Platform", "Platform.edition", "Platform.jpg", "Platform.txt"]
            for name in names {
                try await withFiles(["w/\(name)": Self.bytes(Self.platform()), "p/\(name)": Self.bytes(Self.edition)]) { root in
                    let working = await DocumentImporter.importURLs([root.appendingPathComponent("w/\(name)")], session: session)
                    #expect(working.text.hasPrefix("Imported “Platform”: 3 blocks"), "\(name): \(working.text)")
                    let published = await DocumentImporter.importURLs([root.appendingPathComponent("p/\(name)")], session: session)
                    #expect(published.text.hasPrefix("Imported the edition “Platform”: "), "\(name): \(published.text)")
                }
            }
            #expect(try await notes(session).count == names.count * 2)
        }
    }

    /// The text format keeps its own extension rule for everything that is not a
    /// Variorum file, JSON of another kind among it.
    @Test func anyOtherFileIsTheTextFormatsAsBefore() async throws {
        try await withDoorSession { session in
            let files = [
                "plain.variorum": text("Just words."), "data.txt": text("{ \"a\": 1 }"), "list.md": text("[1, 2]"),
                "data.json": text("{ \"a\": 1 }"),
            ]
            try await withFiles(files) { root in
                func pick(_ name: String) async -> DocumentImportSpeech {
                    await DocumentImporter.importURLs([root.appendingPathComponent(name)], session: session)
                }
                #expect(await pick("plain.variorum").text == "Imported “plain” to the Pool · ⌥⌘Z undoes")
                #expect(await pick("data.txt").text == "Imported “data” to the Pool · ⌥⌘Z undoes")
                #expect(await pick("list.md").text == "Imported “list” to the Pool · ⌥⌘Z undoes")
                let says = try await refusal(session) { await pick("data.json") }
                #expect(says == "Couldn’t import “data.json” — only .md, .txt and .variorum files import.")
            }
            #expect(try await notes(session) == ["data", "list", "plain"])
        }
    }

    /// Whatever its name says or does not say, a file can be picked.
    @Test func thePanelOffersAFileOfAnyName() {
        let named = ["variorum", "json", "edition", "md", "txt", "jpg", "nothing-knows-this"]
            .compactMap { UTType(filenameExtension: $0) }
        #expect(named.count == 7)
        for type in named + [.data, .folder] {
            #expect(DocumentImportPanel.contentTypes.contains { type.conforms(to: $0) }, "\(type)")
        }
    }

    // MARK: - One gesture

    @Test func aGestureOfEveryKindIsOneUndoEntry() async throws {
        try await withDoorSession { session in
            let files = [
                "note.md": text("{t:\"Words\"}\n\nOne."), "Platform.variorum": try Self.bytes(Self.platform(title: "Copy")),
                "Platform.edition.json": try Self.bytes(Self.edition),
            ]
            try await withFiles(files) { root in
                let speech = await DocumentImporter.importURLs(
                    files.keys.sorted().map { root.appendingPathComponent($0) }, session: session)
                #expect(speech.kind == .receipt)
                #expect(speech.text == "Imported 3 notes to the Pool · ⌥⌘Z undoes")
                #expect(speech.opens == nil, "several items just say what landed")
            }
            #expect(try await notes(session) == ["Copy", "Platform", "Words"])
            #expect(session.undoStack.depth == 1)

            let stack = session.undoStack
            _ = try await session.runner.run { ops in try stack.undo(with: ops) }
            #expect(try await notes(session) == [])
            _ = try await session.runner.run { ops in try stack.redo(with: ops) }
            #expect(try await notes(session) == ["Copy", "Platform", "Words"])
        }
    }

    /// The tags a working copy wears are heard as an imported text note's are.
    @Test func aCopyALivingBookCollectsIsCountedWhereItWent() async throws {
        try await withDoorSession { session in
            _ = try await session.runner.run { ops in
                let tag = try ops.createTag(name: "poems")
                return try ops.createReading(
                    name: "poems", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag.id))).id
            }
            let files = ["a.variorum": try Self.bytes(Self.platform(tags: ["poems"])), "b.md": text("Eggs.")]
            try await withFiles(files) { root in
                let speech = await DocumentImporter.importURLs(
                    ["a.variorum", "b.md"].map { root.appendingPathComponent($0) }, session: session)
                #expect(speech.text == "Imported 1 note to the Pool and 1 note collected by “poems” · ⌥⌘Z undoes")
            }
        }
    }

    // MARK: - Refusals

    /// A file for each thing the check can find, and what it finds.
    private static let broken: [(failure: VariorumFile.Failure, text: String)] = {
        func working(_ blocks: String, _ more: String = "") -> String {
            #"{ "variorum": 1, "kind": "working", "title": "MARK-24", "blocks": [ \#(blocks) ]\#(more) }"#
        }
        func block(
            _ id: String = "b1", chosen: String = "t1", standard: String = "t1",
            takes: String = #"{ "id": "t1", "text": "MARK-24" }"#
        ) -> String {
            #"{ "id": "\#(id)", "chosen": "\#(chosen)", "default": "\#(standard)", "takes": [ \#(takes) ] }"#
        }
        func published(
            _ more: String = "", opening: String = "r1", takes: String = #"{ "id": "a", "text": "MARK-24" }, { "id": "b", "text": "" }"#,
            readings: String = #"{ "id": "r1", "name": "First", "picks": { "p1": "a" } }"#
        ) -> String {
            """
            { "variorum": 1, "kind": "published", \(more) "opening": "\(opening)",
              "passages": [ { "id": "p1", "takes": [ \(takes) ] } ], "readings": [ \(readings) ] }
            """
        }
        let two = "\(block()), \(block("b2", chosen: "t2", standard: "t2", takes: #"{ "id": "t2", "text": "" }"#))"
        let link = #"{ "block": "b2", "from": "b1", "kind": "derived", "made": "2026-12-05T09:00:00.000Z" }"#
        return [
            (.unsupportedVersion(2), #"{ "variorum": 2, "kind": "working", "title": "MARK-24" }"#),
            (.unsupportedKind("MARK-24"), #"{ "variorum": 1, "kind": "MARK-24" }"#),
            (.malformed(at: "blocks"), #"{ "variorum": 1, "kind": "working", "title": "MARK-24" }"#),
            (.duplicateID("b1"), working("\(block()), \(block())")),
            (.blockWithoutActiveTake(block: "b1"), working(block(takes: #"{ "id": "t1", "text": "MARK-24", "archived": true }"#))),
            (.chosenTakeNotInBlock(block: "b1", take: "t9"), working(block(chosen: "t9"))),
            (.defaultTakeNotInBlock(block: "b1", take: "t9"), working(block(standard: "t9"))),
            (.parentTakeNotInBlock(take: "t1", parent: "t9"), working(block(takes: #"{ "id": "t1", "text": "", "parent": "t9" }"#))),
            (.takeIsItsOwnAncestor(take: "t1"), working(block(takes: #"{ "id": "t1", "text": "", "parent": "t1" }"#))),
            (.lensPickNotInFile(lens: "l1", block: "b1", take: "t9"), working(block(),
                #", "lenses": [ { "id": "l1", "name": "Night", "made": "2026-12-06T10:00:00.000Z", "picks": { "b1": "t9" } } ]"#)),
            (.linkNotInFile(block: "b2", from: "b1"), working(block(), #", "lineage": [ \#(link) ]"#)),
            (.duplicateLink(block: "b2", from: "b1"), working(two, #", "lineage": [ \#(link), \#(link) ]"#)),
            (.versionNotLinked(version: "v1"), working(block(),
                #", "versions": [ { "id": "v1", "saved": "2026-12-05T10:00:00.000Z", "blocks": [] } ]"#)),
            (.workingCopyField(at: "tags"), published(#""tags": [ "MARK-24" ],"#)),
            (.passageWithoutTake(passage: "p1"), published(takes: "")),
            (.noReading, published(readings: "")),
            (.openingNotInFile("MARK-24"), published(opening: "MARK-24")),
            (.pickNotInFile(reading: "r1", passage: "p1", take: "z"), published(
                readings: #"{ "id": "r1", "name": "First", "picks": { "p1": "z" } }"#)),
            (.readingWithoutPick(reading: "r1", passage: "p1"), published(
                readings: #"{ "id": "r1", "name": "First", "picks": { } }"#)),
        ]
    }()

    /// Each is refused in its one sentence, whatever the file is called: a name
    /// the text format reads never turns its bytes into a note.
    @Test func aVariorumFileWithSomethingWrongInItIsRefusedByName() async throws {
        try await withDoorSession { session in
            for (index, file) in Self.broken.enumerated() {
                #expect(throws: file.failure, "case \(index)") { try VariorumFile.open(Data(file.text.utf8)) }
                for name in ["Platform.variorum", "Platform.md", "Platform.json"] {
                    try await withFiles([name: text(file.text)]) { root in
                        let says = try await refusal(session) {
                            await DocumentImporter.importURLs([root.appendingPathComponent(name)], session: session)
                        }
                        #expect(says == file.failure.importRefusal(fileNamed: name))
                        #expect(says.contains("“\(name)”"), "\(says)")
                        #expect(!says.contains("MARK-24"), "\(says)")
                    }
                }
            }
            #expect(try await notes(session) == [])
        }
    }

    private static func cutShort(_ name: String) -> String {
        "“\(name)” is damaged: it is cut short, or part of it cannot be read. Nothing was imported."
    }

    /// As a download that stopped leaves it. No name and no place of the cut
    /// turns the file's own code into the text of a note.
    @Test func aFileCutShortIsRefusedAsDamaged() async throws {
        try await withDoorSession { session in
            for whole in [try Self.bytes(Self.platform()), try Self.bytes(Self.edition)] {
                let cut = whole.dropLast(40)
                #expect(throws: VariorumFile.Failure.notJSON) { try VariorumFile.open(cut) }
                for name in ["Platform.variorum", "Platform.json", "Platform.md"] {
                    try await withFiles([name: cut]) { root in
                        let says = try await refusal(session) {
                            await DocumentImporter.importURLs([root.appendingPathComponent(name)], session: session)
                        }
                        #expect(says == Self.cutShort(name))
                    }
                }
            }
            #expect(try await notes(session) == [])
        }
    }

    @Test func itIsRefusedWhereverTheCutFalls() async throws {
        let whole = try Self.bytes(Self.platform())
        var cuts = stride(from: 5, to: whole.count, by: 97).map { whole.prefix($0) } + [whole.dropLast()]
        // Inside a letter; and saved again by a program that opens a file with
        // a byte-order mark, or with blank lines.
        cuts += [text(#"{ "title": "Caf"#) + [0xC3], [0xEF, 0xBB, 0xBF] + whole.dropLast(40), text(" \r\n\t") + whole.dropLast(40)]
        let files = Dictionary(uniqueKeysWithValues: cuts.enumerated().map { ("\($0).md", $1) })
        try await withFiles(files) { root in
            for name in files.keys {
                guard case .failure(let failure) = DocumentImporter.plan([root.appendingPathComponent(name)]) else {
                    Issue.record("\(name), of \(files[name]?.count ?? 0) bytes, was read as text")
                    continue
                }
                #expect(DocumentImportCopy.refusal(failure) == Self.cutShort(name))
            }
        }
    }

    /// `{` and then `"` is how a broken file is told. The text format's header
    /// tokens never open so, nor does a brace before prose.
    @Test func textThatOpensWithABraceIsStillText() async throws {
        try await withDoorSession { session in
            for (name, contents, title, landed) in [
                ("a.md", "{t:\"Words\"}\n\nOne.", "Words", ["One."]), ("b.txt", "{#poems/night}\n\nOne.", "b", ["One."]),
                ("c.variorum", "{ and so it began.", "c", ["{ and so it began."]), ("d.md", "{\n\nOne.", "d", ["{", "One."]),
            ] {
                try await withFiles([name: text(contents)]) { root in
                    let speech = await DocumentImporter.importURLs([root.appendingPathComponent(name)], session: session)
                    #expect(speech.text == "Imported “\(title)” to the Pool · ⌥⌘Z undoes")
                    let note = try #require(try await self.contents(session, of: speech))
                    #expect(note.blocks.map { $0.takes[0].text } == landed)
                }
            }
        }
    }

    /// The two refusals the screens page draws, word for word.
    @Test func theDrawnRefusalsAreWhatTheDoorSays() {
        #expect(DocumentImportCopy.refusal(.variorumFile(.unsupportedVersion(2), fileName: "Platform.variorum"))
            == "“Platform.variorum” was made by a newer Variorum. Update Variorum to open it.")
        #expect(DocumentImportCopy.refusal(.variorumFile(
            .lensPickNotInFile(lens: "l1", block: "b1", take: "t9"), fileName: "Platform.variorum"))
            == "“Platform.variorum” is damaged: a Lens picks a take that is not in the file. Nothing was imported.")
    }

    @Test func oneBadFileRefusesTheWholeGesture() async throws {
        try await withDoorSession { session in
            let files = [
                "a.md": text("Fine."), "b.variorum": try Self.bytes(Self.platform()),
                "c.json": text(#"{ "variorum": 9, "kind": "working" }"#),
            ]
            try await withFiles(files) { root in
                let says = try await refusal(session) {
                    await DocumentImporter.importURLs(
                        files.keys.sorted().map { root.appendingPathComponent($0) }, session: session)
                }
                #expect(says == "“c.json” was made by a newer Variorum. Update Variorum to open it.")
            }
        }
    }

    /// The import operation checks the value again, and can only find what the
    /// first check would have. It is said the same way.
    @Test func whatTheOperationsOwnCheckFindsIsSaidTheSameWay() async throws {
        try await withDoorSession { session in
            var note = Self.platform()
            note.blocks[0].defaultTake = "MARK-24"
            let failure = VariorumFile.Failure.defaultTakeNotInBlock(block: "b1", take: "MARK-24")
            let item = DocumentImportItem.variorumFile(.working(note), fileName: "Platform.variorum")
            let thrown = await #expect(throws: DocumentImportFailure.variorumFile(failure, fileName: "Platform.variorum")) {
                try await DocumentImporter.run([item], session: session)
            }
            let error = try #require(thrown)
            #expect(DocumentImportCopy.refusal(operation: error)
                == "“Platform.variorum” is damaged: a block names a take that is not in the file. Nothing was imported.")
            #expect(try await notes(session) == [])
        }
    }

    @Test func aWingThatIsGoneTakesNothing() async throws {
        try await withDoorSession { session in
            session.wing.switchTo("a-wing-that-is-gone")
            let files = ["a.variorum": try Self.bytes(Self.platform()), "b.json": try Self.bytes(Self.edition), "c.md": text("Words.")]
            try await withFiles(files) { root in
                for name in files.keys.sorted() {
                    let says = try await refusal(session) {
                        await DocumentImporter.importURLs([root.appendingPathComponent(name)], session: session)
                    }
                    #expect(says == "Couldn’t import — the wing you were in isn’t there any more. Nothing was imported.", "\(name)")
                }
            }
        }
    }

    // MARK: - Inside a folder

    @Test func aFolderThatHoldsAVariorumFileIsRefusedAndNamesIt() async throws {
        try await withDoorSession { session in
            let good = try Self.bytes(Self.platform())
            for (path, contents) in [
                ("one/Platform.variorum", good), ("Platform.md", good), ("one/two/Platform.txt", try Self.bytes(Self.edition)),
                ("one/Platform.variorum", text(#"{ "variorum": 1, "kind": "working" }"#)),
                ("one/Platform.variorum", good.dropLast(40)), ("Platform.md", try Self.bytes(Self.edition).dropLast(40)),
            ] {
                try await withFiles(["a.md": text("Fine."), "one/b.md": text("Fine."), path: contents]) { root in
                    let says = try await refusal(session) { await DocumentImporter.importURLs([root], session: session) }
                    #expect(says == "Couldn’t import “picked” — “\(path)” is a Variorum file, and a folder brings in only "
                        + "text files. Import that file by itself, then the folder without it.")
                }
            }
            // Of several, the first by name; beside other items, the whole gesture.
            let files = [
                "loose.md": text("Fine."), "book/10.variorum": good, "book/2.variorum": good, "book/3.md": text("Fine."),
            ]
            try await withFiles(files) { root in
                let says = try await refusal(session) {
                    await DocumentImporter.importURLs(
                        ["loose.md", "book"].map { root.appendingPathComponent($0) }, session: session)
                }
                #expect(says.contains("“book” — “2.variorum” is a Variorum file"), "\(says)")
            }
        }
    }

    /// `.variorum` is a text file's name too, and a folder of those is a book.
    @Test func aFolderOfTextFilesNamedVariorumIsStillABook() async throws {
        try await withDoorSession { session in
            try await withFiles(["a.variorum": text("One."), "one/b.variorum": text("Two.")]) { root in
                #expect(await DocumentImporter.importURLs([root], session: session).text
                    == "Imported “picked” — 2 notes in 1 chapter · ⌥⌘Z undoes")
            }
        }
    }

    // MARK: - The receipt

    @Test func aReceiptLeavesOutWhatThereIsNoneOf() {
        func says(_ kind: VariorumFile.Kind, _ blocks: Int, _ takes: Int, _ lenses: Int, _ comments: Int, _ versions: Int) -> String {
            DocumentImportCopy.receipt([.variorumFile(ImportedVariorumFile(
                kind: kind, postID: "p", title: "Platform", blocks: blocks, takes: takes, lenses: lenses,
                comments: comments, versions: versions, collectedBy: []))])
        }
        #expect(says(.working, 1, 1, 0, 0, 0) == "Imported “Platform”: 1 block, 1 take · ⌥⌘Z undoes")
        #expect(says(.working, 10, 20, 2, 3, 1)
            == "Imported “Platform”: 10 blocks, 20 takes, 2 Lenses, 3 comments, 1 saved Version · ⌥⌘Z undoes")
        #expect(says(.working, 0, 0, 0, 0, 0) == "Imported “Platform” · ⌥⌘Z undoes")
        #expect(says(.published, 2, 2, 0, 0, 0) == "Imported the edition “Platform”: 2 blocks, 2 takes · ⌥⌘Z undoes")
    }
}
