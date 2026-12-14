//
//  LeftoverDoorsTests.swift
//  VariorumCoreTests
//
//  VX-1294 and R-1186-6 (notes/plans/vx-1323/design.md §8): the two core
//  doors a leftover meets. Binding a gathering whose unnamed one-tag lane has
//  lost its tag names that chapter by the name the tag had, plain
//  (P-1323-D4); the collect door's refusal over a deleted tag offers no road
//  back that cannot work ("recreate it" — a tag made again is a new tag).
//  Confirm pins: each was red on the tree before this batch.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1294 / R-1186-6 — the bind's chapter and the collect door over a deleted tag")
struct LeftoverDoorsTests {
    private static func spec(_ term: RuleTerm) throws -> String? { try RuleGrammar.encode(term) }

    /// VX-1294: the chapter takes the name the tag had, plain — never
    /// "(deleted tag)"; a lane with her own name keeps it; one no row names
    /// keeps the dead term's words.
    @Test func theBindNamesADeadLanesChapterByTheNameTheTagHad() throws {
        try withOperations { ops, db in
            let outdoors = try ops.createTag(name: "outdoors")
            let walk = try ops.createTag(parent: outdoors.id, name: "walk")
            let garden = try ops.createTag(name: "garden")
            let gathering = try ops.createReading(
                name: "week", kind: .gathering, querySpec: Self.spec(.star),
                lanes: [
                    .init(rule: .tag(walk.id)),
                    .init(name: "gardens", rule: .tag(garden.id)),
                    .init(name: "walks", rule: .tag(walk.id)),
                    .init(rule: .tag("nowhere")),
                ])
            try ops.deleteTag(walk.id, removing: .empty)
            _ = try ops.convertSmartReadingToCurated(gathering.id)
            let chapters = try db.read { try Queries.readingSections($0, readingID: gathering.id) }
            #expect(chapters.map(\.name) == ["walk", "gardens", "walks", "(deleted tag)"])
        }
    }

    /// R-1186-6: the collect door names the deleted tag and says it was
    /// deleted; it no longer sends her to recreate it.
    @Test func theCollectDoorSaysTheTagWasDeleted() throws {
        try withOperations { ops, _ in
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: Self.spec(.tag(walk.id)))
            try ops.deleteTag(walk.id, removing: .empty)
            let note = try ops.createPost(title: "a note")
            var said: String?
            do {
                _ = try ops.collectPostIntoSmartReading(note.id, into: gathering.id)
            } catch let OperationError.smartFilterUnsatisfiable(_, reason) {
                said = reason
            }
            #expect(said == "its filter needs the tag #walk, which was deleted")
            #expect(said?.contains("recreate") == false)
        }
    }
}
