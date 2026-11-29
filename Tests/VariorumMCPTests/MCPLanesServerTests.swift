import Dependencies
import Foundation
import GRDB
import MCP
import Testing

@testable import VariorumCore
@testable import VariorumMCP
@testable import VariorumMCPSocket

// VX-1079 (the VX-1085 run, batch 6 — R-1036-16; R-1085-6) — a gathering's LANES
// on the wire, end to end over the socket: `create_gathering`'s birth lanes
// (write new on the wing), `set_gathering_lanes` (the lanes replaced whole, at
// edit on the gathering's place, one client-named undo), and `move_note_to_lane`
// (her drag's one act at edit on the note, the gathering readable; R-1085-6's
// refusal naming the tag and `allow_removing` proceeding). The refusals: a
// readable book hears that lanes are a gathering's; a hidden gathering answers
// as a missing id, byte for byte. Features: no red-on-old owed (the tools did
// not exist).

private func spec(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String,
    _ duration: MCPGrantRule.Duration = .always
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: duration)
}

private func call(
    _ connection: HarnessConnection, _ name: String, _ arguments: [String: Value]
) async throws -> (content: [Tool.Content], isError: Bool?) {
    try await connection.client.callTool(name: name, arguments: arguments)
}

@Suite("VX-1079 — a gathering's lanes on the wire", .serialized)
struct MCPLanesServerTests {
    /// A Studio wing (the client's EDIT wing) with a weekly gathering — rule
    /// `#week`, tags monday · tuesday · thursday · done — and one more wing.
    private struct World {
        let studio: String
        let gathering: String
        let tags: [String: String]
    }

