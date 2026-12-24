import Foundation
import Testing
@testable import VariorumCore

/// The Variorum file's model and codec (`Domain/VariorumFile.swift`): a value
/// round-trips, the same value gives the same bytes, and a file is refused
/// whole, by name, for each thing it can get wrong.
@Suite("The Variorum file: codec")
struct VariorumFileCodecTests {
    private typealias File = VariorumFile

    private static func stamp(_ text: String) -> Date {
        DateFormatter.variorumISO8601.date(from: text)!
    }

    /// A note that uses every field once.
    private static let whole = File.Note(
        title: "Platform", tagPaths: ["poems", "poems/night"], entryDate: "2026-12-20",
        profile: .blog, segmentation: .oneBlock, wordTarget: 200, sealed: true,
        floatingNotes: "Read it aloud.",
        blocks: [
            File.Block(
                id: "b1", name: "opening", callout: BlockPresentation(color: "blue", emoji: "💡"),
                tagPaths: ["image"], chosenTake: "t2", defaultTake: "t1",
                takes: [
                    File.Take(
                        id: "t1", text: "A moth rests on the timetable.", locked: true,
                        commits: [
                            File.Commit(
                                id: "c1", text: "A moth.", kind: .manual, name: "first try",
                                made: stamp("2026-12-01T09:30:00.123Z")),
                            File.Commit(
                                id: "c2", text: "A moth rests.", kind: .auto,
                                made: stamp("2026-12-02T09:30:00.999Z")),
                        ]),
                    File.Take(id: "t2", text: "The timetable flutters.", label: "wind", parent: "t1"),
                    File.Take(id: "t3", text: "Set aside / kept.", archived: true, parent: "t2"),
                ],
                comments: [
                    File.Comment(
                        id: "m1", text: "Too quiet?", written: stamp("2026-12-03T10:00:00.000Z"),
                        edited: stamp("2026-12-04T10:00:00.001Z")),
                    File.Comment(id: "m2", text: "No.", written: stamp("2026-12-05T10:00:00.000Z")),
                ]),
            File.Block(
                id: "b2", chosenTake: nil, defaultTake: "t4",
                takes: [File.Take(id: "t4", text: "The porter has gone home.\n\nOne blue lamp remains.")]),
            File.Block(
                id: "b3", chosenTake: "t5", defaultTake: "t5",
                takes: [File.Take(id: "t5", text: "Your train is early."), File.Take(id: "t6", text: "")]),
        ],
        archivedBlocks: [
            File.FormerBlock(
                block: File.Block(
                    id: "b4", name: "kept aside", chosenTake: "t8", defaultTake: "t7",
                    takes: [File.Take(id: "t7", text: "A bench."), File.Take(id: "t8", text: "A cold bench.")]),
                left: stamp("2026-12-05T08:00:00.000Z"), place: 0),
        ],
        leftBehindBlocks: [
            File.FormerBlock(
                block: File.Block(
                    id: "b5", chosenTake: nil, defaultTake: "t9", takes: [File.Take(id: "t9", text: "The porter.")]),
                left: stamp("2026-12-05T09:00:00.000Z"), place: 3),
        ],
        lineage: [
            File.Link(block: "b2", from: "b5", kind: .derived, act: "merge", made: stamp("2026-12-05T09:00:00.000Z")),
            File.Link(block: "b6", from: "b1", kind: .derived, made: stamp("2026-12-05T10:00:00.000Z")),
            File.Link(block: "b6", from: "b1", kind: .version, act: "manual", made: stamp("2026-12-05T10:00:00.000Z")),
        ],
        lenses: [
            File.Lens(id: "l1", name: "Night", made: stamp("2026-12-06T10:00:00.000Z"), picks: ["b3": "t6", "b1": "t3"]),
            File.Lens(id: "l2", name: "Plain", made: stamp("2026-12-07T10:00:00.000Z"), picks: ["b4": "t7"]),
        ],
        references: [
            File.Reference(name: "The line", address: "https://example.com/line?a=1&b=2"),
            File.Reference(address: "https://example.com"),
        ],
        versions: [
            File.Version(
                id: "v1", saved: stamp("2026-12-05T10:00:00.000Z"), title: "Platform, early", profile: .blog,
                segmentation: .paragraph, floatingNotes: "Shorter.",
                blocks: [
                    File.Block(
                        id: "b6", chosenTake: "t10", defaultTake: "t10",
                        takes: [File.Take(
                            id: "t10", text: "A moth.",
                            commits: [File.Commit(
                                id: "c3", text: "A moth.", kind: .auto, made: stamp("2026-12-05T10:00:00.000Z"))])]),
                ]),
        ])

