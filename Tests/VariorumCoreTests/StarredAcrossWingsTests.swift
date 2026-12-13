//
//  StarredAcrossWingsTests.swift
//  VariorumCoreTests
//
//  VX-1087 — Starred across wings (`notes/plans/vx-1086-execution-plan.md`
//  §3, P-1086-A-9; R-1036-11, R-1036-25, R-1036-41). The one read the
//  sidebar's Starred holds, `Queries.sidebarStarred`: with Starred on "This
//  wing" it lists exactly the one-wing read's rows (the parity cell — a store
//  with no choices shows today's Starred); on "All wings" it lists every star
//  in her ONE star order — never regrouped by wing — each row saying its
//  thing's effective wing (a gone wing's is Home's), less the wings switched
//  out of all-wings Starred, whose own stars still show while she stands in
//  them. And its cost: the stars, in a fixed number of statements, every
//  starred row sought by its id (P1).
//
//  FEATURE pins — a new scope, so no red-on-old to show.
//

import Dependencies
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore

@Suite("VX-1087 — Starred across wings: the read")
struct StarredAcrossWingsTests {
    /// Home holds two notes and a column-only starred book; Field holds a
    /// note and a book; Kitchen a note; one note's wing is gone (Home's). Star
    /// order: h1 · f1 · k1 · gone · fb · h2, then the column-only book.
    private struct World {
        let field: Wing
        let kitchen: Wing
        let h1: Container
        let h2: Container
        let f1: Container
        let k1: Container
        let gone: Container
        let fb: Reading
        let column: Reading
    }

    private func world(_ ops: Operations, _ db: AppDatabase) throws -> World {
        let field = try ops.createWing(name: "Field")
        let kitchen = try ops.createWing(name: "Kitchen")
        let h1 = try ops.createPost(title: "h1")
        let h2 = try ops.createPost(title: "h2")
        let f1 = try ops.createPost(title: "f1", wingId: field.id)
        let k1 = try ops.createPost(title: "k1", wingId: kitchen.id)
        let gone = try ops.createPost(title: "gone")
        let fb = try ops.createReading(name: "Field book", kind: .book, wingId: field.id)
        let column = try ops.createReading(name: "Column book", kind: .book)
        try db.write { db in
            try db.execute(sql: "UPDATE container SET wing_id = 'a-wing-no-row-names' WHERE id = ?",
                           arguments: [gone.id])
            try db.execute(sql: "UPDATE reading SET starred = 1 WHERE id = ?", arguments: [column.id])
        }
        for target in [StarTarget.post(h1.id), .post(f1.id), .post(k1.id), .post(gone.id),
                       .reading(fb.id), .post(h2.id)] {
            try ops.setStarred(target, starred: true)
        }
        return World(field: field, kitchen: kitchen, h1: h1, h2: h2, f1: f1, k1: k1,
                     gone: gone, fb: fb, column: column)
    }

    private func read(_ db: AppDatabase, standing: String) throws -> [Queries.StarredItem] {
        try db.read { try Queries.sidebarStarred($0, standing: standing) }
    }

    /// The rows without the wing they say — the one-wing read's shape.
    private func bare(_ items: [Queries.StarredItem]) -> [Queries.StarredItem] {
        items.map { Queries.StarredItem(target: $0.target, name: $0.name) }
    }

    // MARK: - The rule

    @Test func theRuleShowsTheStandingWingAlwaysAndOthersOnlyOnAllWings() {
        var choices = WingChoices()
        #expect(choices.showsStar(inWing: "w", standing: "w"))
        #expect(!choices.showsStar(inWing: "", standing: "w"), "This wing: another wing's star is not shown")
        choices.starredScope = .all
        #expect(choices.showsStar(inWing: "", standing: "w"))
        choices.outOfStarred = [""]
        #expect(!choices.showsStar(inWing: "", standing: "w"), "a wing switched out")
        #expect(choices.showsStar(inWing: "", standing: ""), "…still shows its own while she stands in it")
    }

    // MARK: - The parity cell

