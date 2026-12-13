import Dependencies
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore

// VX-1041 — THE ALL WINGS LIBRARY's reads (R-1036-22, R-1036-36, R-1036-13;
// `notes/plans/vx-1086-execution-plan.md` §3 P-1086-A-6, §9 BATCH 3). The
// Library's listing, its pages, the catalog, the Timeline and the search
// family read a SPAN of wings (`WingSpan.allWings` — the wings taking part);
// a span holding Home carries the dangling rule; each row says its wing on
// that span; and the one-wing forms answer as they always did (every shipped
// pin runs unmodified beside these). These are FEATURE pins — a new scope,
// no red-on-old to show.

private func question(_ text: String) -> SearchQuery {
    SearchQueryParser.parse(text, typeAhead: true, locale: Locale(identifier: "en_US"))
}

@Suite("VX-1041 — the All Wings Library's reads over the wings taking part")
struct AllWingsLibraryReadsTests {
    /// Home, Studio and Attic (Attic switched out of all wings, so the span
    /// is Home + Studio), and a wing whose row is gone (its note reads as
    /// Home's). Every note says "ferry"; each live wing has a book, and each a
    /// `classics` tag of its own worn by one note.
    private struct World {
        let studio: String, attic: String
        let h1: String, h2: String, s1: String, s2: String, a1: String, g1: String
        let homeBook: String, studioBook: String, atticBook: String
        var span: WingSpan { .allWings(["", studio]) }
    }

    private func world(_ ops: Operations, _ db: AppDatabase) throws -> World {
        let studio = try ops.createWing(name: "Studio").id
        let attic = try ops.createWing(name: "Attic").id
        let gone = try ops.createWing(name: "Gone").id
        func note(_ title: String, _ wing: String, tag: VariorumCore.Tag? = nil) throws -> String {
            let post = try ops.createPost(title: title, wingId: wing)
            _ = try ops.newBlock(in: post.id, text: "\(title) took the ferry at dawn")
            if let tag { _ = try ops.applyTag(tag.id, toPost: post.id) }
            return post.id
        }
        let homeClassics = try ops.createTag(name: "classics")
        let studioClassics = try ops.createTag(name: "classics", wingID: studio)
        let atticClassics = try ops.createTag(name: "classics", wingID: attic)
        let world = World(
            studio: studio, attic: attic,
            h1: try note("h1", "", tag: homeClassics), h2: try note("h2", ""),
            s1: try note("s1", studio, tag: studioClassics), s2: try note("s2", studio),
            a1: try note("a1", attic, tag: atticClassics), g1: try note("g1", gone),
            homeBook: try ops.createReading(
                name: "home book", kind: .book, autoTagIDs: [homeClassics.id]).id,
            studioBook: try ops.createReading(
                name: "studio book", kind: .book, wingId: studio, autoTagIDs: [studioClassics.id]).id,
            atticBook: try ops.createReading(
                name: "attic book", kind: .book, wingId: attic, autoTagIDs: [atticClassics.id]).id)
        try db.write { db in
            try db.execute(
                sql: "UPDATE wing SET deleted_at = '2026-06-30T00:00:00.000Z' WHERE id = ?", arguments: [gone])
        }
        return world
    }

    private func wings(_ w: World) -> [String: String] {
        [w.h1: "", w.h2: "", w.s1: w.studio, w.s2: w.studio, w.a1: w.attic, w.g1: ""]
    }

    // MARK: - The one fragment

    /// A one-wing span is the shipped fragment byte for byte; the All Wings
    /// Library's span ORs each wing's arm (Home's carrying the dangling
    /// rule); an empty span matches nothing.
    @Test func theSpansFragmentIsEachWingsArm() {
        for wing in ["", "w1"] {
            let shipped = Queries.wingScope(column: "c.wing_id", wingID: wing)
            for span in [WingSpan.one(wing), .allWings([wing])] {
                let read = Queries.wingScope(column: "c.wing_id", span: span)
                #expect(read.sql == shipped.sql)
                #expect(read.arguments.map { $0 as? String } == shipped.arguments.map { $0 as? String })
            }
        }
        let both = Queries.wingScope(column: "c.wing_id", span: .allWings(["w2", "", "w1", "w1"]))
        #expect(both.sql == "(c.wing_id IN (?, ?) OR c.wing_id = '' OR c.wing_id NOT IN \(Queries.liveWingIDsSQL))")
        #expect(both.arguments.map { $0 as? String } == ["w1", "w2"])
        let noHome = Queries.wingScope(column: "c.wing_id", span: .allWings(["w1", "w2"]))
        #expect(noHome.sql == "(c.wing_id IN (?, ?))")
        #expect(Queries.wingScope(column: "c.wing_id", span: .allWings([])).sql == "0")
        #expect(WingSpan.allWings(["w1"]).isAllWings && !WingSpan.one("w1").isAllWings)
    }

