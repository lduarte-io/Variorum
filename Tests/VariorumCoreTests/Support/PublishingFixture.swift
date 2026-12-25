import CryptoKit
import Foundation
import Testing
@testable import VariorumCore

/// One of the four shared examples (`notes/plans/vx-24/format-memo.md` §8): the
/// note as made through operations, the author's choices about it, and what
/// each reading has to read, written here by hand.
struct PublishingExample {
    // What the note holds and no published file may. `PlatformPoem` has more.
    static let blockName = "BLOCK-NAME-21"
    static let takeLabel = "TAKE-LABEL-22"
    static let tag = "TAG-23"

    // A and B, the openings; the middle, one passage of two paragraphs; C, D
    // and E, the endings.
    static let a = "A moth rests on the timetable."
    static let b = "The timetable flutters."
    static let middle = "The porter has gone home.\n\nOne blue lamp remains."
    static let c = "Your train is early."
    static let d = "I am late."
    static let e = "The board goes dark."

    let name: String
    let post: String
    /// Nil for the fourth, which is a note of its own.
    let poem: PlatformPoem?
    let note: VariorumFile.Note
    let choices: Publishing.Choices
    /// The readings in the file's order, the first one opening it.
    let reads: [Read]

    struct Read: Equatable {
        let name: String
        let texts: [String]
    }

    init(
        name: String, post: String, poem: PlatformPoem?, note: VariorumFile.Note, choices: Publishing.Choices,
        reads: [Read]
    ) {
        self.name = name
        self.post = post
        self.poem = poem
        self.note = note
        self.choices = choices
        self.reads = reads
    }

    init(_ number: Int, _ ops: Operations, _ db: AppDatabase) throws {
        typealias P = PublishingExample
        guard number < 4 else {
            let post = try ops.createPost(title: "Refrain").id
            for texts in [["Hold the door.", "Let it close."], ["A slow train passes."], ["Hold the door.", "Let it close."]] {
                let block = try ops.newBlock(in: post, text: texts[0]).block.id
                for text in texts.dropFirst() {
                    try ops.autosave(try ops.newBlankVariant(block).id, text: text, charDelta: 1)
                }
            }
            let note = try db.wholeCopy(post)
            var choices = Publishing.defaults(for: note)
            choices.noteReadingName = "First"
            self.init(
                name: "4-the-same-sentence-twice", post: post, poem: nil, note: note, choices: choices,
                reads: [Read(name: "First", texts: ["Hold the door.", "A slow train passes.", "Hold the door."])])
            return
        }

        let poem = try PlatformPoem(ops)
        for block in [poem.opening, poem.middle, poem.ending] { try ops.setBlockName(block, name: P.blockName) }
        for take in [poem.a, poem.c, poem.d] { try ops.setTakeLabel(take, label: P.takeLabel) }
        let tag = try ops.createTag(name: P.tag).id
        _ = try ops.applyTag(tag, toPost: poem.post)
        _ = try ops.applyTag(tag, toBlock: poem.middle)
        if number > 1 { try ops.setLensChoice(lens: poem.night, block: poem.opening, variant: poem.b) }
        if number == 3 { try ops.autosave(try ops.newBlankVariant(poem.ending).id, text: P.e, charDelta: 20) }

        let note = try db.wholeCopy(poem.post)
        var choices = Publishing.defaults(for: note)
        choices.noteReadingName = number == 1 ? "Default" : "Morning"
        choices.takes.remove(note.takeID(PlatformPoem.setAside, block: 2))
        if number == 1 { choices.takes.remove(note.takeID(P.b, block: 0)) }
        choices.readings.remove(note.source("Old"))
        self.init(
            name: ["1-second-opening-private", "2-both-openings-both-endings", "3-a-third-ending-no-reading-picks"][number - 1],
            post: poem.post, poem: poem, note: note, choices: choices,
            reads: [
                Read(name: choices.noteReadingName, texts: [P.a, P.middle, P.c]),
                Read(name: "Night", texts: [number == 1 ? P.a : P.b, P.middle, P.d]),
            ])
    }

