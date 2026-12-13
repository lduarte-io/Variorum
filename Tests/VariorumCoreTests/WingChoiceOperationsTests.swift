import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1088 — Settings ▸ Wings' writes (`Operations+WingChoices.swift`;
// `notes/plans/vx-1086-execution-plan.md` §3, P-1086-A-1 and A-2). Exact state
// transitions: each act changes ONE `setting` row (or, for a reorder of an
// additional wing, its ONE `wing` row) and queues exactly that row; a value
// that changes nothing writes nothing; an id naming no live wing refuses and
// writes nothing; a stored id naming no live wing reads as absent and leaves
// at the next write of its key; `deleteWing` drops the dead wing's id.

@Suite("VX-1088 — the wing choices' operations")
struct WingChoiceOperationsTests {
    /// Every `setting` row, by key.
    private func settings(_ db: AppDatabase) throws -> [String: String] {
        try db.read { db in
            var out: [String: String] = [:]
            for row in try Row.fetchAll(db, sql: "SELECT key, value FROM setting") {
                out[row["key"]] = row["value"] as String
            }
            return out
        }
    }

    /// Every `wing` row, whole.
    private func wingRows(_ db: AppDatabase) throws -> [String: Row] {
        try db.read { db in
            var out: [String: Row] = [:]
            for row in try Row.fetchAll(db, sql: "SELECT * FROM wing") { out[row["id"]] = row }
            return out
        }
    }

    /// The outbox as "table:row", sorted.
    private func outbox(_ db: AppDatabase) throws -> [String] {
        try db.read { db in
            try Row.fetchAll(db, sql: "SELECT table_name, row_id FROM sync_outbox ORDER BY table_name, row_id")
                .map { "\($0["table_name"] as String):\($0["row_id"] as String)" }
        }
    }

    private func choices(_ db: AppDatabase) throws -> WingChoices {
        try db.read { try Queries.wingChoices($0) }
    }

    private func order(_ db: AppDatabase) throws -> [String] {
        try db.read { db in
            let choices = try Queries.wingChoices(db)
            let wings = try Queries.wings(db)
            return WingOrder.orderedIDs(
                wings: wings.map { WingOrder.Place(id: $0.id, position: $0.position) },
                homePosition: choices.homePosition)
        }
    }