    /// The wings taking part are her order less the ones switched out
    /// (R-1036-36), Home included unless she switched it out.
    @Test func theWingsTakingPartAreHerOrderLessTheOnesSwitchedOut() {
        var choices = WingChoices()
        choices.outOfAll = ["a"]
        #expect(WingSpan.takingPart(orderedWingIDs: ["b", "", "a", "c"], choices: choices) == ["b", "", "c"])
        choices.outOfAll = [""]
        #expect(WingSpan.takingPart(orderedWingIDs: ["", "b"], choices: choices) == ["b"])
    }

    /// The store's own span (the Library's faces read it inside the listing's
    /// transaction): Home and the live wings, less the ones switched out; a
    /// gone wing is no member (its rows are Home's); switching back in widens
    /// it at the next read.
    @Test func theStoresSpanIsTheLiveWingsLessTheOnesSwitchedOut() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            #expect(try db.read { try Queries.allWingsSpan($0) } == .allWings(["", w.studio, w.attic]))
            try ops.setWingTakesPartInAll(w.attic, false)
            #expect(try db.read { try Queries.allWingsSpan($0) } == w.span)
            try ops.setWingTakesPartInAll("", false)
            #expect(try db.read { try Queries.allWingsSpan($0) } == .allWings([w.studio]))
            try ops.setWingTakesPartInAll(w.attic, true)
            #expect(try db.read { try Queries.allWingsSpan($0) }.wingIDs == [w.attic, w.studio].sorted())
        }
    }

    // MARK: - The listing

    /// Walking the notes' pages over the span lists every note of the wings
    /// taking part once — the gone wing's as Home's, never Attic's — in the
    /// catalog's own uncapped order, each saying its wing; a one-wing page's
    /// rows say none.
    @Test func theListingPagesEveryWingTakingPart() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            for sort in [Queries.LibrarySort.lastTouched, .createdAt, .title] {
                var cursor: Queries.CatalogCursor?
                var hits: [Queries.CatalogHit] = []
                repeat {
                    let page = try db.read {
                        try Queries.catalogNotesPage(
                            $0, query: "", sort: sort, after: cursor, limit: 2, wings: w.span)
                    }
                    hits += page.hits
                    cursor = page.next
                } while cursor != nil
                let uncapped = try db.read {
                    try Queries.searchCatalog($0, query: "", limitPerKind: nil, sort: sort, wings: w.span)
                        .filter { $0.kind == .post }
                }
                #expect(Set(hits.map(\.id)) == [w.h1, w.h2, w.s1, w.s2, w.g1], "\(sort)")
                #expect(hits.map(\.id) == uncapped.map(\.id), "\(sort): the pages are the catalog's order")
                for hit in hits + uncapped { #expect(hit.wingID == wings(w)[hit.id], "\(sort) \(hit.title)") }
            }
            let noHome = try db.read {
                try Queries.catalogNotesPage($0, query: "", limit: 50, wings: .allWings([w.studio, w.attic]))
            }
            #expect(Set(noHome.hits.map(\.id)) == [w.s1, w.s2, w.a1], "no Home: the gone wing's note is Home's")
            let oneWing = try db.read { try Queries.catalogNotesPage($0, query: "", limit: 50, wingID: "") }
            #expect(Set(oneWing.hits.map(\.id)) == [w.h1, w.h2, w.g1])
            #expect(oneWing.hits.allSatisfy { $0.wingID == nil }, "a one-wing row says nothing new")
        }
    }

    /// The books and the catalog read the span, each book saying its wing;
    /// the palette's catalog over the span names notes and books of every
    /// wing taking part.
    @Test func theBooksAndTheCatalogSayTheirWing() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let books = try db.read { try Queries.catalogBooks($0, query: "", limit: nil, wings: w.span) }
            #expect(Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0.wingID) })
                    == [w.homeBook: "", w.studioBook: w.studio])
            let named = try db.read { try Queries.catalogBookHits($0, ids: [w.atticBook, w.homeBook], saysWing: true) }
            #expect(named.map(\.wingID) == [w.attic, ""])
            #expect(try db.read { try Queries.catalogBookHits($0, ids: [w.homeBook]) }.map(\.wingID) == [nil])
            let palette = try db.read { try Queries.searchCatalog($0, query: "1", wings: w.span) }
            #expect(Set(palette.filter { $0.kind == .post }.map(\.id)) == [w.h1, w.s1, w.g1])
            #expect(palette.allSatisfy { $0.wingID != nil })
            let oneWing = try db.read { try Queries.searchCatalog($0, query: "", wingID: w.studio) }
            #expect(oneWing.allSatisfy { $0.wingID == nil })
        }
    }

    /// The Timeline's lenses read the span, each row saying its wing.
    @Test func theTimelineListsTheSpan() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let page = try db.read { try Queries.timelinePage($0, order: .lastTouched, wings: w.span) }
            #expect(Set(page.map(\.postID)) == [w.h1, w.h2, w.s1, w.s2, w.g1])
            for item in page { #expect(item.wingID == wings(w)[item.postID]) }
            let listing = try db.read { try Queries.library($0, limit: 50, wings: w.span) }
            #expect(Set(listing.map(\.postID)) == [w.h1, w.h2, w.s1, w.s2, w.g1])
            for item in listing { #expect(item.wingID == wings(w)[item.postID]) }
            #expect(try db.read { try Queries.library($0, wingID: w.studio) }.allSatisfy { $0.wingID == nil })
        }
    }

    // MARK: - Search

    /// A typed search over the span answers from every wing taking part — the
    /// groups, their heads saying their wing, the band's counts, the passages
    /// — and nothing from a wing switched out.
    @Test func theSearchAnswersEveryWingTakingPart() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let scope = SearchScope(wings: w.span)
            let page = try db.read { try Queries.searchGroups($0, query: question("ferry "), scope: scope) }
            #expect(Set(page.groups.map(\.homeID)) == [w.h1, w.h2, w.s1, w.s2, w.g1])
            for group in page.groups { #expect(group.note?.wingID == wings(w)[group.homeID]) }
            let counts = try db.read { try Queries.searchCounts($0, query: question("ferry "), scope: scope) }
            #expect(counts?.living.notes == 5)
            let passages = try db.read { try Queries.searchPassages($0, query: question("ferry "), scope: scope) }
            #expect(Set(passages.passages.compactMap(\.noteID)) == [w.h1, w.h2, w.s1, w.s2, w.g1])
            let oneWing = try db.read {
                try Queries.searchGroups($0, query: question("ferry "), scope: SearchScope(wingID: w.studio))
            }
            #expect(Set(oneWing.groups.map(\.homeID)) == [w.s1, w.s2])
            #expect(oneWing.groups.allSatisfy { $0.note?.wingID == nil })
        }
    }

    /// `#tag` over the span names that path in every wing taking part
    /// (R-1036-13) — the listing's narrowing, the typed search, the books it
    /// flows into — never a wing switched out; a word naming the path is
    /// offered once, not once per wing.
    @Test func aTagNamesItsPathInEveryWingTakingPart() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let narrowed = try db.read {
                try Queries.catalogNotesPage(
                    $0, query: "", limit: 50, narrowing: question("#classics"), wings: w.span)
            }
            #expect(Set(narrowed.hits.map(\.id)) == [w.h1, w.s1])
            #expect(narrowed.hits.allSatisfy { $0.wingID == wings(w)[$0.id] })
            let scope = SearchScope(wings: w.span)
            let typed = try db.read {
                try Queries.searchGroups($0, query: question("ferry #classics"), scope: scope)
            }
            #expect(Set(typed.groups.map(\.homeID)) == [w.h1, w.s1])
            let associated = try db.read {
                try Queries.searchTagAssociations($0, query: question("#classics"), scope: scope)
            }
            #expect(Set(associated.map(\.readingID)) == [w.homeBook, w.studioBook])
            let counts = try db.read { try Queries.searchCounts($0, query: question("#classics"), scope: scope) }
            #expect(counts?.living.notes == 2 && counts?.living.books == 2)
            let offers = try db.read { try Queries.searchTagOffers($0, query: question("classics "), scope: scope) }
            #expect(offers.map(\.path) == ["classics"], "one offer per path")
            let homeOnly = try db.read {
                try Queries.catalogNotesPage($0, query: "", limit: 50, wingID: "", narrowing: question("#classics"))
            }
            #expect(homeOnly.hits.map(\.id) == [w.h1], "the one-wing narrowing is unchanged")
        }
    }

    /// The Blocks scope's tagged blocks read the span too; a block says its
    /// home note's wing.
    @Test func theTaggedBlocksReadTheSpan() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            let homeTag = try ops.createTag(name: "line")
            let studioTag = try ops.createTag(name: "line", wingID: w.studio)
            let homeBlock = try ops.newBlock(in: w.h2, text: "a tagged home line")
            let studioBlock = try ops.newBlock(in: w.s2, text: "a tagged studio line")
            _ = try ops.applyTag(homeTag.id, toBlock: homeBlock.block.id)
            _ = try ops.applyTag(studioTag.id, toBlock: studioBlock.block.id)
            let blocks = try db.read {
                try Queries.catalogTaggedBlocks($0, narrowing: question("#line"), wings: w.span)
            }
            #expect(Dictionary(uniqueKeysWithValues: blocks.map { ($0.id, $0.wingID) })
                    == [homeBlock.block.id: "", studioBlock.block.id: w.studio])
        }
    }
}

