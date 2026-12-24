import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-146, the read (A-1169-3, `notes/plans/vx-1169-execution-plan.md`) — A NOTE'S
// REFERENCES on `read_note`, end to end over a real socket. `with_references: true`
// adds what her reference panel lists, in its order: each reference's id, its kind, its
// name when it has one and, on a URL reference, its address. A file reference is read
// as its name and kind only — never its bookmark, a path, its bytes or her remembered
// page. Asked for by name only; a note with none answers an empty list; a saved
// version's read carries none.

private func spec(
    _ kind: MCPGrantRule.ScopeKind, _ id: String, _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: .read, scopeKind: kind, scopeID: id, duration: duration)
}

private func call(
    _ connection: HarnessConnection, _ arguments: [String: Value], tool: String = "read_note"
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: tool, arguments: arguments)
}

private func references(_ answer: [String: Any]) -> [[String: Any]]? {
    answer["references"] as? [[String: Any]]
}

@Suite("VX-146 — read_note carries a note's references when asked", .serialized)
struct MCPReadReferencesServerTests {
    /// A bookmark whose bytes read as a path, so a leak of either is seen.
    private static let bookmark = Data("/Users/someone/Desktop/Paper.pdf".utf8)
    private static let page = #"{"page":41}"#

    private struct World {
        var book = "", note = "", bare = "", blockIDs: [String] = []
        /// In the panel's order: the file, the named link, the bare link.
        var file = "", named = "", unnamed = ""
    }

    /// A two-block note in "drafts" holding a file, a named link and a link with no name —
    /// the file moved to the top, another link removed — and a second note holding none.
    private func build(_ h: ServerHarness) throws -> World {
        let ops = h.operations
        var w = World()
        w.book = try ops.createReading(name: "drafts", kind: .book).id
        w.note = try ops.createPost(title: "sourced").id
        w.bare = try ops.createPost(title: "unsourced").id
        for id in [w.note, w.bare] {
            _ = try ops.addPostToReading(id, to: w.book)
            for words in ["One.", "Two."] {
                w.blockIDs.append(try ops.newBlock(in: id, text: words, registeringUndo: false).block.id)
            }
        }
        w.named = try ops.addReference(
            to: w.note, kind: .url, name: "example.com", url: "https://example.com/a?b=c&d=é").id
        let gone = try ops.addReference(to: w.note, kind: .url, name: "gone", url: "https://gone.example").id
        w.unnamed = try ops.addReference(to: w.note, kind: .url, url: "https://plain.example/page").id
        w.file = try ops.addReference(to: w.note, kind: .file, name: "Paper.pdf", fileBookmark: Self.bookmark).id
        try ops.updateReferenceViewState(w.file, viewState: Self.page)
        try ops.reorderReference(w.file, to: .start)
        try ops.removeReference(gone)
        return w
    }