    /// The smallest legal file, as text, for the refusal cases to break.
    private static let small = """
        { "variorum": 1, "kind": "working",
          "blocks": [ { "id": "b1", "chosen": "t1", "default": "t1",
                        "takes": [ { "id": "t1", "text": "One." }, { "id": "t2", "text": "" } ] } ],
          "lenses": [ { "id": "l1", "name": "Night", "made": "2026-12-06T10:00:00.000Z",
                        "picks": { "b1": "t2" } } ] }
        """

    private func read(_ text: String) throws -> File.Note {
        try File.workingCopy(from: Data(text.utf8))
    }

    /// `small` with one passage of its text changed.
    private func broken(_ target: String, _ replacement: String) -> String {
        #expect(Self.small.contains(target), "the case changes nothing: \(target)")
        return Self.small.replacingOccurrences(of: target, with: replacement)
    }

    // MARK: - Round trip

    @Test func aNoteUsingEveryFieldRoundTrips() throws {
        let data = try File.data(for: Self.whole)
        let read = try File.workingCopy(from: data)
        #expect(read == Self.whole)
        #expect(try File.data(for: read) == data)
    }

    @Test func anEmptyNoteRoundTrips() throws {
        let read = try File.workingCopy(from: try File.data(for: File.Note()))
        #expect(read == File.Note())
    }

    @Test func textRidesByteForByte() throws {
        // Two spellings of one accented letter are equal as Swift strings and
        // different as bytes, so the comparison is of bytes.
        let texts = [
            "caf\u{E9}", "cafe\u{301}", "tab\tquote\" slash/ back\\slash", "a\r\nb\u{2028}c\u{1}",
            "  spaces kept  ", "\n\nleading and trailing\n\n", "👩‍👩‍👧 kept whole", "",
        ]
        let note = File.Note(blocks: texts.enumerated().map { index, text in
            File.Block(
                id: "b\(index)", chosenTake: "t\(index)", defaultTake: "t\(index)",
                takes: [File.Take(id: "t\(index)", text: text)])
        })
        let read = try File.workingCopy(from: try File.data(for: note))
        #expect(read.blocks.map { Array($0.takes[0].text.utf8) } == texts.map { Array($0.utf8) })
    }

    // MARK: - The same value, the same bytes

    @Test func theSameValueGivesTheSameBytes() throws {
        // A dictionary's own order changes with how it was built; the bytes do not.
        func note(_ order: [Int]) -> File.Note {
            var picks: [String: String] = [:]
            for i in order { picks["b\(i)"] = "t\(i)" }
            return File.Note(
                blocks: (1...40).map { i in
                    File.Block(
                        id: "b\(i)", chosenTake: "t\(i)", defaultTake: "t\(i)",
                        takes: [File.Take(id: "t\(i)", text: "\(i)")])
                },
                lenses: [File.Lens(id: "l1", name: "All", made: Self.stamp("2026-12-06T10:00:00.000Z"), picks: picks)])
        }
        let first = try File.data(for: note(Array(1...40)))
        #expect(try File.data(for: note(Array((1...40).reversed()))) == first)
        #expect(try File.data(for: note((1...40).map { ($0 * 7) % 40 + 1 })) == first)
    }