// MARK: - P1: the All Wings Library's cost shape

@Suite("VX-1041 — P1: the All Wings Library's reads keep the Library's cost shape", .serialized)
struct AllWingsLibraryP1Tests {
    /// `notes` notes round-robin over Home, w1 and w2 (live wing rows), ten
    /// of them never touched (held fixed — the edited sort's second arm),
    /// every one placed with one take. Raw rows, the outbox suppressed (a
    /// bench bed); the capture triggers live.
    private func corpus(notes: Int, probe: Bool = false) throws -> AppDatabase {
        let db = try AppDatabase.inMemory()
        try db.write { db in
            try db.execute(sql: "INSERT INTO _sync_applying VALUES (1)")
            try db.execute(sql: "PRAGMA defer_foreign_keys = ON")
            let now = "2026-10-06T00:00:00.000Z"
            for (i, wing) in ["w1", "w2"].enumerated() {
                try db.execute(
                    sql: "INSERT INTO wing (id, name, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
                    arguments: [wing, wing, "a\(i)", now, now])
            }
            let note = try db.makeStatement(sql: """
                INSERT INTO container (id, kind, title, wing_id, created_at, updated_at, last_touched_at)
                VALUES (?, 'post', ?, ?, ?, ?, ?)
                """)
            let block = try db.makeStatement(sql: """
                INSERT INTO block (id, default_variant_id, created_at, updated_at) VALUES (?, ?, ?, ?)
                """)
            let take = try db.makeStatement(sql: """
                INSERT INTO variant (id, block_id, working_text, fan_position, created_at, updated_at)
                VALUES (?, ?, ?, 'a0', ?, ?)
                """)
            let place = try db.makeStatement(sql: """
                INSERT INTO container_block (id, container_id, block_id, position, chosen_variant_id, created_at, updated_at)
                VALUES (?, ?, ?, 'a0', ?, ?, ?)
                """)
            for n in 0..<notes {
                let id = String(format: "n%06d", n)
                let wing = ["", "w1", "w2"][n % 3]
                let touched: String? = n < 10 ? nil : String(format: "2026-10-%02dT%02d:%02d:00.000Z",
                                                            1 + n % 28, n % 24, n % 60)
                try note.execute(arguments: [id, "note \(n)", wing, now, now, touched])
                let blockID = id + "-b"
                let words = probe && n < 6 ? "the quokkaprobe zanzibar" : "the plain words \(n)"
                try block.execute(arguments: [blockID, blockID + "-v", now, now])
                try take.execute(arguments: [blockID + "-v", blockID, words, now, now])
                try place.execute(arguments: [blockID + "-p", id, blockID, blockID + "-v", now, now])
            }
            try db.execute(sql: "DELETE FROM _sync_applying")
        }
        return db
    }

