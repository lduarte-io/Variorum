import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1037 / VX-1109 — the metadata writes, exact state transitions:
// `setGatheringLanes` (gatherings only; the canonical bytes; nil and [] clear;
// no-op guarded; no undo entry; nothing else moves) and `setTagColor` (the one
// family; no-op guarded; clears; per row).
@Suite("Lanes and tag colour — the metadata writes (VX-1037, VX-1109)")
struct LanesMetadataOperationsTests {
    private func reading(_ db: AppDatabase, _ id: String) throws -> Reading? {
        try db.read { try Reading.fetchOne($0, key: id) }
    }

    @Test func setGatheringLanesStoresTheCanonicalValueAndMovesNothingElse() throws {
        try withOperations { _, db in
            let stack = UndoStack()
            let ops = Operations(undoStack: stack)
            let mon = try ops.createTag(name: "monday")
            let tue = try ops.createTag(name: "tuesday")
            let note = try ops.createPost(title: "a note")
            try ops.applyTag(mon.id, toPost: note.id)
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: try RuleGrammar.encode(.or([.tag(mon.id), .tag(tue.id)])))
            stack.removeAll()
            let before = try db.snapshotRow("reading", gathering.id, excluding: ["updated_at", "lanes"])
            let tagsBefore = try db.fetchInt("SELECT COUNT(*) FROM post_tag")
            try db.clearOutbox()

            try ops.setGatheringLanes(gathering.id, lanes: [
                .init(name: "  start \u{0}of week ", rule: .tag(mon.id)), .init(name: "   ", rule: .tag(tue.id)),
            ])
            let stored = try #require(try reading(db, gathering.id))
            #expect(stored.lanes == #"[{"name":"  start of week ","rule":{"tag":"\#(mon.id)"}},{"rule":{"tag":"\#(tue.id)"}}]"#,
                    "her words kept (U+0000 removed); a blank name is none; canonical bytes")
            #expect(stored.updatedAt > gathering.updatedAt)
            #expect(try db.snapshotRow("reading", gathering.id, excluding: ["updated_at", "lanes"]) == before,
                    "no other column of the gathering moves")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM post_tag") == tagsBefore, "lanes tag nothing")
            #expect(try db.fetchInt("SELECT COUNT(*) FROM reading_post") == 0, "lanes seat nothing")
            #expect(try db.outboxContains("reading", gathering.id))
            #expect(stack.depth == 0, "her door is undo-less (the rule editor Save's class)")

            // The no-op guard: the same lanes write nothing.
            try db.clearOutbox()
            try ops.setGatheringLanes(gathering.id, lanes: [
                .init(name: "  start of week ", rule: .tag(mon.id)), .init(rule: .tag(tue.id)),
            ])
            #expect(!(try db.outboxContains("reading", gathering.id)))
            #expect(try reading(db, gathering.id)?.updatedAt == stored.updatedAt)

            // nil and [] both clear to NULL — never "[]".
            try ops.setGatheringLanes(gathering.id, lanes: [])
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [gathering.id]) == nil)
            try db.clearOutbox()
            try ops.setGatheringLanes(gathering.id, lanes: nil)
            #expect(!(try db.outboxContains("reading", gathering.id)), "clearing what is already clear writes nothing")
        }
    }

    /// Ladder round 1, O-F12 — a gathering BORN with its lanes (New
    /// Gathering's quick path): `createReading(lanes:)` writes the canonical
    /// value in the mint's own transaction, so a refusal mints nothing — a
    /// BOOK with lanes refuses `wrongReadingKind` and no row is left — and
    /// `[]` (every other door) leaves the column NULL, byte-identical.
    @Test func aGatheringBornWithItsLanesIsOneWrite() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday"), tue = try ops.createTag(name: "tuesday")
            let spec = try RuleGrammar.encode(.or([.tag(mon.id), .tag(tue.id)]))
            let born = try ops.createReading(
                name: "this week", kind: .gathering, querySpec: spec,
                lanes: [.init(rule: .tag(mon.id)), .init(rule: .tag(tue.id))])
            #expect(born.lanes == #"[{"rule":{"tag":"\#(mon.id)"}},{"rule":{"tag":"\#(tue.id)"}}]"#)
            #expect(try reading(db, born.id)?.lanes == born.lanes, "the answer is the stored row")
            let readings = try db.fetchInt("SELECT COUNT(*) FROM reading")
            do {
                _ = try ops.createReading(name: "a book", kind: .book, lanes: [.init(rule: .tag(mon.id))])
                Issue.record("a book born with lanes was minted")
            } catch let error as OperationError {
                guard case .wrongReadingKind(_, expected: .gathering) = error else {
                    Issue.record("refused \(error), not wrongReadingKind")
                    return
                }
            }
            #expect(try db.fetchInt("SELECT COUNT(*) FROM reading") == readings, "a refusal mints nothing")
            let plain = try ops.createReading(name: "plain", kind: .gathering, querySpec: spec)
            #expect(plain.lanes == nil, "no lanes — the column's absence, as before")
        }
    }

    @Test func lanesAreAGatheringsOnlyAndADeadReadingRefuses() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday")
            let book = try ops.createReading(name: "a book", kind: .book)
            #expect(throws: OperationError.wrongReadingKind(id: book.id, expected: .gathering)) {
                try ops.setGatheringLanes(book.id, lanes: [.init(rule: .tag(mon.id))])
            }
            #expect(try reading(db, book.id)?.lanes == nil)
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            try ops.deleteReading(gathering.id)
            #expect(throws: OperationError.readingNotFound(id: gathering.id)) {
                try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(mon.id))])
            }
        }
    }

    @Test func anArchivedGatheringStillTakesLanes() throws {
        try withOperations { ops, db in
            let mon = try ops.createTag(name: "monday")
            let gathering = try ops.createReading(
                name: "g", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(mon.id)))
            try ops.archiveReading(gathering.id)
            try ops.setGatheringLanes(gathering.id, lanes: [.init(rule: .tag(mon.id))])
            #expect(GatheringLanes.decode(try reading(db, gathering.id)?.lanes) == [.init(rule: .tag(mon.id))],
                    "configuration, like its rule — the archive pauses showing, not editing")
        }
    }

    @Test func setTagColorWritesATokenOfTheFamilyClearsAndIsNoOpGuarded() throws {
        try withOperations { ops, db in
            let tag = try ops.createTag(name: "monday")
            let child = try ops.createTag(parent: tag.id, name: "morning")
            try db.clearOutbox()
            try ops.setTagColor(tag.id, .ochre)
            #expect(try db.fetchString("SELECT color FROM tag WHERE id = ?", [tag.id]) == "ochre")
            #expect(try db.fetchString("SELECT color FROM tag WHERE id = ?", [child.id]) == nil,
                    "a colour is per tag row — never its subtree")
            #expect(try db.outboxContains("tag", tag.id))
            let stamped = try db.fetchString("SELECT updated_at FROM tag WHERE id = ?", [tag.id])

            try db.clearOutbox()
            try ops.setTagColor(tag.id, .ochre)
            #expect(!(try db.outboxContains("tag", tag.id)), "the same token writes nothing")
            #expect(try db.fetchString("SELECT updated_at FROM tag WHERE id = ?", [tag.id]) == stamped)

            try ops.setTagColor(tag.id, nil)
            #expect(try db.fetchString("SELECT color FROM tag WHERE id = ?", [tag.id]) == nil)

            // A token this build does not know reads as none; setting none clears it.
            try db.write { try $0.execute(sql: "UPDATE tag SET color = 'teal' WHERE id = ?", arguments: [tag.id]) }
            #expect(TagColor(stored: try db.fetchString("SELECT color FROM tag WHERE id = ?", [tag.id])) == nil)
            try ops.setTagColor(tag.id, nil)
            #expect(try db.fetchString("SELECT color FROM tag WHERE id = ?", [tag.id]) == nil)

            try ops.deleteTag(child.id)
            #expect(throws: OperationError.tagNotFound(id: child.id)) { try ops.setTagColor(child.id, .sea) }
        }
    }
}
