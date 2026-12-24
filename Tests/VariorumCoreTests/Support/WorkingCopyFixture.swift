import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// A library of its own for the working-copy suites: its own store, an undo
/// stack, a clock that moves by uneven milliseconds, and SEEDED RANDOM ids.
/// `withOperations`' counting ids would hide two things here: every library
/// would hand out the same ids, so an id carried across in a file could not be
/// told from a fresh one, and rows of one date would keep their order by luck.
///
/// `standingClock` lets about half the clock's reads answer the moment before,
/// so rows of one date are ordinary.
func withLibrary<T>(
    seed: UInt64, standingClock: Bool = false, _ body: (Operations, AppDatabase, UndoStack) throws -> T
) throws -> T {
    let db = try AppDatabase.inMemory()
    let stack = UndoStack()
    let ids = LockIsolated(SeededGenerator(seed: seed &* 0x1234_5678_9ABC_DEF1))
    let tick = LockIsolated((now: Double(seed % 7) * 86_400, rng: SeededGenerator(seed: ~seed)))
    return try withDependencies {
        $0.database = db
        $0.uuid = UUIDGenerator {
            ids.withValue { rng in
                var bytes = (0..<16).map { _ in UInt8.random(in: 0...255, using: &rng) }
                bytes[6] = bytes[6] & 0x0F | 0x40
                bytes[8] = bytes[8] & 0x3F | 0x80
                return bytes.withUnsafeBytes { UUID(uuid: $0.loadUnaligned(as: uuid_t.self)) }
            }
        }
        $0.date = DateGenerator {
            tick.withValue { clock in
                if !standingClock || Bool.random(using: &clock.rng) { clock.now += 1.237 }
                return Date(timeIntervalSince1970: 1_782_864_000 + clock.now)
            }
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: seed))
    } operation: {
        try body(Operations(undoStack: stack), db, stack)
    }
}

/// The shared example (`notes/plans/vx-24/format-memo.md` §8), built through
/// operations, with one of everything a working copy does and does not carry.
/// The strings in capitals are searched for in a file's bytes.
struct PlatformPoem {
    static let setAside = "ORCHARD-PRIVATE-73"
    static let comment = "SECRET-COMMENT-37"
    static let earlier = "EARLY-DRAFT-09"
    static let archivedEnding = "ARCHIVED-ENDING-58"
    static let deletedTake = "DELETED-TAKE-11"
    static let deletedComment = "DELETED-COMMENT-12"
    static let deletedBlock = "DELETED-BLOCK-13"
    static let deletedLens = "DELETED-LENS-14"

    let post: String
    let opening: String
    let middle: String
    let ending: String
    /// A, the note's opening; B; C, the note's ending; D, "night"; the blank;
    /// the set-aside line, which is the ending's default; the archived ending.
    let a, b, c, d, blank, aside, archived: String
    let night: String
    /// Picks the archived ending: a pick that reads as no pick.
    let old: String

    init(_ ops: Operations) throws {
        let note = try ops.createPost(title: "Platform", profile: .blog, entryDate: "2026-06-20")
        post = note.id
        try ops.setSegmentationDefault(post, segmentation: .oneBlock)
        try ops.setPostWordTarget(post, wordTarget: 40)
        try ops.updateFloatingNotes(post, notes: "Read it aloud.")

        let first = try ops.newBlock(in: post, text: Self.earlier)
        opening = first.block.id
        a = first.variant.id
        try ops.commit(a, message: "first try")
        try ops.autosave(a, text: "A moth rests on the timetable.", charDelta: 30)
        try ops.commit(a)
        b = try ops.branchVariant(opening, from: a).id
        try ops.autosave(b, text: "The timetable flutters.", charDelta: 20)
        let gone = try ops.branchVariant(opening, from: b)
        try ops.autosave(gone.id, text: Self.deletedTake, charDelta: 5)
        try ops.setBlockName(opening, name: "opening")

        let second = try ops.newBlock(in: post, text: "The porter has gone home.\n\nOne blue lamp remains.")
        middle = second.block.id
        try ops.setBlockPresentation(middle, BlockPresentation(color: "blue", emoji: "💡"))

        let third = try ops.newBlock(in: post, text: Self.setAside)
        ending = third.block.id
        aside = third.variant.id
        c = try ops.branchVariant(ending, from: aside).id
        try ops.autosave(c, text: "Your train is early.", charDelta: 20)
        try ops.chooseVariant(ending, variantID: c)
        archived = try ops.branchVariant(ending, from: c).id
        try ops.autosave(archived, text: Self.archivedEnding, charDelta: 10)
        d = try ops.branchVariant(ending, from: archived).id
        try ops.autosave(d, text: "I am late.", charDelta: 10)
        try ops.setTakeLabel(d, label: "night")
        try ops.lockVariant(d)
        blank = try ops.newBlankVariant(ending).id

        let kept = try ops.addBlockComment(to: ending, text: "Too early?")
        try ops.editBlockComment(kept.id, text: Self.comment)
        try ops.addBlockComment(to: ending, text: "A second thought.")
        try ops.deleteBlockComment(try ops.addBlockComment(to: ending, text: Self.deletedComment).id)

        night = try ops.createLens(post: post, name: "Night").id
        try ops.setLensChoice(lens: night, block: ending, variant: d)
        old = try ops.createLens(post: post, name: "Old").id
        try ops.setLensChoice(lens: old, block: ending, variant: archived)
        try ops.setLensChoice(lens: old, block: opening, variant: b)
        try ops.archiveVariant(archived)
        try ops.deleteLens(try ops.createLens(post: post, name: Self.deletedLens).id)
        try ops.deleteVariant(gone.id)

        let poems = try ops.createTag(name: "poems")
        _ = try ops.applyTag(try ops.createTag(parent: poems.id, name: "night").id, toPost: post)
        _ = try ops.applyTag(poems.id, toPost: post)
        _ = try ops.applyTag(try ops.createTag(name: "image").id, toBlock: ending)

        try ops.deleteBlock(try ops.newBlock(in: post, text: Self.deletedBlock).block.id)

        // What is around the note and never goes with it.
        let book = try ops.createReading(name: "Platform Poems", kind: .book)
        try ops.addPostToReading(post, to: book.id)
        let signal = try ops.createPost(title: "Signal")
        try ops.newBlock(in: signal.id, text: "The signal holds at amber.")
        try ops.addPostToReading(signal.id, to: book.id)
        try ops.setStarred(.post(post), starred: true)
        _ = try ops.setNotePrivate(post, true)
    }
}