    /// The All Wings Library's first page under the edited sort, its VM
    /// steps — w2 switched out, so the page walks past a third of the rows.
    private func pageSteps(_ db: AppDatabase) throws -> Int {
        try db.read { database in
            let span = WingSpan.allWings(["", "w1"])
            let scope = Queries.wingScope(column: "wing_id", span: span)
            let sql = Queries.catalogNotesPageSQL(
                sort: .lastTouched, direction: .desc, hasCursor: false, wingScope: scope.sql, saysWing: true)
            let statement = try database.makeStatement(sql: sql)
            let arm: [(any DatabaseValueConvertible)?] = ["", "%%", "%%"] + scope.arguments + [81]
            try statement.setArguments(StatementArguments(arm + arm + [81]))
            let rows = try Row.fetchAll(statement)
            #expect(rows.count == 81 && rows.allSatisfy { ($0["wing"] as String) != "w2" })
            return Int(sqlite3_stmt_status(statement.sqliteStatement, SQLITE_STMTSTATUS_VM_STEP, 0))
        }
    }

    /// An all-wings listing page is flat in the corpus (the paging pin's own
    /// shape, `LibraryPagingTests.theEditedSortsPageWorkIsFlatInTheCorpus`):
    /// quadrupling the notes leaves the page's work where it was.
    @Test func anAllWingsPageIsFlatInTheCorpus() throws {
        let small = try pageSteps(try corpus(notes: 300))
        let large = try pageSteps(try corpus(notes: 1_200))
        print("[VX-1041-P1] all-wings page (edited, 80 rows, one wing of three out): "
              + "\(small) steps at 300 notes · \(large) at 1,200")
        #expect(Double(large) <= Double(small) * 1.5, "\(small) → \(large)")
    }

