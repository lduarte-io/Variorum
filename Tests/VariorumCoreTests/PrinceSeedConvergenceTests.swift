import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// VX-1187 — the confirm pin: a fresh install seeds *The Prince* at launch,
/// signed out, then signs in to an account that already holds its own Prince
/// seed. Does sync fold the two books, or do two stand?
///
/// The road production takes, on the two-client fake server: each device's
/// Prince is minted the way the fresh store's launch road mints it — the
/// seeder's skeleton (the book under its 1532 clock, the reserved tag on the
/// live clock), its chapters and notes wearing the tag, a born take on each
/// note (the take pass), then the Welcome arrangement (the Welcome shelf, the
/// book OWNED, every shipped note wearing `#classics`, the book shelved on
/// Welcome). The fresh install seeds with no owner, signs in (owner adoption)
/// and syncs. Both engines carry LIVE facts as production's do — the
/// sample-library dedupe's for a covered book and the seeded-furniture
/// fold's — and, like production's (`SampleLibrarySeeder.allDedupeFacts()`,
/// `Book.dedupeCovered`; the hosted wiring pins bind the real lists), none
/// names the Prince.
///
/// The seeder is app code the core package cannot call: this pin mirrors its
/// operations in their order (`SampleLibraryDedupeRepairTests.seedCopy`'s
/// precedent).
///
/// What it shows: TWO Prince books stand on both devices. Nothing folds them —
/// the Prince is outside the sample-library dedupe's facts
/// (`joinsPristineDedupe: false`), and inside them a born-fanned copy would
/// read as engaged, so both would be kept; the seeded-furniture fold has no
/// Prince grain. Its reserved tag and the Welcome shelf DO fold to one. The one
/// live book is held as a known issue naming VX-1187, so the day something
/// folds the pair this fails loud.
@Suite("VX-1187 — two devices' Prince seeds meeting at a fresh install's sign-in")
struct PrinceSeedConvergenceTests {
    static let bookName = "the prince"
    static let tagPath = "machiavelli"
    static let publicationStamp = "1532-01-04T00:00:00.000Z"
    static let chapters: [(chapter: String, title: String, text: String)] = [
        ("about this text", "about this text", "This edition sets the Marriott translation beside the Italian."),
        ("dedication", "to the magnificent lorenzo di piero de' medici",
         "Those who strive to obtain the good graces of a prince."),
        ("types of principalities", "how many kinds of principalities there are",
         "All states, all powers, that have held and hold rule over men.\n\nThey are either hereditary or new."),
    ]

    /// One device's fresh-store Prince, as the launch road leaves it.
    @discardableResult
    private func seedPrince(_ client: SyncClient) throws -> String {
        let publication = try #require(DateFormatter.variorumISO8601.date(from: Self.publicationStamp))
        return try client.with { _, _ in
            func underClock(_ body: (Operations) throws -> Void) throws {
                try withDependencies { $0.date = .constant(publication) } operation: {
                    try body(Operations(undoStack: nil))
                }
            }
            var bookID = ""
            try underClock { ops in
                bookID = try ops.createReading(name: Self.bookName, kind: .book, profile: "book").id
            }
            let live = Operations(undoStack: nil)
            let tagID = try live.createTag(name: Self.tagPath).id
            var noteIDs: [String] = []
            try underClock { ops in
                for entry in Self.chapters {
                    let section = try ops.createSection(in: bookID, name: entry.chapter).id
                    let imported = try ops.importPost(
                        title: entry.title, text: entry.text, undoLabel: "Sample Library",
                        segmentation: .paragraph)
                    let note = imported.container.id
                    _ = try ops.applyTag(tagID, toPost: note)
                    _ = try ops.addPostToReading(note, to: bookID)
                    try ops.assignPostToSection(note, in: bookID, section: section)
                    // The take pass: a second take on the note's first block.
                    let take = try ops.newBlankVariant(imported.blockIDs[0])
                    try ops.autosave(take.id, text: "italiano", charDelta: 8)
                    try ops.setTakeLabel(take.id, label: "italiano")
                    noteIDs.append(note)
                }
            }
            // The Welcome arrangement, on the live clock.
            let welcome = try live.ensureWelcomeShelf(wingID: "")
            _ = try live.setReadingOwned(bookID, owned: true)
            let classics = try live.createTag(name: "classics").id
            for note in noteIDs { _ = try live.applyTag(classics, toPost: note) }
            try live.setReadingShelf(bookID, shelf: welcome.shelf.id)
            return bookID
        }
    }

    private func livePrinceBooks(_ client: SyncClient) throws -> [String] {
        try client.db.read { db in
            try String.fetchAll(
                db, sql: "SELECT id FROM reading WHERE name = ? AND kind = 'book' AND deleted_at IS NULL ORDER BY id",
                arguments: [Self.bookName])
        }
    }

    @Test func twoDevicesPrinceSeedsMeetingAtSignIn() async throws {
        let server = FakeSyncServer()
        let account = try SyncClient(name: "A", prefix: "AA", transport: server)
        let fresh = try SyncClient(name: "F", prefix: "0F", transport: server, clockOffset: 5000, seed: 2)
        for client in [account, fresh] {
            client.sampleLibraryFacts = SampleLibraryDedupeRepairTests.facts()
            client.furnitureFacts = SeededFurnitureDedupeTests.facts()
        }

        // The account's own Prince, seeded at its first launch and synced.
        let accountsBook = try seedPrince(account)
        try await productionQuiescence([account], server: server)

        // The fresh install seeds signed out, then signs in to the account.
        fresh.ownerID = nil
        let freshsBook = try seedPrince(fresh)
        #expect(try fresh.db.fetchInt("SELECT COUNT(*) FROM reading WHERE owner_id IS NULL") == 1,
                "the fresh install's Prince was seeded signed out")
        fresh.ownerID = FakeSyncServer.defaultUserID
        _ = try fresh.with { ops, _ in try ops.adoptOwnerID() }

        try await productionQuiescence([account, fresh], server: server)
        try convergedByteIdentical([account, fresh])
        for client in [account, fresh] {
            // Beside the books: the reserved tag and the Welcome shelf fold.
            #expect(try client.db.fetchInt(
                "SELECT COUNT(*) FROM tag WHERE path = ? AND deleted_at IS NULL", [Self.tagPath]) == 1,
                "\(client.name): one live reserved tag")
            #expect(try client.db.fetchInt(
                "SELECT COUNT(*) FROM shelf WHERE role = 'welcome' AND deleted_at IS NULL") == 1,
                "\(client.name): one Welcome shelf")
            let books = try livePrinceBooks(client)
            #expect(Set(books).isSubset(of: [accountsBook, freshsBook]), "\(client.name): \(books)")
            withKnownIssue("VX-1187: a fresh install's Prince and the account's both stand after sign-in") {
                #expect(books.count == 1, "\(client.name): one live Prince book — standing: \(books)")
            }
        }
    }
}
