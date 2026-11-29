import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-364 (Suspected; the VX-336 record's U9 trace, OWED 2) — a book whose wing
// pointer DANGLES (its wing row gone — reachable after a sync-made deletion)
// is read by every surface as Home's (`Queries.wingScope`, the standing
// dangling-wing rule), so the outflow chooser offers Home's tags. The outflow
// write compared each tag's STORED wing to the book's STORED wing id, so her
// Save (`setReadingOutflow`) and the wire's `set_book_rule` (the same
// `writeReadingOutflow`) refused every pick `tagNotFound`. The pin asks the
// write the question the surfaces ask: the two wings as they are READ.
@Suite("VX-364 — a dangling-wing book takes an outflow")
struct DanglingWingOutflowTests {
    /// A book whose `wing_id` names no live wing (written raw, as a sync
    /// apply would leave it).
    private func danglingBook(_ ops: Operations, _ db: AppDatabase) throws -> Reading {
        let book = try ops.createReading(name: "the book", kind: .book)
        try db.write {
            try $0.execute(
                sql: "UPDATE reading SET wing_id = 'wing-that-is-gone' WHERE id = ?", arguments: [book.id])
        }
        return book
    }

    /// RED ON OLD (the confirm): a Home tag — the wing the book is read in —
    /// is a legal outflow; the write stores it and refuses nothing.
    @Test func aHomeTagIsALegalOutflowForABookWhoseWingDangles() throws {
        try withOperations { ops, db in
            let book = try danglingBook(ops, db)
            let essays = try ops.createTag(name: "essays")
            try ops.setReadingOutflow(book.id, tagIDs: [essays.id])
            #expect(try db.read { try Reading.fetchOne($0, key: book.id) }?.autoTagIDs == [essays.id])
        }
    }

    /// The boundary, green on both sides: a tag of ANOTHER live wing stays
    /// refused — the effective wing is Home, and a live wing's vocabulary is
    /// another library's (§9's total isolation).
    @Test func aTagOfAnotherLiveWingStaysRefused() throws {
        try withOperations { ops, db in
            let book = try danglingBook(ops, db)
            let kitchen = try ops.createWing(name: "Kitchen")
            let foreign = try ops.createTag(name: "recipes", wingID: kitchen.id)
            #expect(throws: OperationError.tagNotFound(id: foreign.id)) {
                try ops.setReadingOutflow(book.id, tagIDs: [foreign.id])
            }
            #expect(try db.read { try Reading.fetchOne($0, key: book.id) }?.autoTagIds == nil)
        }
    }
}
