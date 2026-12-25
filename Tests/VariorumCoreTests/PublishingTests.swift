import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// Publishing a note (`Domain/Publishing.swift`): what is ticked to start, what
/// happens where an untick leaves a gap and what is said about it, the four
/// shared examples, and the list of what is in the file and what is left out.
@Suite("Publishing a note")
struct PublishingTests {
    private typealias File = VariorumFile

    /// A note of one-line takes, for the rules: each block's takes by their
    /// words, the first the block's own.
    private func note(_ blocks: [[String]], lenses: [(name: String, picks: [Int: Int])] = []) -> File.Note {
        File.Note(
            title: "Rules",
            blocks: blocks.enumerated().map { place, texts in
                File.Block(
                    id: "b\(place)", chosenTake: "b\(place)t0", defaultTake: "b\(place)t0",
                    takes: texts.enumerated().map { File.Take(id: "b\(place)t\($0)", text: $1) })
            },
            lenses: lenses.enumerated().map { index, lens in
                File.Lens(
                    id: "l\(index)", name: lens.name, made: Date(timeIntervalSince1970: 0),
                    picks: Dictionary(uniqueKeysWithValues: lens.picks.map { ("b\($0)", "b\($0)t\($1)") }))
            })
    }

    /// Each published reading's name and what it reads, from the bytes.
    private func reads(_ file: File.Published) throws -> [PublishingExample.Read] {
        var page = try ReaderPage(try VariorumFile.data(for: file))
        return try page.readings.map { reading in
            try page.go(to: reading.name)
            return .init(name: reading.name, texts: page.reads)
        }
    }

    // MARK: - What is ticked to start

    @Test func everythingWithWordsIsTickedAndTheNoteItselfOpens() throws {
        try withLibrary(seed: 101) { ops, db, _ in
            let note = try db.wholeCopy(try WorkedPoem(ops).post)
            let choices = Publishing.defaults(for: note)
            #expect(choices.opening == .note)
            #expect(choices.noteReadingName == "Original")
            #expect(choices.readings == [.note, note.source("Night"), note.source("Old")])
            for block in note.blocks {
                for take in block.takes {
                    // The set-aside line and the second opening go out unless
                    // she unticks them; a blank take and an archived one do not.
                    #expect(choices.takes.contains(take.id) == (!take.archived && !take.text.isEmpty), "\(take.text)")
                }
            }
            #expect(choices.takes.contains(note.takeID(PlatformPoem.setAside, block: 2)))
            // Nothing outside the note's own text is offered.
            let offered = Set(note.blocks.flatMap(\.takes).map(\.id))
            #expect(choices.takes.isSubset(of: offered))
            let publication = try Publishing.publish(note, choices)
            #expect(publication.file.passages.count == note.blocks.count)
        }
    }

    @Test func aBlankTakeGoesOutWhenItIsTicked() throws {
        let note = note([["One.", "", " \n "]])
        var choices = Publishing.defaults(for: note)
        #expect(choices.takes == ["b0t0"])
        choices.takes = ["b0t0", "b0t1", "b0t2"]
        #expect(try Publishing.publish(note, choices).file.passages[0].takes.map(\.text) == ["One.", "", " \n "])
        // Alone, it is the passage left out on purpose.
        choices.takes = ["b0t1"]
        let alone = try Publishing.publish(note, choices)
        #expect(alone.file.passages[0].takes.map(\.text) == [""])
        #expect(alone.notices == [.readsAnotherTake(reading: .note, block: "b0", picked: "b0t0", reads: "b0t1")])
    }

    // MARK: - Where a choice leaves a gap

    @Test func aBlockKeepsAtLeastOneTakeTicked() {
        let note = note([["One.", "Uno."], ["Two."], ["Three."]])
        var choices = Publishing.defaults(for: note)
        choices.takes = ["b1t0"]
        #expect(throws: Publishing.Refusal.noTakeTicked(blocks: ["b0", "b2"])) { try Publishing.publish(note, choices) }
    }

