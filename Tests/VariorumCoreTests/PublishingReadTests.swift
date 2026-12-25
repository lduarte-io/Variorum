import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The note as publishing is given it (`Queries.noteForPublishing`): every take
/// with the archive status the library stores, and what that means for a block
/// whose every take is archived.
@Suite("Publishing: the note it is given")
struct PublishingReadTests {
    private typealias File = VariorumFile

    private static let shown = "ARCHIVED-SHOWN-81"
    private static let other = "ARCHIVED-OTHER-82"

    /// A note of three blocks whose middle one has two takes, both archived;
    /// `shown` is the one the note goes on showing.
    ///
    /// The statuses are written to the rows because no act of the app leaves
    /// them so. Every operation refuses to archive a block's last live take
    /// (I10), and where two devices each archive another one, sync's repair
    /// brings a take back in the transaction that lands them (SyncSpec §7). The
    /// schema allows the state, though, and every read has an answer for it: the
    /// slot shows the block's default. Publishing has to have one too.
    private func post(showing shown: String, _ ops: Operations, _ db: AppDatabase) throws -> String {
        let post = try ops.createPost(title: "Kettle").id
        try ops.newBlock(in: post, text: "The kettle is on.")
        let middle = try ops.newBlock(in: post, text: shown)
        let second = try ops.branchVariant(middle.block.id, from: middle.variant.id)
        try ops.autosave(second.id, text: Self.other, charDelta: 10)
        try ops.newBlock(in: post, text: "Nobody is in.")
        try db.write {
            try $0.execute(sql: "UPDATE variant SET status = 'archived' WHERE block_id = ?", arguments: [middle.block.id])
        }
        let reads = try db.read { try Queries.renderPost($0, containerID: post) }.map(\.text)
        #expect(reads == ["The kettle is on.", shown, "Nobody is in."])
        return post
    }

    /// The bytes these choices publish, nil where they are refused.
    private func bytes(_ note: File.Note, _ choices: Publishing.Choices) throws -> String? {
        do {
            return String(decoding: try File.data(for: try Publishing.publish(note, choices).file), as: UTF8.self)
        } catch is Publishing.Refusal {
            return nil
        }
    }

    // MARK: - A block whose every take is archived

