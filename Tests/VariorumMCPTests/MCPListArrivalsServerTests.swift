import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1064 (`notes/plans/vx-1169-execution-plan.md`) — WHAT WAITS AT A BOOK'S
// ARRIVALS, end to end over a real socket. `list_arrivals` answers the waiting notes the
// client can READ, in her review's order, each with since when and why as her row says
// it, and how many there are. The book is decided as `list_notes(book_id:)` decides it.
// Nothing of a waiting note beyond reach is said, and no id of the waiting itself: adding
// and dismissing are hers. What a hidden waiter changes is the two-store catalog's; what
// a note taken out of reach leaves behind is the narrow-and-revoke suite's.

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private typealias Answer = (content: [Tool.Content], isError: Bool?)

private func call(
    _ connection: HarnessConnection, _ arguments: [String: Value], tool: String = "list_arrivals"
) async throws -> Answer {
    try await connection.client.callTool(name: tool, arguments: arguments)
}

private func rows(_ answer: Answer) throws -> [[String: Any]] {
    try #require(try json(answer)["arrivals"] as? [[String: Any]], "\(text(answer))")
}

private func listed(_ answer: Answer) throws -> [String] {
    try rows(answer).compactMap { $0["note_id"] as? String }
}

/// The one row's `why`: nil where the key is absent.
private func why(_ answer: Answer, _ note: String) throws -> [String: Any]? {
    let row = try #require(try rows(answer).first { $0["note_id"] as? String == note }, "\(text(answer))")
    return row["why"] as? [String: Any]
}

@Suite("VX-1064 — list_arrivals: what waits at a book's Arrivals", .serialized)
struct MCPListArrivalsServerTests {
    private static let beyond = "Notes beyond your reach, if any, are not listed."

    private func note(_ h: ServerHarness, _ title: String?, wing: String = "") throws -> String {
        let note = try h.operations.createPost(title: title, wingId: wing)
        _ = try h.operations.newBlock(in: note.id, text: "\(title ?? "untitled") words.", registeringUndo: false)
        return note.id
    }

    /// A note put at a book's Arrivals with the cause given — the real write, whose
    /// provenance is the caller's.
    private func ring(_ h: ServerHarness, _ note: String, at book: String, _ cause: ArrivalProvenance) throws {
        _ = try h.operations.proposeNoteToBook(note, book: book, provenance: cause, undoLabel: "rung")
    }

