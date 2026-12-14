//
//  SeededStoreTemplateTests.swift
//  VariorumTests
//
//  The seeded-store template's equivalence, pinned per recipe: a copy of the host's template is
//  a fresh seed of the same world — every table row for row, the search index read through a
//  match, the seed's answer, and the next id, clock read and random draw of each world's
//  generators — every column but the one `StoreImage.excluded` names, whose reason is pinned here
//  too (nothing in product code reads it). The comparison's power is pinned beside it (one changed
//  row, one outbox row removed, each generator left a draw short), as are the template's own
//  refusals, and the rule that the seeder's own pins never take a copy.
//  (notes/plans/vx-1324/unit-4-template.md)
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

/// What a recipe's world holds once its seed is done: the store, the seed's answer, and the next
/// value each of the world's generators gives.
private struct AfterTheSeed {
    let store: AppDatabase
    let outcome: SampleLibrarySeeder.Outcome
    let next: NextDraws
}

private struct NextDraws: Equatable {
    let id: UUID
    let clock: Date
    let random: UInt64

    /// Read inside a world: one draw from each of its generators.
    static func draw() -> NextDraws {
        @Dependency(\.uuid) var uuid
        @Dependency(\.date) var date
        @Dependency(\.withRandomNumberGenerator) var random
        return NextDraws(id: uuid(), clock: date.now, random: random { $0.next() })
    }
}

private enum Recipe: String, CaseIterable {
    case welcome, sherlock

    var name: String {
        switch self {
        case .welcome: SeededStoreTemplate.welcomeRecipe
        case .sherlock: SeededStoreTemplate.sherlockRecipe
        }
    }
}

/// The recipe's own world, served as `serving` says; `act` runs on the store after the seed and
/// before the reading.
@MainActor
private func afterTheSeed(
    _ recipe: Recipe, serving: SeededStoreTemplate.Serving,
    then act: @MainActor (AppDatabase) throws -> Void = { _ in }
) async throws -> AfterTheSeed {
    try await SeededStoreTemplate.$serving.withValue(serving) {
        switch recipe {
        case .welcome:
            try await SeededStoreTemplate.withWelcomeLibraryWorld { _, db, birth in
                try act(db)
                return AfterTheSeed(store: db, outcome: birth, next: .draw())
            }
        case .sherlock:
            try await SeededStoreTemplate.withSherlockWorldSeeded { _, db, outcome in
                try act(db)
                return AfterTheSeed(store: db, outcome: outcome, next: .draw())
            }
        }
    }
}

/// The full-text index, read through `search_fts` itself rather than its shadow tables.
private func matches(_ store: AppDatabase, _ term: String) throws -> [Int64] {
    try store.read { db in
        try Int64.fetchAll(
            db, sql: "SELECT rowid FROM search_fts WHERE search_fts MATCH ? ORDER BY rowid",
            arguments: [term])
    }
}

@MainActor
@Suite("The seeded-store template — a copy is a fresh seed, row for row", .serialized)
struct SeededStoreTemplateTests {

    @Test func aWelcomeLibraryCopyIsAFreshSeed() async throws {
        try await Self.aCopyIsAFreshSeed(.welcome)
    }

    @Test func aSherlockCopyIsAFreshSeed() async throws {
        try await Self.aCopyIsAFreshSeed(.sherlock)
    }

