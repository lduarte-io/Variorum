import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// What this check answers for a file that is written oddly, case by case,
/// where the browser reader has an answer of its own
/// (`notes/plans/vx-24/agreed-with-the-reader.md` §8 is the seven rules S-1 to
/// S-7). Each answer here is the check's as it stands, whether or not it is the
/// one the rules ask for.
///
/// A case is written as the file's own bytes: an escape in it is the file's
/// escape, never this language's.
@Suite("The shared rules: what the check answers")
struct SharedRulesTests {
    private typealias Published = VariorumFile.Published

    // MARK: - A case, and the answer to it

    /// What the check says of a file's bytes.
    private enum Answer: Equatable, CustomStringConvertible {
        case opens
        case refused(VariorumFile.Failure)

        var description: String {
            switch self {
            case .opens: "opens"
            case .refused(let failure): "refused: \(failure)"
            }
        }

        static func malformed(_ place: String) -> Answer { .refused(.malformed(at: place)) }
    }

    /// A sound published file, each part as it is spelled between its quotes in
    /// the file.
    private struct Piece {
        var number = "1"
        /// Whole fields, each with its comma, at the top of the file.
        var more = ""
        var title = "Small", name = "First", kind = "callout", text = "One."
        var passage = "p1", take = "p1a", reading = "r1"

        var json: String {
            """
            { "variorum": \(number), "kind": "published", \(more)"title": "\(title)", "opening": "\(reading)",
              "passages": [ { "id": "\(passage)", "takes": [ { "id": "\(take)", "text": "\(text)" }, { "id": "p1b", "text": "Two." } ] },
                            { "id": "p2", "callout": { "kind": "\(kind)" }, "takes": [ { "id": "p2a", "text": "Three." } ] } ],
              "readings": [ { "id": "\(reading)", "name": "\(name)", "picks": { "\(passage)": "\(take)" } },
                            { "id": "r2", "name": "Second", "picks": { "\(passage)": "p1b" } } ] }
            """
        }

        var data: Data { Data(json.utf8) }

        static func with(_ change: (inout Piece) -> Void) -> Piece {
            var piece = Piece()
            change(&piece)
            return piece
        }

        static func unknown(_ value: String) -> Piece { with { $0.more = "\"unheardOf\": \(value), " } }
    }

    /// A sound working copy, with its number as it is spelled in the file.
    private static func working(number: String = "1") -> String {
        """
        { "variorum": \(number), "kind": "working", "title": "Small",
          "blocks": [ { "id": "b1", "chosen": "t1", "default": "t1", "takes": [ { "id": "t1", "text": "One." } ] } ] }
        """
    }

    private func answer(_ read: () throws(VariorumFile.Failure) -> Void) -> Answer {
        do throws(VariorumFile.Failure) {
            try read()
            return .opens
        } catch {
            return .refused(error)
        }
    }

    /// The answer both of a published file's roads give.
    private func expect(
        _ expected: Answer, _ data: Data, _ what: String, _ location: SourceLocation = #_sourceLocation
    ) {
        let published = answer { () throws(VariorumFile.Failure) in _ = try VariorumFile.published(from: data) }
        let opened = answer { () throws(VariorumFile.Failure) in _ = try VariorumFile.open(data) }
        #expect(published == expected, "\(what)", sourceLocation: location)
        #expect(opened == expected, "\(what), by `open`", sourceLocation: location)
    }

    private func expectWorking(
        _ expected: Answer, _ data: Data, _ what: String, _ location: SourceLocation = #_sourceLocation
    ) {
        let working = answer { () throws(VariorumFile.Failure) in _ = try VariorumFile.workingCopy(from: data) }
        let opened = answer { () throws(VariorumFile.Failure) in _ = try VariorumFile.open(data) }
        #expect(working == expected, "\(what)", sourceLocation: location)
        #expect(opened == expected, "\(what), by `open`", sourceLocation: location)
    }