    /// Runs `act` and checks it changed exactly `key` among the settings,
    /// no wing row, and queued exactly that row.
    private func expectOneSettingRow(
        _ db: AppDatabase, _ key: String, _ act: () throws -> Void,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let settingsBefore = try settings(db)
        let wingsBefore = try wingRows(db)
        try db.clearOutbox()
        try act()
        let settingsAfter = try settings(db)
        var changed: Set<String> = []
        for key in Set(settingsBefore.keys).union(settingsAfter.keys)
        where settingsBefore[key] != settingsAfter[key] {
            changed.insert(key)
        }
        #expect(changed == [key], "exactly the one setting row changes: \(changed)",
                sourceLocation: sourceLocation)
        #expect(try wingRows(db) == wingsBefore, "no wing row changes", sourceLocation: sourceLocation)
        #expect(try outbox(db) == ["setting:\(key)"], "the outbox holds exactly that row",
                sourceLocation: sourceLocation)
    }

    /// Runs `act` and checks it wrote nothing and queued nothing.
    private func expectNothingWritten(
        _ db: AppDatabase, _ act: () throws -> Void, sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let settingsBefore = try settings(db)
        let wingsBefore = try wingRows(db)
        try db.clearOutbox()
        try act()
        #expect(try settings(db) == settingsBefore, "no setting row changes", sourceLocation: sourceLocation)
        #expect(try wingRows(db) == wingsBefore, "no wing row changes", sourceLocation: sourceLocation)
        #expect(try outbox(db).isEmpty, "nothing queued", sourceLocation: sourceLocation)
    }

    // MARK: - The parity cell

    /// A store with no choices stored reads exactly as before this batch:
    /// Home first then the wings in their row order, every wing taking part,
    /// Starred this wing's, no colour chosen.
    @Test func aStoreWithNoChoicesReadsAsBefore() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            #expect(try choices(db) == WingChoices())
            #expect(try order(db) == ["", a.id, b.id])
            let stored = try settings(db)
            for key in WingChoices.Key.all {
                #expect(stored[key] == nil, "nothing seeds \(key)")
            }
        }
    }

    // MARK: - The Starred choice

    @Test func theStarredChoiceWritesOneRowAndItsNoOpWritesNothing() throws {
        try withOperations { ops, db in
            try expectNothingWritten(db) { try ops.setStarredScope(.wing) }  // the default, over absent
            try expectOneSettingRow(db, WingChoices.Key.starredScope) { try ops.setStarredScope(.all) }
            #expect(try settings(db)[WingChoices.Key.starredScope] == "all")
            #expect(try choices(db).starredScope == .all)
            try expectNothingWritten(db) { try ops.setStarredScope(.all) }
            try expectOneSettingRow(db, WingChoices.Key.starredScope) { try ops.setStarredScope(.wing) }
            #expect(try settings(db)[WingChoices.Key.starredScope] == "wing")
        }
    }

    // MARK: - The two switches

    @Test func eachSwitchWritesItsOneRowCanonically() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try expectNothingWritten(db) { try ops.setWingTakesPartInAll(a.id, true) }
            try expectOneSettingRow(db, WingChoices.Key.outOfAll) { try ops.setWingTakesPartInAll(b.id, false) }
            try expectOneSettingRow(db, WingChoices.Key.outOfAll) { try ops.setWingTakesPartInAll("", false) }
            let expected = WingChoices.serialize(ids: ["", b.id])
            #expect(try settings(db)[WingChoices.Key.outOfAll] == expected, "sorted, deduped")
            try expectNothingWritten(db) { try ops.setWingTakesPartInAll(b.id, false) }
            #expect(try !choices(db).takesPartInAll(b.id) && choices(db).takesPartInAll(a.id))

            try expectOneSettingRow(db, WingChoices.Key.outOfStarred) { try ops.setWingShownInAllStarred(a.id, false) }
            #expect(try settings(db)[WingChoices.Key.outOfStarred] == WingChoices.serialize(ids: [a.id]))
            #expect(try !choices(db).showsInAllStarred(a.id) && choices(db).takesPartInAll(a.id),
                    "the two switches are separate")
            try expectOneSettingRow(db, WingChoices.Key.outOfStarred) { try ops.setWingShownInAllStarred(a.id, true) }
            #expect(try settings(db)[WingChoices.Key.outOfStarred] == "[]")
        }
    }

    @Test func anIdNamingNoLiveWingRefusesAndWritesNothing() throws {
        try withOperations { ops, db in
            let gone = try ops.createWing(name: "Gone")
            try ops.deleteWing(gone.id)
            let settingsBefore = try settings(db)
            try db.clearOutbox()
            for id in [gone.id, "w-never"] {
                #expect(throws: OperationError.wingNotFound(id: id)) { try ops.setWingTakesPartInAll(id, false) }
                #expect(throws: OperationError.wingNotFound(id: id)) { try ops.setWingShownInAllStarred(id, false) }
                #expect(throws: OperationError.wingNotFound(id: id)) { try ops.setWingColor(id, .token(.moss)) }
                #expect(throws: OperationError.wingNotFound(id: id)) { try ops.placeWing(id, .before("")) }
                #expect(throws: OperationError.wingNotFound(id: id)) { try ops.placeWing("", .after(id)) }
            }
            #expect(try settings(db) == settingsBefore)
            #expect(try outbox(db).isEmpty)
        }
    }

    @Test func aStaleIdReadsAsAbsentAndLeavesAtTheNextWrite() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            // A peer's value naming a wing this store never had (or has lost).
            try db.write { db in
                try db.execute(
                    sql: "INSERT INTO setting (key, value) VALUES (?, ?), (?, ?)",
                    arguments: [WingChoices.Key.outOfAll, "[\"w-elsewhere\"]",
                                WingChoices.Key.colors, "{\"w-elsewhere\":\"rose\"}"])
            }
            let read = try choices(db)
            #expect(read.takesPartInAll(a.id) && read.takesPartInAll(""), "no live wing is out")
            #expect(try settings(db)[WingChoices.Key.outOfAll] == "[\"w-elsewhere\"]", "reading never rewrites")
            try ops.setWingTakesPartInAll(a.id, false)
            #expect(try settings(db)[WingChoices.Key.outOfAll] == WingChoices.serialize(ids: [a.id]),
                    "the next write drops the stale id")
            try ops.setWingColor(a.id, .token(.iris))
            #expect(try settings(db)[WingChoices.Key.colors] == "{\"\(a.id)\":\"iris\"}")
        }
    }

    // MARK: - The colour

    @Test func aColourWritesOneRowCanonicallyAndNoneReturnsTheDefault() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            try expectNothingWritten(db) { try ops.setWingColor(a.id, nil) }
            try expectOneSettingRow(db, WingChoices.Key.colors) { try ops.setWingColor(a.id, .custom(0x3E8C77)) }
            try expectOneSettingRow(db, WingChoices.Key.colors) { try ops.setWingColor("", .token(.plum)) }
            #expect(try settings(db)[WingChoices.Key.colors] == "{\"\":\"plum\",\"\(a.id)\":\"#3E8C77\"}")
            try expectNothingWritten(db) { try ops.setWingColor(a.id, TagColorChoice(hex: "3e8c77")) }
            let wings = try db.read { try Queries.wings($0) }
            #expect(WingColor.color(of: a.id, wings: wings, choices: try choices(db)) == .custom(0x3E8C77))
            try expectOneSettingRow(db, WingChoices.Key.colors) { try ops.setWingColor(a.id, nil) }
            #expect(WingColor.color(of: a.id, wings: wings, choices: try choices(db)) == .token(.clay),
                    "none returns the wing to its default")
            #expect(throws: OperationError.invalidTint(value: TagColorChoice.custom(0x1000000).stored)) {
                try ops.setWingColor(a.id, .custom(0x1000000))
            }
        }
    }

    // MARK: - The order

    @Test func anAdditionalWingsMoveWritesItsOneRowAndStampsIt() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            let before = try wingRows(db)
            let settingsBefore = try settings(db)
            try db.clearOutbox()
            try ops.placeWing(b.id, .before(a.id))
            #expect(try order(db) == ["", b.id, a.id])
            let after = try wingRows(db)
            func column(_ rows: [String: Row], _ name: String) -> String? {
                rows[b.id].flatMap { row -> String? in row[name] }
            }
            #expect(after[a.id] == before[a.id], "the other wing is untouched")
            #expect(column(after, "position") != column(before, "position"))
            #expect(column(after, "updated_at") != column(before, "updated_at"), "the moved row is stamped")
            #expect(try settings(db) == settingsBefore, "Home kept no place and needed none")
            #expect(try outbox(db) == ["wing:\(b.id)"])
            try expectNothingWritten(db) { try ops.placeWing(b.id, .before(a.id)) }
            try expectNothingWritten(db) { try ops.placeWing(b.id, .after("")) }
        }
    }

    @Test func twoWingsSwappedRoundTrip() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try ops.placeWing(b.id, .before(a.id))
            #expect(try order(db) == ["", b.id, a.id])
            try ops.placeWing(a.id, .before(b.id))
            #expect(try order(db) == ["", a.id, b.id])
            try ops.placeWing(a.id, .after(b.id))
            #expect(try order(db) == ["", b.id, a.id])
        }
    }

    @Test func homeMovesToTheMiddleAndTheEndThroughItsOneKey() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try expectOneSettingRow(db, WingChoices.Key.homePosition) { try ops.placeWing("", .after(a.id)) }
            #expect(try order(db) == [a.id, "", b.id])
            try expectOneSettingRow(db, WingChoices.Key.homePosition) { try ops.placeWing("", .after(b.id)) }
            #expect(try order(db) == [a.id, b.id, ""])
            try expectNothingWritten(db) { try ops.placeWing("", .after(b.id)) }
            try expectOneSettingRow(db, WingChoices.Key.homePosition) { try ops.placeWing("", .before(a.id)) }
            #expect(try order(db) == ["", a.id, b.id])
        }
    }

    /// A wing put before a Home that has no place: Home's key is written in
    /// the same transaction, then the wing's row.
    @Test func aWingPutBeforeHomeGivesHomeItsPlaceInTheSameAct() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try db.clearOutbox()
            try ops.placeWing(b.id, .before(""))
            #expect(try order(db) == [b.id, "", a.id])
            #expect(try outbox(db) == ["setting:\(WingChoices.Key.homePosition)", "wing:\(b.id)"])
            #expect(try choices(db).homePosition != nil)
        }
    }

    // MARK: - A new wing lands at the end of her order, past Home's place

    /// `createWing` mints past Home's stored place as well as past the last
    /// wing: with Home's key at `"zz"` (a valid key nothing but a hand-written
    /// value reaches), a key minted from the last wing alone sorts under it
    /// unless its second digit is `z` too, so the new wing would land before
    /// Home.
    @Test func aWingMadeAfterHomeWasPlacedLastLandsAfterHome() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            try db.write { db in
                try db.execute(
                    sql: "INSERT INTO setting (key, value) VALUES (?, 'zz')",
                    arguments: [WingChoices.Key.homePosition])
            }
            #expect(try order(db) == [a.id, ""], "premise: Home stands last")
            let made = try ops.createWing(name: "Attic")
            #expect(try order(db) == [a.id, "", made.id], "the new wing lands after Home")
        }
    }

    /// Home put last through her own door, then several wings made in turn:
    /// each new one lands last. A key minted from the last wing alone shares
    /// Home's bounds, so its deciding digit falls either side of Home's.
    @Test func eachWingMadeAfterHomeWasPutLastLandsLast() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try ops.placeWing("", .after(b.id))
            #expect(try order(db) == [a.id, b.id, ""], "premise: Home stands last")
            var made: [String] = []
            for name in ["Cellar", "Loft", "Porch", "Shed", "Barn", "Garret"] {
                let wing = try ops.createWing(name: name)
                made.append(wing.id)
                #expect(try order(db).last == wing.id, "\(name) lands last")
            }
            #expect(try order(db) == [a.id, b.id, ""] + made)
        }
    }

    // MARK: - deleteWing prunes

    @Test func deletingAWingDropsItsIdFromTheThreeKeys() throws {
        try withOperations { ops, db in
            let a = try ops.createWing(name: "Studio")
            let b = try ops.createWing(name: "Attic")
            try ops.setWingTakesPartInAll(a.id, false)
            try ops.setWingTakesPartInAll(b.id, false)
            try ops.setWingShownInAllStarred(a.id, false)
            try ops.setWingColor(a.id, .token(.moss))
            try ops.setWingColor(b.id, .token(.rose))
            try ops.setStarredScope(.all)
            try db.clearOutbox()
            try ops.deleteWing(a.id)
            let stored = try settings(db)
            #expect(stored[WingChoices.Key.outOfAll] == WingChoices.serialize(ids: [b.id]))
            #expect(stored[WingChoices.Key.outOfStarred] == "[]")
            #expect(stored[WingChoices.Key.colors] == "{\"\(b.id)\":\"rose\"}")
            #expect(stored[WingChoices.Key.starredScope] == "all", "the Starred choice is untouched")
            #expect(try outbox(db) == [
                "setting:\(WingChoices.Key.colors)", "setting:\(WingChoices.Key.outOfAll)",
                "setting:\(WingChoices.Key.outOfStarred)", "wing:\(a.id)",
            ])
            // A wing that was in none of the keys leaves them as they are.
            let c = try ops.createWing(name: "Cellar")
            try db.clearOutbox()
            try ops.deleteWing(c.id)
            #expect(try outbox(db) == ["wing:\(c.id)"])
        }
    }
}