    /// Example 2's note with three things about it changed, and published again
    /// with everything ticked as a sheet opens on it.
    static func secondEdited(_ example: PublishingExample, _ ops: Operations, _ db: AppDatabase) throws -> PublishingExample {
        let poem = try #require(example.poem)
        let words = "A moth sleeps on the timetable."
        try ops.chooseVariant(poem.opening, variantID: poem.b)
        try ops.setLensChoice(lens: poem.night, block: poem.opening, variant: poem.a)
        try ops.autosave(poem.a, text: words, charDelta: 6)
        let note = try db.wholeCopy(poem.post)
        var choices = Publishing.defaults(for: note)
        choices.noteReadingName = "Morning"
        return PublishingExample(
            name: "2-after-the-edit", post: poem.post, poem: poem, note: note, choices: choices,
            reads: [
                Read(name: "Morning", texts: [b, middle, c]), Read(name: "Night", texts: [words, middle, d]),
                Read(name: "Old", texts: [b, middle, c]),
            ])
    }

    /// What is around the note, or was deleted from it: a published file may
    /// hold none of it, and the working copy it is made from does not either.
    static let aroundTheNote = [
        "Signal", "The signal holds at amber.", "Platform Poems", PlatformPoem.deletedTake,
        PlatformPoem.deletedComment, PlatformPoem.deletedBlock, PlatformPoem.deletedLens,
    ]

    func publication() throws -> Publishing.Publication { try Publishing.publish(note, choices) }
    func file() throws -> VariorumFile.Published { try publication().file }
    func data() throws -> Data { try VariorumFile.data(for: try file()) }
}

extension AppDatabase {
    /// The note as publishing is given it, by the one read the sheet calls.
    func wholeCopy(_ postID: String) throws -> VariorumFile.Note {
        try #require(try read { try Queries.noteForPublishing($0, postID: postID) })
    }
}

extension VariorumFile.Note {
    /// The working copy's id of the one take of a block that has these words.
    func takeID(_ text: String, block: Int, _ location: SourceLocation = #_sourceLocation) -> String {
        let found = blocks[block].takes.filter { $0.text == text }
        #expect(found.count == 1, "the case names no one take: \(text)", sourceLocation: location)
        return found.first?.id ?? ""
    }

    func source(_ lens: String, _ location: SourceLocation = #_sourceLocation) -> Publishing.Source {
        let found = lenses.filter { $0.name == lens }
        #expect(found.count == 1, "the case names no one Lens: \(lens)", sourceLocation: location)
        return .lens(found.first?.id ?? "")
    }
}

extension Data {
    var sha256: String { SHA256.hash(data: self).map { String(format: "%02x", $0) }.joined() }
}

// MARK: - A reader

/// A published file as a reader has it, parsed by none of the code under test:
/// the takes to choose from come from the passages, and a reading is a set of
/// picks to return to.
struct ReaderPage {
    struct Passage {
        let id: String
        let callout: [String: String]?
        let takes: [(id: String, text: String)]
    }

    let title: String?
    let passages: [Passage]
    let readings: [(id: String, name: String, picks: [String: String])]
    private(set) var picks: [String: String] = [:]

    init(_ data: Data) throws {
        let file = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        title = file["title"] as? String
        passages = try #require(file["passages"] as? [[String: Any]]).map { passage in
            Passage(
                id: try #require(passage["id"] as? String), callout: passage["callout"] as? [String: String],
                takes: try #require(passage["takes"] as? [[String: Any]]).map {
                    (try #require($0["id"] as? String), try #require($0["text"] as? String))
                })
        }
        readings = try #require(file["readings"] as? [[String: Any]]).map {
            (try #require($0["id"] as? String), try #require($0["name"] as? String),
             try #require($0["picks"] as? [String: String]))
        }
        let opening = file["opening"] as? String
        picks = try #require(readings.first { $0.id == opening }).picks
    }

    /// What the page shows now, passage by passage.
    var reads: [String] {
        passages.map { passage in
            (passage.takes.count == 1 ? passage.takes[0] : passage.takes.first { $0.id == picks[passage.id] })?.text
                ?? "NOTHING TO READ"
        }
    }

    /// The names of the readings the page now reads as. None for a mix.
    var named: [String] {
        readings.filter { reading in
            passages.allSatisfy { $0.takes.count == 1 || reading.picks[$0.id] == picks[$0.id] }
        }.map(\.name)
    }

    mutating func choose(_ text: String, at passage: Int) throws {
        picks[passages[passage].id] = try #require(passages[passage].takes.first { $0.text == text }).id
    }

    mutating func go(to reading: String) throws {
        picks = try #require(readings.first { $0.name == reading }).picks
    }
}
