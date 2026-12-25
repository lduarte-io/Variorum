import Foundation
import Testing
@testable import VariorumCore

/// The published file's value, its JSON and its check
/// (`Domain/PublishedFile.swift`). The browser reader refuses the same files,
/// by the lines in `notes/plans/vx-24/agreed-with-the-reader.md`.
@Suite("The published file: codec and check")
struct PublishedFileCodecTests {
    private typealias Published = VariorumFile.Published

    /// A piece that uses every field once.
    private static let whole = Published(
        title: "Platform", opening: "r2",
        passages: [
            .init(id: "p1", takes: [.init(id: "p1a", text: "A moth rests on the timetable."), .init(id: "p1b", text: "")]),
            .init(
                id: "p2", callout: BlockPresentation(color: "blue", emoji: "💡"),
                takes: [.init(id: "p2a", text: "The porter has gone home.\n\nOne blue lamp remains.")]),
        ],
        readings: [
            .init(id: "r1", name: "Original", picks: ["p1": "p1a"]), .init(id: "r2", name: "Night", picks: ["p1": "p1b"]),
        ])

    /// A legal file as text, for each case to change one thing about.
    private static let small = """
        { "variorum": 1, "kind": "published", "title": "Small", "opening": "r1",
          "passages": [ { "id": "p1", "takes": [ { "id": "p1a", "text": "One." }, { "id": "p1b", "text": "" } ] },
                        { "id": "p2", "takes": [ { "id": "p2a", "text": "Two." } ] } ],
          "readings": [ { "id": "r1", "name": "First", "picks": { "p1": "p1a" } } ] }
        """

    private func read(_ text: String) throws -> Published { try VariorumFile.published(from: Data(text.utf8)) }

    private func changed(
        _ target: String, _ replacement: String, _ location: SourceLocation = #_sourceLocation
    ) -> String {
        #expect(Self.small.contains(target), "the case changes nothing: \(target)", sourceLocation: location)
        return Self.small.replacingOccurrences(of: target, with: replacement)
    }

    private func expect(
        _ failure: VariorumFile.Failure, reading text: String, _ location: SourceLocation = #_sourceLocation
    ) {
        #expect(throws: failure, sourceLocation: location) { try read(text) }
    }

    // MARK: - Round trip and bytes

    @Test func aPieceUsingEveryFieldRoundTrips() throws {
        let data = try VariorumFile.data(for: Self.whole)
        #expect(try VariorumFile.published(from: data) == Self.whole)
        #expect(try VariorumFile.data(for: try VariorumFile.published(from: data)) == data)
    }