    /// With nothing chosen (Starred on "This wing") the read lists exactly the
    /// one-wing read's rows in every wing — the gone wing's note as Home's —
    /// and every row says the standing wing.
    @Test func onThisWingItListsExactlyTheOneWingRead() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            for standing in ["", w.field.id, w.kitchen.id] {
                let items = try read(db, standing: standing)
                let oneWing = try db.read { try Queries.starred($0, wingID: standing) }
                #expect(bare(items) == oneWing, "standing in \(standing.isEmpty ? "Home" : standing)")
                #expect(items.allSatisfy { $0.wingID == standing })
            }
            #expect(try read(db, standing: "").map(\.target)
                        == [.post(w.h1.id), .post(w.gone.id), .post(w.h2.id), .reading(w.column.id)],
                    "Home's: the gone wing's note is Home's, the column-only book last")
        }
    }

    // MARK: - All wings

    /// "All wings": every star, in her one star order (the list, then the
    /// column-only tail) wherever she stands — never regrouped by wing — each
    /// row saying its thing's effective wing.
    @Test func onAllWingsItListsEveryStarInHerOneOrder() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            try ops.setStarredScope(.all)
            let storeOrder = try db.read { try Queries.starred($0) }.map(\.target)
            #expect(storeOrder == [.post(w.h1.id), .post(w.f1.id), .post(w.k1.id), .post(w.gone.id),
                                   .reading(w.fb.id), .post(w.h2.id), .reading(w.column.id)])
            for standing in ["", w.field.id] {
                let items = try read(db, standing: standing)
                #expect(items.map(\.target) == storeOrder, "the one order, standing anywhere")
                #expect(items.map(\.wingID) == ["", w.field.id, w.kitchen.id, "", w.field.id, "", ""],
                        "each row says its thing's wing — the gone wing's is Home's")
            }
        }
    }

    /// A wing switched out of all-wings Starred is absent from the other wings'
    /// lists, and still shows its own stars while she stands in it.
    @Test func aWingSwitchedOutIsAbsentElsewhereAndKeepsItsOwnStars() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            try ops.setStarredScope(.all)
            try ops.setWingShownInAllStarred(w.kitchen.id, false)
            #expect(!(try read(db, standing: "").map(\.target).contains(.post(w.k1.id))))
            #expect(!(try read(db, standing: w.field.id).map(\.target).contains(.post(w.k1.id))))
            let inKitchen = try read(db, standing: w.kitchen.id)
            #expect(inKitchen.map(\.target).contains(.post(w.k1.id)), "its own, standing in it")
            #expect(inKitchen.count == 7, "and every other wing's, which take part")
        }
    }

    /// Home switched out takes the gone wing's stars with it (they are Home's).
    @Test func homeSwitchedOutTakesTheGoneWingsStarsWithIt() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            try ops.setStarredScope(.all)
            try ops.setWingShownInAllStarred("", false)
            #expect(try read(db, standing: w.field.id).map(\.target)
                        == [.post(w.f1.id), .post(w.k1.id), .reading(w.fb.id)])
            #expect(try read(db, standing: "").count == 7, "standing in Home: Home's, and the others'")
        }
    }

    /// A stored switch naming no live wing keeps nothing out, and a standing
    /// id naming no live wing stands for Home.
    @Test func aStaleIdIsNeverAskedAndAGoneStandingWingIsHome() throws {
        try withOperations { ops, db in
            _ = try world(ops, db)
            try db.write { db in
                try db.execute(sql: """
                    INSERT OR REPLACE INTO setting (key, value) VALUES
                        ('starred_scope', 'all'), ('wings_out_of_starred', '["a-wing-no-row-names"]')
                    """)
            }
            #expect(try read(db, standing: "").count == 7)
            try ops.setStarredScope(.wing)
            #expect(bare(try read(db, standing: "a-wing-no-row-names"))
                        == bare(try read(db, standing: "")))
        }
    }

    /// Beside the rows Starred shows, the read answers every live star in the
    /// store — the set a star door answers "is this starred?" from — whatever
    /// the choices keep out of the list: on "This wing" and with a wing
    /// switched out alike, and never a dead target's.
    @Test func theStoreWideStarSetHoldsEveryLiveStarWhateverTheListShows() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let every: Set<StarTarget> = [
                .post(w.h1.id), .post(w.f1.id), .post(w.k1.id), .post(w.gone.id),
                .reading(w.fb.id), .post(w.h2.id), .reading(w.column.id),
            ]
            func stars(standing: String) throws -> Queries.SidebarStars {
                try db.read { try Queries.sidebarStars($0, standing: standing) }
            }
            let onThisWing = try stars(standing: "")
            #expect(onThisWing.shown == (try read(db, standing: "")), "the rows are sidebarStarred's")
            #expect(!onThisWing.shown.map(\.target).contains(.post(w.f1.id)), "premise: Field's star is not shown")
            #expect(onThisWing.starred == every)
            try ops.setStarredScope(.all)
            try ops.setWingShownInAllStarred(w.kitchen.id, false)
            #expect(try stars(standing: w.field.id).starred == every)
            try ops.deleteContainer(w.k1.id)
            #expect(try stars(standing: "").starred == every.subtracting([.post(w.k1.id)]),
                    "a dead target's star is not in the set")
        }
    }

    // MARK: - P1

    /// Every SELECT `body` ran, as SQLite expanded it.
    private func capturedSelects(
        _ db: AppDatabase, _ body: (Database) throws -> Void
    ) throws -> [String] {
        try db.read { database in
            let captured = LockIsolated<[String]>([])
            let capturing = LockIsolated(true)
            database.trace(options: .statement) { event in
                guard capturing.value, case .statement(let statement) = event else { return }
                let sql = statement.expandedSQL
                captured.withValue { $0.append(sql) }
            }
            try body(database)
            capturing.setValue(false)
            return captured.value.filter {
                let head = $0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(6).uppercased()
                return head.hasPrefix("SELECT") || head.hasPrefix("WITH")
            }
        }
    }

    /// `SQLITE_STMTSTATUS_VM_STEP` summed over every SELECT `body` ran.
    private func vmSteps(_ db: AppDatabase, _ body: (Database) throws -> Void) throws -> Int {
        let statements = try capturedSelects(db, body)
        return try db.read { database in
            var total = 0
            for sql in statements {
                let statement = try database.makeStatement(sql: sql)
                _ = try Row.fetchAll(statement)
                total += Int(sqlite3_stmt_status(statement.sqliteStatement, SQLITE_STMTSTATUS_VM_STEP, 0))
            }
            return total
        }
    }

    /// `notes` notes spread over Home and two wings, the first `stars` starred
    /// (written into the one setting row directly), Starred on all wings.
    private func corpus(notes: Int, stars: Int, _ body: (AppDatabase) throws -> Void) throws {
        try withOperations { ops, db in
            let wings = [""] + [try ops.createWing(name: "A").id, try ops.createWing(name: "B").id]
            var ids: [String] = []
            for index in 0..<notes {
                ids.append(try ops.createPost(title: "n\(index)", wingId: wings[index % 3]).id)
            }
            let keys = ids.prefix(stars).map { StarTarget.post($0).key }
            let json = String(decoding: try JSONEncoder().encode(Array(keys)), as: UTF8.self)
            try db.write { database in
                try database.execute(
                    sql: "INSERT OR REPLACE INTO setting (key, value) VALUES ('starred', ?), ('starred_scope', 'all')",
                    arguments: [json])
            }
            #expect(try db.read { try Queries.sidebarStarred($0, standing: "") }.count == stars)
            try body(db)
        }
    }

    /// The read runs the same statements whatever the stars (one per kind for
    /// the wings — never one per row), seeks every starred note by its id, and
    /// its work is flat as the corpus grows tenfold under fixed stars.
    @Test func theReadCostsTheStarsInAFixedNumberOfStatements() throws {
        func measure(notes: Int, stars: Int) throws -> (statements: Int, steps: Int) {
            var result = (statements: 0, steps: 0)
            try corpus(notes: notes, stars: stars) { db in
                let selects = try capturedSelects(db) { _ = try Queries.sidebarStarred($0, standing: "") }
                result.statements = selects.count
                result.steps = try vmSteps(db) { _ = try Queries.sidebarStarred($0, standing: "") }
                let plan = try db.read { database in
                    try selects.flatMap { sql in
                        try Row.fetchAll(database, sql: "EXPLAIN QUERY PLAN \(sql)")
                            .map { ($0["detail"] as String?) ?? "" }
                    }
                }
                let containerLines = plan.filter { $0.contains("container") }
                #expect(!containerLines.isEmpty && containerLines.allSatisfy { $0.contains("(id=?)") },
                        "every starred note is sought by its id:\n\(plan.joined(separator: "\n"))")
            }
            return result
        }
        let few = try measure(notes: 90, stars: 10)
        let more = try measure(notes: 90, stars: 40)
        #expect(few.statements == more.statements,
                "\(few.statements) → \(more.statements) statements: the rows' wings are one statement per kind")
        let small = try measure(notes: 60, stars: 30)
        let large = try measure(notes: 600, stars: 30)
        print("VX-1087 sidebar star-read VM steps (30 stars): \(small.steps) → \(large.steps) at notes ×10")
        #expect(Double(large.steps) < Double(small.steps) * 1.5,
                "\(small.steps) → \(large.steps) VM steps — the corpus must not drive it (P1)")
    }
}
