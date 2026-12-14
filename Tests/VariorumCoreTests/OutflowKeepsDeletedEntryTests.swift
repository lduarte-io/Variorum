//
//  OutflowKeepsDeletedEntryTests.swift
//  VariorumCoreTests
//
//  P-1323-D3 (notes/plans/vx-1323/design.md §8): a book's tagging list keeps
//  a deleted tag's entry she did not remove. `setReadingOutflow` takes back
//  an id the stored list already holds, kept as stored, and still refuses a
//  deleted id it does not hold; `tagAllMembers` over the list tags with what
//  is live and skips a kept deleted entry, as a mint already does. Red on
//  old: the write refused the held id, and the members' tagging threw on it.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("P-1323-D3 — the tagging list keeps a deleted entry she did not remove")
struct OutflowKeepsDeletedEntryTests {
    @Test func theWriteKeepsAHeldDeletedEntryAndRefusesAnyOther() throws {
        try withOperations { ops, db in
            let garden = try ops.createTag(name: "garden")
            let walk = try ops.createTag(name: "walk")
            let hike = try ops.createTag(name: "hike")
            let poems = try ops.createTag(name: "poems")
            let book = try ops.createReading(name: "notebook", kind: .book, autoTagIDs: [garden.id, walk.id])
            try ops.deleteTag(walk.id, removing: .empty)
            try ops.deleteTag(hike.id, removing: .empty)
            // Her Save after adding poems: the list as drawn, the deleted entry kept.
            try ops.setReadingOutflow(book.id, tagIDs: [garden.id, walk.id, poems.id])
            #expect(try db.read { try Reading.fetchOne($0, key: book.id)?.autoTagIDs }
                    == [garden.id, walk.id, poems.id])
            // A deleted tag the list never held is refused, nothing written.
            #expect(throws: OperationError.tagNotFound(id: hike.id)) {
                try ops.setReadingOutflow(book.id, tagIDs: [garden.id, walk.id, hike.id])
            }
            #expect(try db.read { try Reading.fetchOne($0, key: book.id)?.autoTagIDs }
                    == [garden.id, walk.id, poems.id])
            // Her own remove drops it.
            try ops.setReadingOutflow(book.id, tagIDs: [garden.id, poems.id])
            #expect(try db.read { try Reading.fetchOne($0, key: book.id)?.autoTagIDs } == [garden.id, poems.id])
        }
    }

    @Test func taggingTheMembersSkipsAKeptDeletedEntry() throws {
        try withOperations { ops, db in
            let garden = try ops.createTag(name: "garden")
            let walk = try ops.createTag(name: "walk")
            let book = try ops.createReading(name: "notebook", kind: .book)
            let note = try ops.createPost(title: "a member")
            _ = try ops.addPostToReading(note.id, to: book.id)
            try ops.setReadingOutflow(book.id, tagIDs: [walk.id, garden.id])
            try ops.deleteTag(walk.id, removing: .empty)
            #expect(try ops.tagAllMembers(book.id) == 1)
            #expect(try db.read {
                try String.fetchAll($0, sql: "SELECT tag_id FROM post_tag WHERE post_id = ? AND deleted_at IS NULL",
                                    arguments: [note.id])
            } == [garden.id])
            try ops.setReadingOutflow(book.id, tagIDs: [walk.id])
            #expect(throws: OperationError.readingHasNoAutoTag(id: book.id)) { try ops.tagAllMembers(book.id) }
        }
    }
}
