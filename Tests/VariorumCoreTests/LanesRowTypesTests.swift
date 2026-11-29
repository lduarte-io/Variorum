import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1085 batch 3, piece 1 — the row types carry the v1_39 columns batch 2
// made (`reading.lanes`, `tag.color`). Before this piece the `Reading` and
// `Tag` records had no field for either, so a value lived only in SQL; every
// operation reads its rows through these types, so the fields are the road
// every lanes and colour operation takes. Pinned: a stored value reads back
// through the type, an ordinary update (rename, rule write, tag rename) writes
// it back byte-for-byte, and the doors' mints are born NULL.
@Suite("Lanes and tag colour — the row types (VX-1085 batch 3)")
struct LanesRowTypesTests {
    @Test func aStoredLanesValueReadsThroughTheReadingAndSurvivesItsUpdates() throws {
        try withOperations { ops, db in
            let tag = try ops.createTag(name: "monday")
            let gathering = try ops.createReading(
                name: "this week", kind: .gathering,
                querySpec: try RuleGrammar.encode(.tag(tag.id)))
            #expect(gathering.lanes == nil, "a door-minted gathering is born with no lanes")
            let value = #"[{"name":"first","rule":{"tag":"\#(tag.id)"}}]"#
            try db.write {
                try $0.execute(sql: "UPDATE reading SET lanes = ? WHERE id = ?", arguments: [value, gathering.id])
            }
            let read = try db.read { try Reading.fetchOne($0, key: gathering.id) }
            #expect(read?.lanes == value)

            // Ordinary updates through the record write the value back unchanged.
            try ops.renameReading(gathering.id, name: "next week")
            try ops.setReadingQuerySpec(gathering.id, querySpec: try RuleGrammar.encode(.or([.tag(tag.id)])))
            #expect(try db.fetchString("SELECT lanes FROM reading WHERE id = ?", [gathering.id]) == value)
        }
    }

    @Test func aStoredColourReadsThroughTheTagAndSurvivesARename() throws {
        try withOperations { ops, db in
            let tag = try ops.createTag(name: "monday")
            #expect(tag.color == nil, "a door-minted tag is born with no colour")
            try db.write {
                try $0.execute(sql: "UPDATE tag SET color = 'sea' WHERE id = ?", arguments: [tag.id])
            }
            #expect(try db.read { try Tag.fetchOne($0, key: tag.id) }?.color == "sea")
            try ops.renameTag(tag.id, newName: "mon")
            #expect(try db.fetchString("SELECT color FROM tag WHERE id = ?", [tag.id]) == "sea")
        }
    }
}