    private func arrival(_ h: ServerHarness, _ note: String, _ book: String) throws -> ReadingPost {
        try #require(try h.database.read {
            try ReadingPost.fetchOne(
                $0, sql: "SELECT * FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                arguments: [book, note])
        })
    }

    private func iso(_ date: Date) -> String { DateFormatter.variorumISO8601.string(from: date) }

    private func grant(_ h: ServerHarness, _ grants: Operations.MCPGrantSpec..., to name: String = "claude-code") throws {
        _ = try h.approve(name, grants.first)
        let client = try h.client(name).id
        for one in grants.dropFirst() { _ = try h.operations.grantMCPAccess(client, one) }
    }

    // MARK: - The answer

    /// Her review's rows, byte for byte: oldest first, each with since when and why — a
    /// note she tagged, one an AI client proposed with its reason, one whose tag she has
    /// deleted since, one she archived while it waited. A waiting note the client can't
    /// read is nowhere in the answer, its name, its tag and its proposer included.
    @Test func theWaitingNotesInReachAreListedAsHerReviewListsThem() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let walk = try ops.createTag(name: "walk"), gone = try ops.createTag(name: "stroll")
            let book = try ops.createReading(
                name: "Lisbon", kind: .book,
                querySpec: try RuleGrammar.encode(.or([.tag(walk.id), .tag(gone.id)])), intakeSeating: .arrivals).id
            let tram = try note(h, "tram"), secret = try note(h, "a hidden stroll"), fado = try note(h, "fado")
            let miradouro = try note(h, "miradouro")
            _ = try ops.applyTag(walk.id, toPost: tram)
            try ring(h, secret, at: book, .proposed(client: "a-stranger", reason: "Never said."))
            _ = try ops.applyTag(gone.id, toPost: miradouro)
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book), spec(.read, .note, tram), spec(.read, .note, fado),
                      spec(.read, .note, miradouro))
            let proposed = try await call(connection, [
                "note_ids": .array([.string(fado)]), "book_id": .string(book), "reason": "For the music chapter.",
            ], tool: "propose_notes_to_book")
            try #require(proposed.isError != true, "\(text(proposed))")
            try ops.deleteTag(gone.id, removing: .empty)
            try ops.archiveContainer(miradouro)

            let since = try [tram, miradouro, fado].map { iso(try arrival(h, $0, book).createdAt) }
            let answer = try await call(connection, ["book_id": .string(book)])
            #expect(answer.isError != true)
            #expect(text(answer) == #"{"arrivals":["#
                + #"{"note_id":"\#(tram)","title":"tram","waiting_since":"\#(since[0])","why":{"kind":"tagged","tag":"walk"}},"#
                + #"{"archived":true,"note_id":"\#(miradouro)","title":"miradouro","waiting_since":"\#(since[1])","#
                + #""why":{"kind":"tagged","tag":"stroll","tag_deleted":true}},"#
                + #"{"note_id":"\#(fado)","title":"fado","waiting_since":"\#(since[2])","why":{"client":"claude-code","#
                + #""kind":"proposed","reason":"For the music chapter."}}],"#
                + #""beyond_reach":"\#(Self.beyond)","waiting_count":3}"#, "\(text(answer))")
            let hers = try await h.database.read { try Queries.bookArrivals($0, readingID: book, limit: 10) }
            #expect(hers.rows.map(\.postID) == [tram, secret, miradouro, fado], "her review's order, the hidden one beside")
            #expect(hers.rows.allSatisfy { !text(answer).contains($0.id) }, "no id of the waiting itself")
            await h.hangUp(connection)
        }
    }

    /// Nothing waiting — an empty list, never a refusal; and nothing waiting IN REACH
    /// answers the same bytes.
    @Test func aBookWithNothingWaitingInReachAnswersAnEmptyList() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let member = try note(h, "a member"), hidden = try note(h, "hidden")
            _ = try h.operations.addPostToReading(member, to: book)
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book))
            let empty = try await call(connection, ["book_id": .string(book)])
            #expect(empty.isError != true)
            #expect(text(empty) == #"{"arrivals":[],"beyond_reach":"\#(Self.beyond)","waiting_count":0}"#)
            try ring(h, hidden, at: book, .proposed(client: "claude-code", reason: nil))
            #expect(text(try await call(connection, ["book_id": .string(book)])) == text(empty),
                    "a waiting note beyond reach is not counted")
            await h.hangUp(connection)
        }
    }

    // MARK: - Why

    /// Every cause this build stamps, as stored, with the parts her row says and no other;
    /// a row older than the stamp, and one that can't be read, carry no `why` at all.
    @Test func whySaysTheStoredCause() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let wing = try ops.createWing(name: "Studio").id
            let book = try ops.createReading(name: "Lisbon", kind: .book, wingId: wing).id
            let walk = try ops.createTag(name: "walk", wingID: wing).id
            // A book the client reads, owning every note rung for another book's sake. The
            // asked book owns its notes too: only such a book's row is ever sent back to
            // waiting as `owned_elsewhere`.
            let owner = try ops.createReading(name: "Owner", kind: .book, wingId: wing).id
            for one in [book, owner] { _ = try ops.setReadingOwned(one, owned: true) }
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .wing, wing))

            var expected: [(note: String, why: [String: String]?)] = []
            for kind in ArrivalProvenance.Kind.allCases {
                let id = try note(h, kind.rawValue, wing: wing)
                switch kind {
                case .proposed:
                    try ring(h, id, at: book, .proposed(client: "another-client", reason: "Its own words."))
                    expected.append((id, ["kind": "proposed", "client": "another-client", "reason": "Its own words."]))
                case .tagged:
                    _ = try ops.applyTag(walk, toPost: id)  // a note wearing it: the name is in reach
                    try ring(h, id, at: book, .init(kind: .tagged, client: "claude-code", tag: walk))
                    expected.append((id, ["kind": "tagged", "client": "claude-code", "tag": "walk"]))
                    // A tag no row names any more: her row's bare word.
                    let nameless = try note(h, "nameless", wing: wing)
                    try ring(h, nameless, at: book, .init(kind: .tagged, tag: "no-such-tag"))
                    expected.append((nameless, ["kind": "tagged"]))
                case .catchup:
                    for after in ArrivalProvenance.CatchUpCause.allCases {
                        let one = try note(h, after.rawValue, wing: wing)
                        try ring(h, one, at: book, .init(kind: .catchup, after: after))
                        expected.append((one, ["kind": "catchup", "after": after.rawValue]))
                    }
                case .ruleEdit, .starred:
                    try ring(h, id, at: book, .init(kind: kind, client: "claude-code"))
                    expected.append((id, ["kind": kind.rawValue, "client": "claude-code"]))
                case .backfill:
                    try ring(h, id, at: book, .init(kind: kind))
                    expected.append((id, ["kind": kind.rawValue]))
                case .journalFiling, .ownedElsewhere, .wingMend:
                    _ = try ops.addPostToReading(id, to: owner)
                    try ring(h, id, at: book, .init(kind: kind))
                    expected.append((id, ["kind": kind.rawValue]))
                }
            }
            for stored in [nil, "not json"] as [String?] {
                let id = try note(h, "unstamped", wing: wing)
                try ring(h, id, at: book, .init(kind: .starred))
                try await h.database.write {
                    try $0.execute(sql: "UPDATE reading_post SET arrival_provenance = ? WHERE post_id = ? AND reading_id = ?",
                                   arguments: [stored, id, book])
                }
                expected.append((id, nil))
            }

            let answer = try await call(connection, ["book_id": .string(book), "limit": 200])
            #expect(try json(answer)["waiting_count"] as? Int == expected.count)
            for (id, cause) in expected {
                #expect(try why(answer, id) as? [String: String] == cause, "\(cause ?? [:]): \(text(answer))")
            }
            #expect(!text(answer).contains(walk), "a tag is its path, never its id")
            await h.hangUp(connection)
        }
    }

    /// **A tagged cause names its tag only while the tag is in reach by another road**
    /// (A-1169-13): taking a tag off a note does not end its wait, so the row can outlive
    /// both the note's wearing and the book's rule. She renames the tag after that, and the
    /// new name is nowhere in the answer: the row says `tagged` and no more.
    @Test func aTagTheNoteHasLostAndTheRuleHasDroppedIsNotNamed() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let walk = try ops.createTag(name: "walk").id
            let (book, tram) = try tagged(h, walk)
            try ops.removeTag(walk, fromPost: tram)
            try ops.setReadingQuerySpec(book, querySpec: nil)
            try ops.renameTag(walk, newName: "zebra")
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book), spec(.read, .note, tram))
            let answer = try await call(connection, ["book_id": .string(book)])
            #expect(!text(answer).contains("zebra"), "a name nothing in reach wears: \(text(answer))")
            #expect(try why(answer, tram) as? [String: String] == ["kind": "tagged"], "\(text(answer))")

            // The same tag deleted: not by the name it had either.
            try ops.deleteTag(walk, removing: .empty)
            let since = try await call(connection, ["book_id": .string(book)])
            #expect(try why(since, tram)?.keys.sorted() == ["kind"], "\(text(since))")
            #expect(!text(since).contains("zebra"), "\(text(since))")
            await h.hangUp(connection)
        }
    }

    /// The two roads that keep the name, each alone: the note still wears the tag, on
    /// itself or on a block it places; and the book's rule still names it — by a copy a
    /// sync fold retired too, and after the tag is deleted, by the name it had.
    @Test func aTagTheNoteWearsOrTheRuleNamesIsNamedAsItIsNow() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            // By the note.
            let worn = try ops.createTag(name: "worn").id
            let (plain, wearer) = try tagged(h, worn)
            try ops.setReadingQuerySpec(plain, querySpec: nil)
            try ops.renameTag(worn, newName: "worn-now")
            // By a block of it alone.
            let onBlock = try ops.createTag(name: "line").id
            let (other, placing) = try tagged(h, onBlock)
            try ops.setReadingQuerySpec(other, querySpec: nil)
            try ops.removeTag(onBlock, fromPost: placing)
            let block = try #require(try await h.database.read {
                try String.fetchOne($0, sql: "SELECT block_id FROM container_block WHERE container_id = ?", arguments: [placing])
            })
            _ = try ops.applyTag(onBlock, toBlock: block)
            try ops.renameTag(onBlock, newName: "line-now")
            // By the rule.
            let ruled = try ops.createTag(name: "ruled").id
            let (collecting, untagged) = try tagged(h, ruled)
            try ops.removeTag(ruled, fromPost: untagged)
            try ops.renameTag(ruled, newName: "ruled-now")

            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, plain), spec(.read, .note, wearer), spec(.read, .book, other),
                      spec(.read, .note, placing), spec(.read, .book, collecting), spec(.read, .note, untagged))
            func said(_ book: String, _ note: String) async throws -> [String: String]? {
                try why(try await call(connection, ["book_id": .string(book)]), note)?.mapValues { "\($0)" }
            }
            #expect(try await said(plain, wearer) == ["kind": "tagged", "tag": "worn-now"])
            #expect(try await said(other, placing) == ["kind": "tagged", "tag": "line-now"])
            #expect(try await said(collecting, untagged) == ["kind": "tagged", "tag": "ruled-now"])

            // A fold on another device: the row keeps the retired copy's id, the rule names
            // the survivor.
            let survivor = try ops.createTag(name: "ruled-survivor").id
            try await h.database.write {
                try $0.execute(sql: "UPDATE tag SET deleted_at = updated_at, folded_into = ? WHERE id = ?",
                               arguments: [survivor, ruled])
                try $0.execute(sql: "UPDATE reading SET query_spec = ? WHERE id = ?",
                               arguments: [try RuleGrammar.encode(.tag(survivor)), collecting])
            }
            #expect(try await said(collecting, untagged) == ["kind": "tagged", "tag": "ruled-survivor"])
            // Deleted, its term still in the rule.
            try ops.deleteTag(survivor, removing: .empty)
            #expect(try await said(collecting, untagged)
                    == ["kind": "tagged", "tag": "ruled-survivor", "tag_deleted": "1"])
            await h.hangUp(connection)
        }
    }

    /// A book collecting the tag at its Arrivals, and a note tagged into it — rung by the
    /// tagging act itself.
    private func tagged(_ h: ServerHarness, _ tag: String) throws -> (book: String, note: String) {
        let book = try h.operations.createReading(
            name: "Book of \(tag)", kind: .book, querySpec: try RuleGrammar.encode(.tag(tag)), intakeSeating: .arrivals).id
        let id = try note(h, "tram \(tag)")
        _ = try h.operations.applyTag(tag, toPost: id)
        try #require(try arrival(h, id, book).provenance?.knownKind == .tagged, "premise: rung by the tag")
        return (book, id)
    }

    /// **A cause this build does not know is not said** (A-1169-10): a later version's word
    /// may speak of a book beyond reach, and her own row says nothing for it either. The
    /// row is listed and counted with its since-when and no `why`: not the word, nor the
    /// client and the reason stored beside it.
    @Test func aCauseThisBuildDoesNotKnowIsNotSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let moment = Date(timeIntervalSince1970: 1_782_870_000)
            var newer = ArrivalProvenance(kind: .wingMend, client: "a-stranger", reason: "Its own words.", at: moment)
            newer.kind = "sent_by_post"
            let waiter = try note(h, "unknown")
            try ring(h, waiter, at: book, newer)
            try #require(try arrival(h, waiter, book).provenance?.kind == "sent_by_post", "premise: stored as it came")
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book), spec(.read, .note, waiter))
            let answer = try await call(connection, ["book_id": .string(book)])
            #expect(text(answer) == #"{"arrivals":[{"note_id":"\#(waiter)","title":"unknown","#
                + #""waiting_since":"\#(iso(moment))"}],"beyond_reach":"\#(Self.beyond)","waiting_count":1}"#, "\(text(answer))")
            let description = try #require(MCPToolCatalog.declaration(named: "list_arrivals")).description
            #expect(!description.contains("others may appear"), "no kind is promised beyond the ones it names")
            await h.hangUp(connection)
        }
    }

    /// **Nor is a resume this build does not know** (A-1169-10): `after` is an open string
    /// too, and her own row then says only that the book resumed collecting. The row says
    /// `catchup` and no more.
    @Test func aResumeThisBuildDoesNotKnowIsNotSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            var newer = ArrivalProvenance(kind: .catchup)
            newer.after = "moved_in"
            let waiter = try note(h, "caught up")
            try ring(h, waiter, at: book, newer)
            try #require(try arrival(h, waiter, book).provenance?.after == "moved_in", "premise: stored as it came")
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book), spec(.read, .note, waiter))
            let answer = try await call(connection, ["book_id": .string(book)])
            #expect(try why(answer, waiter) as? [String: String] == ["kind": "catchup"], "\(text(answer))")
            await h.hangUp(connection)
        }
    }

    /// **A cause that speaks of ANOTHER book is said only where the client can read a
    /// book that explains it** (R-825): a note that came back to an owned book while
    /// another owned book held it reads `owned_elsewhere` to a client that reads the owner,
    /// and carries no `why` — a row older than the stamp's shape — to one that does not.
    /// Its since-when is the demotion's own moment either way.
    @Test func aCauseThatNamesAnotherBookIsSaidOnlyWhenThatBookIsInReach() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let owner = try ops.createReading(name: "Owner", kind: .book).id
            let claim = try ops.createReading(name: "Claim", kind: .book).id
            for book in [owner, claim] { _ = try ops.setReadingOwned(book, owned: true) }
            let contested = try note(h, "contested"), mended = try note(h, "mended")
            _ = try ops.addPostToReading(contested, to: owner)
            try ops.deleteReading(owner)
            _ = try ops.addPostToReading(contested, to: claim)
            try ops.restoreReading(owner)
            let elsewhere = try ops.createReading(name: "Elsewhere", kind: .book).id
            _ = try ops.addPostToReading(mended, to: elsewhere)
            let mend = Date(timeIntervalSince1970: 1_782_870_000)
            try ring(h, mended, at: claim, .init(kind: .wingMend, at: mend))
            let row = try arrival(h, contested, claim)
            try #require(row.status == .arrival && row.provenance?.kind == "owned_elsewhere", "premise: demoted")
            let moment = try #require(row.provenance?.at)
            #expect(moment != iso(row.createdAt), "premise: the row is older than its demotion")

            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, claim), spec(.read, .note, contested), spec(.read, .note, mended))
            let client = try h.client("claude-code").id
            let hidden = try await call(connection, ["book_id": .string(claim)])
            #expect(try Set(listed(hidden)) == [contested, mended])
            #expect(try why(hidden, contested) == nil && why(hidden, mended) == nil, "\(text(hidden))")
            #expect(try rows(hidden).compactMap { $0["waiting_since"] as? String }.sorted()
                    == [moment, iso(mend)].sorted(), "\(text(hidden))")

            _ = try h.operations.grantMCPAccess(client, spec(.read, .book, elsewhere))
            let held = try await call(connection, ["book_id": .string(claim)])
            #expect(try why(held, mended) as? [String: String] == ["kind": "wing_mend"])
            #expect(try why(held, contested) == nil, "the owner is still beyond reach")
            _ = try h.operations.grantMCPAccess(client, spec(.read, .book, owner))
            let said = try await call(connection, ["book_id": .string(claim)])
            #expect(try why(said, contested) as? [String: String] == ["kind": "owned_elsewhere"])
            #expect(!text(said).contains(owner) && !text(said).contains("Owner"), "the book itself is not named")
            await h.hangUp(connection)
        }
    }

    /// **The same cause beside a PLAIN book** (R-825): the asked book owns its notes, and the
    /// note stands in a book that does not, so nothing but the asked book owns it. A client
    /// that reads the plain book hears `owned_elsewhere`; one that does not hears no `why`;
    /// and once the asked book owns its notes no longer, nothing explains the row to anyone.
    @Test func aNoteThatStandsInAPlainBookSaysWhyItWaitsAtABookThatOwnsItsNotes() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let plain = try ops.createReading(name: "Plain", kind: .book).id
            let claim = try ops.createReading(name: "Claim", kind: .book).id
            _ = try ops.setReadingOwned(claim, owned: true)
            let returned = try note(h, "returned")
            _ = try ops.addPostToReading(returned, to: plain)
            try ops.deleteReading(plain)
            _ = try ops.addPostToReading(returned, to: claim)
            try ops.restoreReading(plain)
            let row = try arrival(h, returned, claim)
            try #require(row.status == .arrival && row.provenance?.kind == "owned_elsewhere",
                         "premise: sent back to waiting beside a plain book")

            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, claim), spec(.read, .note, returned))
            func asked() async throws -> Answer { try await call(connection, ["book_id": .string(claim)]) }
            let hidden = try await asked()
            #expect(try listed(hidden) == [returned])
            #expect(try why(hidden, returned) == nil, "the plain book is beyond reach: \(text(hidden))")

            _ = try ops.grantMCPAccess(try h.client("claude-code").id, spec(.read, .wing, ""))
            let said = try await asked()
            #expect(try why(said, returned) as? [String: String] == ["kind": "owned_elsewhere"], "\(text(said))")
            #expect(!text(said).contains(plain) && !text(said).contains("Plain"), "the book itself is not named")

            _ = try ops.setReadingOwned(claim, owned: false)
            let since = try await asked()
            #expect(try listed(since) == [returned])
            #expect(try why(since, returned) == nil, "neither book owns it now: \(text(since))")
            await h.hangUp(connection)
        }
    }

    /// **`journal_filing` by its own road, by the same rule**: the daily door rings where
    /// ownership keeps the day's entry out — a Journal that owns its notes meets an entry
    /// that stands in a plain book, a plain Journal one that another book owns. Asked once
    /// the mark has moved on, when the wire reads the former Journal as any book.
    @Test(arguments: [true, false])
    func aDaysEntryTheJournalCouldNotTakeSaysWhyByTheSameRule(_ journalOwns: Bool) async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let journal = try ops.createReading(name: "Days", kind: .book).id
            let holder = try ops.createReading(name: "Holder", kind: .book).id
            _ = try ops.setReadingOwned(journalOwns ? journal : holder, owned: true)
            try ops.setDailyJournalBook(journal)
            let entry = try ops.createPost(title: "a day", profile: .journal, entryDate: "2026-07-01").id
            _ = try ops.addPostToReading(entry, to: holder)
            try #require(ops.shelveInDailyJournalBook(entry) == .waitingAtDoor(readingID: journal), "premise: rung")
            try #require(try arrival(h, entry, journal).provenance?.kind == "journal_filing")
            try ops.setDailyJournalBook(try ops.createReading(name: "New days", kind: .book).id)

            let connection = try await h.connect(as: "claude-code")
            // A day's entry answers only a per-ask grant of its own.
            try grant(h, spec(.read, .book, journal), spec(.read, .note, entry, .once))
            let hidden = try await call(connection, ["book_id": .string(journal)])
            #expect(try listed(hidden) == [entry] && why(hidden, entry) == nil, "\(text(hidden))")
            _ = try ops.grantMCPAccess(try h.client("claude-code").id, spec(.read, .book, holder))
            let said = try await call(connection, ["book_id": .string(journal)])
            #expect(try why(said, entry) as? [String: String] == ["kind": "journal_filing"], "\(text(said))")
            await h.hangUp(connection)
        }
    }

    // MARK: - Pages

    /// A page at a time, the count the same on every page, `next_cursor` only while more
    /// remain — a page the listing exactly fills has none.
    @Test func itPagesInOrderAndStopsWhenNothingRemains() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book))
            let client = try h.client("claude-code").id
            var readable: [String] = []
            for index in 0..<7 {
                let id = try note(h, "n\(index)")
                try ring(h, id, at: book, .init(kind: .starred))
                // Hidden waiters first, in the middle and last.
                guard ![0, 3, 6].contains(index) else { continue }
                _ = try h.operations.grantMCPAccess(client, spec(.read, .note, id))
                readable.append(id)
            }
            func pages(_ limit: Int) async throws -> [[String]] {
                var pages: [[String]] = []
                var cursor: String?
                repeat {
                    var arguments: [String: Value] = ["book_id": .string(book), "limit": .int(limit)]
                    if let cursor { arguments["cursor"] = .string(cursor) }
                    let page = try await call(connection, arguments)
                    pages.append(try listed(page))
                    #expect(try json(page)["waiting_count"] as? Int == 4 && json(page)["beyond_reach"] as? String == Self.beyond)
                    cursor = try json(page)["next_cursor"] as? String
                } while cursor != nil && pages.count < 10
                return pages
            }
            #expect(try await pages(1) == readable.map { [$0] })
            #expect(try await pages(3) == [Array(readable.prefix(3)), [readable[3]]])
            #expect(try await pages(4) == [readable], "exactly filled: no cursor")
            #expect(try await pages(0) == readable.map { [$0] }, "clamped to 1")
            #expect(try await pages(500) == [readable], "clamped to 200")
            await h.hangUp(connection)
        }
    }

    /// The cursor resumes after a waiting note the client can read NOW. One whose note was
    /// added, dismissed, deleted or made Private, a hidden waiter's, an id naming nothing,
    /// another listing's cursor and noise all answer the book listing's own stale sentence.
    @Test func aCursorResumesOnlyAfterAWaitingNoteInReach() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let book = try ops.createReading(name: "Lisbon", kind: .book).id
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book))
            let client = try h.client("claude-code").id
            var notes: [String: String] = [:]
            for name in ["added", "dismissed", "deleted", "private", "hidden", "kept", "last"] {
                let id = try note(h, name)
                notes[name] = id
                try ring(h, id, at: book, .init(kind: .starred))
                if name != "hidden" { _ = try ops.grantMCPAccess(client, spec(.read, .note, id)) }
            }
            func cursor(_ id: String) -> String { PageCursor(shape: .waiting, key: "0", id: id).encoded }
            func page(_ cursor: String) async throws -> Answer {
                try await call(connection, ["book_id": .string(book), "cursor": .string(cursor)])
            }
            let first = try await call(connection, ["book_id": .string(book), "limit": 1])
            let minted = try #require(try json(first)["next_cursor"] as? String)
            #expect(minted == cursor(notes["added"]!), "the note it ended on and its place among those in reach")
            #expect(try await listed(page(minted)).count == 5)

            _ = try ops.seatArrival(try arrival(h, notes["added"]!, book).id)
            try ops.dismissArrival(try arrival(h, notes["dismissed"]!, book).id)
            try ops.deleteContainer(notes["deleted"]!)
            _ = try ops.setNotePrivate(notes["private"]!, true)
            let listing = try await call(connection, ["book_id": .string(book)], tool: "list_notes")
            try #require(listing.isError != true)
            for (name, stale) in [
                ("added", cursor(notes["added"]!)), ("dismissed", cursor(notes["dismissed"]!)),
                ("deleted", cursor(notes["deleted"]!)), ("private", cursor(notes["private"]!)),
                ("hidden", cursor(notes["hidden"]!)), ("nothing", cursor("no-such-note")),
                ("a book listing's", PageCursor(shape: .book, key: "0", id: notes["kept"]!).encoded),
                ("noise", "not a cursor"),
            ] {
                let refused = try await page(stale)
                #expect(refused.isError == true && text(refused) == MCPReadTools.staleCursorMessage, "\(name): \(text(refused))")
            }
            #expect(try await listed(page(cursor(notes["kept"]!))) == [notes["last"]!])
            let crossed = try await call(
                connection, ["book_id": .string(book), "cursor": .string(cursor(notes["kept"]!))], tool: "list_notes")
            #expect(crossed.isError == true && text(crossed) == MCPReadTools.staleCursorMessage, "nor does list_notes take one")
            await h.hangUp(connection)
        }
    }

    // MARK: - The decision

    /// Decided as `list_notes(book_id:)` decides the same book, whoever asks: the same
    /// standing reads it, every refusal is that tool's own words, a once grant is not
    /// spent and no ask is raised.
    @Test func theBookIsDecidedAsListNotesDecidesIt() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let studio = try ops.createWing(name: "Studio").id
            let book = try ops.createReading(name: "Lisbon", kind: .book, wingId: studio).id
            let idea = try ops.createTag(name: "idea", wingID: studio).id
            let gathering = try ops.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(idea)), wingId: studio).id
            let waiter = try note(h, "waiter", wing: studio)
            try ring(h, waiter, at: book, .init(kind: .starred))
            let reads: [(name: String, grant: Operations.MCPGrantSpec?, allowed: Bool)] = [
                ("book-always", spec(.read, .book, book), true), ("book-once", spec(.read, .book, book, .once), true),
                ("wing", spec(.edit, .wing, studio), true), ("wing-once", spec(.read, .wing, studio, .once), true),
                ("note", spec(.edit, .note, waiter), false), ("gathering", spec(.edit, .gathering, gathering), false),
                ("another-wing", spec(.edit, .wing, ""), false), ("nothing", nil, false),
            ]
            for (name, grant, allowed) in reads {
                let connection = try await h.connect(as: name)
                let id = try h.approve(name, grant)
                let here = try await call(connection, ["book_id": .string(book)])
                let there = try await call(connection, ["book_id": .string(book)], tool: "list_notes")
                #expect((here.isError != true) == allowed && (there.isError != true) == allowed, "\(name): \(text(here))")
                if !allowed { #expect(text(here) == text(there), "\(name)") }
                if let id {
                    #expect(try await h.database.read { try Queries.mcpGrant($0, id: id)?.consumedAt } == nil, "\(name): unspent")
                }
                await h.hangUp(connection)
            }
            // A client she has not answered, and one she denied, hear their standing's own words.
            let unapproved = try await h.connect(as: "unapproved")
            for words in [MCPRefusalCopy.words(.clientPending, .book), MCPRefusalCopy.words(.clientDenied, .book)] {
                #expect(text(try await call(unapproved, ["book_id": .string(book)])) == words)
                #expect(text(try await call(unapproved, ["book_id": .string(book)], tool: "list_notes")) == words)
                try ops.denyMCPClient(try h.client("unapproved").id)
            }
            await h.hangUp(unapproved)
            #expect(h.asks.value.isEmpty, "a listing raises no ask")
        }
    }

    /// Everything unreachable is the one not-shared shape: another book, a Private one the
    /// open book does not open, the daily Journal, a book in the Trash, an unreachable
    /// gathering and an id naming nothing.
    @Test func everythingUnreachableAnswersTheOneShape() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let ops = h.operations
            let hidden = try ops.createReading(name: "Hidden", kind: .book).id
            let secret = try ops.createReading(name: "Secret", kind: .book).id
            _ = try ops.setBookPrivate(secret, true)
            let trashed = try ops.createReading(name: "Trashed", kind: .book).id
            try ops.deleteReading(trashed)
            let entry = try ops.createOrOpenJournalEntry(entryDate: "2026-06-30").container
            _ = ops.shelveInDailyJournalBook(entry.id)
            let journal = try #require(try await h.database.read { try Queries.dailyJournalBookID($0) })
            let tag = try ops.createTag(name: "idea").id
            let gathering = try ops.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag))).id
            for book in [hidden, trashed] {
                try? ring(h, try note(h, "waiting at \(book)"), at: book, .init(kind: .starred))
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", nil)
            let shape = MCPRefusalCopy.words(.notShared, .book)
            for id in [hidden, secret, trashed, journal, gathering, "no-such-book"] {
                let refused = try await call(connection, ["book_id": .string(id)])
                #expect(refused.isError == true && text(refused) == shape, "\(id): \(text(refused))")
            }
            try ops.setMCPSwitch(.openBook, on: true)
            #expect(try await call(connection, ["book_id": .string(hidden)]).isError != true, "the open book reads a book")
            for id in [secret, trashed, journal, "no-such-book"] {
                let refused = try await call(connection, ["book_id": .string(id)])
                #expect(refused.isError == true && text(refused) == shape, "\(id), the open book: \(text(refused))")
            }
            await h.hangUp(connection)
        }
    }

    /// A gathering the client can read says it holds no arrivals, in words that name it.
    @Test func aReadableGatheringSaysItHoldsNone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let tag = try h.operations.createTag(name: "idea").id
            let gathering = try h.operations.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag))).id
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .gathering, gathering))
            let said = try await call(connection, ["book_id": .string(gathering)])
            #expect(said.isError == true && text(said) == MCPReadTools.gatheringArrivalsWords("Ideas"))
            #expect(text(said).contains("\u{201C}Ideas\u{201D} is a gathering") && text(said).contains("Arrivals"))
            await h.hangUp(connection)
        }
    }

    /// A malformed call refuses in words before any decision, and is not logged.
    @Test func aMalformedCallRefusesBeforeAnyDecision() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book))
            for (arguments, words) in [
                ([:], "book_id is required."), (["book_id": 3], "book_id must be a string."),
                (["book_id": .string(book), "limit": "many"], "limit must be an integer."),
                (["book_id": .string(book), "cursor": 3], "cursor must be a string."),
            ] as [([String: Value], String)] {
                let refused = try await call(connection, arguments)
                #expect(refused.isError == true && text(refused) == words, "\(arguments): \(text(refused))")
            }
            let undeclared = try await call(connection, ["book_id": .string(book), "note_id": "x"])
            #expect(undeclared.isError == true && text(undeclared).hasPrefix("note_id isn't an argument of list_arrivals"))
            let null = try await call(connection, ["book_id": .string("\(book)\u{0}")])
            #expect(null.isError == true && text(null).hasPrefix("book_id holds a null character"))
            #expect(try await h.database.read { try Queries.mcpActivityCount($0) } == 0, "nothing logged")
            await h.hangUp(connection)
        }
    }

    // MARK: - A read

    /// It writes nothing but its Activity line: no arrival judged, no undo entry, no
    /// receipt. `list_my_activity` lists it with the reads, on the book the client sent —
    /// landed or refused, and never with a title on a refusal.
    @Test func itWritesNothingButItsActivityLine() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let hidden = try h.operations.createReading(name: "Hidden", kind: .book).id
            let waiter = try note(h, "waiter")
            try ring(h, waiter, at: book, .init(kind: .starred))
            let connection = try await h.connect(as: "claude-code")
            try grant(h, spec(.read, .book, book), spec(.read, .note, waiter))
            func memberships() throws -> [ReadingPost] {
                try h.database.read { try ReadingPost.fetchAll($0, sql: "SELECT * FROM reading_post ORDER BY id") }
            }
            let before = try memberships()
            let queued = try await h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") }
            #expect(try await listed(call(connection, ["book_id": .string(book)])) == [waiter])
            #expect(try await call(connection, ["book_id": .string(hidden)]).isError == true)
            #expect(try memberships() == before)
            #expect(try await h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") } == queued)
            #expect(h.undoStack.depth == 0 && h.receipts.value.isEmpty)
            func acts(_ arguments: [String: Value]) async throws -> [[String: Any]] {
                try #require(try json(try await call(connection, arguments, tool: "list_my_activity"))["acts"] as? [[String: Any]])
                    .filter { $0["tool"] as? String == "list_arrivals" }
            }
            #expect(try await acts([:]).isEmpty, "a read, listed only when reads are asked for")
            let logged = try await acts(["include_reads": true])
            #expect(logged.map { $0["outcome"] as? String } == ["refused", "allowed"])
            #expect(logged.map { $0["target_id"] as? String } == [hidden, book])
            #expect(logged.allSatisfy { $0["target_kind"] as? String == "book" && $0["title"] == nil }, "\(logged)")
            await h.hangUp(connection)
        }
    }

    // MARK: - The catalog

    /// Listed where it can act — a book or a wing grant, or the open book — and never by a
    /// note or a gathering grant alone. A read by its hints; its schema closed; its
    /// description naming the tool that proposes and saying who judges.
    @Test func itIsDeclaredAsAReadThatABookOrAWingLists() async throws {
        let declaration = try #require(MCPToolCatalog.declaration(named: "list_arrivals"))
        #expect(declaration.rung == .read && declaration.scopes == [.book, .wing] && !declaration.writes)
        #expect(declaration.tool.annotations.readOnlyHint == true && declaration.tool.annotations.idempotentHint == true)
        let schema = try #require(declaration.inputSchema.objectValue)
        #expect(schema["additionalProperties"] == false && schema["required"] == ["book_id"])
        #expect(Set(schema["properties"]?.objectValue?.keys.map { $0 } ?? []) == ["book_id", "limit", "cursor"])
        for said in ["propose_notes_to_book", "read_note", "list_books", "waiting_count", "waiting_since", "tag_deleted",
                     "next_cursor", "beyond_reach", "Only the author", "gathering"] {
            #expect(declaration.description.contains(said), "\(said)")
        }
        for kind in ArrivalProvenance.Kind.allCases {
            #expect(declaration.description.contains(kind.rawValue), "\(kind.rawValue)")
        }

        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let book = try h.operations.createReading(name: "Lisbon", kind: .book).id
            let one = try note(h, "one")
            let tag = try h.operations.createTag(name: "idea").id
            let gathering = try h.operations.createReading(
                name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag))).id
            for (name, grant, lists) in [
                ("on-a-note", spec(.edit, .note, one), false), ("on-a-gathering", spec(.edit, .gathering, gathering), false),
                ("on-a-book", spec(.read, .book, book), true), ("on-a-wing", spec(.read, .wing, ""), true),
            ] {
                let connection = try await h.connect(as: name)
                _ = try h.approve(name, grant)
                let names = try await connection.client.listTools().tools.map(\.name)
                #expect(names.contains("list_arrivals") == lists, "\(name)")
                await h.hangUp(connection)
            }
        }
    }
}