    @Test func theSoundFilesOpen() {
        expect(.opens, Piece().data, "the published file")
        expectWorking(.opens, Data(Self.working().utf8), "the working copy")
    }

    // MARK: - Names with nothing to see in them (S-3)

    /// Characters nobody sees, and whether the app's own rule for "this text
    /// holds no words" finds each one blank. The published file's does for all.
    private static let invisible: [(scalar: Unicode.Scalar, blankInTheApp: Bool)] = [
        ("\u{0}", true), ("\u{85}", true), ("\u{200B}", true),
        ("\u{200C}", false), ("\u{200D}", false), ("\u{2060}", false), ("\u{FEFF}", false),
    ]

    /// The scalar as a JSON escape, which is how a file can hold any of them.
    private func escape(_ scalar: Unicode.Scalar) -> String {
        "\\u" + String(format: "%04x", scalar.value)
    }

    /// The agreed set, character by character, and no other in all of Unicode.
    @Test func whatIsBlankInAPublishedFile() {
        let blank = (0...0x10FFFF).compactMap(Unicode.Scalar.init).filter { Published.isBlank(String($0)) }.map(\.value)
        #expect(blank == [0] + Array(0x9...0xD) + [0x20, 0x85, 0xA0, 0x1680] + Array(0x2000...0x200D)
            + [0x2028, 0x2029, 0x202F, 0x205F, 0x2060, 0x3000, 0xFEFF])
        #expect(Published.isBlank("") && Published.isBlank(" \u{200D}\u{FEFF}\n"))
        #expect(!Published.isBlank(" \u{200D}a\u{FEFF}"), "it is not a trim")
        for (scalar, blank) in Self.invisible { #expect(StoredText.isBlank(String(scalar)) == blank, "\(escape(scalar))") }
    }

    @Test func aNameWithNothingToSeeInAFile() throws {
        for (scalar, _) in Self.invisible where scalar != "\0" {
            let alone = escape(scalar), around = "\(alone)Q\(alone)", kept = "\(scalar)Q\(scalar)"
            expect(.malformed("readings[0].name"), Piece.with { $0.name = alone }.data, "name \(alone)")
            expect(.malformed("passages[1].callout.kind"), Piece.with { $0.kind = alone }.data, "kind \(alone)")
            #expect(try VariorumFile.published(from: Piece.with { $0.title = alone }.data).title == nil, "title \(alone)")

            let file = try VariorumFile.published(from: Piece.with { $0.title = around; $0.name = around; $0.kind = around }.data)
            #expect(Array(file.readings[0].name.utf8) == Array(kept.utf8), "name \(around)")
            #expect(try Array(#require(file.passages[1].callout).kind.utf8) == Array(kept.utf8), "kind \(around)")
            #expect(try Array(#require(file.title).utf8) == Array(kept.utf8), "title \(around)")
        }
    }

    /// The writer holds the same rule, so no file is written that is refused.
    @Test func aNameWithNothingToSeeIsNeverWritten() throws {
        func file(title: String = "Small", name: String = "First", kind: String = "callout") -> Published {
            Published(
                title: title, opening: "r1",
                passages: [.init(id: "p1", callout: BlockPresentation(kind: kind), takes: [.init(id: "p1a", text: "One.")])],
                readings: [.init(id: "r1", name: name, picks: [:])])
        }
        for (scalar, _) in Self.invisible where scalar != "\0" {
            let alone = String(scalar), around = "\(scalar)Q\(scalar)", says = escape(scalar)
            #expect(throws: VariorumFile.Failure.malformed(at: "readings[0].name"), "\(says)") {
                try VariorumFile.data(for: file(name: alone))
            }
            #expect(throws: VariorumFile.Failure.malformed(at: "passages[0].callout.kind"), "\(says)") {
                try VariorumFile.data(for: file(kind: alone))
            }
            #expect(!String(decoding: try VariorumFile.data(for: file(title: alone)), as: UTF8.self).contains(#""title""#), "\(says)")
            #expect(try file(title: alone).workingCopy(made: Date(timeIntervalSince1970: 0)).title == nil, "\(says)")