    @Test func theFileIsWrittenAsItIsAgreed() throws {
        let file = Published(
            title: "Small", opening: "r1",
            passages: [.init(id: "p1", callout: BlockPresentation(color: "sand"), takes: [.init(id: "p1a", text: "One / two.")])],
            readings: [.init(id: "r1", name: "Original", picks: [:])])
        #expect(String(decoding: try VariorumFile.data(for: file), as: UTF8.self) == """
            {
              "kind" : "published",
              "opening" : "r1",
              "passages" : [
                {
                  "callout" : {
                    "color" : "sand",
                    "kind" : "callout"
                  },
                  "id" : "p1",
                  "takes" : [
                    {
                      "id" : "p1a",
                      "text" : "One / two."
                    }
                  ]
                }
              ],
              "readings" : [
                {
                  "id" : "r1",
                  "name" : "Original",
                  "picks" : {

                  }
                }
              ],
              "title" : "Small",
              "variorum" : 1
            }
            """)
    }

    @Test func aTakesTextRidesByteForByte() throws {
        let texts = [
            "caf\u{E9}", "cafe\u{301}", "tab\tquote\" slash/ back\\slash", "a\r\nb\u{2028}c\u{1}", "  spaces kept  ",
            "\n\nleading and trailing\n\n", "👩‍👩‍👧 kept whole", "</script><b>as typed</b> &amp;", "",
        ]
        let file = Published(
            opening: "r1", passages: texts.enumerated().map { .init(id: "p\($0)", takes: [.init(id: "p\($0)a", text: $1)]) },
            readings: [.init(id: "r1", name: "Original", picks: [:])])
        let data = try VariorumFile.data(for: file)
        #expect(try VariorumFile.published(from: data).passages.map { Array($0.takes[0].text.utf8) } == texts.map { Array($0.utf8) })
        #expect(try ReaderPage(data).passages.map { Array($0.takes[0].text.utf8) } == texts.map { Array($0.utf8) })
    }

    // MARK: - What a file is, by its bytes

    @Test func aFileOpensAsTheKindItIs() throws {
        let note = VariorumFile.Note(title: "Whole", blocks: [
            VariorumFile.Block(id: "b1", chosenTake: "t1", defaultTake: "t1", takes: [.init(id: "t1", text: "One.")]),
        ])
        #expect(try VariorumFile.open(try VariorumFile.data(for: note)) == .working(note))
        #expect(try VariorumFile.open(try VariorumFile.data(for: Self.whole)) == .published(Self.whole))
        // Neither kind's own check takes the other for its own.
        #expect(throws: VariorumFile.Failure.unsupportedKind("working")) {
            try VariorumFile.published(from: try VariorumFile.data(for: note))
        }
        #expect(throws: VariorumFile.Failure.unsupportedKind("published")) {
            try VariorumFile.workingCopy(from: try VariorumFile.data(for: Self.whole))
        }
    }

    @Test func anUnknownNumberOrKindIsRefusedWhicheverRoadReadsIt() throws {
        let cases: [(VariorumFile.Failure, String)] = [
            (.unsupportedVersion(2), changed(#""variorum": 1"#, #""variorum": 2"#)),
            (.unsupportedKind("almanac"), changed(#""kind": "published""#, #""kind": "almanac""#)),
            // The number is read first: a later one's kind is not this build's to judge.
            (.unsupportedVersion(9), #"{ "variorum": 9, "kind": "almanac" }"#),
            (.malformed(at: "variorum"), changed(#""variorum": 1"#, #""variorum": "one""#)),
            (.malformed(at: "kind"), changed(#""kind": "published", "#, "")),
            (.notAVariorumFile, changed(#""variorum": 1, "#, "")),
            (.notAVariorumFile, "[1, 2]"), (.notJSON, "A moth rests."), (.notJSON, String(Self.small.dropLast(3))),
        ]
        for (failure, text) in cases {
            expect(failure, reading: text)
            #expect(throws: failure) { try VariorumFile.open(Data(text.utf8)) }
        }
    }

    // MARK: - The agreed lines, a to g

    @Test func aPassageWithOneTakeNeedsNoPickAndOneWithSeveralNeedsOne() throws {
        #expect(try read(Self.small).readings[0].picks == ["p1": "p1a"])
        // A pick on the one-take passage is allowed when it names that take.
        #expect(try read(changed(#"{ "p1": "p1a" }"#, #"{ "p1": "p1a", "p2": "p2a" }"#)).readings[0].picks["p2"] == "p2a")
        expect(.readingWithoutPick(reading: "r1", passage: "p1"), reading: changed(#"{ "p1": "p1a" }"#, "{ }"))
        expect(.readingWithoutPick(reading: "r1", passage: "p1"), reading: changed(#"{ "p1": "p1a" }"#, #"{ "p2": "p2a" }"#))
    }

    @Test func aTitleMayBeAbsentAndABlankOneIsNone() throws {
        #expect(try read(changed(#""title": "Small", "#, "")).title == nil)
        for blank in ["", "  ", #"\n"#] {
            #expect(try read(changed(#""title": "Small""#, #""title": "\#(blank)""#)).title == nil)
        }
        // None is ever written.
        for title in [nil, "", "  "] {
            var file = Self.whole
            file.title = title
            #expect(!String(decoding: try VariorumFile.data(for: file), as: UTF8.self).contains(#""title""#))
        }
    }

    @Test func aReadingHasANameAndTheFileOpensOnOne() {
        for blank in ["", "   ", #"\n\t"#, "\u{A0}", "\u{2003}"] {
            expect(.malformed(at: "readings[0].name"), reading: changed(#""First""#, "\"\(blank)\""))
        }
        expect(.malformed(at: "readings[0].name"), reading: changed(#""name": "First", "#, ""))
        expect(.openingNotInFile("r9"), reading: changed(#""opening": "r1""#, #""opening": "r9""#))
        expect(.openingNotInFile("p1"), reading: changed(#""opening": "r1""#, #""opening": "p1""#))
        expect(.malformed(at: "opening"), reading: changed(#""opening": "r1","#, ""))
        expect(.noReading, reading: changed(#"[ { "id": "r1", "name": "First", "picks": { "p1": "p1a" } } ]"#, "[]"))
    }

    @Test func noIdIsNamedTwiceWhateverNamesIt() {
        expect(.duplicateID("p1a"), reading: changed(#""id": "p1b""#, #""id": "p1a""#))
        expect(.duplicateID("p1"), reading: changed(#""id": "p2","#, #""id": "p1","#))
        expect(.duplicateID("p1"), reading: changed(#""id": "p2a""#, #""id": "p1""#))
        expect(.duplicateID("p1a"), reading: changed(#""id": "p2a""#, #""id": "p1a""#))
        expect(.duplicateID("p2a"), reading: changed(#""id": "r1", "#, #""id": "p2a", "#))
    }

    @Test func aPassageHasATakeAndATakeHasAText() throws {
        #expect(try read(Self.small).passages[0].takes[1].text == "", "an empty text is a take published empty")
        expect(.passageWithoutTake(passage: "p2"), reading: changed(#"[ { "id": "p2a", "text": "Two." } ]"#, "[]"))
        expect(.malformed(at: "passages[1].takes[0].text"), reading: changed(#""id": "p2a", "text": "Two.""#, #""id": "p2a""#))
        expect(.malformed(at: "passages[1].takes[0].text"), reading: changed(#""Two.""#, "2"))
        expect(.malformed(at: "passages[1].takes[0].text"), reading: changed(#""Two.""#, "null"))
    }

    @Test func aPickNamesATakeOfItsOwnPassage() {
        for (picks, passage, take) in [
            (#"{ "p1": "p1c" }"#, "p1", "p1c"), (#"{ "p1": "p2a" }"#, "p1", "p2a"),
            (#"{ "p1": "p1a", "p9": "p1a" }"#, "p9", "p1a"), (#"{ "p1": "p1a", "p2": "p1b" }"#, "p2", "p1b"),
            (#"{ "p1": "p1a", "p1b": "p1b" }"#, "p1b", "p1b"),
        ] {
            expect(.pickNotInFile(reading: "r1", passage: passage, take: take), reading: changed(#"{ "p1": "p1a" }"#, picks))
        }
    }

    @Test func aPassageMayCarryACallout() throws {
        func framed(_ callout: String) -> String { changed(#""id": "p2","#, #""id": "p2", "callout": \#(callout),"#) }
        #expect(try read(framed(#"{ "kind": "callout", "color": "sand", "emoji": "💡" }"#)).passages[1].callout
            == BlockPresentation(color: "sand", emoji: "💡"))
        #expect(try read(framed(#"{ "kind": "callout" }"#)).passages[1].callout == BlockPresentation())
        #expect(try read(Self.small).passages[1].callout == nil)
        for (callout, place) in [
            (#""blue""#, "callout"), ("null", "callout"), (#"{ "color": "sand" }"#, "callout.kind"),
            (#"{ "kind": " " }"#, "callout.kind"), (#"{ "kind": "callout", "color": 7 }"#, "callout.color"),
            (#"{ "kind": "callout", "emoji": null }"#, "callout.emoji"),
        ] {
            expect(.malformed(at: "passages[1].\(place)"), reading: framed(callout))
        }
    }

    // MARK: - Unknown and misplaced fields

    /// The four places a field name can stand, each as `small` with one field
    /// put there, and where that is.
    private func placing(_ field: String) -> [(text: String, at: String)] {
        [
            (changed(#""title": "Small","#, #""title": "Small", \#(field),"#), ""),
            (changed(#"{ "id": "p1","#, #"{ \#(field), "id": "p1","#), "passages[0]."),
            (changed(#"{ "id": "p1b","#, #"{ \#(field), "id": "p1b","#), "passages[0].takes[1]."),
            (changed(#"{ "id": "r1","#, #"{ \#(field), "id": "r1","#), "readings[0]."),
        ]
    }

    @Test func aFieldNeitherSideKnowsIsPassedOver() throws {
        let plain = try read(Self.small)
        for value in [#""a word""#, "null", #"{ "comments": [ { "text": "inside a field no one reads" } ] }"#] {
            for (text, at) in placing(#""unheardOf": \#(value)"#) {
                #expect(try read(text) == plain, "at \(at)")
            }
        }
        // The names left off the belt on purpose are only unknown fields.
        for (text, _) in placing(#""label": "night""#) { #expect(try read(text) == plain) }
        #expect(try read(changed(#"{ "id": "p1","#, #"{ "name": "a block's", "id": "p1","#)) == plain)
    }

    /// The list both sides hold (`agreed-with-the-reader.md` §3), as agreed. That
    /// each is a name a working copy's file spells is
    /// `VariorumFileCodecTests.everyFieldAPublishedFileRefusesIsOneThisFileSpells`.
    @Test func theBeltIsTheAgreedList() {
        #expect(VariorumFile.workingCopyFields == [
            "blocks", "archivedBlocks", "leftBehindBlocks", "lineage", "lenses", "versions", "references",
            "comments", "commits", "floatingNotes", "tags", "profile", "segmentation", "wordTarget",
            "sealed", "locked", "archived", "parent", "chosen", "default",
        ])
    }

    /// A working copy's JSON spells its tags `tags`, on the note and on a block.
    @Test func aPublishedFileThatCarriesTagsIsRefused() {
        for (text, at) in placing(#""tags": ["poems/night"]"#) {
            expect(.workingCopyField(at: at + "tags"), reading: text)
        }
    }

    /// The model's own names for a note's tags and its day, which no file
    /// carries: `tags` and `date` are what is written. `date` is off the belt.
    @Test func aNameNoFileCarriesIsOnlyAnUnknownField() throws {
        let plain = try read(Self.small)
        for field in [#""tagPaths": ["poems/night"]"#, #""entryDate": "2026-12-20""#, #""date": "2026-12-20""#] {
            for (text, at) in placing(field) {
                #expect(try read(text) == plain, "\(field) at \(at)")
            }
        }
    }

    @Test func aFieldOnlyAWorkingCopyHasIsRefusedWhereverItStands() {
        for name in VariorumFile.workingCopyFields.sorted() {
            // Whatever it holds: a value of its own shape, or nothing at all.
            for value in ["[]", "true", "null"] {
                for (text, at) in placing(#""\#(name)": \#(value)"#) {
                    expect(.workingCopyField(at: at + name), reading: text)
                }
            }
        }
    }

    @Test func theBeltIsHeldAgainstFieldNamesAndNeverAgainstIds() throws {
        // Every name on it, as a passage's id and so as a key of `picks`.
        let names = VariorumFile.workingCopyFields.sorted()
        let file = Published(
            opening: "opening",
            passages: names.map { .init(id: $0, takes: [.init(id: "\($0) one", text: "1"), .init(id: "\($0) two", text: "2")]) },
            readings: [.init(id: "opening", name: "comments", picks: Dictionary(uniqueKeysWithValues: names.map { ($0, "\($0) two") }))])
        #expect(try VariorumFile.published(from: try VariorumFile.data(for: file)) == file)
    }

    // MARK: - One passage picked twice

    /// A reading whose `picks` names ONE passage twice, its id spelled once with
    /// a composed é and once with an e and a combining accent: one id by
    /// canonical equivalence, two keys in the bytes. Neither exporter can write
    /// such a file, and the browser reader refuses it. The check here opens it
    /// and keeps the pick written first, as it does with one key written twice.
    /// This records what happens (`agreed-with-the-reader.md` §3a) and does not
    /// say it is right.
    @Test func aPassagePickedTwiceInTwoCompositionsOfItsId() throws {
        let composed = "caf\u{E9}", decomposed = "cafe\u{301}"
        #expect(composed == decomposed && Array(composed.utf8) != Array(decomposed.utf8))
        func file(passage: String, picks: [(String, String)]) -> String {
            """
            { "variorum": 1, "kind": "published", "opening": "r1",
              "passages": [ { "id": "\(passage)", "takes": [ { "id": "a", "text": "One." }, { "id": "b", "text": "Two." } ] } ],
              "readings": [ { "id": "r1", "name": "First",
                              "picks": { \(picks.map { "\"\($0)\": \"\($1)\"" }.joined(separator: ", ")) } } ] }
            """
        }
        func reads(_ passage: String, _ picks: [(String, String)]) throws -> [String] {
            let piece = try read(file(passage: passage, picks: picks))
            #expect(piece.readings[0].picks.count == 1)
            return piece.takes(in: piece.readings[0]).map(\.id)
        }
        for passage in [composed, decomposed] {
            #expect(try reads(passage, [(composed, "a"), (decomposed, "b")]) == ["a"])
            #expect(try reads(passage, [(decomposed, "b"), (composed, "a")]) == ["b"])
        }
        // The same key written twice, byte for byte.
        #expect(try reads(composed, [(composed, "a"), (composed, "b")]) == ["a"])
    }

    @Test func aKnownFieldOfTheWrongTypeIsNamedByItsPlace() {
        for (target, replacement, place) in [
            (#""title": "Small""#, #""title": 7"#, "title"), (#""title": "Small""#, #""title": null"#, "title"),
            (#""opening": "r1""#, #""opening": 1"#, "opening"), (#""id": "p2","#, #""id": 2,"#, "passages[1].id"),
            (#"{ "p1": "p1a" }"#, "[]", "readings[0].picks"), (#", "picks": { "p1": "p1a" }"#, "", "readings[0].picks"),
            (#"{ "p1": "p1a" }"#, #"{ "p1": 1 }"#, "readings[0].picks.p1"),
        ] {
            expect(.malformed(at: place), reading: changed(target, replacement))
        }
        expect(.malformed(at: "passages"), reading: #"{ "variorum": 1, "kind": "published", "opening": "r1", "readings": [] }"#)
        expect(.malformed(at: "readings"), reading: #"{ "variorum": 1, "kind": "published", "opening": "r1", "passages": [] }"#)
    }

    // MARK: - No bad file is written

    @Test func aValueTheCheckRefusesIsNeverWritten() {
        func expect(_ failure: VariorumFile.Failure, _ change: (inout Published) -> Void) {
            var file = Self.whole
            change(&file)
            #expect(throws: failure) { try VariorumFile.data(for: file) }
            #expect(throws: failure) { try file.workingCopy(made: Date(timeIntervalSince1970: 0)) }
        }
        expect(.noReading) { $0.readings = [] }
        expect(.openingNotInFile("r3")) { $0.opening = "r3" }
        expect(.passageWithoutTake(passage: "p2")) { $0.passages[1].takes = [] }
        expect(.readingWithoutPick(reading: "r2", passage: "p1")) { $0.readings[1].picks = [:] }
        expect(.pickNotInFile(reading: "r1", passage: "p1", take: "p2a")) { $0.readings[0].picks["p1"] = "p2a" }
        expect(.duplicateID("p1a")) { $0.passages[1].takes[0].id = "p1a" }
        expect(.malformed(at: "readings[1].name")) { $0.readings[1].name = " " }
        expect(.malformed(at: "passages[1].callout.kind")) { $0.passages[1].callout?.kind = "" }
    }

    // MARK: - The refusals, in words

    @Test func everyRefusalIsASentenceThatQuotesNothingOutOfTheFile() {
        let mark = "OUT-OF-THE-FILE-31"
        let refusals: [VariorumFile.Failure] = [
            .notJSON, .notAVariorumFile, .notUTF8, .keyTwice(at: mark), .halfACharacter(at: mark), .nullCharacter(at: mark),
            .unsupportedVersion(2), .unsupportedVersion(0), .unsupportedKind(mark),
            .unsupportedKind("working"), .unsupportedKind("published"), .malformed(at: mark), .duplicateID(mark),
            .blockWithoutActiveTake(block: mark), .chosenTakeNotInBlock(block: mark, take: mark),
            .defaultTakeNotInBlock(block: mark, take: mark), .parentTakeNotInBlock(take: mark, parent: mark),
            .takeIsItsOwnAncestor(take: mark), .lensPickNotInFile(lens: mark, block: mark, take: mark),
            .linkNotInFile(block: mark, from: mark), .duplicateLink(block: mark, from: mark), .versionNotLinked(version: mark),
            .workingCopyField(at: mark), .passageWithoutTake(passage: mark), .noReading, .openingNotInFile(mark),
            .pickNotInFile(reading: mark, passage: mark, take: mark), .readingWithoutPick(reading: mark, passage: mark),
        ]
        for refusal in refusals {
            let says = refusal.importRefusal(fileNamed: "Platform.variorum")
            #expect(says.hasPrefix("“Platform.variorum” ") && says.hasSuffix("."), "\(says)")
            #expect(!says.contains(mark), "\(says)")
            #expect(!says.contains("JSON") && !says.contains("["), "\(says)")
        }
        #expect(VariorumFile.Failure.unsupportedVersion(2).importRefusal(fileNamed: "Platform.variorum")
            == "“Platform.variorum” was made by a newer Variorum. Update Variorum to open it.")
        #expect(VariorumFile.Failure.lensPickNotInFile(lens: "l1", block: "b1", take: "t9").importRefusal(fileNamed: "Platform.variorum")
            == "“Platform.variorum” is damaged: a Lens picks a take that is not in the file. Nothing was imported.")
        #expect(VariorumFile.Failure.notUTF8.importRefusal(fileNamed: "Platform.variorum")
            == "“Platform.variorum” is damaged: it was saved in another text encoding. Nothing was imported.")
        #expect(VariorumFile.Failure.keyTwice(at: "title").importRefusal(fileNamed: "Platform.variorum")
            == "“Platform.variorum” is damaged: it says one thing twice. Nothing was imported.")
    }
}