    /// A FRESH seed against a COPY of the host's template — the template captured by whichever
    /// test asked first (here, if none has), never from the fresh world — so the comparison
    /// holds the seed's determinism and the copy's fidelity together.
    private static func aCopyIsAFreshSeed(_ recipe: Recipe) async throws {
        _ = try await afterTheSeed(recipe, serving: .served)
        let drawn = try #require(SeededStoreTemplate.drawsRecorded(for: recipe.name),
                                 "premise: the host holds a capture of \(recipe.name)")
        for draw in SeededStoreTemplate.Draw.allCases {
            #expect((drawn[draw] ?? 0) > 0,
                    "premise: the seed draws from the \(draw) generator, so its short check means something")
        }

        let fresh = try await afterTheSeed(recipe, serving: .fresh)
        let copy = try await afterTheSeed(recipe, serving: .copy(shortBy: nil))
        let freshImage = try StoreImage.of(fresh.store)
        #expect(!(freshImage.tables["reading"] ?? []).isEmpty, "premise: the fresh seed wrote its books")
        let difference = StoreImage.firstDifference(freshImage, try StoreImage.of(copy.store))
        #expect(difference == nil, "the copy is the fresh seed, row for row: \(difference ?? "")")
        #expect(copy.outcome == fresh.outcome, "the seed's answer comes back as it was")
        #expect(copy.next == fresh.next,
                "the next id, clock read and random draw are a fresh seed's: \(copy.next) against \(fresh.next)")
        let found = try matches(fresh.store, "holmes")
        #expect(!found.isEmpty, "premise: the fresh index finds Sherlock")
        #expect(try matches(copy.store, "holmes") == found, "the copied index answers a match the same")

        // The comparison's power: one changed row is caught, by its table.
        let changed = try await afterTheSeed(recipe, serving: .copy(shortBy: nil)) { db in
            try db.write { db in
                try db.execute(sql: """
                    UPDATE reading SET name = name || ' changed'
                    WHERE rowid = (SELECT min(rowid) FROM reading)
                    """)
            }
        }
        let caught = StoreImage.firstDifference(freshImage, try StoreImage.of(changed.store))
        #expect(caught?.hasPrefix("table reading") == true,
                "one changed row is named by its table: \(caught ?? "nothing caught")")

        // …and leaving the outbox's stamp out does not blind the outbox: a row removed is caught.
        let removed = try await afterTheSeed(recipe, serving: .copy(shortBy: nil)) { db in
            try db.write { db in
                try db.execute(sql: "DELETE FROM sync_outbox WHERE rowid = (SELECT min(rowid) FROM sync_outbox)")
            }
        }
        let missing = StoreImage.firstDifference(freshImage, try StoreImage.of(removed.store))
        #expect(missing?.hasPrefix("table sync_outbox") == true,
                "one outbox row removed is named by its table: \(missing ?? "nothing caught")")

        // …and each generator left one draw short is caught at its next draw.
        for draw in SeededStoreTemplate.Draw.allCases {
            let short = try await afterTheSeed(recipe, serving: .copy(shortBy: draw))
            #expect((short.next.id != fresh.next.id) == (draw == .id),
                    "the id generator: \(draw) short gives \(short.next.id) against \(fresh.next.id)")
            #expect((short.next.clock != fresh.next.clock) == (draw == .clock),
                    "the clock: \(draw) short gives \(short.next.clock) against \(fresh.next.clock)")
            #expect((short.next.random != fresh.next.random) == (draw == .random),
                    "the random generator: \(draw) short gives \(short.next.random) against \(fresh.next.random)")
        }
    }

    /// A world whose generators are not the recipe's is refused at the template, naming the
    /// first draw that differs — here only the jitter's seed differs, so every id and clock read
    /// replays and the first random draw is the one named.
    @Test func aWorldThatIsNotTheRecipesIsRefusedAtItsFirstDifferentDraw() async throws {
        _ = try await afterTheSeed(.sherlock, serving: .served)
        let db = try AppDatabase.inMemory()
        let start = Date(timeIntervalSince1970: 1_782_950_400)
        let tick = LockIsolated(0)
        await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = DateGenerator {
                let seconds = tick.withValue { value -> Int in
                    defer { value += 1 }
                    return value
                }
                return start.addingTimeInterval(Double(seconds))
            }
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1662))
        } operation: { @MainActor in
            let refusal = await #expect(throws: SeededStoreTemplate.Refusal.self) {
                try await SeededStoreTemplate.$serving.withValue(.copy(shortBy: nil)) {
                    try await SeededStoreTemplate.seed(SeededStoreTemplate.sherlockRecipe, store: db) {
                        SampleLibrarySeeder.Outcome.alreadySeeded
                    }
                }
            }
            #expect(refusal?.description.contains("random draw 1 of") == true,
                    "named at the first draw that differs: \(refusal?.description ?? "no refusal")")
        }
    }

    /// A store something has already written to is not the one the capture began from: refused,
    /// and nothing is copied over it.
    @Test func aStoreThatIsNotTheCapturesStartIsRefused() async throws {
        _ = try await afterTheSeed(.sherlock, serving: .served)
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_950_400))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1661))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            _ = try session.operations.createPost(title: "hers")
            let refusal = await #expect(throws: SeededStoreTemplate.Refusal.self) {
                try await SeededStoreTemplate.$serving.withValue(.copy(shortBy: nil)) {
                    try await SeededStoreTemplate.seed(SeededStoreTemplate.sherlockRecipe, store: db) {
                        SampleLibrarySeeder.Outcome.alreadySeeded
                    }
                }
            }
            #expect(refusal?.description.contains("not the one the capture began from") == true,
                    "\(refusal?.description ?? "no refusal")")
            let books = try await db.read { try Queries.readings($0).count }
            #expect(books == 0, "nothing was copied over her store")
        }
    }

    // MARK: - Why the outbox's stamp may be left out

    /// Product code, where a reader of `queued_at` would live.
    static let productFolders = ["../../../Sources", "../Variorum", "../Shared", "../VariorumMobile"]

    /// What product code does with the outbox's stamp: lines that declare it, insert it, or
    /// mention it in a comment are its three allowed uses; every other line naming it (a
    /// select, an order, a comparison, a Swift `queuedAt`) is a use the exclusion must be
    /// re-judged against.
    struct StampUses {
        var declarations = 0, inserts = 0, comments = 0
        var others: [String] = []
    }

    static func stampUses(in files: [(String, String)]) -> StampUses {
        var uses = StampUses()
        for (file, text) in files {
            for (index, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated()
            where line.contains("queued_at") || line.contains("queuedAt") {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.hasPrefix("//") {
                    uses.comments += 1
                } else if trimmed.wholeMatch(of: /queued_at\s+TEXT NOT NULL,?/) != nil {
                    uses.declarations += 1
                } else if trimmed.wholeMatch(of: /INSERT (OR REPLACE )?INTO sync_outbox \(table_name, row_id, queued_at\)/) != nil {
                    uses.inserts += 1
                } else {
                    uses.others.append("\(file):\(index + 1): \(trimmed)")
                }
            }
        }
        return uses
    }

    @Test func theOutboxStampIsOnlyEverDeclaredAndInserted() throws {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        var files: [(String, String)] = []
        for folder in Self.productFolders {
            let url = tests.appendingPathComponent(folder).standardizedFileURL
            let found = LeftWindowsCoverage.sources(in: url, skipping: [])
            #expect(!found.isEmpty, "premise: the scan reads \(url.path)")
            files += found.map { ("\(folder)/\($0.0)", $0.1) }
        }
        let uses = Self.stampUses(in: files)
        print("outbox stamp: \(files.count) product files, \(uses.declarations) declarations, \(uses.inserts) inserts, \(uses.comments) comment lines")
        #expect(uses.declarations > 0 && uses.inserts > 0, "premise: the scan finds the column's declarations and inserts")
        #expect(uses.others.isEmpty, """
            product code does more with sync_outbox.queued_at than declare and insert it — \
            SeededStoreTemplate's comparison leaves that column out (StoreImage.excluded) only because \
            nothing reads it; re-judge that exclusion before this lands: \(uses.others.joined(separator: "; "))
            """)

        // The scan's own rules, on small sources.
        let allowed = Self.stampUses(in: [("A.swift", """
            /// `queued_at` is SQLite's clock.
                      queued_at  TEXT NOT NULL,
                    INSERT OR REPLACE INTO sync_outbox (table_name, row_id, queued_at)
            """)])
        #expect(allowed.others.isEmpty && allowed.declarations == 1 && allowed.inserts == 1 && allowed.comments == 1)
        for read in [
            "SELECT table_name, row_id, queued_at FROM sync_outbox",
            "SELECT row_id FROM sync_outbox ORDER BY queued_at",
            "let stamp = row.queuedAt",
            "INSERT INTO sync_outbox (table_name, row_id, queued_at) SELECT a, b, queued_at FROM old",
        ] {
            #expect(Self.stampUses(in: [("B.swift", read)]).others.count == 1, "a use is caught: \(read)")
        }
    }

    // MARK: - The seeder's own pins seed for real

    /// The files whose tests pin the seeder, the launch's furniture, the restore and latch roads
    /// and the fresh-store rule: there the seed IS the claim, so none may take a copy.
    static let seederPins = [
        "SampleLibraryTests.swift", "JekyllTakemaniaSeedTests.swift", "PrinceSeedTests.swift",
        "PrinceFreshStoreTests.swift", "LaunchFurnitureTests.swift", "LaunchSeedTombstoneTests.swift",
        "EncryptionBookDoorTests.swift", "JournalSegmentationClearingTests.swift",
    ]

    /// Whether the code of a source (comments and string literals blanked) names the template.
    static func namesTheTemplate(_ source: String) -> Bool {
        String(decoding: LeftWindowsCoverage.code(source), as: UTF8.self).contains("SeededStoreTemplate")
    }

    @Test func noSeederPinNamesTheTemplate() throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        for file in Self.seederPins {
            let source = try String(contentsOf: folder.appendingPathComponent(file), encoding: .utf8)
            #expect(source.contains("@Test"), "premise: \(file) is read from the target's sources")
            #expect(!Self.namesTheTemplate(source),
                    "\(file) holds the seeder's own pins: its seeds are its claims and must stay real — it may not name SeededStoreTemplate")
        }
        // The scan's own rule, on small sources: code that names it is caught, words that only
        // mention it are not.
        #expect(Self.namesTheTemplate("let world = SeededStoreTemplate.withSherlockWorld"))
        #expect(!Self.namesTheTemplate("// SeededStoreTemplate, said in a comment\nlet s = \"SeededStoreTemplate\""))
    }
}
