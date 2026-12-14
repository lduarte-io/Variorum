//
//  SeededStoreTemplate.swift
//  VariorumTests
//
//  The seeded-store template: a recipe's seed runs FOR REAL once per test host, and every later
//  test that asks for that recipe gets a copy of the store it left. The two recipes and their
//  worlds live here, once, so the suites that use them and the equivalence pin
//  (`SeededStoreTemplateTests`) build exactly the same world.
//
//  How a copy stays a fresh seed (the pin holds each part):
//    · The first ask seeds inside its own world with its id, clock and random generators wrapped
//      in pass-through recorders: every draw still comes from the world's own generator, and its
//      value is kept. The store is then copied page for page by SQLite's online backup (GRDB's
//      public `Database.backup(to:)`) into an in-memory queue held for the host's life.
//    · A later ask checks that its store is the one the capture began from, copies the pages
//      into ITS OWN store by the same backup, then draws from its own generators exactly the
//      values the real seed drew, each one checked — so its generators stand where a fresh seed
//      leaves them, and a world that is not the recipe's fails here, by name, before the test's
//      body runs. The seed's returned value is handed back as it was.
//    · A recipe's world creates the store and hands it to the test's body only after the
//      template has returned, so nothing can read or write the store before the copy lands.
//
//  One column is not reproduced: a copy carries the capture's `sync_outbox.queued_at` stamps,
//  older than a fresh store's own by however long the host has run. SQLite's clock writes that
//  column, so no two stores ever agree on it, and nothing reads it — the comparison leaves it out
//  (`StoreImage.excluded`), and `SeededStoreTemplateTests` fails by name if product code ever
//  does more with it than declare it and insert it.
//
//  `VARIORUM_SEED_TEMPLATE=off` in the host's environment (`TEST_RUNNER_VARIORUM_SEED_TEMPLATE=off`
//  in front of xcodebuild) makes every ask run the seed for real and nothing else: a measuring and
//  diagnostic road only, never a gate's. The pin sets its own serving and ignores it.
//  (notes/plans/vx-1324/unit-4-template.md)
//

import Dependencies
import Foundation
import GRDB
import OSLog
import VariorumCore
@testable import Variorum

enum SeededStoreTemplate {

    /// How an ask is served. Worlds ask `.ambient`; the pin forces the others.
    enum Serving: Sendable, Equatable {
        /// The knob decides: a template ask, or with the knob off a real seed and nothing else.
        case ambient
        /// A real seed, never captured, never copied.
        case fresh
        /// A template ask whatever the knob says: the host's first ask captures, the rest copy.
        case served
        /// A copy of the host's template, which must exist; `shortBy` leaves that one generator
        /// a draw short (the pin's power check, and nowhere else).
        case copy(shortBy: Draw?)
    }

    enum Draw: Sendable, Equatable, CaseIterable {
        case id, clock, random
    }

    @TaskLocal static var serving: Serving = .ambient

    static let knobIsOff = ProcessInfo.processInfo.environment["VARIORUM_SEED_TEMPLATE"] == "off"

    /// A refusal of the template's: the world asking is not the recipe's, or the pin asked for a
    /// copy no capture has made.
    struct Refusal: Error, CustomStringConvertible {
        let description: String
    }

    /// One recipe's capture: the store's pages after the real seed, the store before it, every
    /// value the seed drew from each generator, and what the seed returned.
    private struct Template {
        let pages: DatabaseQueue
        let before: StoreImage
        let ids: [UUID]
        let clock: [Date]
        let random: [UInt64]
        let result: any Sendable
    }

    @MainActor private static var templates: [String: Template] = [:]

    /// How many values the host's capture of `recipe` drew from each generator; nil before any
    /// capture. The pin's premise: a generator the seed never draws from would make its
    /// one-draw-short check say nothing.
    @MainActor
    static func drawsRecorded(for recipe: String) -> [Draw: Int]? {
        templates[recipe].map { [.id: $0.ids.count, .clock: $0.clock.count, .random: $0.random.count] }
    }
    @MainActor private static var capturing: Set<String> = []
    @MainActor private static var waiters: [String: [CheckedContinuation<Void, Never>]] = [:]

    private static let log = Logger(subsystem: "io.lduarte.Variorum", category: "seed-template")

