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
        lenses: [
            File.Lens(id: "l1", name: "Night", made: stamp("2026-12-06T10:00:00.000Z"), picks: ["b3": "t6", "b1": "t3"]),
            File.Lens(id: "l2", name: "Plain", made: stamp("2026-12-07T10:00:00.000Z")),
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