/// The same poem, worked on: everything a note's history can hold, made by the
/// app's own operations, with what is deleted among it. It reads, in order, the
/// poem's opening, middle and ending, then the cut and joined lines.
struct WorkedPoem {
    static let leavingAsh = "LEAVING-ASH-61"
    static let leavingSoot = "LEAVING-SOOT-62"
    static let deletedAside = "DELETED-ASIDE-63"
    static let deletedVersion = "DELETED-VERSION-64"
    static let removedLink = "removed.example.com"

    let poem: PlatformPoem
    var post: String { poem.post }
    /// Cut in place: `clock` keeps its first half, `minds` is the second.
    let clock, clockTake, minds: String
    /// A fanned block cut take by take: left behind whole, its halves in the
    /// note as `lampTop` and `lampFoot`.
    let lamp, lampTop, lampFoot: String
    /// Joined, and the join joined again onto `lampFoot`: all four are left
    /// behind, and `line` stands for them.
    let gull, rails, joined, line: String
    /// Set aside: `sign` from before everything, `bench` then `tannoy` from
    /// between the opening and the middle. `bench` shows its second take, and
    /// Night picks its first.
    let sign, bench, benchFirst, tannoy: String
    /// Saved while the poem was three blocks, and after all the above.
    let early, late: String

    init(_ ops: Operations) throws {
        poem = try PlatformPoem(ops)
        let post = poem.post
        early = try ops.saveNoteVersion(post).post.id

        let slow = try ops.newBlock(in: post, text: "The clock is slow. Nobody minds.")
        clock = slow.block.id
        clockTake = slow.variant.id
        try ops.commit(clockTake, message: "before the cut")
        minds = try ops.divide(clock, cut: 18).block.id
        try ops.autosave(clockTake, text: "The clock is slow tonight.", charDelta: 8)
        try ops.commit(clockTake, message: "after the cut")

        let hum = try ops.newBlock(in: post, text: "The lamp hums. It always has.")
        lamp = hum.block.id
        let other = try ops.branchVariant(lamp, from: hum.variant.id).id
        try ops.autosave(other, text: "A lamp. Humming.", charDelta: 10)
        try ops.setTakeLabel(other, label: "short")
        try ops.addBlockComment(to: lamp, text: "Keep the hum.")
        try ops.setBlockName(lamp, name: "the lamp")
        let halves = try ops.divideW(lamp, cuts: [hum.variant.id: 14, other: 7])
        lampTop = halves.first.block.id
        lampFoot = halves.second.block.id

        let bird = try ops.newBlock(in: post, text: "A gull.")
        gull = bird.block.id
        try ops.commit(bird.variant.id, message: "only a gull")
        try ops.autosave(bird.variant.id, text: "A gull walks the edge.", charDelta: 15)
        rails = try ops.newBlock(in: post, text: "The rails shine.").block.id
        joined = try ops.merge(gull, rails).block.id
        line = try ops.merge(lampFoot, joined).block.id

        sign = try ops.newBlock(in: post, text: "Mind the step.", at: .start).block.id
        let seat = try ops.newBlock(in: post, text: "A bench.", at: .after(poem.opening))
        bench = seat.block.id
        benchFirst = seat.variant.id
        let cold = try ops.branchVariant(bench, from: benchFirst).id
        try ops.autosave(cold, text: "A cold bench.", charDelta: 5)
        try ops.chooseVariant(bench, variantID: cold)
        try ops.setLensChoice(lens: poem.night, block: bench, variant: benchFirst)
        tannoy = try ops.newBlock(in: post, text: "The tannoy coughs.", at: .after(bench)).block.id
        for block in [tannoy, sign, bench] { try ops.archiveBlock(block) }

        // Deleted, or leaving with what was deleted.
        let ash = try ops.newBlock(in: post, text: Self.leavingAsh).block.id
        let soot = try ops.newBlock(in: post, text: Self.leavingSoot).block.id
        try ops.deleteBlock(try ops.merge(ash, soot).block.id)
        let aside = try ops.newBlock(in: post, text: Self.deletedAside).block.id
        try ops.archiveBlock(aside)
        try ops.deleteBlock(aside)
        let gone = try ops.newBlock(in: post, text: Self.deletedVersion).block.id
        let version = try ops.saveNoteVersion(post).post.id
        try ops.deleteBlock(gone)
        try ops.deleteContainer(version)

        try ops.addReference(to: post, kind: .url, name: "The line", url: "https://example.com/line?a=1&b=2")
        try ops.addReference(to: post, kind: .file, name: "timetable.pdf", fileBookmark: Data([1, 2, 3]))
        try ops.addReference(to: post, kind: .url, url: "https://example.org", at: .start)
        try ops.removeReference(
            try ops.addReference(to: post, kind: .url, url: "https://" + Self.removedLink).id)

        late = try ops.saveNoteVersion(post).post.id
    }
}

