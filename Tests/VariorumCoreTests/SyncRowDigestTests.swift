import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// `SyncRow.contentDigest`: one row, one digest, whichever way the wire
/// spells its numbers; two different rows, two digests.
@Suite("A row's digest — the canonical form of what was sent")
struct SyncRowDigestTests {
    private func digest(_ columns: [String: SyncValue], table: String = "container", rowID: String = "r") -> String {
        SyncRow(table: table, rowID: rowID, columns: columns, syncVersion: 1).contentDigest
    }

    // MARK: The same row

    @Test func aWholeRealIsTheIntegerItEquals() {
        #expect(digest(["n": .real(5)]) == digest(["n": .integer(5)]))
        #expect(digest(["n": .real(-17)]) == digest(["n": .integer(-17)]))
        #expect(digest(["n": .real(9_007_199_254_740_992)]) == digest(["n": .integer(9_007_199_254_740_992)]))
        #expect(digest(["n": .real(1e18)]) == digest(["n": .integer(1_000_000_000_000_000_000)]))
        #expect(digest(["n": .real(-9_223_372_036_854_775_808)]) == digest(["n": .integer(.min)]),
                "the range's low end is a whole REAL")
    }

    @Test func negativeZeroIsZero() {
        #expect(digest(["n": .real(-0.0)]) == digest(["n": .integer(0)]))
        #expect(digest(["n": .real(-0.0)]) == digest(["n": .real(0)]))
    }

    @Test func aMissingColumnIsANullOne() {
        #expect(digest(["a": .text("x"), "b": .null]) == digest(["a": .text("x")]))
    }

    /// `sync_version` rides outside the columns: the same words at another
    /// version are the same content.
    @Test func theVersionIsNotPartOfTheContent() {
        let columns: [String: SyncValue] = ["a": .text("x")]
        #expect(SyncRow(table: "tag", rowID: "r", columns: columns, syncVersion: 1).contentDigest
                == SyncRow(table: "tag", rowID: "r", columns: columns, syncVersion: 9).contentDigest)
    }

    @Test func theOrderColumnsArriveInDoesNotMatter() {
        let names = (0..<40).map { "column_\($0)" }
        let forward = Dictionary(uniqueKeysWithValues: names.map { ($0, SyncValue.text($0)) })
        var backward: [String: SyncValue] = [:]
        backward.reserveCapacity(400)
        for name in names.reversed() { backward[name] = .text(name) }
        #expect(digest(forward) == digest(backward))
    }

    // MARK: Two different rows

    @Test func aFractionIsNeitherItsFloorNorItsNeighbour() {
        #expect(digest(["n": .real(12.5)]) != digest(["n": .integer(12)]))
        #expect(digest(["n": .real(12.5)]) != digest(["n": .real(12.500000000000002)]))
        #expect(digest(["n": .real(0.1)]) == digest(["n": .real(0.1)]))
    }

    /// Outside `Int64` a whole REAL stays a REAL on both sides, and through
    /// the wire's coding.
    @Test func aWholeRealOutsideInt64StaysAReal() throws {
        for number in [1e300, -1e300, 9_223_372_036_854_775_808] {
            let sent = SyncValue.real(number)
            let answered = try JSONDecoder().decode(SyncValue.self, from: JSONEncoder().encode(sent))
            #expect(digest(["n": sent]) == digest(["n": answered]), "\(number)")
        }
        #expect(digest(["n": .real(1e300)]) != digest(["n": .real(2e300)]))
        #expect(digest(["n": .real(9_223_372_036_854_775_808)]) != digest(["n": .integer(.max)]))
    }

    @Test func textIsNeverTheNumberItSpells() {
        #expect(digest(["n": .text("5")]) != digest(["n": .integer(5)]))
        #expect(digest(["n": .text("12.5")]) != digest(["n": .real(12.5)]))
        #expect(digest(["n": .text("")]) != digest(["n": .null]))
    }

    @Test func namesAndValuesNeverRunTogether() {
        #expect(digest(["ab": .text("c")]) != digest(["a": .text("bc")]))
        #expect(digest(["a": .text("b"), "c": .text("d")]) != digest(["a": .text("bcd")]))
        #expect(digest(["a": .text("x"), "b": .null]) != digest(["a": .null, "b": .text("x")]))
        #expect(digest(["a": .integer(1), "b": .integer(23)]) != digest(["a": .integer(12), "b": .integer(3)]))
    }

    @Test func theTableAndTheRowArePartOfIt() {
        let columns: [String: SyncValue] = ["a": .text("x")]
        #expect(digest(columns, table: "tag") != digest(columns, table: "lens"))
        #expect(digest(columns, rowID: "r1") != digest(columns, rowID: "r2"))
        #expect(digest(columns, table: "tag", rowID: "x") != digest(columns, table: "tagx", rowID: ""))
    }

    /// The names a mismatch reports, and never a value: the same canonical
    /// form, column by column.
    @Test func theDifferingColumnsAreNamedByTheSameForm() {
        func row(_ columns: [String: SyncValue]) -> SyncRow {
            SyncRow(table: "container", rowID: "r", columns: columns, syncVersion: 1)
        }
        let held = row(["churn": .real(5), "title": .text("a"), "gone": .null, "x": .real(1.5)])
        #expect(SyncRow.differingColumns(held, row(["churn": .integer(5), "title": .text("a"), "x": .real(1.5)])) == [])
        #expect(SyncRow.differingColumns(
            held, row(["churn": .integer(6), "title": .text("b"), "extra": .integer(0), "x": .real(1.5)]))
            == ["churn", "extra", "title"])
    }

    // MARK: Every synced table, through the real wire's coding

    /// Hands a pushed row back as a refused upload's current row and as a
    /// downloaded one.
    private struct Answers: SyncTransport {
        let row: SyncRow
        func push(
            _ batch: [SyncRow], activeKeyID: String, keyProof: SyncKeyProof
        ) async throws -> [SyncPushOutcome] {
            batch.map { .rejected(current: SyncPulledRow(row: $0, serverSeq: 1)) }
        }
        func pull(
            since: Int64, limit: Int, activeKeyID: String, keyProof: SyncKeyProof, deviceID: String?
        ) async throws -> [SyncPulledRow] { [SyncPulledRow(row: row, serverSeq: 1)] }
        func schemaVersion() async throws -> Int { SyncSchema.lockstepVersion }
        func fetchChallenges(_ count: Int) async throws -> [String] { [] }
        func enrollKeyProof(legacyProof: String, macKey: String, activeKeyID: String) async throws {}
    }

    /// One row of `table` with EVERY synced column non-NULL, stored and then
    /// fetched as the engine fetches it. Built from the registry and the live
    /// schema, so a table or a column a later migration adds joins by itself.
    private func fullRow(of table: SyncTable, real: Double, in store: DatabaseQueue) throws -> SyncRow {
        try store.write { db in
            try db.execute(sql: "PRAGMA ignore_check_constraints = ON")
            try db.execute(sql: "INSERT INTO _sync_applying (applying) VALUES (1)")
            defer { try? db.execute(sql: "DELETE FROM _sync_applying") }
            var names: [String] = [], values: [DatabaseValue] = []
            for info in try Row.fetchAll(db, sql: "PRAGMA table_info(\(table.name))") {
                let name: String = info["name"]
                guard name != "sync_version", !table.excludedColumns.contains(name) else { continue }
                names.append(name)
                switch (info["type"] as String).uppercased() {
                case "INTEGER": values.append(1.databaseValue)
                case "REAL": values.append(real.databaseValue)
                default: values.append("\(table.name).\(name)".databaseValue)
                }
            }
            try db.execute(
                sql: """
                    INSERT OR REPLACE INTO \(table.name) (\(names.joined(separator: ", ")))
                    VALUES (\(names.map { _ in "?" }.joined(separator: ", ")))
                    """,
                arguments: StatementArguments(values))
            return try #require(try SyncRow.fetch(db, table: table, rowID: "\(table.name).\(table.primaryKey)"))
        }
    }

    /// A row of every synced table sealed, carried over the wire's own types
    /// both ways and opened: one digest. A REAL column holds a whole number in
    /// one pass, a fraction in another and the negative zero in the third.
    @Test(arguments: [5.0, 12.625, -0.0])
    func everyTablesRowDigestsTheSameFetchedAndThroughTheWire(real: Double) async throws {
        let store = try unenforcedDatabase()
        let crypto = SyncPayloadCrypto(keys: SyncTestKeys.keys)
        let proof = SyncKeyProof(challenge: "nonce", proof: "proof")
        var realColumns = 0
        for table in SyncSchema.tables {
            let held = try fullRow(of: table, real: real, in: store)
            realColumns += held.columns.values.filter { $0 == .real(real) }.count
            #expect(Set(held.columns.keys) == table.plainColumns.union(table.encryptedColumns), "\(table.name)")
            #expect(held.columns.values.allSatisfy { $0 != .null }, "\(table.name): every column carries a value")

            let sealed = try crypto.encryptForWire(held)
            let wire = WireShapedTransport(Answers(row: sealed))
            let outcomes = try await wire.push([sealed], activeKeyID: "k", keyProof: proof)
            guard case .rejected(let current?) = outcomes.first else {
                Issue.record("\(table.name): the refused upload lost its current row"); continue
            }
            let pulled = try #require(
                try await wire.pull(since: 0, limit: 1, activeKeyID: "k", keyProof: proof, deviceID: nil).first)
            for (road, answered) in [("the refused upload", current), ("the download", pulled)] {
                let opened = try crypto.decryptFromWire(answered).row
                #expect(opened.contentDigest == held.contentDigest, "\(table.name), \(road)")
                #expect(SyncRow.differingColumns(held, opened) == [], "\(table.name), \(road)")
            }
        }
        #expect(realColumns >= 3, "the note's churn and the canvas' two positions at the least")
    }
}
