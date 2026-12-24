import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// **A NOTE TAKEN OUT OF REACH STOPS SHOWING THROUGH**
// (`notes/plans/vx-1169-execution-plan.md` §13, O-1) — end to end over a real socket. The
// two-store catalog asks a client that never reached the hidden things; this suite asks
// one that DID, on the connection it read them on: everything is asked while it reads the
// note, the note is taken out of its reach, and everything is asked again.
//
// Two stores are built through the same calls. The SUBJECT — a starred, sealed note with
// a locked take, a reference, a deleted comment and tags on itself and on its block, in a
// starred book of its own, waiting at another book's Arrivals — is minted in the first
// alone, by its own operations value with its own ids and clock (`hiddenOperations`), so
// every other row aligns. The second store is the one where it never existed; it is asked
// with the same strings, which name nothing there. For every way out of reach and every
// arm:
//
// - BEFORE, the first store's answer shows the subject and differs from the second's (an
//   arm that never showed it proves nothing);
// - AFTER, the two answers are byte-identical and no id of the subject is in either;
// - an arm that then refuses speaks the one not-shared shape, and an id naming nothing in
//   the SAME store hears the same bytes.
//
// One arm's subject is a BOOK, not a note (`explainingBookArms`): a note that stays in reach
// waits at an owned book's Arrivals because it stands in another book, and that other book
// leaves. The row is there in both stores, sent back to waiting at the same moment, so what
// the pin holds is that the book leaves nothing more behind it: not the cause, not its
// name. THAT the note waits, and since when, does depend on the book — had it never been,
// the note would be in the owned book — and is `notes/mcp-invisibility-residuals.md`'s
// entry 7.
//
// A new answer joins by adding its arms (`arms`, or an extension's list summed into it)
// and, where it reads a fact the subject does not wear yet, that fact in `mintSubject`.

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private func s(_ string: String) -> Value { .string(string) }

/// How the subject leaves the client's reach.
enum OutOfReach: String, CaseIterable, Sendable {
    /// The grants naming the note and its book, revoked.
    case itsOwnGrantRevoked
    /// The wing grant that reached both, revoked.
    case theWingGrantRevoked
    /// The wing grant changed to a grant on one book, which the note is not in — it only
    /// waits at that book's Arrivals.
    case theWingGrantNarrowedToABook
    /// The note and its book marked Private, the wing grant standing.
    case madePrivate

    var startsFromTheWing: Bool { self != .itsOwnGrantRevoked }
}

/// The ids the arms name. The subject's are minted in one store and name nothing in the
/// other.
struct ReachWorld: Sendable {
    var studio = "", idea = "", margin = "", lisbon = "", ideas = "", kept = "", waiter = ""
    // A book that owns its notes, and the note that waits there for standing in another.
    var claim = "", contested = ""
    // The subject, and a tag nothing else wears.
    var gone = "", itsBook = "", itsTag = ""
    // The other book `contested` stands in: a plain one, minted with the subject.
    var holder = ""

    /// The Arrivals cursor a page ending on the subject gives: it rang first.
    var cursorOnGone: String { PageCursor(shape: .waiting, key: "0", id: gone).encoded }
    /// The tag listing's cursor on that tag, third by path.
    var cursorOnItsTag: String { PageCursor(shape: .tag, key: "2", id: itsTag).encoded }
}

/// One call, asked before and after.
struct ReachArm: Sendable {
    /// What the arm answers once the subject is out of reach.
    enum After: Sendable {
        /// The listing of what is left.
        case lists
        /// The one not-shared shape for a note or a book: the same as `missing` hears.
        case refuses(MCPRefusalCopy.Target, missing: [String: Value])
        /// The stale-cursor sentence.
        case stale
        /// Whatever the wing's own grant leaves: refused with it, listed while it stands.
        case followsTheWing
    }

    let label: String
    let tool: String
    /// What A's answer holds while the client reads the subject.
    let shows: @Sendable (ReachWorld) -> [String]
    var after = After.lists
    /// Only a wing grant reaches this arm's place, so it is not asked where the subject
    /// is reached by its own grants.
    var needsTheWing = false
    let args: @Sendable (ReachWorld) -> [String: Value]
}

@Suite("VX-1169 — a note taken out of reach stops showing through", .serialized)
struct MCPNarrowAndRevokeServerTests {
    static let arms: [ReachArm] = starArms + readFactsArms + arrivalsArms + explainingBookArms + tagsArms
        + gatheringCountArms