    private func world(_ h: ServerHarness, lanes: Bool = true) throws -> World {
        let ops = h.operations
        let studio = try ops.createWing(name: "Studio")
        var tags: [String: String] = [:]
        for path in ["week", "monday", "tuesday", "thursday", "done"] {
            tags[path] = try ops.createTag(name: path, wingID: studio.id).id
        }
        let gathering = try ops.createReading(
            name: "This week", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tags["week"]!)),
            wingId: studio.id)
        if lanes {
            try ops.setGatheringLanes(gathering.id, lanes: [
                .init(rule: .tag(tags["monday"]!)), .init(rule: .tag(tags["tuesday"]!)),
                .init(name: "Thursday, not done", rule: .and([.tag(tags["thursday"]!), .not(.tag(tags["done"]!))])),
            ])
        }
        return World(studio: studio.id, gathering: gathering.id, tags: tags)
    }

    private func note(_ h: ServerHarness, _ w: World, _ title: String, _ paths: [String]) throws -> String {
        let post = try h.operations.createPost(title: title, wingId: w.studio)
        _ = try h.operations.newBlock(in: post.id, text: "Words of \(title).", registeringUndo: false)
        for path in paths { _ = try h.operations.applyTag(w.tags[path]!, toPost: post.id) }
        return post.id
    }

    private func worn(_ h: ServerHarness, _ postID: String) throws -> [String] {
        try h.database.read {
            try String.fetchAll($0, sql: """
                SELECT t.path FROM post_tag pt JOIN tag t ON t.id = pt.tag_id
                WHERE pt.post_id = ? AND pt.deleted_at IS NULL ORDER BY t.path
                """, arguments: [postID])
        }
    }

    private func readingCount(_ h: ServerHarness) throws -> Int? {
        try h.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM reading") }
    }

    private func status(_ h: ServerHarness, _ readingID: String, _ postID: String) throws -> String? {
        try h.database.read {
            try String.fetchOne(
                $0, sql: "SELECT status FROM reading_post WHERE reading_id = ? AND post_id = ? AND deleted_at IS NULL",
                arguments: [readingID, postID])
        }
    }

    private func lanes(_ h: ServerHarness, _ id: String) throws -> String? {
        try h.database.read { try String.fetchOne($0, sql: "SELECT lanes FROM reading WHERE id = ?", arguments: [id]) }
    }

    // MARK: - create_gathering's lanes

    /// Born with its lanes: a path a lane, `{rule, name}` a named lane, the
    /// missing tags minted once in the wing; the answer says the lanes as
    /// stored; the one undo takes the gathering whole.
    @Test func aGatheringIsBornWithItsLanes() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .wing, studio.id))
            let result = try await call(connection, "create_gathering", [
                "name": .string("Week"), "wing_id": .string(studio.id),
                "rule": .object(["or": .array([.object(["tag": .string("week/monday")]),
                                               .object(["tag": .string("week/later")])])]),
                "lanes": .array([.string("#week/monday"),
                                 .object(["rule": .object(["tag": .string("week/later")]), "name": .string("Later")])]),
            ])
            #expect(result.isError != true, "\(text(result))")
            let answer = try json(result)
            let id = try #require(answer["gathering_id"] as? String)
            #expect(answer["minted_tags"] as? Int == 3, "week, week/monday, week/later — once each")
            let said = try #require(answer["lanes"] as? [[String: Any]])
            #expect(said.map { $0["lane_index"] as? Int } == [0, 1])
            #expect(said.map { $0["heading"] as? String } == ["monday", "Later"])
            #expect(said.map { $0["name"] as? String } == [nil, "Later"], "name only when set")
            #expect((said[0]["rule"] as? [String: Any])?["tag"] as? String == "week/monday")
            #expect(try lanes(h, id) != nil)
            #expect(h.undoStack.topLabel == "claude-code's gathering")
            // No lanes: the answer is byte-unchanged (no lanes key).
            let plain = try json(try await call(connection, "create_gathering", [
                "name": .string("Plain"), "wing_id": .string(studio.id), "rule": .object(["tag": .string("week")]),
            ]))
            #expect(plain["lanes"] == nil)
            await h.hangUp(connection)
        }
    }

    /// VX-606 reaches inside a lane object (an undeclared key refuses the call
    /// before anything is read or written); a lane in neither shape is said.
    @Test func aLaneObjectIsClosedAndAShapelessLaneIsSaid() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let studio = try h.operations.createWing(name: "Studio")
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.writeNew, .wing, studio.id))
            let extra = try await call(connection, "create_gathering", [
                "name": .string("Week"), "wing_id": .string(studio.id), "rule": .object(["tag": .string("week")]),
                "lanes": .array([.object(["rule": .object(["tag": .string("week")]), "colour": .string("sea")])]),
            ])
            #expect(extra.isError == true && text(extra).hasPrefix("lanes[0].colour isn't an argument"), "\(text(extra))")
            let shapeless = try await call(connection, "create_gathering", [
                "name": .string("Week"), "wing_id": .string(studio.id), "rule": .object(["tag": .string("week")]),
                "lanes": .array([.int(3)]),
            ])
            #expect(shapeless.isError == true && text(shapeless) == MCPWriteTools.laneItemWords("lanes[0]"))
            #expect(try readingCount(h) == 0)
            await h.hangUp(connection)
        }
    }

    // MARK: - set_gathering_lanes

    /// The lanes replaced whole at edit on the wing: the answer, the receipt,
    /// ONE client-named undo; the same lanes again write nothing; `[]` clears.
    @Test func theLanesAreReplacedWholeWithOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h, lanes: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let landed = try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.gathering), "lanes": .array([.string("monday"), .string("friday")]),
            ])
            #expect(landed.isError != true, "\(text(landed))")
            let answer = try json(landed)
            #expect(answer["changed"] as? Bool == true && answer["minted_tags"] as? Int == 1, "friday minted")
            #expect((answer["lanes"] as? [[String: Any]])?.map { $0["heading"] as? String } == ["monday", "friday"])
            #expect(h.receipts.value.map(\.act) == [.gatheringLanes] && h.receipts.value.first?.targetTitle == "This week")
            #expect(h.undoStack.topLabel == "claude-code's gathering lanes")
            let stored = try lanes(h, w.gathering)
            let depth = h.undoStack.depth
            let same = try json(try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.gathering), "lanes": .array([.string("monday"), .string("friday")]),
            ]))
            #expect(same["changed"] as? Bool == false && h.undoStack.depth == depth && h.receipts.value.count == 1)
            #expect(try lanes(h, w.gathering) == stored)
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try lanes(h, w.gathering) == nil, "one undo puts the old (no) lanes back")
            _ = try h.undoStack.redo(with: h.writeOperations)
            let cleared = try json(try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.gathering), "lanes": .array([]),
            ]))
            #expect(cleared["changed"] as? Bool == true && (cleared["lanes"] as? [Any])?.isEmpty == true)
            #expect(try lanes(h, w.gathering) == nil)
            await h.hangUp(connection)
        }
    }

    /// VX-357 on this door: a lane's name holding U+0000 is stored without it
    /// and the answer counts it (and every rule path's).
    @Test func aLaneNamesNullIsRemovedAndCounted() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h, lanes: false)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let landed = try json(try await call(connection, "set_gathering_lanes", [
                "book_id": .string(w.gathering),
                "lanes": .array([.object(["rule": .object(["tag": .string("monday")]), "name": .string("Mon\u{0}day")])]),
            ]))
            #expect(landed[MCPNullCharacters.answerKey] as? Int == 1)
            #expect((landed["lanes"] as? [[String: Any]])?.first?["name"] as? String == "Monday")
            await h.hangUp(connection)
        }
    }

    /// A readable BOOK hears that lanes are a gathering's; a gathering the
    /// client can't reach answers exactly as an id naming nothing; a READ
    /// grant on the gathering hears the rung and raises her ask.
    @Test func aBookIsSaidAHiddenGatheringIsTheOneShapeAndReadIsTooLow() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h, lanes: false)
            let book = try h.operations.createReading(name: "Letters", kind: .book, wingId: w.studio)
            let elsewhere = try h.operations.createWing(name: "Elsewhere")
            let hidden = try h.operations.createReading(
                name: "Hidden", kind: .gathering, querySpec: try RuleGrammar.encode(.star), wingId: elsewhere.id)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let onBook = try await call(connection, "set_gathering_lanes", [
                "book_id": .string(book.id), "lanes": .array([.string("monday")]),
            ])
            #expect(onBook.isError == true && text(onBook) == MCPWriteTools.notAGatheringWords("Letters"))
            let onHidden = try await call(connection, "set_gathering_lanes", [
                "book_id": .string(hidden.id), "lanes": .array([.string("monday")]),
            ])
            let onNothing = try await call(connection, "set_gathering_lanes", [
                "book_id": .string("00000000-0000-0000-0000-00000000FFFF"), "lanes": .array([.string("monday")]),
            ])
            #expect(onHidden.isError == true && text(onHidden) == text(onNothing), "hidden reads as missing")
            #expect(try lanes(h, hidden.id) == nil)
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .gathering, w.gathering))
            let low = try await call(reader, "set_gathering_lanes", [
                "book_id": .string(w.gathering), "lanes": .array([.string("monday")]),
            ])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .gathering && h.asks.value.last?.rung == .edit)
            await h.hangUp(reader)
            await h.hangUp(connection)
        }
    }

    // MARK: - the reads say lanes

    /// `list_notes` on a laned gathering lists lane by lane — each note with
    /// its lane and its also-lanes — and heads the answer with every lane (an
    /// EMPTY one too) counting only the notes the client can READ (a Private
    /// note filed under monday never counts — R-825), the unfiled counted
    /// apart; `list_books` carries the lanes as set_gathering_lanes takes them.
    @Test func theReadsSayTheLanesAndCountReadableNotesOnly() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let m = try note(h, w, "m", ["week", "monday"])
            let t1 = try note(h, w, "t1", ["week", "tuesday"])
            let t2 = try note(h, w, "t2", ["week", "tuesday", "thursday"])
            let x = try note(h, w, "x", ["week"])
            let hidden = try note(h, w, "hidden", ["week", "monday"])
            _ = try h.operations.setNotePrivate(hidden, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let listed = try json(try await call(connection, "list_notes", ["book_id": .string(w.gathering)]))
            let notes = try #require(listed["notes"] as? [[String: Any]])
            #expect(notes.compactMap { $0["id"] as? String } == [m, t1, t2, x], "lane by lane, the unfiled last")
            #expect(notes.map { $0["lane"] as? String } == ["monday", "tuesday", "tuesday", nil])
            #expect(notes[3]["lane_index"] is NSNull && notes[3]["lane"] is NSNull)
            #expect(notes[2]["also_lane_indexes"] as? [Int] == [2])
            #expect(notes[2]["also_lanes"] as? [String] == ["Thursday, not done"])
            let headers = try #require(listed["lanes"] as? [[String: Any]])
            #expect(headers.map { $0["heading"] as? String } == ["monday", "tuesday", "Thursday, not done"])
            #expect(headers.map { $0["notes"] as? Int } == [1, 2, 0], "readable rows only; the empty lane kept")
            #expect(listed["unfiled"] as? Int == 1)
            let books = try json(try await call(connection, "list_books", [:]))
            let entry = (books["books"] as? [[String: Any]] ?? []).first { $0["id"] as? String == w.gathering }
            let lanes = try #require(entry?["lanes"] as? [[String: Any]])
            #expect(lanes.map { $0["heading"] as? String } == ["monday", "tuesday", "Thursday, not done"])
            #expect(lanes.map { $0["name"] as? String } == [nil, nil, "Thursday, not done"])
            // A laneless gathering's answers are byte-unchanged: no lane keys.
            let plain = try h.operations.createReading(
                name: "Plain", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(w.tags["week"]!)),
                wingId: w.studio)
            let plainListed = try json(try await call(connection, "list_notes", ["book_id": .string(plain.id)]))
            #expect(plainListed["lanes"] == nil && plainListed["unfiled"] == nil)
            #expect((plainListed["notes"] as? [[String: Any]])?.first?["lane"] == nil)
            await h.hangUp(connection)
        }
    }

    /// The headers count THIS listing: with a tag filter, only the notes
    /// wearing it; paged, every page carries the whole listing's headers.
    @Test func theLaneHeadersCountTheFilteredListingOnEveryPage() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            _ = try note(h, w, "m", ["week", "monday"])
            _ = try note(h, w, "t1", ["week", "tuesday"])
            _ = try note(h, w, "t2", ["week", "tuesday", "done"])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let filtered = try json(try await call(connection, "list_notes", [
                "book_id": .string(w.gathering), "tag": .string("done"),
            ]))
            #expect((filtered["lanes"] as? [[String: Any]])?.map { $0["notes"] as? Int } == [0, 1, 0])
            let first = try json(try await call(connection, "list_notes", [
                "book_id": .string(w.gathering), "limit": .int(1),
            ]))
            let second = try json(try await call(connection, "list_notes", [
                "book_id": .string(w.gathering), "limit": .int(1), "cursor": .string(first["next_cursor"] as? String ?? ""),
            ]))
            let counts = { (o: [String: Any]) in (o["lanes"] as? [[String: Any]])?.map { $0["notes"] as? Int } }
            #expect(counts(first) == [1, 2, 0] && counts(second) == [1, 2, 0])
            await h.hangUp(connection)
        }
    }

    // MARK: - move_note_to_lane

    /// Her drag on the wire: the tags on and off, the answer naming the lane,
    /// the receipt, ONE client-named undo putting every tag back; a note
    /// already there writes nothing.
    @Test func aNoteMovesBetweenLanesWithOneUndo() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let n = try note(h, w, "plan", ["week", "tuesday"])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let moved = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(0),
            ])
            #expect(moved.isError != true, "\(text(moved))")
            #expect(text(moved) == #"{"added_tags":["monday"],"book_id":"\#(w.gathering)","changed":true,"lane":"monday","lane_index":0,"note_id":"\#(n)","removed_tags":["tuesday"]}"#)
            #expect(try worn(h, n) == ["monday", "week"])
            #expect(h.receipts.value.map(\.act) == [.laneMove] && h.receipts.value.first?.detail == "monday")
            #expect(h.undoStack.topLabel == "claude-code's lane move")
            let depth = h.undoStack.depth
            let again = try json(try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(0),
            ]))
            #expect(again["changed"] as? Bool == false && h.undoStack.depth == depth && h.receipts.value.count == 1)
            // Ladder round 1, O-F6 / Fa-F4: the answer names the lane from the
            // act (already there), byte-equal to what the re-read said.
            #expect(again["lane_index"] as? Int == 0 && again["lane"] as? String == "monday")
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try worn(h, n) == ["tuesday", "week"])
            let unfiled = try json(try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "unfiled": .bool(true),
            ]))
            #expect(unfiled["lane_index"] is NSNull && unfiled["lane"] is NSNull)
            #expect(try worn(h, n) == ["week"])
            await h.hangUp(connection)
        }
    }

    /// R-1085-6, verbatim: where her ask would fire (the destination leaves
    /// out a tag the note wears), the wire REFUSES naming the tag — nothing
    /// written — and `allow_removing` naming it proceeds, still one undo.
    @Test func theAskIsARefusalNamingTheTagAndAllowRemovingProceeds() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let n = try note(h, w, "plan", ["week", "monday", "done"])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let asked = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(2),
            ])
            #expect(asked.isError == true)
            #expect(text(asked) == MCPWriteTools.removesTagsWords(.init(laneName: "Thursday, not done", tagPaths: ["done"])))
            #expect(text(asked).contains("allow_removing: [\"done\"]") && text(asked).contains("#done"))
            #expect(try worn(h, n) == ["done", "monday", "week"] && h.receipts.value.isEmpty, "nothing written")
            let allowed = try json(try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(2),
                "allow_removing": .array([.string("#done")]),
            ]))
            #expect(allowed["changed"] as? Bool == true && allowed["lane"] as? String == "Thursday, not done")
            #expect(Set(allowed["removed_tags"] as? [String] ?? []) == ["monday", "done"])
            #expect(try worn(h, n) == ["thursday", "week"])
            _ = try h.undoStack.undo(with: h.writeOperations)
            #expect(try worn(h, n) == ["done", "monday", "week"], "one undo puts #done back too")
            await h.hangUp(connection)
        }
    }

    /// The planner's refusals speak her door's words through the one chain —
    /// a lane that isn't there, a star lane — never a raw case.
    @Test func thePlannersRefusalsAreHerWords() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            try h.operations.setGatheringLanes(w.gathering, lanes: [
                .init(rule: .tag(w.tags["monday"]!)), .init(name: "Starred", rule: .star),
            ])
            let n = try note(h, w, "plan", ["week", "monday"])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let gone = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(7),
            ])
            #expect(gone.isError == true && text(gone) == GatheringLanes.MoveBlocker.noSuchLane.reason)
            let star = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(1),
            ])
            #expect(star.isError == true && text(star) == GatheringLanes.MoveBlocker.starLane(name: "Starred").reason)
            #expect(try worn(h, n) == ["monday", "week"])
            await h.hangUp(connection)
        }
    }

    /// The PLACE first: a gathering the client can't read answers as an id
    /// naming nothing even when it may edit the note; a READ note grant hears
    /// the rung (edit) with her ask raised on the note.
    @Test func theGatheringMustBeReadableAndTheNoteEditable() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let n = try note(h, w, "plan", ["week", "tuesday"])
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .note, n))
            let hidden = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(0),
            ])
            let nothing = try await call(connection, "move_note_to_lane", [
                "book_id": .string("00000000-0000-0000-0000-00000000FFFF"), "note_id": .string(n), "lane_index": .int(0),
            ])
            #expect(hidden.isError == true && text(hidden) == text(nothing))
            #expect(try worn(h, n) == ["tuesday", "week"])
            let reader = try await h.connect(as: "reader")
            _ = try h.approve("reader", spec(.read, .gathering, w.gathering))
            let low = try await call(reader, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(0),
            ])
            #expect(low.isError == true && text(low).contains(MCPRefusalCopy.askedSentence), "\(text(low))")
            #expect(h.asks.value.last?.scopeKind == .note && h.asks.value.last?.rung == .edit)
            #expect(try worn(h, n) == ["tuesday", "week"])
            await h.hangUp(reader)
            await h.hangUp(connection)
        }
    }

    /// A-809-11 on this road: the move's tag is an applying act HEARD AS THE
    /// CLIENT'S — a Private book collecting it bells the note, never seats it.
    @Test func theMovesTagBellsAtAPrivateBook() async throws {
        let h = try ServerHarness()
        defer { h.tearDown() }
        try await h.within {
            let w = try world(h)
            let n = try note(h, w, "plan", ["week", "tuesday"])
            let vault = try h.operations.createReading(
                name: "Vault", kind: .book, querySpec: try RuleGrammar.encode(.tag(w.tags["monday"]!)),
                wingId: w.studio)
            _ = try h.operations.setBookPrivate(vault.id, true)
            let connection = try await h.connect(as: "claude-code")
            _ = try h.approve("claude-code", spec(.edit, .wing, w.studio))
            let moved = try await call(connection, "move_note_to_lane", [
                "book_id": .string(w.gathering), "note_id": .string(n), "lane_index": .int(0),
            ])
            #expect(moved.isError != true, "\(text(moved))")
            #expect(try status(h, vault.id, n) == "arrival", "the wire's applying act bells where membership fences")
            await h.hangUp(connection)
        }
    }
}