    /// The panel's rows in the panel's order, byte for byte: each with its id and kind, a
    /// name only where it has one, an address only on a link — and the file as its name and
    /// kind alone. Asking implies the JSON form.
    @Test func theAnswerCarriesThePanelsRowsInItsOrder() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let answer = try await call(connection, ["note_id": .string(w.note), "with_references": true])
            try #require(answer.isError != true, "\(text(answer))")
            #expect(text(answer).contains(#""references":[{"kind":"file","name":"Paper.pdf","reference_id":"\#(w.file)"},"#
                + #"{"kind":"url","name":"example.com","reference_id":"\#(w.named)","url":"https://example.com/a?b=c&d=é"},"#
                + #"{"kind":"url","reference_id":"\#(w.unnamed)","url":"https://plain.example/page"}]"#), "\(text(answer))")
            #expect(try references(json(answer))?.compactMap { $0["reference_id"] as? String }
                    == (try await h.database.read { try Queries.references($0, containerID: w.note).map(\.id) }),
                    "the panel's own listing")
            for never in ["/Users/", "Desktop", Self.bookmark.base64EncodedString(), "page\":41", "view_state", "bookmark",
                          "gone.example"] {
                #expect(!text(answer).contains(never), "never \(never): \(text(answer))")
            }
            await h.hangUp(connection)
        }
    }

    /// Asked for by name only: every other form of a note that holds references is what it
    /// was before it held any, and a note that holds none answers an empty list.
    @Test func nothingIsSaidUnlessAskedAndNoneIsAnEmptyList() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let unasked: [[String: Value]] = [
                [:], ["with_ids": true], ["ids_only": true], ["limit": 1], ["with_ids": true, "with_references": false],
                ["with_tray": true, "with_versions": true, "with_lenses": true, "with_lineage": true],
            ]
            var held: [String] = []
            for asks in unasked {
                held.append(text(try await call(connection, asks.merging(["note_id": .string(w.note)]) { $1 })))
                #expect(!held.last!.contains("reference") && !held.last!.contains("example"), "\(asks): \(held.last!)")
            }
            let asked = text(try await call(connection, ["note_id": .string(w.note), "with_references": true]))
            for id in [w.file, w.named, w.unnamed] { try h.operations.removeReference(id) }
            for (asks, before) in zip(unasked, held) {
                #expect(text(try await call(connection, asks.merging(["note_id": .string(w.note)]) { $1 })) == before, "\(asks)")
            }
            let emptied = text(try await call(connection, ["note_id": .string(w.note), "with_references": true]))
            #expect(emptied.contains(#""references":[]"#), "\(emptied)")
            #expect(emptied.replacingOccurrences(of: #""references":[],"#, with: "") == held[1],
                    "with_ids and the one key, nothing else")
            #expect(asked != emptied)
            let bare = try json(try await call(connection, ["note_id": .string(w.bare), "with_references": true]))
            #expect(references(bare)?.isEmpty == true, "a note that never held one: an empty list, not an absent key")
            await h.hangUp(connection)
        }
    }

    /// The list is the note's, so it rides the first page and no later one; it composes with
    /// `ids_only`.
    @Test func itRidesTheFirstPageOnly() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            for extra in [[:], ["ids_only": true]] as [[String: Value]] {
                let asks = extra.merging(["note_id": .string(w.note), "with_references": true, "limit": 1]) { $1 }
                let first = try json(try await call(connection, asks))
                #expect(references(first)?.count == 3)
                let next = try #require(first["next_cursor"] as? String)
                let second = try json(try await call(connection, asks.merging(["cursor": .string(next)]) { $1 }))
                #expect((second["blocks"] as? [Any])?.count == 1 && second["references"] == nil)
            }
            await h.hangUp(connection)
        }
    }

    /// A saved version holds no reference rows (the save copies the blocks, never the
    /// panel), and its read refuses nothing and carries no list: asked or not, the same
    /// bytes. A row put on the version's own container by hand is not the live read's either.
    @Test func aSavedVersionsReadCarriesNone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let version = try h.operations.saveNoteVersion(w.note).post.id
            #expect(try await h.database.read { try Queries.references($0, containerID: version) }.isEmpty)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let moment: [String: Value] = ["note_id": .string(w.note), "version_id": .string(version), "with_ids": true]
            func both() async throws -> (plain: String, asked: String) {
                let asked = try await call(connection, moment.merging(["with_references": true]) { $1 })
                #expect(asked.isError != true)
                return (text(try await call(connection, moment)), text(asked))
            }
            let resting = try await both()
            #expect(resting.asked == resting.plain && !resting.asked.contains("reference"), "\(resting.asked)")
            _ = try h.operations.addReference(to: version, kind: .url, name: "odd", url: "https://odd.example")
            let after = try await both()
            #expect(after.asked == resting.plain, "\(after.asked)")
            await h.hangUp(connection)
        }
    }

    /// The read's own decision: an unshared note, a Private one and an id naming nothing
    /// answer one byte-identical shape whether or not the references are asked for, and a
    /// once grant is spent by the one read.
    @Test func theReadsOwnDecisionAnswersTheAsk() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let unshared = try h.operations.createPost(title: "not shared").id
            let fenced = try h.operations.createPost(title: "fenced").id
            _ = try h.operations.addPostToReading(fenced, to: w.book)
            for id in [unshared, fenced] {
                _ = try h.operations.addReference(to: id, kind: .url, name: "secret.example", url: "https://secret.example")
            }
            _ = try h.operations.setNotePrivate(fenced, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let missing = try await call(connection, ["note_id": "no-such-note"])
            #expect(missing.isError == true)
            for id in [unshared, fenced, "no-such-note"] {
                let asked = try await call(connection, ["note_id": .string(id), "with_references": true])
                #expect(asked.isError == true && text(asked) == text(missing), "\(id): \(text(asked))")
            }

            let once = try await h.connect(as: "codex")
            _ = try h.approve("codex", spec(.note, w.note, .once))
            let first = try await call(once, ["note_id": .string(w.note), "with_references": true])
            #expect(try references(json(first))?.count == 3)
            let second = try await call(once, ["note_id": .string(w.note), "with_references": true])
            #expect(second.isError == true && text(second) == text(missing), "the once grant is one read: \(text(second))")
            await h.hangUp(once)
            await h.hangUp(connection)
        }
    }

    /// A URL reference whose address is a file on her Mac (her add door takes one) is a
    /// path, so its address stays home: the row says its id, kind and name.
    @Test func aFileAddressIsNeverSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            var local: [String] = []
            for address in ["file://localhost/Users/someone/notes.html", "FILE:///Users/someone/other.html"] {
                local.append(try h.operations.addReference(to: w.bare, kind: .url, name: "localhost", url: address).id)
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let answer = try await call(connection, ["note_id": .string(w.bare), "with_references": true])
            #expect(text(answer).contains(#""references":["# + local.map {
                #"{"kind":"url","name":"localhost","reference_id":"\#($0)"}"#
            }.joined(separator: ",") + "]"), "\(text(answer))")
            #expect(!text(answer).contains("someone"))
            await h.hangUp(connection)
        }
    }

    /// The list is bounded as the read's other note-wide lists are: past the cap it says so,
    /// never a silent drop.
    @Test func pastTheCapTheListSaysSo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            var added: [String] = []
            for index in 0..<MCPNoteStructure.carriageCap {
                added.append(try h.operations.addReference(
                    to: w.bare, kind: .url, name: "r\(index)", url: "https://r.example/\(index)").id)
            }
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let asks: [String: Value] = ["note_id": .string(w.bare), "with_references": true]
            let full = try json(try await call(connection, asks))
            #expect(references(full)?.compactMap { $0["reference_id"] as? String } == added)
            #expect(full["references_truncated"] == nil, "at the cap, everything is there")
            _ = try h.operations.addReference(to: w.bare, kind: .url, name: "one more", url: "https://r.example/last")
            let past = try json(try await call(connection, asks))
            #expect(references(past)?.compactMap { $0["reference_id"] as? String } == added)
            #expect(past["references_truncated"] as? Bool == true)
            await h.hangUp(connection)
        }
    }

    /// The argument is declared, a boolean, and `read_note`'s alone; the description says
    /// what comes back.
    @Test func theArgumentIsDeclaredOnReadNoteAlone() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try build(h)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.book, w.book))
            let wrong = try await call(connection, ["note_id": .string(w.note), "with_references": "yes"])
            #expect(wrong.isError == true && text(wrong) == "with_references must be true or false.")
            let exported = try await call(connection, ["note_id": .string(w.note), "with_references": true], tool: "export_note")
            #expect(exported.isError == true
                    && text(exported) == MCPArgumentSchema.words(tool: "export_note", undeclared: ["with_references"]))
            let properties = try #require(MCPToolCatalog.readNote.inputSchema.objectValue?["properties"]?.objectValue)
            #expect(properties["with_references"]?.objectValue?["type"] == "boolean")
            for needle in ["with_references: true", "reference_id"] {
                #expect(MCPToolCatalog.readNote.description.contains(needle), "the description says \(needle)")
            }
            await h.hangUp(connection)
        }
    }
}