    // MARK: - The arms

    /// `starred` on `list_notes` and `list_books` rows, in every shape that lists the
    /// subject.
    static let starArms: [ReachArm] = [
        ReachArm(label: "list_notes · everything shared", tool: "list_notes", shows: starredNote) { _ in [:] },
        ReachArm(label: "list_notes · by its tag", tool: "list_notes", shows: starredNote) { _ in ["tag": s("idea")] },
        ReachArm(label: "list_notes · the wing", tool: "list_notes", shows: starredNote, after: .followsTheWing,
                 needsTheWing: true) { w in ["wing_id": s(w.studio)] },
        ReachArm(label: "list_notes · a gathering that assembles it", tool: "list_notes", shows: starredNote,
                 after: .followsTheWing, needsTheWing: true) { w in ["book_id": s(w.ideas)] },
        ReachArm(label: "list_notes · that gathering, paged", tool: "list_notes", shows: starredNote,
                 after: .followsTheWing, needsTheWing: true) { w in ["book_id": s(w.ideas), "limit": .int(1)] },
        ReachArm(label: "list_notes · its own book", tool: "list_notes", shows: starredNote,
                 after: .refuses(.book, missing: ["book_id": s("no-such-book")])) { w in ["book_id": s(w.itsBook)] },
        ReachArm(label: "list_books", tool: "list_books", shows: { w in
            [#""id":"\#(w.itsBook)""#, "Its own book", #""starred":true"#]
        }) { _ in [:] },
        ReachArm(label: "list_books · archived ones too", tool: "list_books", shows: { w in [w.itsBook] }) { _ in
            ["include_archived": true] },
    ]

    /// What `read_note` carries: `locked`, `sealed`, `with_references`,
    /// `with_deleted_comments`, alone, together and paged.
    static let readFactsArms: [ReachArm] = [
        reading("with ids (a locked take, a sealed note)", ["with_ids": true], [#""locked":true"#, #""sealed":true"#]),
        reading("ids_only", ["ids_only": true], [#""locked":true"#, #""sealed":true"#]),
        reading("its references", ["with_references": true], ["zebra.example"]),
        reading("its deleted comments", ["with_deleted_comments": true], ["zebra, taken back"]),
        reading("every ask, paged", ["with_references": true, "with_deleted_comments": true, "with_tray": true, "limit": 1],
                ["zebra.example", "zebra, taken back", #""sealed":true"#]),
    ]

    /// `list_arrivals`: the rows, `waiting_count`, a page, a cursor given while the note
    /// was read, and the note's own book.
    static let arrivalsArms: [ReachArm] = [
        ReachArm(label: "list_arrivals · the book it waits at", tool: "list_arrivals", shows: { w in
            [w.gone, "another-client", "Zebra reasons.", #""waiting_count":2"#]
        }) { w in ["book_id": s(w.lisbon)] },
        ReachArm(label: "list_arrivals · that book, paged", tool: "list_arrivals", shows: { w in
            [w.gone, #""next_cursor":"\#(w.cursorOnGone)""#, #""waiting_count":2"#]
        }) { w in ["book_id": s(w.lisbon), "limit": .int(1)] },
        ReachArm(label: "list_arrivals · resumed from the cursor that named it", tool: "list_arrivals", shows: { w in
            [w.waiter, #""waiting_count":2"#]
        }, after: .stale) { w in ["book_id": s(w.lisbon), "cursor": s(w.cursorOnGone)] },
        ReachArm(label: "list_arrivals · its own book", tool: "list_arrivals", shows: { _ in [#""arrivals":[]"#] },
                 after: .refuses(.book, missing: ["book_id": s("no-such-book")])) { w in ["book_id": s(w.itsBook)] },
    ]

    /// `list_arrivals`' `why` where the cause speaks of another book and that book leaves: the
    /// note stays listed and counted, and no cause is said.
    static let explainingBookArms: [ReachArm] = [
        ReachArm(label: "list_arrivals · a note that waits because another book holds it", tool: "list_arrivals", shows: { w in
            [w.contested, #""why":{"kind":"owned_elsewhere"}"#, #""waiting_count":1"#]
        }) { w in ["book_id": s(w.claim)] },
    ]

    /// `list_tags`: a count it raised by its own tag and one it raised by its block's, a
    /// tag only it wore and one only its block wore, over everything and in the wing, a
    /// page, a cursor on a tag still worn and one on the tag that left with it.
    static let tagsArms: [ReachArm] = [
        ReachArm(label: "list_tags · everything shared", tool: "list_tags", shows: itsTags) { _ in [:] },
        // Never refused, whatever reaches the wing: what is left there is listed.
        ReachArm(label: "list_tags · the wing", tool: "list_tags", shows: itsTags) { w in ["wing_id": s(w.studio)] },
        ReachArm(label: "list_tags · paged", tool: "list_tags", shows: { _ in [#""notes":3,"tag":"idea""#, "next_cursor"] }) { _ in
            ["limit": .int(1)] },
        ReachArm(label: "list_tags · resumed after a tag still worn", tool: "list_tags", shows: { _ in
            [#""notes":2,"tag":"margin""#, "zebra-alone", "zebra-line"]
        }) { w in ["cursor": s(PageCursor(shape: .tag, key: "0", id: w.idea).encoded)] },
        ReachArm(label: "list_tags · resumed after the tag only it wore", tool: "list_tags", shows: { _ in ["zebra-line"] },
                 after: .stale) { w in ["cursor": s(w.cursorOnItsTag)] },
    ]

    /// `list_books`' `notes` on the gatherings that assemble it, by a tag and by a star. A
    /// gathering is listed under its own grant or its wing's, and either reads every member
    /// the fence lets through, so the note's own grant can neither add to its count nor
    /// leave it: only the ways that start from the wing ask these.
    static let gatheringCountArms: [ReachArm] = [
        ReachArm(label: "list_books · what gatherings count", tool: "list_books", shows: { _ in
            [#""name":"Ideas","notes":3"#, #""name":"Stars","notes":2"#]
        }, needsTheWing: true) { _ in [:] },
        ReachArm(label: "list_books · what gatherings count, archived ones too", tool: "list_books", shows: { _ in
            [#""name":"Ideas","notes":3"#, #""name":"Stars","notes":2"#]
        }, needsTheWing: true) { _ in ["include_archived": true] },
    ]

    private static let itsTags: @Sendable (ReachWorld) -> [String] = { w in
        [#""notes":3,"tag":"idea""#, #""notes":2,"tag":"margin""#, #""notes":1,"tag":"zebra-alone","tag_id":"\#(w.itsTag)""#,
         #""notes":1,"tag":"zebra-line""#]
    }

    private static let starredNote: @Sendable (ReachWorld) -> [String] = { w in
        [#""id":"\#(w.gone)","starred":true"#]
    }

    private static func reading(_ label: String, _ asks: [String: Value], _ shows: [String]) -> ReachArm {
        ReachArm(
            label: "read_note · \(label)", tool: "read_note", shows: { w in [w.gone] + shows },
            after: .refuses(.note, missing: asks.merging(["note_id": s("no-such-note")]) { $1 })
        ) { w in asks.merging(["note_id": s(w.gone)]) { $1 } }
    }

    // MARK: - The world

    /// What both stores hold: Studio, its starred book "Lisbon" (one starred member, one
    /// note waiting at its Arrivals, both wearing #idea, the member's block #margin), a
    /// gathering of #idea and one of the starred, and an owned book with a note sent back to
    /// waiting at its Arrivals.
    private func build(_ h: ServerHarness) throws -> ReachWorld {
        let ops = h.operations
        var w = ReachWorld()
        w.studio = try ops.createWing(name: "Studio").id
        w.idea = try ops.createTag(name: "idea", wingID: w.studio).id
        w.margin = try ops.createTag(name: "margin", wingID: w.studio).id
        w.lisbon = try ops.createReading(name: "Lisbon", kind: .book, wingId: w.studio).id
        w.ideas = try ops.createReading(
            name: "Ideas", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(w.idea)), wingId: w.studio).id
        _ = try ops.createReading(
            name: "Stars", kind: .gathering, querySpec: try RuleGrammar.encode(.star), wingId: w.studio)
        for title in ["kept", "waiter"] {
            let note = try ops.createPost(title: title, wingId: w.studio)
            let block = try ops.newBlock(in: note.id, text: "\(title) words.", registeringUndo: false).block.id
            _ = try ops.applyTag(w.idea, toPost: note.id)
            if title == "kept" {
                w.kept = note.id
                _ = try ops.applyTag(w.margin, toBlock: block)
            } else {
                w.waiter = note.id
            }
        }
        _ = try ops.addPostToReading(w.kept, to: w.lisbon)
        _ = try ops.proposeNoteToBook(
            w.waiter, book: w.lisbon, provenance: .proposed(client: "claude-code", reason: "Stays."), undoLabel: "rung")
        for target in [StarTarget.post(w.kept), .reading(w.lisbon)] { try ops.setStarred(target, starred: true) }
        w.claim = try ops.createReading(name: "Claim", kind: .book, wingId: w.studio).id
        _ = try ops.setReadingOwned(w.claim, owned: true)
        w.contested = try ops.createPost(title: "contested", wingId: w.studio).id
        _ = try ops.proposeNoteToBook(
            w.contested, book: w.claim,
            provenance: .init(kind: .ownedElsewhere, at: Date(timeIntervalSince1970: 1_782_870_000)), undoLabel: "rung")
        return w
    }

    /// THE SUBJECT, wearing every fact an arm reads — on `hidden`'s ids and clock (a day
    /// behind, so it leads the Arrivals and the gathering, and so their first pages) — and the
    /// plain book `contested` stands in, which leaves with it.
    private func mintSubject(_ hidden: Operations, _ w: inout ReachWorld) throws {
        let note = try hidden.createPost(title: "gone", wingId: w.studio)
        let block = try hidden.newBlock(in: note.id, text: "zebra words.", registeringUndo: false)
        let take = try hidden.branchVariant(block.block.id, from: block.variant.id)
        try hidden.lockVariant(take.id)
        let comment = try hidden.addBlockComment(to: block.block.id, text: "zebra, taken back")
        try hidden.deleteBlockComment(comment.id)
        _ = try hidden.addReference(to: note.id, kind: .url, name: "zebra.example", url: "https://zebra.example")
        let book = try hidden.createReading(name: "Its own book", kind: .book, wingId: w.studio)
        _ = try hidden.addPostToReading(note.id, to: book.id)
        _ = try hidden.applyTag(w.idea, toPost: note.id)
        _ = try hidden.applyTag(w.margin, toBlock: block.block.id)
        w.itsTag = try hidden.createTag(name: "zebra-alone", wingID: w.studio).id
        _ = try hidden.applyTag(w.itsTag, toPost: note.id)
        _ = try hidden.applyTag(try hidden.createTag(name: "zebra-line", wingID: w.studio).id, toBlock: block.block.id)
        _ = try hidden.proposeNoteToBook(
            note.id, book: w.lisbon, provenance: .proposed(client: "another-client", reason: "Zebra reasons."),
            undoLabel: "rung")
        for target in [StarTarget.post(note.id), .reading(book.id)] { try hidden.setStarred(target, starred: true) }
        try hidden.lockPost(note.id)
        w.gone = note.id
        w.itsBook = book.id
        w.holder = try hidden.createReading(name: "Its holder", kind: .book, wingId: w.studio).id
        _ = try hidden.addPostToReading(w.contested, to: w.holder)
    }

    private struct Said: Equatable {
        let text: String
        let isError: Bool
    }

    /// One store's transcript: every arm asked, the subject taken out of reach, every arm
    /// asked again on the same connection — and what an id naming nothing hears there.
    /// `subject` nil mints it (the first store); else its ids are only passed as strings.
    private func transcript(
        _ way: OutOfReach, subject: ReachWorld?
    ) async throws -> (world: ReachWorld, before: [String: Said], after: [String: Said], missing: [String: Said]) {
        let h = try ServerHarness()
        defer { h.tearDown() }
        return try await h.within {
            var w = try build(h)
            let hidden = hiddenOperations(h)
            if let subject {
                w.gone = subject.gone
                w.itsBook = subject.itsBook
                w.itsTag = subject.itsTag
                w.holder = subject.holder
            } else {
                try mintSubject(hidden, &w)
            }
            let connection = try await h.connect(as: "claude-code")
            // Standing in every way: the waiting note's own grant, so what is left at
            // Lisbon's Arrivals is still there to be counted.
            _ = try h.approve("claude-code", spec(.read, .note, w.waiter))
            let client = try h.client("claude-code").id
            // And the owned book with the note waiting there — the note by a per-ask grant,
            // which a listing never spends and which still reads it under the fence its other
            // book's Private mark puts on it.
            _ = try h.operations.grantMCPAccess(client, spec(.read, .book, w.claim))
            _ = try h.operations.grantMCPAccess(client, spec(.read, .note, w.contested, .once))
            var reaching: [String] = []
            if way.startsFromTheWing {
                reaching = [try h.operations.grantMCPAccess(client, spec(.read, .wing, w.studio))]
            } else if subject == nil {
                reaching = [try hidden.grantMCPAccess(client, spec(.read, .note, w.gone)),
                            try hidden.grantMCPAccess(client, spec(.read, .book, w.itsBook)),
                            try hidden.grantMCPAccess(client, spec(.read, .book, w.holder))]
            }
            if way != .theWingGrantNarrowedToABook {
                _ = try h.operations.grantMCPAccess(client, spec(.read, .book, w.lisbon))
            }
            func ask(_ tool: String, _ arguments: [String: Value]) async throws -> Said {
                let answer = try await connection.client.callTool(name: tool, arguments: arguments)
                return Said(text: text(answer), isError: answer.isError == true)
            }
            var before: [String: Said] = [:], after: [String: Said] = [:], missing: [String: Said] = [:]
            let arms = Self.arms.filter { way.startsFromTheWing || !$0.needsTheWing }
            for arm in arms { before[arm.label] = try await ask(arm.tool, arm.args(w)) }
            switch way {
            case .itsOwnGrantRevoked, .theWingGrantRevoked:
                try h.operations.revokeMCPGrants(reaching)
            case .theWingGrantNarrowedToABook:
                _ = try h.operations.grantMCPAccess(client, spec(.read, .book, w.lisbon), replacing: reaching)
            case .madePrivate:
                if subject == nil {
                    _ = try hidden.setNotePrivate(w.gone, true)
                    for book in [w.itsBook, w.holder] { _ = try hidden.setBookPrivate(book, true) }
                }
            }
            for arm in arms {
                after[arm.label] = try await ask(arm.tool, arm.args(w))
                if case .refuses(_, let arguments) = arm.after { missing[arm.label] = try await ask(arm.tool, arguments) }
            }
            await h.hangUp(connection)
            return (w, before, after, missing)
        }
    }

    // MARK: - The pin

    @Test(arguments: OutOfReach.allCases)
    func whatLeftTheClientsReachAnswersAsIfItHadNeverBeen(_ way: OutOfReach) async throws {
        let with = try await transcript(way, subject: nil)
        let without = try await transcript(way, subject: with.world)
        let w = with.world
        for arm in Self.arms where way.startsFromTheWing || !arm.needsTheWing {
            let label = "\(way.rawValue) · \(arm.label)"
            let read = try #require(with.before[arm.label]), never = try #require(without.before[arm.label])
            #expect(!read.isError && read != never, "\(label): read before, and only there:\n\(read.text)\n\(never.text)")
            for shown in arm.shows(w) { #expect(read.text.contains(shown), "\(label): \(shown) in \(read.text)") }

            let left = try #require(with.after[arm.label]), none = try #require(without.after[arm.label])
            #expect(left == none, "\(label) still shows what left the client's reach:\n\(left.text)\n\(none.text)")
            #expect(MCPTwoStoreCatalogServerTests.hiddenIDs(in: left.text).isEmpty, "\(label): \(left.text)")
            #expect(!left.text.lowercased().contains("zebra"), "\(label): \(left.text)")
            switch arm.after {
            case .lists:
                #expect(!left.isError, "\(label): \(left.text)")
            case .followsTheWing:
                #expect(left.isError == (way != .madePrivate), "\(label): \(left.text)")
            case .stale:
                #expect(left == Said(text: MCPReadTools.staleCursorMessage, isError: true), "\(label): \(left.text)")
            case .refuses(let target, _):
                #expect(left == Said(text: MCPRefusalCopy.words(.notShared, target), isError: true), "\(label): \(left.text)")
                #expect(with.missing[arm.label] == left, "\(label): an id naming nothing hears the same")
            }
        }
    }

    /// Every arm's label is its own, and names a tool the door declares.
    @Test func everyArmIsItsOwnCall() {
        #expect(Set(Self.arms.map(\.label)).count == Self.arms.count)
        for arm in Self.arms { #expect(MCPToolCatalog.declaration(named: arm.tool) != nil, "\(arm.tool)") }
    }
}
