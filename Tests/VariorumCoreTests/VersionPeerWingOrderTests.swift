//
//  VersionPeerWingOrderTests.swift
//  VariorumCoreTests
//
//  VX-1088's rider in batch 4 (`notes/plans/vx-1086-execution-plan.md` §9,
//  "BATCH 4"; the order is P-1086-A-2's): the lineage line names a note's
//  versions in other wings in HER wing order — the order Settings ▸ Wings sets,
//  Home's place included — not Home first then the rows.
//
//  RED ON OLD: `Queries.versionPeerSplit` sorted the other wings Home first,
//  then by the additional wings' row order, so once she placed Home after
//  another wing the line still named Home first.
//

import Foundation
import GRDB
import Testing

@testable import VariorumCore

@Suite("VX-1086 — a note's other-wing versions follow her wing order")
struct VersionPeerWingOrderTests {
    @Test func theOtherWingsFollowHerOrderHomesPlaceIncluded() throws {
        try withOperations { ops, db in
            let field = try ops.createWing(name: "Field")
            let kitchen = try ops.createWing(name: "Kitchen")
            let note = try ops.createPost(title: "the note", wingId: field.id)
            _ = try ops.newBlock(in: note.id, text: "Prose.")
            _ = try ops.copyNoteToWing(note.id, to: "")
            _ = try ops.copyNoteToWing(note.id, to: kitchen.id)
            func others() throws -> [String] {
                try db.read { try Queries.versionPeerSplit($0, of: note.id) }.otherWings
            }
            #expect(try others() == ["", kitchen.id], "Home first while she has not placed it")
            try ops.placeWing("", .after(kitchen.id))
            #expect(try others() == [kitchen.id, ""], "Home after Kitchen once she puts it there")
            try ops.placeWing(kitchen.id, .before(field.id))
            #expect(try others() == [kitchen.id, ""], "her order: Kitchen, Field, Home")
        }
    }
}
