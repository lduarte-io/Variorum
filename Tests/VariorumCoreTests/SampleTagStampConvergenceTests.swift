import Dependencies
import Foundation
import GRDB
import Testing
@testable import VariorumCore

/// R-1186-10 on the road it exists for: a fresh install's sample-book seed
/// meets the account's own copy of the book's reserved tag. The account's
/// copy was minted by an earlier build under the book's fixed publication
/// clock (every existing copy keeps that stamp); the fresh install mints its
/// copy the way the seeder mints it now, on the device's live clock, and that
/// copy holds the SMALLER id. The fold keeps the earlier-created, so the
/// account's copy keeps on both devices, in both orders, and both seeded
/// notes wear it.
///
/// The seeder is app code the core package cannot call: its stamp is bound
/// to the live clock by the hosted pin
/// `SampleLibraryTests.theReservedTagIsStampedAtInstallTime(book:)`; this pin
/// carries the seed's two stamps by value onto the two-client fake server.
@Suite("tag.path — a sample book's reserved tag on a fresh install's join (R-1186-10)")
struct SampleTagStampConvergenceTests {
    /// The Prince's reserved tag and its book's publication stamp
    /// (`SampleLibraryPrinceBook.tagName` / `.publicationStamp`).
    static let tagPath = "machiavelli"
    static let publicationStamp = "1532-01-04T00:00:00.000Z"

    /// Mints the reserved tag and wears it on a fresh note. `seedClock` nil is
    /// the seeder's mint now (the device's live clock); a date is a mint under
    /// that fixed clock — what every build before R-1186-10 wrote.
    private func seedReservedTag(_ client: SyncClient, seedClock: Date?) throws -> (tag: String, note: String) {
        try client.with { ops, _ in
            let note = try ops.createPost(title: "about this text", profile: .generic).id
            let tag: String
            if let seedClock {
                tag = try withDependencies { $0.date = .constant(seedClock) } operation: {
                    try Operations().createTag(name: Self.tagPath).id
                }
            } else {
                tag = try Operations().createTag(name: Self.tagPath).id
            }
            _ = try ops.applyTag(tag, toPost: note)
            return (tag, note)
        }
    }

    @Test(arguments: [true, false])
    func theAccountsCopyKeepsAgainstAFreshInstallsSmallerIDCopy(freshDevicePullsFirst: Bool) async throws {
        let publication = try #require(DateFormatter.variorumISO8601.date(from: Self.publicationStamp))
        let server = FakeSyncServer()
        let account = try SyncClient(name: "A", prefix: "BB", transport: server)
        let fresh = try SyncClient(name: "F", prefix: "0F", transport: server, clockOffset: 5000, seed: 2)

        let accounts = try seedReservedTag(account, seedClock: publication)
        _ = try await account.push()
        let freshs = try seedReservedTag(fresh, seedClock: nil)
        #expect(freshs.tag < accounts.tag, "the fresh install's copy holds the smaller id")
        #expect(try fresh.db.fetchString("SELECT created_at FROM tag WHERE id = ?", [freshs.tag])
                    != Self.publicationStamp,
                "the fresh install's copy carries its live clock's stamp")

        if freshDevicePullsFirst {
            _ = try await fresh.pull()
            #expect(try foldPointer(fresh, freshs.tag) == accounts.tag, "F's own pull folds its copy into the account's")
        } else {
            _ = try await fresh.push()
            _ = try await account.pull()
            #expect(try foldPointer(account, freshs.tag) == accounts.tag, "A's pull folds the fresh copy into its own")
            #expect(try account.outboxContains("tag", freshs.tag), "the retirement pushes")
        }
        try await productionQuiescence([account, fresh], server: server)
        try convergedByteIdentical([account, fresh])
        for client in [account, fresh] {
            #expect(try client.db.deletedAt("tag", accounts.tag) == nil, "\(client.name): the account's copy keeps")
            #expect(try client.db.fetchString("SELECT created_at FROM tag WHERE id = ?", [accounts.tag])
                        == Self.publicationStamp, "\(client.name): its stamp is untouched")
            #expect(try foldPointer(client, freshs.tag) == accounts.tag, "\(client.name): the fresh copy retired into it")
            #expect(try liveWearings(client, note: accounts.note) == [accounts.tag], "\(client.name)")
            #expect(try liveWearings(client, note: freshs.note) == [accounts.tag],
                    "\(client.name): the fresh install's seeded note wears the account's tag")
        }
    }
}