    private func pageRequests(_ db: Database, reset: Bool) -> Int {
        var hit: Int32 = 0, miss: Int32 = 0, high: Int32 = 0
        sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_HIT, &hit, &high, reset ? 1 : 0)
        sqlite3_db_status(db.sqliteConnection, SQLITE_DBSTATUS_CACHE_MISS, &miss, &high, reset ? 1 : 0)
        return Int(hit) + Int(miss)
    }

    /// An all-wings search scales with its matches (`SearchP1Tests`' shape):
    /// the same six probe notes (two in each wing, w2's out of the span)
    /// cost the same pages in a 5× corpus.
    @Test func anAllWingsSearchTracksItsMatches() throws {
        func cost(_ db: AppDatabase) throws -> (groups: Int, counts: Int) {
            try db.read { database in
                let query = SearchQueryParser.parse("zanzibar ", locale: Locale(identifier: "en_US"))
                let scope = SearchScope(wings: .allWings(["", "w1"]))
                _ = pageRequests(database, reset: true)
                let page = try Queries.searchGroups(database, query: query, scope: scope)
                let groups = pageRequests(database, reset: true)
                let counts = try Queries.searchCounts(database, query: query, scope: scope)
                #expect(page.groups.count == 4 && counts?.living.notes == 4, "the probe notes of the wings taking part")
                return (groups, pageRequests(database, reset: false))
            }
        }
        let small = try cost(try corpus(notes: 2_000, probe: true))
        let large = try cost(try corpus(notes: 10_000, probe: true))
        print("[VX-1041-P1] all-wings search 'zanzibar': 2k notes groups \(small.groups) · counts \(small.counts) pages"
              + " · 10k notes groups \(large.groups) · counts \(large.counts) pages")
        #expect(Double(large.groups) <= Double(small.groups) * 2 && Double(large.counts) <= Double(small.counts) * 2)
    }
}