    /// Runs `seed` against `db` as the serving says. `db` must be the store the calling world
    /// created and has handed to nothing else yet, and `seed` the recipe's own seed road.
    @MainActor
    static func seed<T: Sendable>(
        _ recipe: String, store db: AppDatabase, _ seed: @MainActor () async throws -> T
    ) async throws -> T {
        var serving = Self.serving
        if serving == .ambient { serving = knobIsOff ? .fresh : .served }
        switch serving {
        case .ambient, .fresh:
            log.notice("seed template (\(recipe, privacy: .public)): seeded for real, not served")
            return try await seed()
        case .copy(let shortBy):
            guard let template = templates[recipe] else {
                throw Refusal(description: "seed template (\(recipe)): a copy was asked for before any test captured one")
            }
            return try copy(recipe, template, into: db, shortBy: shortBy)
        case .served:
            while capturing.contains(recipe) {
                await withCheckedContinuation { waiters[recipe, default: []].append($0) }
            }
            if let template = templates[recipe] {
                return try copy(recipe, template, into: db, shortBy: nil)
            }
            capturing.insert(recipe)
            defer {
                capturing.remove(recipe)
                for waiter in waiters.removeValue(forKey: recipe) ?? [] { waiter.resume() }
            }
            return try await capture(recipe, store: db, seed)
        }
    }

    // MARK: - The capture

    @MainActor
    private static func capture<T: Sendable>(
        _ recipe: String, store db: AppDatabase, _ seed: @MainActor () async throws -> T
    ) async throws -> T {
        let before = try StoreImage.of(db)
        @Dependency(\.uuid) var worldUUID
        @Dependency(\.date) var worldDate
        @Dependency(\.withRandomNumberGenerator) var worldRandom
        let uuid = worldUUID, date = worldDate, random = worldRandom
        let ids = LockIsolated<[UUID]>([])
        let clock = LockIsolated<[Date]>([])
        let draws = LockIsolated<[UInt64]>([])
        let result = try await withDependencies {
            $0.uuid = UUIDGenerator {
                let next = uuid()
                ids.withValue { $0.append(next) }
                return next
            }
            $0.date = DateGenerator {
                let now = date.now
                clock.withValue { $0.append(now) }
                return now
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(
                RecordingRandom(base: random, draws: draws))
        } operation: {
            try await seed()
        }
        let pages = try DatabaseQueue()
        try db.writeWithoutTransaction { source in
            try pages.writeWithoutTransaction { copy in try source.backup(to: copy) }
        }
        templates[recipe] = Template(
            pages: pages, before: before,
            ids: ids.value, clock: clock.value, random: draws.value, result: result)
        log.notice("seed template (\(recipe, privacy: .public)): seeded for real and captured — \(ids.value.count) ids, \(clock.value.count) clock reads, \(draws.value.count) random draws")
        return result
    }

    /// Passes every draw through to the world's own generator and keeps its value.
    private struct RecordingRandom: RandomNumberGenerator, Sendable {
        let base: WithRandomNumberGenerator
        let draws: LockIsolated<[UInt64]>

        mutating func next() -> UInt64 {
            let value = base { $0.next() }
            draws.withValue { $0.append(value) }
            return value
        }
    }

    // MARK: - The copy

    @MainActor
    private static func copy<T: Sendable>(
        _ recipe: String, _ template: Template, into db: AppDatabase, shortBy: Draw?
    ) throws -> T {
        let now = try StoreImage.of(db)
        if let difference = StoreImage.firstDifference(template.before, now) {
            throw Refusal(description: "seed template (\(recipe)): this store is not the one the capture began from — \(difference)")
        }
        try db.writeWithoutTransaction { copy in
            try template.pages.read { source in try source.backup(to: copy) }
        }
        @Dependency(\.uuid) var uuid
        @Dependency(\.date) var date
        @Dependency(\.withRandomNumberGenerator) var random
        try replay(recipe, "id", template.ids, short: shortBy == .id) { uuid() }
        try replay(recipe, "clock", template.clock, short: shortBy == .clock) { date.now }
        try replay(recipe, "random", template.random, short: shortBy == .random) {
            random { $0.next() }
        }
        guard let result = template.result as? T else {
            throw Refusal(description: "seed template (\(recipe)): the capture returned \(type(of: template.result)), this ask wants \(T.self)")
        }
        log.notice("seed template (\(recipe, privacy: .public)): copied")
        return result
    }

    /// Draws `recorded.count` values (one fewer when `short`) from the world's generator, each
    /// one checked against the value the real seed drew at that place.
    private static func replay<V: Equatable>(
        _ recipe: String, _ generator: String, _ recorded: [V], short: Bool, draw: () -> V
    ) throws {
        let count = short ? max(recorded.count - 1, 0) : recorded.count
        for index in 0..<count {
            let drawn = draw()
            guard drawn == recorded[index] else {
                throw Refusal(description: "seed template (\(recipe)): this world is not the recipe's — its \(generator) draw \(index + 1) of \(recorded.count) gave \(drawn) where the captured seed drew \(recorded[index])")
            }
        }
    }
}

// MARK: - A store, read whole

/// Everything a store holds that the template must reproduce: its schema, `user_version`, and
/// every table's rows in rowid order (a `WITHOUT ROWID` table by its full column list) — the
/// synced tables, the outbox and sync bookkeeping, the search index's own tables and the
/// local-only tables alike. A virtual table is read through its shadow tables. One column is
/// left out by name (`excluded`); its table's other columns are still read row for row.
struct StoreImage: Equatable, Sendable {
    var schema: [[String]]
    var userVersion: Int
    var tables: [String: [[DatabaseValue]]]

