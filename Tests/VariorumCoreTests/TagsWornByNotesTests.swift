import Dependencies
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore

/// VX-1066 — the tags many notes wear, read from the notes
/// (`Queries.tagsWorn(_:byNotes:)`, the wire's `list_tags`). It is the ONE wearer rule
/// (`Queries.tagWearersSQL`) from its other side, so it can never say a note wears what
/// the tag filter would not find on it; and it costs the notes asked, never the library.
@Suite("VX-1066 — the tags many notes wear, read from the notes")
struct TagsWornByNotesTests {
    private func worn(_ db: AppDatabase, _ notes: [String]) throws -> [Queries.TagWearing] {
        try db.read { try Queries.tagsWorn($0, byNotes: notes) }
    }

    /// The same pairs from the tags' side: every note `tagWearersSQL` gives for exactly
    /// each live tag, where the tag is of the note's own wing as surfaces read them.
    private func fromTheTags(_ db: AppDatabase) throws -> Set<Queries.TagWearing> {
        try db.read { database in
            let liveWings = Set(try String.fetchAll(database, sql: "SELECT id FROM wing WHERE deleted_at IS NULL"))
            var pairs: Set<Queries.TagWearing> = []
            for tag in try Tag.fetchAll(database, sql: "SELECT * FROM tag WHERE deleted_at IS NULL") {
                let own = Queries.effectiveWingID(tag.wingId, liveWingIDs: liveWings)
                for note in try Row.fetchAll(database, sql: """
                    SELECT c.id, c.wing_id FROM (\(Queries.tagWearersSQL)) wearers
                    JOIN container c ON c.id = wearers.id AND c.deleted_at IS NULL AND c.kind = 'post'
                    """, arguments: ["tags": #"["\#(tag.id)"]"#])
                where Queries.effectiveWingID(note["wing_id"], liveWingIDs: liveWings) == own {
                    pairs.insert(.init(noteID: note["id"], tagID: tag.id))
                }
            }
            return pairs
        }
    }

    /// Over every state an application, a block, a note, a tag and a wing can be in, the
    /// two sides give the same pairs, each once — and the pairs are the ones expected.
    @Test func theNotesSideAndTheTagsSideAgree() throws {
        try withOperations { ops, db in
            let studio = try ops.createWing(name: "Studio").id, attic = try ops.createWing(name: "Attic").id
            let life = try ops.createTag(name: "life").id
            let goals = try ops.createTag(parent: life, name: "goals").id
            let gone = try ops.createTag(name: "gone").id
            let studioLife = try ops.createTag(name: "life", wingID: studio).id
            let atticLife = try ops.createTag(name: "life", wingID: attic).id
            func note(_ title: String, _ wing: String = "", wearing tags: [String] = []) throws -> String {
                let id = try ops.createPost(title: title, wingId: wing).id
                for tag in tags { _ = try ops.applyTag(tag, toPost: id) }
                return id
            }
            func block(_ note: String, wearing tag: String) throws -> String {
                let id = try ops.newBlock(in: note, text: "A line.", registeringUndo: false).block.id
                _ = try ops.applyTag(tag, toBlock: id)
                return id
            }
            // Itself, and through two blocks beside it: once.
            let itself = try note("itself", wearing: [life])
            for _ in 0..<2 { _ = try block(itself, wearing: life) }
            // By a block alone; a tag under the other one is its own.
            let byBlock = try note("by a block", wearing: [goals])
            _ = try block(byBlock, wearing: life)
            // Nothing a note wears: an application removed, a block deleted, a block moved
            // out to a pool, a tag deleted, a note deleted.
            let bare = try note("bare", wearing: [life, gone])
            try ops.removeTag(life, fromPost: bare)
            try ops.deleteBlock(try block(bare, wearing: life))
            let pool = try ops.createPool(title: "Snippets").id
            try ops.moveBlock(try block(bare, wearing: life), to: pool)
            try ops.deleteTag(gone, removing: .empty)
            let dead = try note("dead", wearing: [life])
            try ops.deleteContainer(dead)
            // An archived note still wears; a block taken out of one note is the other's.
            let archived = try note("archived", wearing: [life])
            let moved = try note("moved to")
            try ops.moveBlock(try block(archived, wearing: goals), to: moved)
            try ops.archiveContainer(archived)
            // A wing's own tag; another wing's tag on one of its blocks (not its library's).
            let inStudio = try note("studio", studio, wearing: [studioLife])
            _ = try block(inStudio, wearing: life)
            // A wing gone since: its note and its tag both read as Home's, and so does a
            // Home tag on one of that note's blocks.
            let inAttic = try note("attic", attic, wearing: [atticLife])
            _ = try block(inAttic, wearing: goals)
            try db.write {
                try $0.execute(sql: "UPDATE wing SET deleted_at = '2026-06-30T00:00:00.000Z' WHERE id = ?", arguments: [attic])
            }

            let every = [itself, byBlock, bare, dead, archived, moved, inStudio, inAttic, pool, "no-such-note"]
            let pairs = try worn(db, every)
            #expect(Set(pairs).count == pairs.count, "each pair once")
            #expect(try Set(pairs) == fromTheTags(db))
            #expect(Set(pairs) == Set([
                (itself, life), (byBlock, goals), (byBlock, life), (archived, life), (moved, goals),
                (inStudio, studioLife), (inAttic, atticLife), (inAttic, goals),
            ].map { Queries.TagWearing(noteID: $0.0, tagID: $0.1) }))
            #expect(try Set(worn(db, [byBlock, bare]).map(\.noteID)) == [byBlock], "only the notes asked")
            #expect(try worn(db, []).isEmpty)

            let places = try db.read { try Queries.tagPlaces($0, ids: [studioLife, goals, gone, atticLife, life, "no-such-tag"]) }
            #expect(places.map(\.path) == ["life", "life", "life", "life/goals"], "by path; the deleted and the missing absent")
            #expect(Dictionary(uniqueKeysWithValues: places.map { ($0.id, $0.wingID) })
                    == [life: "", atticLife: "", studioLife: studio, goals: ""], "a gone wing's tag is Home's")
        }
    }

    /// P1 on the plan: the asked ids drive, each table is sought by the note, its blocks
    /// or a key; none is scanned.
    @Test func theAskedNotesDriveTheRead() throws {
        let database = try AppDatabase.inMemory()
        let plan = try database.read { db in
            try Row.fetchAll(
                db, sql: "EXPLAIN QUERY PLAN \(Queries.tagsWornByNotesSQL)", arguments: ["notes": #"["a","b"]"#])
                .map { ($0["detail"] as String?) ?? "" }
        }
        let said = plan.joined(separator: "\n")
        #expect(said.contains("idx_post_tag_post (post_id=?)"), "plan:\n\(said)")
        #expect(said.contains("idx_cblock_order (container_id=?)"), "plan:\n\(said)")
        #expect(said.contains("idx_block_tag_block (block_id=?)"), "plan:\n\(said)")
        for alias in ["c", "pt", "cb", "bt", "b", "t"] {
            #expect(!plan.contains { $0 == "SCAN \(alias)" || $0.hasPrefix("SCAN \(alias) ") }, "\(alias) scanned; plan:\n\(said)")
        }
        #expect(!said.contains("idx_container_kind") && !said.contains("AUTOMATIC"), "plan:\n\(said)")
    }

    /// The same notes asked cost the same in a library fifteen times thicker, where every
    /// other note and block wears the same tag.
    @Test func theReadDoesNotGrowWithTheLibrary() throws {
        func work(library: Int) throws -> Int {
            try withOperations { ops, db in
                let tag = try ops.createTag(name: "quote").id
                func wearer(_ title: String) throws -> String {
                    let note = try ops.createPost(title: title).id
                    _ = try ops.applyTag(tag, toPost: note)
                    _ = try ops.applyTag(tag, toBlock: try ops.newBlock(in: note, text: "x", registeringUndo: false).block.id)
                    return note
                }
                let asked = try (0..<5).map { try wearer("asked \($0)") }
                for index in 0..<library { _ = try wearer("library \(index)") }
                return try db.read { database throws -> Int in
                    let counter = LockIsolated(0)
                    let context = Unmanaged.passRetained(counter).toOpaque()
                    defer { Unmanaged<LockIsolated<Int>>.fromOpaque(context).release() }
                    sqlite3_progress_handler(database.sqliteConnection, 1, { pointer in
                        guard let pointer else { return 0 }
                        Unmanaged<LockIsolated<Int>>.fromOpaque(pointer).takeUnretainedValue().withValue { $0 += 1 }
                        return 0
                    }, context)
                    defer { sqlite3_progress_handler(database.sqliteConnection, 0, nil, nil) }
                    #expect(try Queries.tagsWorn(database, byNotes: asked).count == 5)
                    return counter.value
                }
            }
        }
        let thin = try work(library: 20), thick = try work(library: 300)
        #expect(Double(thick) < Double(thin) * 1.5, "library x15: \(thin) then \(thick) VM instructions")
    }
}