    @Test func aBlockWhoseEveryTakeIsBlankIsNoPassage() throws {
        let note = note([["One."], ["", " \n"], ["Two."]], lenses: [("Night", [1: 1])])
        var choices = Publishing.defaults(for: note)
        for ticked in [Set<String>(), ["b1t1"]] {
            choices.takes = ticked.union(["b0t0", "b2t0"])
            let publication = try Publishing.publish(note, choices)
            #expect(publication.file.passages.map { $0.takes.map(\.text) } == [["One."], ["Two."]])
            #expect(publication.notices == [
                .blankBlock(block: "b1"), .readsTheSame(reading: .lens("l0"), as: .note),
            ])
        }
    }

    @Test func aPassageOpensOnTheFirstTickedTakeWhereTheNotesOwnIsUnticked() throws {
        var note = note([["One.", "Two.", "Three."]])
        note.blocks[0].chosenTake = "b0t1"
        var choices = Publishing.defaults(for: note)
        #expect(try reads(try Publishing.publish(note, choices).file) == [.init(name: "Original", texts: ["Two."])])
        #expect(try Publishing.publish(note, choices).notices.isEmpty)
        choices.takes.remove("b0t1")
        let publication = try Publishing.publish(note, choices)
        #expect(try reads(publication.file) == [.init(name: "Original", texts: ["One."])])
        #expect(publication.notices == [.readsAnotherTake(reading: .note, block: "b0", picked: "b0t1", reads: "b0t0")])
    }

    @Test func theNotesOwnTakeIsTheOneTheAppShows() throws {
        // Where the note names no take, or one that is archived, it reads the
        // block's default, and so does the publication.
        for chosen in [nil, "b0t2"] {
            var note = note([["One.", "Two.", "Three."]])
            note.blocks[0].chosenTake = chosen
            note.blocks[0].defaultTake = "b0t1"
            note.blocks[0].takes[2].archived = true
            let publication = try Publishing.publish(note, Publishing.defaults(for: note))
            #expect(try reads(publication.file) == [.init(name: "Original", texts: ["Two."])])
            #expect(publication.notices.isEmpty)
            #expect(publication.file.passages[0].takes.map(\.text) == ["One.", "Two."])
        }
    }

    @Test func aLensWhoseTakeIsNotPublishedReadsWhatThePassageOpensOn() throws {
        var note = note(
            [["One.", "Two.", "Three."], ["Four.", "Five."]], lenses: [("Night", [0: 1, 1: 1]), ("Old", [0: 2])])
        note.blocks[0].takes[2].archived = true
        var choices = Publishing.defaults(for: note)
        // Old picks an archived take, which is not offered.
        var publication = try Publishing.publish(note, choices)
        #expect(try reads(publication.file) == [
            .init(name: "Original", texts: ["One.", "Four."]), .init(name: "Night", texts: ["Two.", "Five."]),
            .init(name: "Old", texts: ["One.", "Four."]),
        ])
        #expect(publication.notices == [
            .readsAnotherTake(reading: .lens("l1"), block: "b0", picked: "b0t2", reads: "b0t0"),
            .readsTheSame(reading: .lens("l1"), as: .note),
        ])
        // Night's own is unticked; and with the note's unticked too, every
        // reading that asked for either reads what the passage opens on.
        choices.takes.remove("b0t1")
        publication = try Publishing.publish(note, choices)
        #expect(try reads(publication.file)[1].texts == ["One.", "Five."])
        #expect(publication.notices.first == .readsAnotherTake(reading: .lens("l0"), block: "b0", picked: "b0t1", reads: "b0t0"))
    }

    @Test func aLensFallsToTheNotesOwnTakeAndNotToTheFirst() throws {
        var note = note([["One.", "Two.", "Three."]], lenses: [("Night", [0: 0]), ("Old", [0: 2])])
        note.blocks[0].chosenTake = "b0t1"
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b0t2")
        let publication = try Publishing.publish(note, choices)
        #expect(try reads(publication.file).map(\.texts) == [["Two."], ["One."], ["Two."]])
        #expect(publication.notices == [
            .readsAnotherTake(reading: .lens("l1"), block: "b0", picked: "b0t2", reads: "b0t1"),
            .readsTheSame(reading: .lens("l1"), as: .note),
        ])
    }

    @Test func aLensThatFollowsTheNoteIsSaidToMoveWithIt() throws {
        // The note's own reading is not published, so the Lens is the only one
        // that reads here, and only its notice can say so.
        let note = note([["One.", "Two."], ["Three.", "Four."]], lenses: [("Night", [1: 1])])
        var choices = Publishing.defaults(for: note)
        choices.readings = [.lens("l0")]
        choices.opening = .lens("l0")
        choices.takes.remove("b0t0")
        let publication = try Publishing.publish(note, choices)
        #expect(try reads(publication.file) == [.init(name: "Night", texts: ["Two.", "Four."])])
        #expect(publication.notices == [.readsAnotherTake(reading: .lens("l0"), block: "b0", picked: "b0t0", reads: "b0t1")])
    }

    @Test func aReadingThatReadsAsAnotherIsPublishedUnderItsOwnName() throws {
        let note = note([["One.", "Two."]], lenses: [("Night", [0: 1]), ("Dusk", [0: 1]), ("Plain", [:])])
        let all = try Publishing.publish(note, Publishing.defaults(for: note))
        #expect(all.file.readings.map(\.name) == ["Original", "Night", "Dusk", "Plain"])
        #expect(all.notices == [
            .readsTheSame(reading: .lens("l1"), as: .lens("l0")), .readsTheSame(reading: .lens("l2"), as: .note),
        ])
        // With Night's take unticked all four read alike, and all four go out.
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b0t1")
        let one = try Publishing.publish(note, choices)
        #expect(one.file.readings.map(\.name) == ["Original", "Night", "Dusk", "Plain"])
        #expect(try reads(one.file).allSatisfy { $0.texts == ["One."] })
        #expect(one.notices.filter { if case .readsTheSame(_, .note) = $0 { true } else { false } }.count == 3)
    }

    @Test func theFileOpensOnTheReadingTickedToOpen() throws {
        let note = note([["One.", "Two."]], lenses: [("Night", [0: 1])])
        var choices = Publishing.defaults(for: note)
        choices.opening = .lens("l0")
        let file = try Publishing.publish(note, choices).file
        #expect(file.opening == "r2")
        #expect(try ReaderPage(try VariorumFile.data(for: file)).reads == ["Two."])
        choices.noteReadingName = "  Morning\n"
        #expect(try Publishing.publish(note, choices).file.readings.map(\.name) == ["Morning", "Night"])
        choices.readings.remove(.note)
        #expect(try Publishing.publish(note, choices).file.opening == "r1", "numbered over what is published")
    }

    // MARK: - Choices that cannot be published

    @Test func choicesThatCannotBePublishedAreRefusedByName() {
        let note = note([["One.", "Two."]], lenses: [("Night", [0: 1])])
        func expect(_ refusal: Publishing.Refusal, _ change: (inout Publishing.Choices) -> Void) {
            var choices = Publishing.defaults(for: note)
            change(&choices)
            #expect(throws: refusal) { try Publishing.publish(note, choices) }
        }
        expect(.noTakeTicked(blocks: ["b0"])) { $0.takes = [] }
        expect(.openingNotTicked) { $0.readings.remove(.note) }
        expect(.noteReadingWithoutName) { $0.noteReadingName = " \n" }
        expect(.notOffered("b7t0")) { $0.takes.insert("b7t0") }
        expect(.notOffered("l9")) { $0.readings.insert(.lens("l9")) }
        expect(.notOffered("l9")) { $0.opening = .lens("l9") }
        expect(.noReadingTicked) { $0.readings = [] }
        // A name is asked only of a reading that goes out.
        var choices = Publishing.defaults(for: note)
        choices.noteReadingName = ""
        choices.readings = [.lens("l0")]
        choices.opening = .lens("l0")
        #expect(throws: Never.self) { try Publishing.publish(note, choices) }
    }

    @Test func anArchivedTakeCannotBeTicked() {
        var note = note([["One.", "Two."]])
        note.blocks[0].takes[1].archived = true
        var choices = Publishing.defaults(for: note)
        choices.takes.insert("b0t1")
        #expect(throws: Publishing.Refusal.notOffered("b0t1")) { try Publishing.publish(note, choices) }
    }

    @Test func blocksWhoseEveryTakeIsArchivedAreNamedBeforeATickIsAskedFor() throws {
        var note = note([["One."], ["Two.", "Due."], ["Three."], ["Four."], ["", "Five."]])
        for block in [1, 3, 4] {
            for take in note.blocks[block].takes.indices { note.blocks[block].takes[take].archived = true }
        }
        // The fourth block's too, but the take the note shows there is blank.
        var choices = Publishing.defaults(for: note)
        #expect(choices.takes == ["b0t0", "b2t0"])
        choices.takes = []
        #expect(throws: Publishing.Refusal.everyTakeArchived(blocks: ["b1", "b3"])) { try Publishing.publish(note, choices) }
        // With a take of each brought back, the missing ticks are what is said.
        note.blocks[1].takes[1].archived = false
        note.blocks[3].takes[0].archived = false
        #expect(throws: Publishing.Refusal.noTakeTicked(blocks: ["b0", "b1", "b2", "b3"])) { try Publishing.publish(note, choices) }
        #expect(try Publishing.publish(note, Publishing.defaults(for: note)).notices == [
            .blankBlock(block: "b4"), .readsAnotherTake(reading: .note, block: "b1", picked: "b1t0", reads: "b1t1"),
        ])
        // Alone in a note, such a block is named and not called wordless.
        note.blocks = [note.blocks[1]]
        note.blocks[0].takes[1].archived = true
        #expect(throws: Publishing.Refusal.everyTakeArchived(blocks: ["b1"])) {
            try Publishing.publish(note, Publishing.defaults(for: note))
        }
    }

    @Test func aNoteWithNoWordsHasNothingToPublish() {
        for empty in [note([]), note([[""], ["  ", ""]])] {
            #expect(throws: Publishing.Refusal.nothingToPublish) {
                try Publishing.publish(empty, Publishing.defaults(for: empty))
            }
        }
    }

    // MARK: - The bytes

    @Test func theSameNoteAndTheSameChoicesGiveTheSameBytes() throws {
        try withLibrary(seed: 102) { ops, db, _ in
            let example = try PublishingExample(3, ops, db)
            let data = try example.data()
            #expect(try example.data() == data)
            // Read again, the note is the same note and so are its bytes.
            #expect(try VariorumFile.data(for: try Publishing.publish(try db.wholeCopy(example.post), example.choices).file) == data)
        }
        // Another library's ids and dates, the same poem: the same bytes.
        let (one, other) = (
            try withLibrary(seed: 103) { ops, db, _ in try PublishingExample(2, ops, db).data() },
            try withLibrary(seed: 104) { ops, db, _ in try PublishingExample(2, ops, db).data() })
        #expect(one == other)
    }

    @Test func idsAreCountedOverWhatIsPublished() throws {
        let note = note([["", ""], ["One.", "Two.", "Three."], ["Four."]], lenses: [("Off", [:]), ("Night", [1: 2])])
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b1t0")
        choices.readings.remove(.lens("l0"))
        let file = try Publishing.publish(note, choices).file
        #expect(file.passages.map(\.id) == ["p1", "p2"])
        #expect(file.passages[0].takes.map(\.id) == ["p1a", "p1b"])
        #expect(file.readings.map(\.id) == ["r1", "r2"])
        // A one-take passage is given no pick.
        #expect(file.readings.map(\.picks) == [["p1": "p1a"], ["p1": "p1b"]])
    }

    @Test func aBlockWithMoreTakesThanLettersKeepsEveryIdItsOwn() throws {
        let note = note([(1...800).map { "\($0)" }, ["One."]])
        let file = try Publishing.publish(note, Publishing.defaults(for: note)).file
        let ids = file.passages[0].takes.map(\.id)
        #expect([ids[0], ids[25], ids[26], ids[27], ids[701], ids[702]] == ["p1a", "p1z", "p1aa", "p1ab", "p1zz", "p1aaa"])
        #expect(throws: Never.self) { try file.validate() }
    }

    // MARK: - The four shared examples

    @Test(arguments: 1...4)
    func anExampleReadsAsItsAuthorTickedAndHoldsNothingElse(number: Int) throws {
        try withLibrary(seed: 110) { ops, db, _ in
            let example = try PublishingExample(number, ops, db)
            let data = try example.data()
            #expect(try reads(try VariorumFile.published(from: data)) == example.reads)
            #expect(try ReaderPage(data).reads == example.reads[0].texts)

            // Every item ticked and every item left out, worked out from the
            // choices alone; and the ticks agree with what is written by hand.
            let ticks = PublishingTicks(example.note, example.choices)
            #expect(ticks.readings.filter(\.ticked).map { .init(name: $0.name, texts: $0.texts) } == example.reads)
            for finding in try ticks.held(against: data, around: PublishingExample.aroundTheNote) {
                #expect(finding.holds, "\(example.name): \(finding.says)")
            }

            // And by name, on the bytes.
            let bytes = String(decoding: data, as: UTF8.self)
            var absent = PublishingExample.aroundTheNote + [
                PlatformPoem.setAside, PlatformPoem.comment, PlatformPoem.earlier, PlatformPoem.archivedEnding,
                PublishingExample.blockName, PublishingExample.takeLabel, PublishingExample.tag, "poems", "image",
                "A second thought.", "Read it aloud.", "first try", "Old", "2026-",
            ]
            if number == 1 { absent.append(PublishingExample.b) }
            for words in absent { #expect(!bytes.contains(words), "\(example.name) holds \(words)") }
            let ids = try db.rows(ofNote: example.post).ids
            #expect(!ids.contains { bytes.localizedCaseInsensitiveContains($0) }, "a library id is in the file")
        }
    }

    @Test(arguments: [2, 3])
    func theSecondExampleIsWalkedAsAReaderWould(number: Int) throws {
        typealias P = PublishingExample
        var page = try withLibrary(seed: 111) { ops, db, _ in try ReaderPage(try P(number, ops, db).data()) }
        func shows(_ opening: String, _ ending: String, _ named: [String], _ step: Int) {
            #expect(page.reads == [opening, P.middle, ending], "example \(number), step \(step)")
            #expect(page.named == named, "example \(number), step \(step)")
        }
        shows(P.a, P.c, ["Morning"], 1)
        try page.choose(P.d, at: 2)
        shows(P.a, P.d, [], 2)
        try page.choose(P.b, at: 0)
        shows(P.b, P.d, ["Night"], 3)
        try page.choose(P.c, at: 2)
        shows(P.b, P.c, [], 4)
        try page.go(to: "Night")
        shows(P.b, P.d, ["Night"], 5)
        try page.choose(P.a, at: 0)
        shows(P.a, P.d, [], 6)
        try page.go(to: "Morning")
        shows(P.a, P.c, ["Morning"], 7)
        try page.go(to: "Night")
        shows(P.b, P.d, ["Night"], 8)
        guard number == 3 else { return }
        // The third ending, which no reading picks, with either opening.
        try page.choose(P.e, at: 2)
        shows(P.b, P.e, [], 9)
        try page.choose(P.a, at: 0)
        shows(P.a, P.e, [], 10)
    }

    @Test func changingOnePassageLeavesTheOneWithTheSameWords() throws {
        try withLibrary(seed: 112) { ops, db, _ in
            var page = try ReaderPage(try PublishingExample(4, ops, db).data())
            try page.choose("Let it close.", at: 0)
            #expect(page.reads == ["Let it close.", "A slow train passes.", "Hold the door."])
            try page.go(to: "First")
            try page.choose("Let it close.", at: 2)
            #expect(page.reads == ["Hold the door.", "A slow train passes.", "Let it close."])
        }
    }

    // MARK: - A later edit

    @Test func aLaterEditCannotMoveAPublication() throws {
        typealias P = PublishingExample
        try withLibrary(seed: 113) { ops, db, _ in
            let first = try PublishingExample(2, ops, db)
            let file = try first.file(), data = try first.data()

            let edited = try PublishingExample.secondEdited(first, ops, db)
            #expect(edited.note != first.note)
            // The piece already published reads as it did, value and bytes.
            #expect(try VariorumFile.published(from: data) == file)
            #expect(try reads(try VariorumFile.published(from: data)) == first.reads)
            #expect(try first.data() == data, "the note as it was, published again with the same choices")

            // A new one differs where the edit says.
            let again = try reads(try edited.file())
            #expect(again == edited.reads)
            #expect(again[0].texts != first.reads[0].texts && again[1].texts != first.reads[1].texts)
            #expect(try edited.data() != data)
        }
    }

    // MARK: - What is in it and what is left out

    @Test(arguments: 1...4)
    func theListAgreesWithTheBytesItemByItem(number: Int) throws {
        try withLibrary(seed: 114) { ops, db, _ in
            let example = try PublishingExample(number, ops, db)
            let page = try ReaderPage(try example.data())
            let origin = try example.publication().origin
            let list = try #require(Publishing.inventory(
                of: try VariorumFile.published(from: try example.data()), origin: origin, from: example.note))
            #expect(list.title == page.title)
            #expect(list.readings == page.readings.map(\.name))
            #expect(list.passages.map(\.passage) == page.passages.map(\.id))
            #expect(list.passages.map(\.block) == example.note.blocks.map(\.id) && list.blankBlocks.isEmpty)
            for (entry, passage) in zip(list.passages, page.passages) {
                let block = try #require(example.note.blocks.first { $0.id == entry.block })
                let words = Dictionary(uniqueKeysWithValues: block.takes.map { ($0.id, $0.text) })
                #expect(entry.takesIn.map { words[$0] } == passage.takes.map(\.text))
                let frame = entry.callout.map { ["kind": $0.kind, "color": $0.color, "emoji": $0.emoji].compactMapValues(\.self) }
                #expect(frame == passage.callout)
                let live = block.takes.filter { !$0.archived }.map(\.id)
                #expect(entry.takesIn == live.filter(example.choices.takes.contains))
                #expect(entry.takesOut == live.filter { !example.choices.takes.contains($0) })
            }
        }
    }

    @Test func theListNamesEachCalloutFrameThatGoesOut() throws {
        try withLibrary(seed: 118) { ops, db, _ in
            let example = try PublishingExample(1, ops, db)
            let data = try example.data(), file = try VariorumFile.published(from: data)
            let origin = try example.publication().origin
            let list = try #require(Publishing.inventory(of: file, origin: origin, from: example.note))
            #expect(list.passages.map(\.callout) == [nil, BlockPresentation(kind: "callout", color: "blue", emoji: "💡"), nil])
            // The same frame as in the bytes, by a decoder that is not the file's.
            let page = try ReaderPage(data)
            #expect(page.passages.map(\.callout) == [nil, ["kind": "callout", "color": "blue", "emoji": "💡"], nil])

            // The list says what the file holds, never what the note does: a
            // file with other frames is listed with its own.
            var other = file
            other.passages[1].callout = BlockPresentation(kind: "aside", color: nil, emoji: "🌙")
            other.passages[2].callout = BlockPresentation(kind: "callout", color: "sand", emoji: nil)
            let decoded = try VariorumFile.published(from: try VariorumFile.data(for: other))
            let again = try #require(Publishing.inventory(of: decoded, origin: origin, from: example.note))
            #expect(again.passages.map(\.callout) == other.passages.map(\.callout))
        }
        try withLibrary(seed: 119) { ops, db, _ in
            // A piece with no callout anywhere.
            let example = try PublishingExample(4, ops, db)
            let list = try #require(Publishing.inventory(
                of: try VariorumFile.published(from: try example.data()), origin: try example.publication().origin,
                from: example.note))
            #expect(list.passages.count == 3 && list.passages.allSatisfy { $0.callout == nil })
        }
    }

    @Test func whatIsLeftOutIsCounted() throws {
        try withLibrary(seed: 115) { ops, db, _ in
            let example = try PublishingExample(1, ops, db)
            let publication = try example.publication()
            let list = try #require(Publishing.inventory(
                of: publication.file, origin: publication.origin, from: example.note))
            #expect(list.leftOut == .init(
                takes: 2, blankTakes: 1, readings: 1, comments: 2, commits: 3, archivedTakes: 1, archivedBlocks: 0,
                leftBehindBlocks: 0, versions: 0, tags: 4, blockNames: 3, takeLabels: 3, references: 0,
                hasFloatingNotes: true))
        }
        try withLibrary(seed: 116) { ops, db, _ in
            // The poem with its whole history behind it.
            let note = try db.wholeCopy(try WorkedPoem(ops).post)
            let publication = try Publishing.publish(note, Publishing.defaults(for: note))
            let left = try #require(Publishing.inventory(
                of: publication.file, origin: publication.origin, from: note)).leftOut
            #expect(left.archivedBlocks == 3 && left.leftBehindBlocks == 5 && left.versions == 2)
            #expect(left.takes == 0 && left.readings == 0 && left.references == 2)
            let data = try VariorumFile.data(for: publication.file)
            for finding in try PublishingTicks(note, Publishing.defaults(for: note))
                .held(against: data, around: PublishingExample.aroundTheNote + [
                    WorkedPoem.leavingAsh, WorkedPoem.leavingSoot, WorkedPoem.deletedAside, WorkedPoem.deletedVersion,
                    WorkedPoem.removedLink, "timetable.pdf", "example.com", "example.org",
                ]) { #expect(finding.holds, "\(finding.says)") }
        }
    }

    @Test func ofTwoTakesWithTheSameWordsTheTickedOneIsNamed() throws {
        let note = note([["Hold the door.", "Hold the door."], ["Let it close.", "Let it close.", "", "Let it close."]])
        for (ticked, first, second): (Set<String>, [[String]], [[String]]) in [
            (["b0t1", "b1t1"], [["b0t1"], ["b0t0"]], [["b1t1"], ["b1t0", "b1t2", "b1t3"]]),
            (["b0t0", "b1t0", "b1t3"], [["b0t0"], ["b0t1"]], [["b1t0", "b1t3"], ["b1t1", "b1t2"]]),
        ] {
            var choices = Publishing.defaults(for: note)
            choices.takes = ticked
            let publication = try Publishing.publish(note, choices)
            let data = try VariorumFile.data(for: publication.file)
            let list = try #require(Publishing.inventory(
                of: try VariorumFile.published(from: data), origin: publication.origin, from: note))
            #expect(list.passages.map { [$0.takesIn, $0.takesOut] } == [first, second], "ticked: \(ticked.sorted())")
            #expect(list.leftOut.takes == 5 - ticked.count && list.leftOut.blankTakes == 1)
            // Which is which is said beside the file and never in it.
            let bytes = String(decoding: data, as: UTF8.self)
            #expect(!bytes.contains("b0") && !bytes.contains("b1"))
        }
    }

    @Test func theOriginSaysWhatEachPartOfTheFileIs() throws {
        // Two Lenses of one name, one of them unticked, and a wordless block.
        let note = note(
            [["", ""], ["One.", "Two.", "Three."], ["Four."]], lenses: [("Night", [1: 1]), ("Off", [:]), ("Night", [1: 2])])
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b1t0")
        choices.readings.remove(.lens("l1"))
        let publication = try Publishing.publish(note, choices)
        #expect(publication.origin == .init(
            passages: [.init(block: "b1", takes: ["b1t1", "b1t2"]), .init(block: "b2", takes: ["b2t0"])],
            readings: [.note, .lens("l0"), .lens("l2")]))
        #expect(publication.file.readings.map(\.name) == ["Original", "Night", "Night"])
    }

    @Test func aListIsMadeOnlyWhereTheFileTheOriginAndTheNoteAgree() throws {
        let note = note([["One.", "Two."], ["", ""], ["Three.", "Four."]], lenses: [("Night", [0: 1]), ("Off", [2: 1])])
        var choices = Publishing.defaults(for: note)
        choices.takes.remove("b2t1")
        choices.readings.remove(.lens("l1"))
        let publication = try Publishing.publish(note, choices)
        let (file, origin) = (publication.file, publication.origin)
        #expect(Publishing.inventory(of: file, origin: origin, from: note) != nil)

        // Another note, or this one edited since.
        for (says, edit): (String, (inout File.Note) -> Void) in [
            ("a published take's words", { $0.blocks[0].takes[1].text = "Two, later." }),
            ("a published take archived", { $0.blocks[0].takes[1].archived = true }),
            ("a published take gone", { $0.blocks[0].takes.removeLast() }),
            ("the takes in another order", { $0.blocks[0].takes.swapAt(0, 1) }),
            ("a published block gone", { $0.blocks.removeLast() }),
            ("the blocks in another order", { $0.blocks.swapAt(0, 2) }),
            ("a new block with words", {
                $0.blocks.append(File.Block(id: "b9", chosenTake: "t9", defaultTake: "t9", takes: [.init(id: "t9", text: "Five.")]))
            }),
            ("words in the block that had none", { $0.blocks[1].takes[1].text = "Six." }),
            ("a published Lens gone", { $0.lenses.removeFirst() }),
        ] {
            var edited = note
            edit(&edited)
            #expect(Publishing.inventory(of: file, origin: origin, from: edited) == nil, "\(says)")
        }

        // Another file.
        for (says, edit): (String, (inout File.Published) -> Void) in [
            ("a take's words", { $0.passages[0].takes[1].text = "Two " }),
            ("the words of the take left out", { $0.passages[1].takes[0].text = "Four." }),
            ("a take more", { $0.passages[1].takes.append(.init(id: "p2b", text: "Four.")) }),
            ("a take fewer", { $0.passages[0].takes.removeLast() }),
            ("a passage more", { $0.passages.append(.init(id: "p3", takes: [.init(id: "p3a", text: "")])) }),
            ("a passage fewer", { $0.passages.removeLast() }),
            ("a reading more", { $0.readings.append(.init(id: "r3", name: "Off", picks: ["p1": "p1a"])) }),
            ("a reading fewer", { $0.readings.removeLast() }),
        ] {
            var other = file
            edit(&other)
            #expect(Publishing.inventory(of: other, origin: origin, from: note) == nil, "\(says)")
        }

        // The origin of other ticks on the same note.
        choices.takes = ["b0t0", "b0t1", "b2t1"]
        let other = try Publishing.publish(note, choices)
        #expect(Publishing.inventory(of: file, origin: other.origin, from: note) == nil)
        #expect(Publishing.inventory(of: other.file, origin: other.origin, from: note) != nil)
    }

    // MARK: - No row

    @Test func publishingWritesNoRow() throws {
        try withLibrary(seed: 117) { ops, db, _ in
            let example = try PublishingExample(2, ops, db)
            try db.clearOutbox()
            let changes = try db.fetchInt("SELECT total_changes()"), before = try db.rows(ofNote: example.post)
            _ = try example.data()
            #expect(try db.fetchInt("SELECT total_changes()") == changes)
            #expect(try db.fetchInt("SELECT COUNT(*) FROM sync_outbox") == 0)
            #expect(try db.rows(ofNote: example.post) == before)
        }
    }
}
