import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// The numbers the export sheet says and the import's receipt repeats, and the
/// one question each tick answers: does it change the file.
@Suite("A working copy: its counts")
struct WorkingCopyCountsTests {
    private typealias File = VariorumFile

    private func value(_ db: AppDatabase, _ postID: String) throws -> File.Note {
        try #require(try db.read { try Queries.workingCopy($0, postID: postID) })
    }

    private func take(_ id: String, commits: Int = 0, archived: Bool = false) -> File.Take {
        File.Take(id: id, text: "words", archived: archived, commits: (0..<commits).map {
            File.Commit(id: "\(id)c\($0)", text: "earlier", kind: .auto, made: Date(timeIntervalSince1970: 0))
        })
    }

    private func block(_ id: String, _ takes: [File.Take], comments: Int = 0) -> File.Block {
        File.Block(
            id: id, chosenTake: takes[0].id, defaultTake: takes[0].id, takes: takes,
            comments: (0..<comments).map {
                File.Comment(id: "\(id)m\($0)", text: "a comment", written: Date(timeIntervalSince1970: 0))
            })
    }

    // MARK: - The numbers

    /// Every number has its own size here, so none can stand in for another.
    @Test func eachNumberCountsItsOwnThing() {
        let long = Date(timeIntervalSince1970: 0)
        func former(_ block: File.Block) -> File.FormerBlock { File.FormerBlock(block: block, left: long, place: 0) }
        let note = File.Note(
            title: "Platform", floatingNotes: "Read it aloud.",
            blocks: [
                block("b1", [take("t1", commits: 3), take("t2", commits: 1, archived: true)], comments: 2),
                block("b2", [take("t3"), take("t4", archived: true)], comments: 1),
            ],
            // What an earlier block or a Version carries is not counted apart.
            archivedBlocks: [former(block("b3", [take("t5", commits: 9), take("t6", archived: true)], comments: 9))],
            leftBehindBlocks: [
                former(block("b4", [take("t7", commits: 9)])), former(block("b5", [take("t8")])),
                former(block("b6", [take("t9")])), former(block("b7", [take("t10")])),
            ],
            lineage: [File.Link(block: "b2", from: "b4", kind: .derived, made: long)],
            lenses: (1...7).map { File.Lens(id: "l\($0)", name: "Lens \($0)", made: long) },
            versions: (1...6).map {
                File.Version(id: "v\($0)", saved: long, blocks: [block("vb\($0)", [take("vt\($0)", commits: 9)])])
            })
        #expect(note.counts == .init(
            lenses: 7, comments: 3, hasFloatingNotes: true, hasCommentsInHistory: true, commits: 4,
            archivedTakes: 2, earlierBlocks: 5, versions: 6, hasLinks: true))
    }

    @Test func aNoteWithNoneOfItCountsNothing() {
        let note = File.Note(title: "Platform", blocks: [block("b1", [take("t1"), take("t2")])])
        #expect(note.counts == .init())
        #expect(!note.counts.commentsAddSomething(withHistory: true))
        #expect(!note.counts.historyAddsSomething)
    }

    /// The library's own rows as the oracle, over the poem with everything a
    /// note's history can hold.
    @Test func theNumbersAreTheLibrarysOwn() throws {
        try withLibrary(seed: 31) { ops, db, _ in
            let poem = try WorkedPoem(ops)
            let counts = try value(db, poem.post).counts
            func rows(_ from: String) throws -> Int {
                try db.read {
                    try Int.fetchOne($0, sql: "SELECT COUNT(*) \(from)", arguments: ["note": poem.post]) ?? -1
                }
            }
            let placed = """
                IN (SELECT block_id FROM container_block WHERE container_id = :note AND deleted_at IS NULL)
                """
            #expect(counts.comments == (try rows("FROM block_comment WHERE deleted_at IS NULL AND block_id \(placed)")))
            #expect(counts.commits == (try rows("""
                FROM commit_point c JOIN variant v ON v.id = c.variant_id
                WHERE v.deleted_at IS NULL AND v.block_id \(placed)
                """)))
            #expect(counts.archivedTakes == (try rows(
                "FROM variant WHERE deleted_at IS NULL AND status = 'archived' AND block_id \(placed)")))
            #expect(counts.lenses == (try rows("FROM lens WHERE deleted_at IS NULL AND container_id = :note")))
            #expect(counts.comments > 0 && counts.commits > 0 && counts.archivedTakes > 0 && counts.lenses > 0)
            // Three set aside; the lamp, the gull, the rails and the two joined
            // of them left behind.
            #expect(counts.earlierBlocks == 3 + 5)
            #expect(counts.versions == 2)
            #expect(counts.hasFloatingNotes && counts.hasCommentsInHistory && counts.hasLinks)
        }
    }

    /// What the receipt counts on the way in is what the sheet said on the way out.
    @Test func aNoteSaysOneNumberGoingOutAndComingIn() throws {
        try withLibrary(seed: 32) { ops, db, _ in
            let poem = try WorkedPoem(ops)
            let sent = try value(db, poem.post)
            let copy = try ops.importWorkingCopy(try File.workingCopy(from: try File.data(for: sent)))
            #expect(try value(db, copy.post.id).counts == sent.counts)
        }
    }

    // MARK: - What a tick adds

    /// A note of each make: which tick changes its file, and why.
    enum Make: String, CaseIterable, Sendable {
        case plain, commented, floatingNotes, commentOnASetAsideBlock, floatingNotesInAVersion, commentInAVersion
        case committed, archivedTake, setAsideBlock, version, cutInPlace, joined, poem, workedPoem

        func note(_ ops: Operations) throws -> String {
            switch self {
            case .poem: return try PlatformPoem(ops).post
            case .workedPoem: return try WorkedPoem(ops).post
            default: break
            }
            let post = try ops.createPost(title: "Platform").id
            let first = try ops.newBlock(in: post, text: "The clock is slow. Nobody minds.")
            let other = try ops.newBlock(in: post, text: "The rails shine.")
            switch self {
            case .plain, .poem, .workedPoem: break
            case .commented: _ = try ops.addBlockComment(to: first.block.id, text: "Too early?")
            case .floatingNotes: try ops.updateFloatingNotes(post, notes: "Read it aloud.")
            case .commentOnASetAsideBlock:
                _ = try ops.addBlockComment(to: other.block.id, text: "Too bright?")
                try ops.archiveBlock(other.block.id)
            case .floatingNotesInAVersion:
                try ops.updateFloatingNotes(post, notes: "Read it aloud.")
                _ = try ops.saveNoteVersion(post)
                try ops.updateFloatingNotes(post, notes: nil)
            case .commentInAVersion:
                let comment = try ops.addBlockComment(to: first.block.id, text: "Too early?")
                _ = try ops.saveNoteVersion(post)
                try ops.deleteBlockComment(comment.id)
            case .committed: _ = try ops.commit(first.variant.id)
            case .archivedTake:
                try ops.archiveVariant(try ops.branchVariant(first.block.id, from: first.variant.id).id)
            case .setAsideBlock: try ops.archiveBlock(other.block.id)
            case .version: _ = try ops.saveNoteVersion(post)
            case .cutInPlace: _ = try ops.divide(first.block.id, cut: 18)
            case .joined: _ = try ops.merge(first.block.id, other.block.id)
            }
            return post
        }
    }

    /// A tick says "nothing to add" exactly when the file written with it off is
    /// the file written with it on, whatever the other tick says.
    @Test(arguments: Make.allCases)
    func aTickAddsNothingExactlyWhenTheFileIsTheSameWithoutIt(make: Make) throws {
        try withLibrary(seed: 33) { ops, db, _ in
            let post = try make.note(ops)
            let counts = try value(db, post).counts
            func file(comments: Bool, history: Bool) throws -> Data {
                try db.workingCopy(post, .init(comments: comments, history: history))
            }
            for history in [true, false] {
                let differs = try file(comments: true, history: history) != file(comments: false, history: history)
                #expect(counts.commentsAddSomething(withHistory: history) == differs, "comments, history \(history)")
            }
            for comments in [true, false] {
                let differs = try file(comments: comments, history: true) != file(comments: comments, history: false)
                #expect(counts.historyAddsSomething == differs, "history, comments \(comments)")
            }
        }
    }

    /// The makes whose counts alone would say the wrong thing.
    @Test func whatNoCountNamesIsStillSaid() throws {
        func counts(_ make: Make) throws -> File.Note.Counts {
            try withLibrary(seed: 34) { ops, db, _ in try value(db, try make.note(ops)).counts }
        }
        let aside = try counts(.commentOnASetAsideBlock)
        #expect(aside == .init(hasCommentsInHistory: true, earlierBlocks: 1))
        #expect(aside.commentsAddSomething(withHistory: true) && !aside.commentsAddSomething(withHistory: false))
        #expect(try counts(.floatingNotesInAVersion).hasCommentsInHistory)
        #expect(try counts(.commentInAVersion).hasCommentsInHistory && counts(.commentInAVersion).comments == 0)
        #expect(try counts(.cutInPlace) == .init(hasLinks: true))
    }

    // MARK: - A note that holds nothing

    @Test func onlyANoteWithNothingAtAllHoldsNothing() throws {
        try withLibrary(seed: 35) { ops, db, _ in
            let bare = try ops.createPost(title: nil).id
            #expect(try value(db, bare).holdsNothing)
            let blank = try ops.newBlock(in: bare, text: "")
            #expect(try value(db, bare).holdsNothing, "a blank block is no words")

            func holds(_ what: String, _ make: (String, String) throws -> Void) throws {
                let post = try ops.createPost(title: nil).id
                try make(post, try ops.newBlock(in: post, text: "").block.id)
                #expect(!(try value(db, post).holdsNothing), "\(what) is something")
            }
            try holds("a word") { _, block in
                try ops.autosave(try #require(try ops.newBlankVariant(block)).id, text: "word", charDelta: 4)
            }
            try holds("a comment") { _, block in _ = try ops.addBlockComment(to: block, text: "Soon.") }
            try holds("floating notes") { post, _ in try ops.updateFloatingNotes(post, notes: "Soon.") }
            try holds("a tag") { post, _ in _ = try ops.applyTag(try ops.createTag(name: "soon").id, toPost: post) }
            try holds("a Version") { post, _ in _ = try ops.saveNoteVersion(post) }
            try holds("a Lens") { post, _ in _ = try ops.createLens(post: post, name: "Night") }
            try holds("a link to a web page") { post, _ in
                _ = try ops.addReference(to: post, kind: .url, url: "https://example.com/line")
            }
            let named = try ops.createPost(title: "Platform").id
            #expect(!(try value(db, named).holdsNothing), "a title is something")

            // The words are gone and the commit still has them.
            try ops.autosave(blank.variant.id, text: "word", charDelta: 4)
            _ = try ops.commit(blank.variant.id)
            try ops.autosave(blank.variant.id, text: "", charDelta: 4)
            #expect(!(try value(db, bare).holdsNothing), "a commit is something")
        }
    }
}