            let whole = file(title: around, name: around, kind: around)
            let again = try VariorumFile.published(from: try VariorumFile.data(for: whole))
            #expect(Array(again.readings[0].name.utf8) == Array(around.utf8), "\(says)")
            #expect(try Array(#require(again.passages[0].callout).kind.utf8) == Array(around.utf8), "\(says)")
            #expect(try Array(#require(again.title).utf8) == Array(around.utf8), "\(says)")
        }
    }

    /// No string of a published value may hold U+0000, wherever it stands: the
    /// writer refuses it, and so does the import of a value made by hand.
    @Test func aPublishedValueThatHoldsTheNullCharacterIsNeverWritten() throws {
        let sound = Published(
            title: "Small", opening: "r1",
            passages: [.init(
                id: "p1", callout: BlockPresentation(color: "blue", emoji: "💡"),
                takes: [.init(id: "p1a", text: "One."), .init(id: "p1b", text: "Two.")])],
            readings: [.init(id: "r1", name: "First", picks: ["p1": "p1a"])])
        #expect(throws: Never.self) { try VariorumFile.data(for: sound) }
        let cases: [(at: String, change: (inout Published) -> Void)] = [
            ("title", { $0.title = "Sm\0all" }), ("title", { $0.title = "\0" }), ("opening", { $0.opening = "r1\0" }),
            ("passages[0].id", { $0.passages[0].id = "p1\0" }), ("passages[0].takes[1].id", { $0.passages[0].takes[1].id = "p\01b" }),
            ("passages[0].takes[0].text", { $0.passages[0].takes[0].text = "One\0." }),
            ("passages[0].callout.kind", { $0.passages[0].callout?.kind = "\0" }),
            ("passages[0].callout.color", { $0.passages[0].callout?.color = "blue\0" }),
            ("passages[0].callout.emoji", { $0.passages[0].callout?.emoji = "\0" }),
            ("readings[0].id", { $0.readings[0].id = "\0r1" }), ("readings[0].name", { $0.readings[0].name = "\0" }),
            ("readings[0].picks", { $0.readings[0].picks = ["p1\0": "p1a"] }),
            ("readings[0].picks", { $0.readings[0].picks = ["p1": "p1a\0"] }),
        ]
        for (at, change) in cases {
            var file = sound
            change(&file)
            #expect(throws: VariorumFile.Failure.nullCharacter(at: at)) { try VariorumFile.data(for: file) }
            #expect(throws: VariorumFile.Failure.nullCharacter(at: at)) { try file.workingCopy(made: Date(timeIntervalSince1970: 0)) }
        }
    }

    @Test func aNoteWithSuchANamePublished() throws {
        func note(title: String = "Small", lenses: [String] = ["Night"], kind: String = "callout") -> VariorumFile.Note {
            VariorumFile.Note(
                title: title,
                blocks: [VariorumFile.Block(
                    id: "b1", callout: BlockPresentation(kind: kind, color: "blue"), chosenTake: "t1", defaultTake: "t1",
                    takes: [.init(id: "t1", text: "One.")])],
                lenses: lenses.enumerated().map { .init(id: "l\($0 + 1)", name: $1, made: Date(timeIntervalSince1970: 0)) })
        }
        func publish(_ note: VariorumFile.Note, _ change: (inout Publishing.Choices) -> Void = { _ in }) throws -> Published {
            var choices = Publishing.defaults(for: note)
            change(&choices)
            return try VariorumFile.published(from: try VariorumFile.data(for: try Publishing.publish(note, choices).file))
        }
        for (scalar, _) in Self.invisible {
            let alone = String(scalar), says = escape(scalar)
            #expect(try publish(note(title: alone)).title == nil, "\(says)")
            #expect(try publish(note(kind: alone)).passages[0].callout == nil, "\(says)")
            #expect(throws: Publishing.Refusal.noteReadingWithoutName, "\(says)") { try publish(note()) { $0.noteReadingName = alone } }

            // Each such Lens is named, in note order, and one that is not ticked is no matter.
            let several = note(lenses: [alone, "Night", " \(alone) "])
            #expect(throws: Publishing.Refusal.readingWithoutName(readings: [.lens("l1"), .lens("l3")]), "\(says)") { try publish(several) }
            #expect(try publish(several) { $0.readings = [.note, .lens("l2")] }.readings.map(\.name) == ["Original", "Night"], "\(says)")
        }
        #expect(try publish(note()).passages[0].callout == BlockPresentation(color: "blue"))
    }

    /// Such names in a library, by the operations its doors call. A Lens may be
    /// named so, and then the author is told which one before anything is written.
    @Test func whatALibraryKeepsOfSuchANameAndHowItPublishes() throws {
        try withLibrary(seed: 140) { ops, db, _ in
            for (scalar, blankInTheApp) in Self.invisible {
                let alone = String(scalar), says = escape(scalar)
                let post = try ops.createPost(title: alone).id
                let block = try ops.newBlock(in: post, text: "One.").block.id
                if blankInTheApp {
                    #expect(throws: OperationError.invalidLensName(name: alone), "\(says)") { try ops.createLens(post: post, name: alone) }
                } else {
                    #expect(try ops.createLens(post: post, name: alone).name == alone, "\(says)")
                    try ops.setBlockPresentation(block, BlockPresentation(kind: alone))
                }
                let note = try db.wholeCopy(post)
                #expect(note.title == (blankInTheApp ? nil : alone), "\(says)")
                var choices = Publishing.defaults(for: note)
                if !blankInTheApp {
                    let lens = Publishing.Source.lens(note.lenses[0].id)
                    #expect(throws: Publishing.Refusal.readingWithoutName(readings: [lens]), "\(says)") { try Publishing.publish(note, choices) }
                    choices.readings.remove(lens)
                }
                let file = try VariorumFile.published(from: try VariorumFile.data(for: try Publishing.publish(note, choices).file))
                #expect(file.title == nil && file.passages[0].callout == nil && file.readings.map(\.name) == ["Original"], "\(says)")
            }
        }
    }

    // MARK: - The bytes a file is in (S-4)

    private static let mark: [UInt8] = [0xEF, 0xBB, 0xBF]

    private func utf16(_ text: String, bigEnd: Bool, marked: Bool) -> Data {
        let units = (marked ? [0xFEFF] : []) + Array(text.utf16)
        return Data(units.flatMap { bigEnd ? [UInt8($0 >> 8), UInt8($0 & 0xFF)] : [UInt8($0 & 0xFF), UInt8($0 >> 8)] })
    }

    private func utf32(_ text: String, bigEnd: Bool, marked: Bool) -> Data {
        let units = (marked ? [0xFEFF] : []) + text.unicodeScalars.map(\.value)
        return Data(units.flatMap { unit in
            let bytes = [24, 16, 8, 0].map { UInt8(unit >> $0 & 0xFF) }
            return bigEnd ? bytes : bytes.reversed()
        })
    }

    /// ISO 8859-1: a byte for each character, which is UTF-8 only where every
    /// character is ASCII.
    private func latin1(_ text: String) -> Data { Data(text.unicodeScalars.map { UInt8($0.value) }) }

    /// Its mark begins with UTF-16's own, and the decoder asks for that first.
    private static let takenForUTF16 = "UTF-32 little end first, marked"

    /// A text in every encoding but UTF-8 that holds all of it.
    private func encodings(of text: String) -> [(name: String, data: Data)] {
        [true, false].flatMap { marked in
            [true, false].flatMap { bigEnd in
                [("UTF-16", utf16(text, bigEnd: bigEnd, marked: marked)), ("UTF-32", utf32(text, bigEnd: bigEnd, marked: marked))]
                    .map { ("\($0) \(bigEnd ? "big" : "little") end first, \(marked ? "marked" : "no mark")", $1) }
            }
        }
    }

    @Test func aFileInAnotherEncoding() throws {
        let piece = Piece.with { $0.title = "The caf\u{E9}" }
        expect(.opens, piece.data, "UTF-8")
        expect(.opens, Data(Self.mark) + piece.data, "UTF-8 with its mark")
        for (name, data) in encodings(of: piece.json) where name != Self.takenForUTF16 {
            expect(.opens, data, name)
            #expect(try VariorumFile.published(from: data).title == "The caf\u{E9}", "\(name)")
        }
        expect(.refused(.notJSON), utf32(piece.json, bigEnd: false, marked: true), Self.takenForUTF16)
        expect(.refused(.notJSON), latin1(piece.json), "one accented letter in a title, as ISO 8859-1")
        expect(.opens, latin1(Piece.unknown("\"caf\u{E9}\"").json), "one accented letter in an unknown field, as ISO 8859-1")
        expect(.refused(.notJSON), latin1(Piece.with { $0.more = "\"caf\u{E9}\": 1, " }.json), "one in an unknown field's name")

        for (name, data) in encodings(of: Self.working()) {
            expectWorking(name == Self.takenForUTF16 ? .refused(.notJSON) : .opens, data, "a working copy, \(name)")
        }
    }

    /// Why another encoding needs a refusal of its own: bytes the check calls
    /// no JSON are the text format's, and it makes a note of any text at all.
    @Test func whatTheTextFormatMakesOfAFileInAnotherEncoding() throws {
        for (name, data) in encodings(of: Piece().json) {
            // The Import door's own decoding of text (`DocumentImporter.decoded`).
            let text = String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
            let note = try VariorumDocumentFolder.note(named: "Small.txt", contents: text)
            #expect(StoredText.stripped(note.document.blocks.map(\.text).joined()).contains("p1a"), "\(name)")
        }
    }

    /// What the decoder passes over and a browser's parser stops at.
    @Test func aFileThatIsNotQuiteJSON() {
        func changed(_ target: String, _ replacement: String) -> Data {
            let json = Piece().json
            #expect(json.contains(target), "the case changes nothing: \(target)")
            return Data(json.replacingOccurrences(of: target, with: replacement).utf8)
        }
        expect(.opens, changed(#""text": "Two." } ]"#, #""text": "Two." }, ]"#), "a comma after the last take")
        expect(.opens, changed(#""text": "Two." }"#, #""text": "Two.", }"#), "a comma after the last field")
        for (name, value) in [
            ("a line break in a string", "\"a\nb\""), ("an escape JSON has not", #""a\xb""#), ("an escape JSON has not, before a letter", #""\q""#),
            ("a number with a nought before it", "01"), ("a number with nothing after its point", "1."),
            ("a number that is only a sign", "-"),
        ] {
            expect(.opens, Piece.unknown(value).data, "in an unknown field, \(name)")
        }
        for (name, value) in [
            ("a number with a plus", "+1"), ("a number that starts at its point", ".5"), ("no number", "NaN"),
            ("a word in capitals", "TRUE"), ("a remark", "/* a */ 1"), ("single quotes", "'a'"), ("a form feed", "\u{C}1"),
            ("half an escape", #""\u12""#),
        ] {
            expect(.refused(.notJSON), Piece.unknown(value).data, "in an unknown field, \(name)")
        }
        expect(.refused(.notJSON), Piece.with { $0.title = "a\nb" }.data, "a line break in a title")
        expect(.refused(.notJSON), Piece.with { $0.title = #"a\xb"# }.data, "an escape JSON has not, in a title")
        expect(.refused(.notJSON), Piece().data + Data("{}".utf8), "a second value after the file")
        expect(.refused(.notJSON), Piece().data + Data([0, 0]), "null bytes after the file")
        // Both take these.
        for value in ["1e999", "-0", #""\/""#, "\"\u{2028}\u{7F}\"", "123456789012345678901234567890"] {
            expect(.opens, Piece.unknown(value).data, "in an unknown field, \(value)")
        }
    }

    /// The decoder's own floor. The file's one object is a level, so an unknown
    /// field has one less than it.
    @Test func anUnknownFieldNestedVeryDeep() {
        for depth in [500, 510, 511] {
            expect(.opens, Piece.unknown(String(repeating: "[", count: depth) + String(repeating: "]", count: depth)).data, "\(depth) lists")
        }
        for depth in [512, 513, 600, 100_000] {
            expect(.refused(.notJSON), Piece.unknown(String(repeating: "[", count: depth) + String(repeating: "]", count: depth)).data, "\(depth) lists")
        }
    }

    // MARK: - Half a character, and the null character (S-5, S-6)

    /// The piece with `escape` written in each place a known field's string can
    /// stand, and what the check calls the first of them.
    private func everywhere(_ escape: String) -> [(what: String, at: String, data: Data)] {
        [
            ("a take's text", "passages[0].takes[0].text", Piece.with { $0.text = "a\(escape)b" }.data),
            ("a passage's id and the pick's key", "passages[0].id", Piece.with { $0.passage = "p\(escape)" }.data),
            ("a take's id and the pick's value", "passages[0].takes[0].id", Piece.with { $0.take = "t\(escape)" }.data),
            ("the opening and the id it names", "opening", Piece.with { $0.reading = "r\(escape)" }.data),
            ("the title", "title", Piece.with { $0.title = "a\(escape)b" }.data),
            ("a reading's name", "readings[0].name", Piece.with { $0.name = "a\(escape)b" }.data),
            ("a callout's kind", "passages[1].callout.kind", Piece.with { $0.kind = "a\(escape)b" }.data),
        ]
    }

    private func inAnUnknownField(_ escape: String) -> [(what: String, data: Data)] {
        [
            ("an unknown field's value", Piece.unknown("\"a\(escape)b\"").data),
            ("a key inside an unknown field", Piece.unknown("{ \"a\(escape)b\": 1 }").data),
            ("an unknown field's name", Piece.with { $0.more = "\"a\(escape)b\": 1, " }.data),
        ]
    }

    @Test func halfACharacter() throws {
        for half in [#"\ud800"#, #"\udc00"#, #"\udc00\ud800"#, #"\ud800\ud800"#] {
            for (what, _, data) in everywhere(half) { expect(.refused(.notJSON), data, "\(half) in \(what)") }
            let unknown = inAnUnknownField(half)
            expect(.opens, unknown[0].data, "\(half) in \(unknown[0].what)")
            expect(.opens, unknown[1].data, "\(half) in \(unknown[1].what)")
            expect(.refused(.notJSON), unknown[2].data, "\(half) in \(unknown[2].what)")
        }
        // Both halves in their order are one character, in every place.
        let whole = #"\ud83d\ude00"#
        for (what, data) in everywhere(whole).map({ ($0.what, $0.data) }) + inAnUnknownField(whole) { expect(.opens, data, "\(whole) in \(what)") }
        #expect(try VariorumFile.published(from: Piece.with { $0.text = whole }.data).passages[0].takes[0].text == "\u{1F600}")
    }

    @Test func theNullCharacterInAPublishedFile() {
        for (what, at, data) in everywhere(#"\u0000"#) { expect(.refused(.nullCharacter(at: at)), data, what) }
        for (what, data) in inAnUnknownField(#"\u0000"#) { expect(.opens, data, what) }
    }

    /// Only this app reads a working copy, so the character is no question
    /// between two readers: the file opens, and the import drops it as the
    /// store's rule has it (`StoredText`).
    @Test func theNullCharacterInAWorkingCopyIsDroppedAsItLands() throws {
        try withLibrary(seed: 141) { ops, db, _ in
            let null = #"\u0000"#
            let data = Data("""
                { "variorum": 1, "kind": "working", "title": "Sm\(null)all", "unheard\(null)Of": "\(null)",
                  "blocks": [ { "id": "b1\(null)", "name": "open\(null)ing", "chosen": "t1", "default": "t1",
                                "callout": { "kind": "call\(null)out", "emoji": "\(null)💡" }, "tags": [ "po\(null)ems" ],
                                "takes": [ { "id": "t1", "text": "On\(null)e.", "label": "wi\(null)nd" } ],
                                "comments": [ { "id": "m1", "text": "Too qui\(null)et?", "written": "2026-12-03T10:00:00.000Z" } ] } ],
                  "lenses": [ { "id": "l1", "name": "Ni\(null)ght", "made": "2026-12-06T10:00:00.000Z" } ] }
                """.utf8)
            expectWorking(.opens, data, "the null character everywhere")
            let copy = try ops.importWorkingCopy(try VariorumFile.workingCopy(from: data))
            let landed = try db.workingCopy(copy.post.id), text = String(decoding: landed, as: UTF8.self)
            #expect(!text.contains(null))
            for words in ["Small", "opening", "callout", "💡", "poems", "One.", "wind", "Too quiet?", "Night"] {
                #expect(text.contains("\"\(words)\""), "\(words)")
            }
        }
    }

    /// A frame is stored as JSON, where the character would live on as its
    /// escape, so it is dropped as a frame comes in and again as one goes out:
    /// a stored frame may have come by some other road.
    @Test func aFramesNullCharacterIsDroppedOnTheWayInAndOnTheWayOut() throws {
        try withLibrary(seed: 142) { ops, db, _ in
            let frame = BlockPresentation(kind: "a\u{0}b", color: "blue\u{0}", emoji: "\u{0}")
            let kept = BlockPresentation(kind: "ab", color: "blue", emoji: "")
            func note(_ frame: BlockPresentation) -> VariorumFile.Note {
                VariorumFile.Note(blocks: [VariorumFile.Block(
                    id: "b1", callout: frame, chosenTake: "t1", defaultTake: "t1", takes: [.init(id: "t1", text: "One.")])])
            }
            let copy = try ops.importWorkingCopy(note(frame)), block = copy.blockIDs[0]
            func stored() throws -> BlockPresentation? { try db.read { try Block.fetchOne($0, key: block) }?.blockPresentation }
            #expect(try stored() == kept)

            try db.write { try $0.execute(sql: "UPDATE block SET presentation = ? WHERE id = ?", arguments: [frame.encodedJSON(), block]) }
            #expect(try stored() == frame)
            let given = try db.wholeCopy(copy.post.id)
            #expect(given.blocks[0].callout == kept)
            let edition = try VariorumFile.data(for: try Publishing.publish(given, Publishing.defaults(for: given)).file)
            for data in [edition, try db.workingCopy(copy.post.id)] {
                #expect(!String(decoding: data, as: UTF8.self).contains(#"\u0000"#))
            }
            #expect(try VariorumFile.published(from: edition).passages[0].callout == kept)
        }
    }

    /// The trim is the store's (`Operations.createLens`), so it is a change the
    /// import makes and the file does not.
    @Test func aReadingsNameWithSpacesAroundItFromFileToNoteAndBack() throws {
        try withLibrary(seed: 143) { ops, db, _ in
            let data = Data(Piece().json.replacingOccurrences(of: "Second", with: " Night ").utf8)
            let file = try VariorumFile.published(from: data)
            #expect(file.readings.map(\.name) == ["First", " Night "])
            let copy = try ops.importPublished(file)
            #expect(try db.read { try Queries.lenses($0, post: copy.post.id) }.map(\.name) == ["Night"])
            let note = try db.wholeCopy(copy.post.id)
            let again = try Publishing.publish(note, Publishing.defaults(for: note)).file
            #expect(again.readings.map(\.name) == ["Original", "Night"])
        }
    }

    // MARK: - A working copy

    /// The rules about a file's text hold for this kind too, and its answers
    /// are the same ones.
    @Test func aWorkingCopyThatIsWrittenOddly() throws {
        func changed(_ target: String, _ replacement: String) -> Data {
            #expect(Self.working().contains(target), "the case changes nothing: \(target)")
            return Data(Self.working().replacingOccurrences(of: target, with: replacement).utf8)
        }
        let twice = changed(#""text": "One.""#, #""text": "One.", "text": "Two.""#)
        expectWorking(.opens, twice, "a take with two texts")
        #expect(try VariorumFile.workingCopy(from: twice).blocks[0].takes[0].text == "One.")
        expectWorking(.refused(.notJSON), changed("One.", #"One\ud800"#), "half a character in a take's text")
        expectWorking(.opens, changed(#""title": "Small""#, #""title": "Small", "unheardOf": "\ud800""#), "half of one in an unknown field")
        let null = changed("One.", #"One\u0000"#)
        expectWorking(.opens, null, "the null character in a take's text")
        #expect(try VariorumFile.workingCopy(from: null).blocks[0].takes[0].text == "One\0")
        // Cut short in another encoding, its bytes do not open as an object's do
        // in UTF-8, which is what the Import door asks of a file cut short.
        let cut = utf16(String(Self.working().dropLast(3)), bigEnd: false, marked: true)
        expectWorking(.refused(.notJSON), cut, "cut short, in UTF-16")
        #expect(cut.first != UInt8(ascii: "{"))
    }

    // MARK: - The number (S-7)

    @Test func theNumberAsItIsWritten() {
        let cases: [(String, Answer)] = [
            ("1.0", .opens), ("1e0", .opens), ("1E0", .opens), ("10e-1", .opens), ("1.0000000000000001", .opens),
            ("1.5", .refused(.notJSON)), ("2", .refused(.unsupportedVersion(2))), ("2.0", .refused(.unsupportedVersion(2))),
            ("-1", .refused(.unsupportedVersion(-1))), ("\"1\"", .malformed("variorum")),
            ("0.99999999999999999", .opens), ("01", .refused(.notJSON)), ("null", .malformed("variorum")),
            ("0", .refused(.unsupportedVersion(0))), ("-0", .refused(.unsupportedVersion(0))),
            ("99999999999999999999", .refused(.notJSON)),
        ]
        for (number, expected) in cases {
            expect(expected, Piece.with { $0.number = number }.data, number)
            expectWorking(expected, Data(Self.working(number: number).utf8), "a working copy, \(number)")
        }
    }

    // MARK: - A take with nothing to see in it

    /// U+200B is blank to the app's rule, so such a take is a blank take: it
    /// starts unticked, and a block with no other take is no passage.
    @Test func aTakeThatHoldsOnlyAnInvisibleCharacter() throws {
        func note(_ texts: [String]) -> VariorumFile.Note {
            VariorumFile.Note(blocks: [
                VariorumFile.Block(
                    id: "b1", chosenTake: "t1", defaultTake: "t1",
                    takes: texts.enumerated().map { .init(id: "t\($0 + 1)", text: $1) }),
                VariorumFile.Block(id: "b2", chosenTake: "t9", defaultTake: "t9", takes: [.init(id: "t9", text: "Words.")]),
            ])
        }
        for (scalar, blank) in Self.invisible where scalar != "\0" {
            let text = String(scalar), says = escape(scalar)
            let fan = note([text, "One."])
            #expect(Publishing.defaults(for: fan).takes == (blank ? ["t2", "t9"] : ["t1", "t2", "t9"]), "\(says)")
            let alone = note([text])
            let publication = try Publishing.publish(alone, Publishing.defaults(for: alone))
            #expect(publication.notices == (blank ? [.blankBlock(block: "b1")] : []), "\(says)")
            #expect(publication.file.passages.map { $0.takes.map(\.text) } == (blank ? [["Words."]] : [[text], ["Words."]]), "\(says)")
        }
    }
}