    /// The one column no comparison reads: the outbox's `queued_at`, which the capture trigger,
    /// a migration and two sync writes stamp with SQLite's own clock (`strftime(…, 'now')`), so
    /// two stores opened seconds apart already differ in it. Nothing in product code reads it;
    /// `SeededStoreTemplateTests.theOutboxStampIsOnlyEverDeclaredAndInserted` holds that.
    static let excluded: [String: String] = ["sync_outbox": "queued_at"]

    struct ExcludedColumnGone: Error, CustomStringConvertible {
        let description: String
    }

    static func of(_ store: AppDatabase) throws -> StoreImage {
        try store.read { db in
            let schema = try Row.fetchAll(
                db,
                sql: "SELECT type, name, tbl_name, COALESCE(sql, '') AS sql FROM sqlite_master ORDER BY type, name"
            ).map { row -> [String] in [row["type"], row["name"], row["tbl_name"], row["sql"]] }
            var tables: [String: [[DatabaseValue]]] = [:]
            for entry in schema where entry[0] == "table" && !entry[3].uppercased().hasPrefix("CREATE VIRTUAL TABLE") {
                let name = entry[1]
                let quoted = "\"" + name.replacingOccurrences(of: "\"", with: "\"\"") + "\""
                let order: String
                if entry[3].uppercased().contains("WITHOUT ROWID") {
                    let columns = try Row.fetchAll(db, sql: "PRAGMA table_info(\(quoted))").count
                    order = (1...max(columns, 1)).map(String.init).joined(separator: ", ")
                } else {
                    order = "rowid"
                }
                var columns = "*"
                if let left = excluded[name] {
                    let names = try Row.fetchAll(db, sql: "PRAGMA table_info(\(quoted))").map { row -> String in row["name"] }
                    guard names.contains(left) else {
                        throw ExcludedColumnGone(description: "StoreImage: \(name).\(left) is no longer a column — the one exclusion names nothing")
                    }
                    columns = names.filter { $0 != left }
                        .map { "\"" + $0.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
                        .joined(separator: ", ")
                }
                tables[name] = try Row.fetchAll(db, sql: "SELECT \(columns) FROM \(quoted) ORDER BY \(order)")
                    .map { Array($0.databaseValues) }
            }
            let userVersion = try Int.fetchOne(db, sql: "PRAGMA user_version") ?? 0
            return StoreImage(schema: schema, userVersion: userVersion, tables: tables)
        }
    }

    /// The first place two images differ, in words; nil when they are the same.
    static func firstDifference(_ a: StoreImage, _ b: StoreImage) -> String? {
        if a.schema != b.schema { return "the schema differs" }
        if a.userVersion != b.userVersion { return "user_version \(a.userVersion) against \(b.userVersion)" }
        if Set(a.tables.keys) != Set(b.tables.keys) { return "the tables differ" }
        for name in a.tables.keys.sorted() {
            let rowsA = a.tables[name] ?? [], rowsB = b.tables[name] ?? []
            if rowsA.count != rowsB.count { return "table \(name): \(rowsA.count) rows against \(rowsB.count)" }
            for (index, (rowA, rowB)) in zip(rowsA, rowsB).enumerated() where rowA != rowB {
                return "table \(name), row \(index + 1): \(rowA) against \(rowB)"
            }
        }
        return nil
    }
}

// MARK: - Recipe W: the Welcome arrangement's world, the installed base's books seeded

extension SeededStoreTemplate {
    static let welcomeRecipe = "welcome-library"