extension AppDatabase {
    /// The note's working copy as bytes, whole unless told otherwise.
    func workingCopy(
        _ postID: String, _ contents: VariorumFile.Contents = .everything
    ) throws -> Data {
        try VariorumFile.data(for: try #require(try read {
            try Queries.workingCopy($0, postID: postID, contents: contents)
        }))
    }

    /// Every row that hangs on a note, by table then id: the note, its slots
    /// and blocks, their takes, commits, comments, tags and links, its Lenses
    /// with their picks, its tags and memberships. Deleted rows included.
    func rows(ofNote postID: String) throws -> [String: [String: [String: DatabaseValue]]] {
        let blocks = "SELECT block_id FROM container_block WHERE container_id = :note"
        let selections = [
            "container": "id = :note",
            "container_block": "container_id = :note",
            "block": "id IN (\(blocks))",
            "variant": "block_id IN (\(blocks))",
            "commit_point": "variant_id IN (SELECT id FROM variant WHERE block_id IN (\(blocks)))",
            "block_comment": "block_id IN (\(blocks))",
            "block_tag": "block_id IN (\(blocks))",
            "edge": "source_block_id IN (\(blocks)) OR target_block_id IN (\(blocks))",
            "lens": "container_id = :note",
            "lens_choice": "lens_id IN (SELECT id FROM lens WHERE container_id = :note)",
            "post_tag": "post_id = :note",
            "reading_post": "post_id = :note",
            "reference": "container_id = :note",
        ]
        return try read { db in
            var found: [String: [String: [String: DatabaseValue]]] = [:]
            for (table, condition) in selections {
                var byID: [String: [String: DatabaseValue]] = [:]
                for row in try Row.fetchAll(
                    db, sql: "SELECT * FROM \(table) WHERE \(condition)", arguments: ["note": postID]) {
                    byID[row["id"]] = Dictionary(uniqueKeysWithValues: row.map { ($0.0, $0.1) })
                }
                found[table] = byID
            }
            return found
        }
    }
}

extension AppDatabase {
    /// `rows(ofNote:)` over a note and its saved Versions together.
    func rows(ofFamily ids: [String]) throws -> [String: [String: [String: DatabaseValue]]] {
        try ids.map { try rows(ofNote: $0) }.reduce(into: [:]) { family, rows in
            family.merge(rows) { $0.merging($1) { mine, _ in mine } }
        }
    }
}

extension [String: [String: [String: DatabaseValue]]] {
    var ids: Set<String> { Set(values.flatMap(\.keys)) }

    /// The live rows that hang on these blocks and on nothing else: the blocks,
    /// their takes, comments and tags, and the links between two of them. Of a
    /// note's rows, what deleting it leaves of the blocks that had left it.
    func live(hangingOnlyOn blocks: Set<String>) -> Self {
        let pointers = [
            "block": ["id"], "variant": ["block_id"], "block_comment": ["block_id"], "block_tag": ["block_id"],
            "edge": ["source_block_id", "target_block_id"],
        ]
        var found: Self = [:]
        for (table, columns) in pointers {
            for (id, row) in self[table] ?? [:] {
                guard row["deleted_at"] == DatabaseValue.null else { continue }
                let named = columns.compactMap { String.fromDatabaseValue(row[$0] ?? .null) }
                if named.count == columns.count, blocks.isSuperset(of: named) { found[table, default: [:]][id] = row }
            }
        }
        return found
    }

    /// The same rows without the columns an undo is allowed to disturb.
    func dropping(_ columns: Set<String>) -> Self {
        mapValues { $0.mapValues { row in row.filter { !columns.contains($0.key) } } }
    }
}