    @Test func anArchivedTakeIsNeverOfferedWhereTheNoteStillShowsIt() throws {
        try withLibrary(seed: 130) { ops, db, _ in
            let note = try db.wholeCopy(try post(showing: Self.shown, ops, db))
            #expect(note.blocks.count == 3)
            let middle = note.blocks[1]
            #expect(middle.takes.map(\.text) == [Self.shown, Self.other])
            #expect(middle.takes.allSatisfy { $0.archived })
            #expect(middle.shownTake?.text == Self.shown)

            let choices = Publishing.defaults(for: note)
            #expect(choices.takes == Set([note.blocks[0], note.blocks[2]].flatMap(\.takes).map(\.id)))
            #expect(throws: Publishing.Refusal.everyTakeArchived(blocks: [middle.id])) {
                try Publishing.publish(note, choices)
            }
            for take in middle.takes {
                var ticked = choices
                ticked.takes.insert(take.id)
                #expect(throws: Publishing.Refusal.notOffered(take.id)) { try Publishing.publish(note, ticked) }
            }

            // Whichever of the two is ticked, no file holds either one's words.
            for extra in [[], [0], [1], [0, 1]] {
                var ticked = choices
                ticked.takes.formUnion(extra.map { middle.takes[$0].id })
                let sent = try bytes(note, ticked)
                #expect(sent?.contains(Self.shown) != true && sent?.contains(Self.other) != true, "ticked: \(extra)")
            }
        }
    }

    @Test(arguments: ["", " \n"])
    func whereTheTakeItShowsIsBlankTheBlockIsNoPassage(shown: String) throws {
        try withLibrary(seed: 131) { ops, db, _ in
            let note = try db.wholeCopy(try post(showing: shown, ops, db))
            let middle = note.blocks[1]
            #expect(middle.takes.map(\.text) == [shown, Self.other] && middle.takes.allSatisfy { $0.archived })

            let choices = Publishing.defaults(for: note)
            let publication = try Publishing.publish(note, choices)
            #expect(publication.notices == [.blankBlock(block: middle.id)])
            #expect(publication.file.passages.map { $0.takes.map(\.text) } == [["The kettle is on."], ["Nobody is in."]])
            let sent = try #require(try bytes(note, choices))
            #expect(!sent.contains(Self.other))

            var ticked = choices
            ticked.takes.insert(middle.takes[1].id)
            #expect(throws: Publishing.Refusal.notOffered(middle.takes[1].id)) { try Publishing.publish(note, ticked) }
        }
    }

    @Test func aTakeBroughtBackIsOfferedAgain() throws {
        try withLibrary(seed: 132) { ops, db, _ in
            let id = try post(showing: Self.shown, ops, db)
            let other = try db.read {
                try String.fetchOne($0, sql: "SELECT id FROM variant WHERE working_text = ?", arguments: [Self.other])
            }
            try ops.unarchiveVariant(try #require(other))
            let note = try db.wholeCopy(id)
            let publication = try Publishing.publish(note, Publishing.defaults(for: note))
            #expect(publication.file.passages[1].takes.map(\.text) == [Self.other])
            let sent = try #require(try bytes(note, Publishing.defaults(for: note)))
            #expect(!sent.contains(Self.shown))
        }
    }

    // MARK: - Beside the working copy's read

    @Test func aNoteWithNoSuchBlockIsReadAsItsWorkingCopyIs() throws {
        try withLibrary(seed: 133) { ops, db, _ in
            let worked = try WorkedPoem(ops)
            let whole = try #require(try db.read { try Queries.workingCopy($0, postID: worked.post, contents: .everything) })
            #expect(!whole.archivedBlocks.isEmpty && !whole.leftBehindBlocks.isEmpty && !whole.versions.isEmpty)
            #expect(try db.wholeCopy(worked.post) == whole)

            try ops.deleteContainer(worked.post)
            let gone = try db.read { try Queries.noteForPublishing($0, postID: worked.post) }
            #expect(gone == nil)
        }
        for number in 1...4 {
            try withLibrary(seed: 134) { ops, db, _ in
                let example = try PublishingExample(number, ops, db)
                let whole = try db.read { try Queries.workingCopy($0, postID: example.post) }
                #expect(example.note == whole)
            }
        }
    }

    @Test func aNoteWithSuchABlockCannotBeWrittenAsAWorkingCopy() throws {
        try withLibrary(seed: 135) { ops, db, _ in
            let id = try post(showing: Self.shown, ops, db)
            let note = try db.wholeCopy(id)
            #expect(throws: File.Failure.blockWithoutActiveTake(block: note.blocks[1].id)) { try File.data(for: note) }
            // The working copy's own read gives the block a live take, and that
            // one is written.
            let copy = try File.workingCopy(from: try db.workingCopy(id))
            #expect(copy.blocks[1].takes.map(\.archived) == [false, true])
        }
    }

    @Test func noTakeAnywhereInTheNoteIsMadeLive() throws {
        try withLibrary(seed: 136) { ops, db, _ in
            // The poem with its history: blocks set aside, blocks left behind,
            // saved Versions, Lenses that pick in and out of them.
            let worked = try WorkedPoem(ops)
            var expected = try db.wholeCopy(worked.post)
            func archive(_ blocks: inout [File.Block]) {
                for block in blocks.indices {
                    for take in blocks[block].takes.indices { blocks[block].takes[take].archived = true }
                }
            }
            func archive(_ formers: inout [File.FormerBlock]) {
                for former in formers.indices {
                    for take in formers[former].block.takes.indices { formers[former].block.takes[take].archived = true }
                }
            }
            archive(&expected.blocks)
            archive(&expected.archivedBlocks)
            archive(&expected.leftBehindBlocks)
            for version in expected.versions.indices { archive(&expected.versions[version].blocks) }

            try db.write { try $0.execute(sql: "UPDATE variant SET status = 'archived'") }
            let note = try db.wholeCopy(worked.post)
            #expect(note == expected)
            #expect(Publishing.defaults(for: note).takes.isEmpty)
            #expect(throws: Publishing.Refusal.everyTakeArchived(blocks: note.blocks.map(\.id))) {
                try Publishing.publish(note, Publishing.defaults(for: note))
            }
        }
    }
}