    @Test func aFieldThatSaysNothingIsLeftOut() throws {
        let note = File.Note(blocks: [
            File.Block(id: "b1", chosenTake: "t1", defaultTake: "t1", takes: [File.Take(id: "t1", text: "One.")]),
        ])
        #expect(String(decoding: try File.data(for: note), as: UTF8.self) == """
            {
              "blocks" : [
                {
                  "chosen" : "t1",
                  "default" : "t1",
                  "id" : "b1",
                  "takes" : [
                    {
                      "id" : "t1",
                      "text" : "One."
                    }
                  ]
                }
              ],
              "kind" : "working",
              "variorum" : 1
            }
            """)
    }

    @Test func aFieldThisBuildDoesNotKnowIsPassedOver() throws {
        let plain = try read(Self.small)
        #expect(try read(broken(#""kind": "working","#, #""kind": "working", "mood": { "a": [1] },"#)) == plain)
    }

    // MARK: - Refusals, each by name

    // MARK: - The names a published file is refused for

    /// Every field name a file spells, wherever it stands. A Lens's `picks` are
    /// keyed by block ids, which are nobody's field names.
    private static func fieldNames(in data: Data) throws -> Set<String> {
        func names(_ value: Any) -> Set<String> {
            if let list = value as? [Any] { return list.reduce(into: []) { $0.formUnion(names($1)) } }
            guard let fields = value as? [String: Any] else { return [] }
            return fields.reduce(into: []) { all, field in
                all.insert(field.key)
                if field.key != "picks" { all.formUnion(names(field.value)) }
            }
        }
        return names(try JSONSerialization.jsonObject(with: data))
    }

    /// The belt (`VariorumFile.workingCopyFields`) names what only a working copy
    /// has. A name this file does not spell would guard nothing, so each is
    /// looked for in a real file that uses every field.
    @Test func everyFieldAPublishedFileRefusesIsOneThisFileSpells() throws {
        let spelled = try Self.fieldNames(in: File.data(for: Self.whole))
        #expect(File.workingCopyFields.subtracting(spelled).sorted() == [])
        // A field added to a working copy lands here until someone says whether a
        // published file may carry it. The first line is what a published file
        // has or may come to have; the second stands only inside a field the belt
        // already refuses.
        #expect(spelled.subtracting(File.workingCopyFields) == Set([
            "variorum", "kind", "title", "id", "takes", "text", "name", "callout", "color", "emoji", "picks", "label", "date",
            "act", "address", "block", "edited", "from", "left", "made", "place", "saved", "written",
        ]))
    }

    private func expect(
        _ failure: File.Failure, reading text: String, _ location: SourceLocation = #_sourceLocation
    ) {
        #expect(throws: failure, sourceLocation: location) { try read(text) }
    }

    @Test func theSmallFileItselfIsRead() throws {
        #expect(try read(Self.small).blocks[0].takes.map(\.text) == ["One.", ""])
    }

    @Test func bytesThatAreNotAVariorumFileAreRefused() {
        expect(.notJSON, reading: "")
        expect(.notJSON, reading: "A moth rests on the timetable.")
        expect(.notJSON, reading: String(Self.small.dropLast(4)))
        expect(.notAVariorumFile, reading: "[1, 2]")
        expect(.notAVariorumFile, reading: #"{ "title": "Someone else's JSON" }"#)
    }

    @Test func anUnknownNumberOrKindIsRefused() {
        expect(.unsupportedVersion(2), reading: broken(#""variorum": 1"#, #""variorum": 2"#))
        expect(.unsupportedVersion(0), reading: broken(#""variorum": 1"#, #""variorum": 0"#))
        expect(.malformed(at: "variorum"), reading: broken(#""variorum": 1"#, #""variorum": "one""#))
        expect(.unsupportedKind("published"), reading: broken(#""working""#, #""published""#))
        expect(.malformed(at: "kind"), reading: broken(#""kind": "working","#, ""))
        // The number is read first: a later version's kind is not this build's to judge.
        expect(.unsupportedVersion(9), reading: #"{ "variorum": 9, "kind": "opera" }"#)
    }

    @Test func aMissingOrMistypedFieldIsNamedByItsPlace() {
        expect(.malformed(at: "blocks[0].takes[1].text"), reading: broken(#""text": """#, #""words": """#))
        expect(.malformed(at: "blocks[0].takes[1].text"), reading: broken(#""text": """#, #""text": 7"#))
        expect(.malformed(at: "blocks[0].default"), reading: broken(#""default": "t1","#, ""))
        expect(.malformed(at: "lenses[0].made"), reading: broken("2026-12-06T10:00:00.000Z", "yesterday"))
        expect(.malformed(at: "blocks"), reading: #"{ "variorum": 1, "kind": "working" }"#)
        expect(.malformed(at: "profile"), reading: broken(#""blocks""#, #""profile": "novel", "blocks""#))
    }

    @Test func aValueNoOperationWouldStoreIsRefused() {
        expect(.malformed(at: "date"), reading: broken(#""blocks""#, #""date": "2026-2-30", "blocks""#))
        expect(.malformed(at: "wordTarget"), reading: broken(#""blocks""#, #""wordTarget": 0, "blocks""#))
        expect(.malformed(at: "lenses[0].name"), reading: broken(#""Night""#, #""  ""#))
        expect(.malformed(at: "blocks[0].callout.kind"), reading: broken(
            #""chosen": "t1","#, #""chosen": "t1", "callout": { "kind": "" },"#))
        expect(.malformed(at: "blocks[0].comments[0].text"), reading: broken(
            #""chosen": "t1","#,
            #""chosen": "t1", "comments": [{ "id": "m1", "text": " ", "written": "2026-12-06T10:00:00.000Z" }],"#))
    }

    @Test func anIdNamedTwiceIsRefusedWhateverNamesIt() {
        expect(.duplicateID("t1"), reading: broken(#""id": "t2""#, #""id": "t1""#))
        expect(.duplicateID("b1"), reading: broken(#""id": "l1""#, #""id": "b1""#))
        expect(.duplicateID("b1"), reading: broken(#""id": "t2""#, #""id": "b1""#))
        expect(.duplicateID("t1"), reading: broken(#""text": "One.""#, """
            "text": "One.", "commits": [{ "id": "t1", "text": "", "kind": "auto", "made": "2026-12-06T10:00:00.000Z" }]
            """))
    }

    @Test func aBlockWithNoLiveTakeIsRefused() {
        expect(.blockWithoutActiveTake(block: "b1"), reading:
            #"{ "variorum": 1, "kind": "working", "blocks": [{ "id": "b1", "default": "t1", "takes": [] }] }"#)
        expect(.blockWithoutActiveTake(block: "b1"), reading: """
            { "variorum": 1, "kind": "working", "blocks": [
              { "id": "b1", "default": "t1", "takes": [{ "id": "t1", "text": "One.", "archived": true }] }] }
            """)
    }

    @Test func aChoiceThatNamesNothingInItsBlockIsRefused() {
        expect(.chosenTakeNotInBlock(block: "b1", take: "t9"),
               reading: broken(#""chosen": "t1""#, #""chosen": "t9""#))
        expect(.defaultTakeNotInBlock(block: "b1", take: "t9"),
               reading: broken(#""default": "t1""#, #""default": "t9""#))
        expect(.lensPickNotInFile(lens: "l1", block: "b1", take: "t9"),
               reading: broken(#""b1": "t2""#, #""b1": "t9""#))
        expect(.lensPickNotInFile(lens: "l1", block: "b9", take: "t2"),
               reading: broken(#""b1": "t2""#, #""b9": "t2""#))
        expect(.parentTakeNotInBlock(take: "t2", parent: "t9"),
               reading: broken(#""text": """#, #""text": "", "parent": "t9""#))
    }

    @Test func aTakeOfAnotherBlockIsNotAChoiceHere() throws {
        // Every relationship is within its block, however real the take is.
        var note = Self.whole
        note.blocks[1].chosenTake = "t1"
        #expect(throws: File.Failure.chosenTakeNotInBlock(block: "b2", take: "t1")) { try File.data(for: note) }
        note = Self.whole
        note.lenses[0].picks = ["b2": "t1"]
        #expect(throws: File.Failure.lensPickNotInFile(lens: "l1", block: "b2", take: "t1")) {
            try File.data(for: note)
        }
    }

    // MARK: - Refusals: what is out of the note, the links, the Versions

    /// `whole` with one thing about it changed, and the refusal that names it.
    private func expect(
        _ failure: File.Failure, _ location: SourceLocation = #_sourceLocation,
        after change: (inout File.Note) -> Void
    ) {
        var note = Self.whole
        change(&note)
        #expect(throws: failure, sourceLocation: location) { try File.data(for: note) }
        #expect(throws: failure, sourceLocation: location) { try note.validate() }
    }

    @Test func aBlockOutOfTheNoteIsCheckedAsOneInItIs() {
        expect(.blockWithoutActiveTake(block: "b4")) { $0.archivedBlocks[0].block.takes = [] }
        expect(.chosenTakeNotInBlock(block: "b5", take: "t1")) { $0.leftBehindBlocks[0].block.chosenTake = "t1" }
        expect(.duplicateID("b1")) { $0.archivedBlocks[0].block.id = "b1" }
        expect(.duplicateID("t1")) {
            $0.leftBehindBlocks[0].block.takes[0].id = "t1"
            $0.leftBehindBlocks[0].block.defaultTake = "t1"
        }
        expect(.malformed(at: "leftBehindBlocks[0].callout.kind")) {
            $0.leftBehindBlocks[0].block.callout = BlockPresentation(kind: "", color: nil, emoji: nil)
        }
        for place in [-1, 4] {
            expect(.malformed(at: "archivedBlocks[0].place")) { $0.archivedBlocks[0].place = place }
            expect(.malformed(at: "leftBehindBlocks[0].place")) { $0.leftBehindBlocks[0].place = place }
        }
        // A Lens may hold a pick on a block that has left the note, never on
        // a Version's.
        expect(.lensPickNotInFile(lens: "l2", block: "b6", take: "t10")) { $0.lenses[1].picks = ["b6": "t10"] }
    }

    @Test func aLinkNamesTwoBlocksOfTheFileOnce() {
        expect(.linkNotInFile(block: "b9", from: "b5")) { $0.lineage[0].block = "b9" }
        expect(.linkNotInFile(block: "b2", from: "t1")) { $0.lineage[0].from = "t1" }
        expect(.malformed(at: "lineage[0].from")) { $0.lineage[0].from = "b2" }
        expect(.duplicateLink(block: "b2", from: "b5")) { $0.lineage.append($0.lineage[0]) }
        // The other way round is another link where it has a direction, and the
        // same one where it has none.
        expect(.duplicateLink(block: "b1", from: "b6")) {
            $0.lineage.append(File.Link(block: "b1", from: "b6", kind: .version, made: Self.stamp("2026-12-06T10:00:00.000Z")))
        }
        var note = Self.whole
        note.lineage.append(File.Link(block: "b5", from: "b2", kind: .derived, made: Self.stamp("2026-12-06T10:00:00.000Z")))
        #expect(throws: Never.self) { try note.validate() }
    }

    @Test func aVersionHangsOnABlockOfTheNote() {
        expect(.versionNotLinked(version: "v1")) { $0.lineage.removeLast() }
        // A block that has left the note still holds it; another Version does not.
        var note = Self.whole
        note.lineage[2].from = "b5"
        #expect(throws: Never.self) { try note.validate() }
        expect(.versionNotLinked(version: "v2")) {
            var second = $0.versions[0]
            second.id = "v2"
            second.blocks[0] = File.Block(
                id: "b7", chosenTake: nil, defaultTake: "t11", takes: [File.Take(id: "t11", text: "")])
            $0.versions.append(second)
            $0.lineage.append(File.Link(block: "b7", from: "b6", kind: .version, made: second.saved))
        }
        expect(.duplicateID("l1")) { $0.versions[0].id = "l1" }
        expect(.malformed(at: "versions[0].blocks[0].comments[0].text")) {
            $0.versions[0].blocks[0].comments = [File.Comment(id: "m9", text: " ", written: $0.versions[0].saved)]
        }
    }

    @Test func anAddressIsOneTheReferencePanelLoads() {
        for address in ["", "  ", "example.com", "file:///Users/someone/notes.pdf", "javascript:alert(1)", "https://"] {
            expect(.malformed(at: "references[1].address")) { $0.references[1].address = address }
        }
    }

    @Test func aMistypedFieldDeepInTheFileIsNamedByItsPlace() throws {
        let text = String(decoding: try File.data(for: Self.whole), as: UTF8.self)
        func broken(_ target: String, _ replacement: String) -> String {
            #expect(text.contains(target), "the case changes nothing: \(target)")
            return text.replacingOccurrences(of: target, with: replacement)
        }
        expect(.malformed(at: "archivedBlocks[0].left"), reading: broken("2026-12-05T08:00:00.000Z", "yesterday"))
        expect(.malformed(at: "archivedBlocks[0].place"), reading: broken(#""place" : 0"#, #""place" : "first""#))
        expect(.malformed(at: "lineage[0].kind"), reading: broken(#""kind" : "derived""#, #""kind" : "cousin""#))
        expect(.malformed(at: "versions[0].blocks[0].takes[0].text"), reading: broken(
            #"""
            "id" : "t10",
                          "text" : "A moth."
            """#, #""id" : "t10""#))
        expect(.malformed(at: "references[1].address"), reading: broken(
            #""address" : "https://example.com""# + "\n", #""address" : 7"# + "\n"))
    }

    @Test func aTakeThatDescendsFromItselfIsRefused() throws {
        var note = Self.whole
        note.blocks[0].takes[0].parent = "t1"
        #expect(throws: File.Failure.takeIsItsOwnAncestor(take: "t1")) { try File.data(for: note) }
        // Around three takes, and named by a take on the loop.
        note.blocks[0].takes[0].parent = "t3"
        #expect(throws: File.Failure.takeIsItsOwnAncestor(take: "t1")) { try File.data(for: note) }
        // A parent may stand later in the fan: that is not a loop.
        note = Self.whole
        note.blocks[0].takes[0].parent = "t2"
        note.blocks[0].takes[1].parent = nil
        #expect(try File.workingCopy(from: try File.data(for: note)) == note)
    }
}
