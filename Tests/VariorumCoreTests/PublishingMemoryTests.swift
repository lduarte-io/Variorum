import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// What is remembered of a saved publication (`Domain/PublishingMemory.swift`):
/// which library take and Lens each id of a read is, and the choices the next
/// sheet opens on.
@Suite("Publishing: what is remembered")
struct PublishingMemoryTests {
    private typealias File = VariorumFile

    private func read(_ db: AppDatabase, _ postID: String) throws -> (note: File.Note, key: Publishing.Key) {
        try #require(try db.read { try Queries.noteAndKeyForPublishing($0, postID: postID) })
    }

    /// The memory as it is after it has been kept: written as JSON and read.
    private func kept(_ memory: Publishing.Memory) throws -> Publishing.Memory {
        try JSONDecoder().decode(Publishing.Memory.self, from: try JSONEncoder().encode(memory))
    }

    // MARK: - The key

    @Test func theKeyNamesTheLibrarysTakeAndLensUnderEveryId() throws {
        try withLibrary(seed: 150) { ops, db, _ in
            let worked = try WorkedPoem(ops), poem = worked.poem
            let (note, key) = try read(db, worked.post)
            #expect(note == (try db.read { try Queries.noteForPublishing($0, postID: worked.post) }))
            #expect(note == (try db.read { try Queries.workingCopy($0, postID: worked.post) }))

            /// The library's own answers: a block's takes in fan order, and the
            /// blocks a note or a Version reads, in order.
            func fan(_ block: String) throws -> [String?] {
                try db.read {
                    try String.fetchAll(
                        $0, sql: "SELECT id FROM variant WHERE block_id = ? AND deleted_at IS NULL ORDER BY fan_position, id",
                        arguments: [block])
                }
            }
            func placed(_ container: String) throws -> [String] {
                try db.read {
                    try String.fetchAll(
                        $0, sql: "SELECT block_id FROM container_block WHERE container_id = ? AND deleted_at IS NULL ORDER BY position, id",
                        arguments: [container])
                }
            }
            func keyed(_ blocks: [File.Block]) -> [[String?]] { blocks.map { $0.takes.map { key.takes[$0.id] } } }

            #expect(keyed(note.blocks) == (try placed(worked.post).map(fan)))
            #expect(keyed(note.archivedBlocks.map(\.block)) == (try [worked.sign, worked.bench, worked.tannoy].map(fan)))
            #expect(Set(keyed(note.leftBehindBlocks.map(\.block)))
                == Set(try [worked.lamp, worked.lampFoot, worked.gull, worked.rails, worked.joined].map(fan)))
            #expect(note.versions.count == 2)
            for (version, id) in zip(note.versions, [worked.early, worked.late]) {
                #expect(keyed(version.blocks) == (try placed(id).map(fan)))
            }
            let archived = note.takeID(PlatformPoem.archivedEnding, block: 2)
            #expect(key.takes[archived] == poem.archived)
            #expect(note.blocks[2].takes.first { $0.id == archived }?.archived == true)

            // Every take of the value, and nothing else.
            let everyTake = (note.ownBlocks + note.versions.flatMap(\.blocks)).flatMap(\.takes)
            #expect(Set(key.takes.keys) == Set(everyTake.map(\.id)) && Set(key.takes.values).count == everyTake.count)

            #expect(note.lenses.map(\.name) == ["Night", "Old"])
            #expect(key.lenses == [note.lenses[0].id: poem.night, note.lenses[1].id: poem.old])
        }
    }

    @Test func aTakeTheReadMadeUpIsNoneOfTheLibrarys() throws {
        try withLibrary(seed: 151) { ops, db, _ in
            let post = try ops.createPost(title: "Kettle").id
            let block = try ops.newBlock(in: post, text: "The kettle is on.")
            let first = try read(db, post)
            let memory = Publishing.Memory(Publishing.defaults(for: first.note), for: first.note, first.key)
            #expect(memory.takes == [block.variant.id: true])

            // Its one block deleted, the note is given a blank one for its
            // saved Version to hang on.
            _ = try ops.saveNoteVersion(post)
            try ops.deleteBlock(block.block.id)
            let (note, key) = try read(db, post)
            #expect(note.versions.count == 1)
            let madeUp = try #require(note.blocks.first?.takes.first)
            #expect(note.blocks.count == 1 && madeUp.text.isEmpty && key.takes[madeUp.id] == nil)
            // Nobody wrote it, so it is not pointed out, and it is not kept.
            let start = Publishing.start(for: note, key, remembering: memory)
            #expect(start.added.isEmpty && start.choices.takes.isEmpty)
            #expect(Publishing.Memory(start.choices, for: note, key).takes.isEmpty)

            try ops.deleteContainer(post)
            #expect(try db.read { try Queries.noteAndKeyForPublishing($0, postID: post) } == nil)
        }
    }

    // MARK: - Nothing remembered

    @Test func withNothingRememberedItOpensOnTheDefaults() throws {
        for number in 1...4 {
            try withLibrary(seed: 152) { ops, db, _ in
                let (note, key) = try read(db, try PublishingExample(number, ops, db).post)
                let start = Publishing.start(for: note, key, remembering: nil)
                #expect(start.choices == Publishing.defaults(for: note) && start.added.isEmpty)
            }
        }
    }

    // MARK: - The next time

    @Test func theNoteItselfOpensAsItWasLeft() throws {
        for number in 1...4 {
            try withLibrary(seed: 153) { ops, db, _ in
                let example = try PublishingExample(number, ops, db)
                let (note, key) = try read(db, example.post)
                #expect(note == example.note)
                let memory = try kept(Publishing.Memory(example.choices, for: note, key))
                let start = Publishing.start(for: note, key, remembering: memory)
                #expect(start.choices == example.choices && start.added.isEmpty)
            }
        }
    }

    @Test func whatWasUntickedStartsUntickedThoughTheNoteWentOn() throws {
        try withLibrary(seed: 154) { ops, db, _ in
            let example = try PublishingExample(2, ops, db)
            let poem = try #require(example.poem)
            let (before, keyBefore) = try read(db, poem.post)
            var choices = example.choices
            choices.opening = before.source("Night")
            let memory = try kept(Publishing.Memory(choices, for: before, keyBefore))

            // A block at the start, so every id of the next read moves; a take
            // with words and a blank one; the archived ending brought back; a
            // ticked take archived and another deleted; a Lens more.
            let step = try ops.newBlock(in: poem.post, text: "Mind the step.", at: .start).variant.id
            let wakes = try ops.branchVariant(poem.opening, from: poem.a).id
            try ops.autosave(wakes, text: "The moth wakes.", charDelta: 5)
            let blank = try ops.newBlankVariant(poem.opening).id
            try ops.unarchiveVariant(poem.archived)
            try ops.archiveVariant(poem.d)
            try ops.deleteVariant(poem.b)
            let dawn = try ops.createLens(post: poem.post, name: "Dawn").id
            let middle = try db.read {
                try String.fetchOne($0, sql: "SELECT id FROM variant WHERE block_id = ?", arguments: [poem.middle])
            }

            let (note, key) = try read(db, poem.post)
            #expect(note.takeID(PublishingExample.a, block: 1) != before.takeID(PublishingExample.a, block: 0))
            let start = Publishing.start(for: note, key, remembering: memory)
            // Unticked still: the line she set aside, and the blank ending.
            #expect(Set(start.choices.takes.map { key.takes[$0] }) == [step, poem.a, wakes, middle, poem.c, poem.archived])
            #expect(Set(start.added.map { key.takes[$0] }) == [step, wakes, blank, poem.archived])
            #expect(start.choices.readings == [.note, note.source("Night"), note.source("Dawn")])
            #expect(key.lenses[note.lenses.last?.id ?? ""] == dawn)
            #expect(start.choices.opening == note.source("Night") && start.choices.noteReadingName == "Morning")

            let file = try Publishing.publish(note, start.choices).file
            #expect(!String(decoding: try File.data(for: file), as: UTF8.self).contains(PlatformPoem.setAside))
        }
    }

    // MARK: - The rule, case by case

    /// A note of one-line takes, each block's first its own, and its key: every
    /// library id is the file's with `lib-` before it.
    private func note(
        _ blocks: [String: String?]..., lenses: [String] = []
    ) -> (note: File.Note, key: Publishing.Key) {
        let note = File.Note(
            title: "Rules",
            blocks: blocks.enumerated().map { place, takes in
                let ids = takes.keys.sorted()
                return File.Block(
                    id: "b\(place)", chosenTake: ids[0], defaultTake: ids[0],
                    takes: ids.map { File.Take(id: $0, text: takes[$0].flatMap(\.self) ?? "") })
            },
            lenses: lenses.map { File.Lens(id: $0, name: "Lens \($0)", made: Date(timeIntervalSince1970: 0)) })
        func lib(_ ids: [String]) -> [String: String] { Dictionary(uniqueKeysWithValues: ids.map { ($0, "lib-\($0)") }) }
        return (note, Publishing.Key(takes: lib(note.blocks.flatMap(\.takes).map(\.id)), lenses: lib(lenses)))
    }

    private func start(
        _ now: (note: File.Note, key: Publishing.Key), after choices: Publishing.Choices,
        on then: (note: File.Note, key: Publishing.Key)
    ) throws -> Publishing.Start {
        Publishing.start(
            for: now.note, now.key, remembering: try kept(Publishing.Memory(choices, for: then.note, then.key)))
    }

    @Test func anUntickThatNowLeavesAPassageBareIsSaidAndNeverUndone() throws {
        let then = note(["a": "One.", "b": "Two."], ["c": "Three."])
        let choices = Publishing.Choices(readings: [.note], takes: ["b", "c"])
        let now = note(["a": "One."], ["c": "Three."])
        let opened = try start(now, after: choices, on: then)
        #expect(opened.choices.takes == ["c"] && opened.added.isEmpty)
        #expect(throws: Publishing.Refusal.noTakeTicked(blocks: ["b0"])) { try Publishing.publish(now.note, opened.choices) }
    }

    @Test func aTakeOfferedThenKeepsItsTickWhateverItSaysNow() throws {
        // `a` had words and was ticked; `b` was blank, `c` was unticked.
        let then = note(["a": "One.", "b": "", "c": "Three.", "d": "Four."])
        let choices = Publishing.Choices(readings: [.note], takes: ["a", "d"])
        let opened = try start(note(["a": "", "b": "Two.", "c": "Three, again.", "d": "Four."]), after: choices, on: then)
        #expect(opened.choices.takes == ["a", "d"] && opened.added.isEmpty)
        // A blank take she ticked is ticked the next time too.
        let ticked = Publishing.Choices(readings: [.note], takes: ["a", "b"])
        #expect(try start(then, after: ticked, on: then).choices == ticked)
    }

    @Test func aTakeAddedSinceStartsAsTheDefaultsHaveItAndIsPointedOut() throws {
        let then = note(["a": "One."])
        let now = note(["a": "One.", "b": "Two.", "c": " \n"], ["d": "Four."])
        let opened = try start(now, after: Publishing.Choices(readings: [.note], takes: ["a"]), on: then)
        #expect(opened.choices.takes == ["a", "b", "d"] && opened.added == ["b", "c", "d"])
    }

    @Test func aLensKeepsItsTickAndOneAddedSinceStartsTicked() throws {
        let then = note(["a": "One."], lenses: ["l1", "l2", "l3"])
        let choices = Publishing.Choices(readings: [.lens("l1")], takes: ["a"], opening: .lens("l1"))
        let opened = try start(note(["a": "One."], lenses: ["l1", "l2", "l4"]), after: choices, on: then)
        #expect(opened.choices.readings == [.lens("l1"), .lens("l4")] && opened.choices.opening == .lens("l1"))
    }

    @Test func anOpeningThatIsGoneGivesWayToTheNotesOwnReadingElseTheFirstTicked() throws {
        let lenses = ["l1", "l2", "l3"]
        let then = note(["a": "One."], lenses: lenses)
        func opened(_ readings: Set<Publishing.Source>, now left: [String]) throws -> Publishing.Start {
            try start(
                note(["a": "One."], lenses: left),
                after: Publishing.Choices(readings: readings, takes: ["a"], opening: .lens("l3")), on: then)
        }
        #expect(try opened([.note, .lens("l2"), .lens("l3")], now: lenses).choices.opening == .lens("l3"))
        #expect(try opened([.note, .lens("l2"), .lens("l3")], now: ["l1", "l2"]).choices.opening == .note)
        #expect(try opened([.lens("l2"), .lens("l3")], now: ["l1", "l2"]).choices.opening == .lens("l2"))
        // Nothing ticked is left. No untick is undone for it: it is refused.
        let now = note(["a": "One."], lenses: ["l1", "l2"])
        let bare = try opened([.lens("l3")], now: ["l1", "l2"])
        #expect(bare.choices.readings.isEmpty && bare.choices.opening == .note)
        #expect(throws: Publishing.Refusal.noReadingTicked) { try Publishing.publish(now.note, bare.choices) }

        // One that is there and unticked, which no saved publication leaves.
        var memory = Publishing.Memory(
            Publishing.Choices(readings: [.lens("l2")], takes: ["a"], opening: .lens("l1")), for: then.note, then.key)
        #expect(Publishing.start(for: then.note, then.key, remembering: memory).choices.opening == .lens("l2"))
        memory.opening = nil
        #expect(Publishing.start(for: then.note, then.key, remembering: memory).choices.opening == .lens("l2"))
    }

    // MARK: - What is kept

    @Test func whatIsKeptIsLibraryIdsAndTheOneName() throws {
        try withLibrary(seed: 155) { ops, db, _ in
            let example = try PublishingExample(3, ops, db)
            let poem = try #require(example.poem)
            let (note, key) = try read(db, poem.post)
            let memory = Publishing.Memory(example.choices, for: note, key)
            // An archived take was not offered, so it is not in it.
            let offered = try db.read {
                try Set(String.fetchAll($0, sql: """
                    SELECT v.id FROM variant v JOIN container_block cb ON cb.block_id = v.block_id
                    WHERE cb.container_id = ? AND cb.deleted_at IS NULL AND v.deleted_at IS NULL AND v.status = 'active'
                    """, arguments: [poem.post]))
            }
            #expect(Set(memory.takes.keys) == offered && !offered.contains(poem.archived))
            #expect(Set(memory.takes.filter { !$0.value }.keys) == [poem.aside, poem.blank])
            #expect(memory.lenses == [poem.night: true, poem.old: false])
            #expect(memory.noteReading && memory.noteReadingName == "Morning" && memory.opening == nil)

            let bytes = String(decoding: try JSONEncoder().encode(memory), as: UTF8.self)
            let words = note.blocks.flatMap(\.takes).map(\.text).filter { !$0.isEmpty }
                + note.lenses.map(\.name) + [try #require(note.title), PublishingExample.blockName, PublishingExample.takeLabel]
            for word in words { #expect(!bytes.contains(word), "\(word)") }
        }
    }
}
