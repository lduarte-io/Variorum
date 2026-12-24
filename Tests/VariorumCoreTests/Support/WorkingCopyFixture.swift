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

extension [String: [String: [String: DatabaseValue]]] {
    var ids: Set<String> { Set(values.flatMap(\.keys)) }

    /// The same rows without the columns an undo is allowed to disturb.
    func dropping(_ columns: Set<String>) -> Self {
        mapValues { $0.mapValues { row in row.filter { !columns.contains($0.key) } } }
    }
}