    /// The Welcome arrangement's world: an in-memory store, incrementing ids, a clock that ticks
    /// one second a read, the fractional index's jitter seeded, and a session whose seeded-book
    /// marks are injected — a headless run never reads or writes the test host's defaults (the
    /// test host IS the dev app).
    @MainActor
    static func withWelcomeWorld<T>(
        _ body: @MainActor (AppSession, AppDatabase) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1886))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            session.seededBookMarkIsSet = { _ in false }
            session.markSeededBook = { _ in }
            return try await body(session, db)
        }
    }

    /// A launch's seeds, marks injected; returns the LAUNCH BOOK's outcome, which the launch's
    /// Welcome decision reads. The default is every book of `Book.all` with the launch set FIRST:
    /// the Prince seeds a fresh store only (R-633-16), so in `Book.all`'s own order it would
    /// decline the store Sherlock had just filled; this order builds a store born fresh with the
    /// Prince that also holds the installed base's books.
    @MainActor
    @discardableResult
    static func launchSeeds(
        _ session: AppSession,
        books: [SampleLibrarySeeder.Book] = SampleLibrarySeeder.Book.launchSet
            + SampleLibrarySeeder.Book.all.filter { !SampleLibrarySeeder.Book.launchSet.contains($0) }
    ) async -> SampleLibrarySeeder.Outcome {
        var birth: SampleLibrarySeeder.Outcome = .alreadySeeded
        for book in books {
            let outcome = await SampleLibrarySeeder.seedIfNeeded(
                session: session, book: book, loadMark: { false }, saveMark: { _ in })
            if book == SampleLibrarySeeder.Book.launchBook { birth = outcome }
        }
        _ = await StarredGatheringSeeder.seedIfNeeded(
            session: session, loadMark: { false }, saveMark: { _ in })
        return birth
    }

    /// Recipe W: the Welcome world with `launchSeeds`' default books seeded through the template
    /// before the body is handed the store; `birth` is the launch book's outcome.
    @MainActor
    static func withWelcomeLibraryWorld<T>(
        _ body: @MainActor (AppSession, AppDatabase, _ birth: SampleLibrarySeeder.Outcome) async throws -> T
    ) async throws -> T {
        try await withWelcomeWorld { session, db in
            let birth = try await seed(welcomeRecipe, store: db) { await launchSeeds(session) }
            return try await body(session, db, birth)
        }
    }
}

// MARK: - Recipe S: Sherlock alone

extension SeededStoreTemplate {
    static let sherlockRecipe = "sherlock"

    /// Recipe S: an in-memory store, incrementing ids, a clock that ticks one second a read, the
    /// jitter seeded, and *The Adventures of Sherlock Holmes* seeded (its mark a local the world
    /// never reads again) through the template before the body is handed the store.
    @MainActor
    static func withSherlockWorld<T>(
        _ body: @MainActor (AppSession, AppDatabase) async throws -> T
    ) async throws -> T {
        try await withSherlockWorldSeeded { session, db, _ in try await body(session, db) }
    }

    /// Recipe S, with the seed's outcome — the pin compares it.
    @MainActor
    static func withSherlockWorldSeeded<T>(
        _ body: @MainActor (AppSession, AppDatabase, SampleLibrarySeeder.Outcome) async throws -> T
    ) async throws -> T {
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        return try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1661))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let mark = LockIsolated(false)
            let outcome = try await seed(sherlockRecipe, store: db) {
                await SampleLibrarySeeder.seedIfNeeded(
                    session: session,
                    loadMark: { mark.value },
                    saveMark: { flag in mark.setValue(flag) })
            }
            return try await body(session, db, outcome)
        }
    }
}
