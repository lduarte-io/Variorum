//
//  MCPWingFacesTests.swift
//  VariorumTests (Mac)
//
//  THE WING ON THE WIRE, the app's faces: a client's wing move said as her
//  own door says it (and her sweep as ONE line — mockup §9), `show_in_app`'s
//  wing target delivered as her switcher's own act with the receipt naming
//  who moved her (VX-158 — mockup §7), the move's refusals in her words (her
//  door's frozen sentence through the server's hook; the divergence refusal
//  on the undo door), the activity lines. Plus a found defect (red-on-old): a
//  single act too long for the bar said "made 1 changes".
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
import VariorumMCP
@testable import Variorum

@MainActor
private func withSession<T>(_ body: @MainActor (AppSession, AppDatabase) async throws -> T) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 61))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

private func move(
    _ title: String?, to wingID: String, named wing: String, left: Int, client: String = "claude-code"
) -> MCPWriteReceipt {
    MCPWriteReceipt(
        clientName: client, act: .wingMove, targetID: wingID, targetTitle: wing, detail: title,
        show: .note(noteID: "n1", blockID: nil, select: nil), leftBooks: left)
}

@MainActor
@Suite("13n-c U6 — the wing on the wire: the app's faces", .serialized)
struct MCPWingFacesTests {
    // MARK: - The move's receipt (her door's words; her sweep, one line)

    @Test func aWingMoveSpeaksAsHerDoorDoesAndASweepIsOneLine() {
        #expect(MCPReceiptCopy.line([move("ch 7", to: "w1", named: "variorum", left: 0)])
                == "claude-code moved \u{201C}ch 7\u{201D} to \u{201C}variorum\u{201D} \u{00B7} \u{2325}\u{2318}Z undoes")
        #expect(MCPReceiptCopy.line([move("ch 7", to: "w1", named: "variorum", left: 1)])
                == "claude-code moved \u{201C}ch 7\u{201D} to \u{201C}variorum\u{201D} \u{2014} it left 1 book "
                    + "\u{00B7} \u{2325}\u{2318}Z undoes")
        #expect(MCPReceiptCopy.line([move("ch 7", to: "", named: "Home", left: 2)])
                == "claude-code moved \u{201C}ch 7\u{201D} to Home \u{2014} it left 2 books \u{00B7} \u{2325}\u{2318}Z undoes",
                "Home is a place-name, never quoted")
        // The mockup §9's own line overflows the bar's budget: the note's
        // title goes first (Open › opens it), never where it went or the books.
        #expect(MCPReceiptCopy.line([move("parser notes", to: "w1", named: "variorum", left: 2)])
                == "claude-code moved a note to \u{201C}variorum\u{201D} \u{2014} it left 2 books \u{00B7} "
                    + "\u{2325}\u{2318}Z undoes")
        let sweep = (1...14).map { move("note \($0)", to: "w1", named: "variorum", left: 1) }
        #expect(MCPReceiptCopy.line(sweep)
                == "claude-code moved 14 notes to \u{201C}variorum\u{201D} \u{00B7} \u{2325}\u{2318}Z undoes",
                "her sweep reads as one line")
        #expect(Operations.MCPWriteAct.wingMove.undoLabel(client: "claude-code") == "claude-code's wing move",
                "the Edit menu's “Undo claude-code's wing move”")
    }

    /// Bug-class, found tracing the wing move's line — the red: a single act
    /// whose line overflows the bar fell to "made 1 changes".
    @Test func aSingleActTooLongForTheBarSaysAChangeNeverOneChanges() {
        let long = MCPWriteReceipt(
            clientName: "claude-code", act: .note, targetID: "n1",
            targetTitle: String(repeating: "a very long title ", count: 4))
        #expect(MCPReceiptCopy.line([long]) == "claude-code made a change \u{00B7} \u{2325}\u{2318}Z undoes")
        let tagged = MCPWriteReceipt(
            clientName: "claude-code", act: .tag, targetID: "n1", targetTitle: "x",
            detail: String(repeating: "t", count: 60))
        #expect(MCPReceiptCopy.line([long, tagged]) == "claude-code made 2 changes \u{00B7} \u{2325}\u{2318}Z undoes")
    }

    // MARK: - show_in_app → a wing (her switcher's own act)

    @Test func showInAppToAWingSwitchesItAsHerSwitcherDoesAndSaysWho() async throws {
        try await withSession { (session: AppSession, db: AppDatabase) async throws in
            // VX-705 — STAGING ONLY: a move at once re-reads its place first (the press roads' gone
            // table), as a real show's wing always stands when the wire's read found it — so the
            // wing "w1" is staged as a row.
            let stamp = DateFormatter.variorumISO8601.string(from: Date(timeIntervalSince1970: 1_782_864_000))
            try await db.write { db in
                try db.execute(
                    sql: "INSERT INTO wing (id, name, position, created_at, updated_at) VALUES ('w1', 'variorum', 'a0', ?, ?)",
                    arguments: [stamp, stamp])
            }
            let door = MCPDoor(serverAllowed: false)
            door.attach(session: session)
            defer { door.detach() }
            let router = ShellRouter()
            let resting = router.workspace.focusedSelection
            door.standingProvider = { (.notFrontmost, router) }
            let target = MCPShowTarget.wing(wingID: "w1", name: "variorum", shownBy: "claude-code")
            // VX-676: behind, it is the ASK — nothing moved, no receipt; the
            // ask is dismissed before the move's own lines below.
            let request = MCPShowRequest.pin(target, dial: .moveAtOnce)
            #expect(await door.agentShow(request) == .offer)
            #expect(session.wing.currentID == "" && session.status.quietLine == nil, "behind: nothing moved, nothing said")
            let asked = try #require(door.showOffer)
            door.dismissShowOffer(asked.itemID)

            door.standingProvider = { (.frontmostMainWindow, router) }
            #expect(await door.agentShow(request) == .navigate)
            #expect(session.wing.currentID == "w1")
            let line = try #require(session.status.quietLine)
            #expect(line.text == "Now in \u{201C}variorum\u{201D} \u{2014} claude-code showed you this wing.")
            #expect(line.kind == .receipt, "a receipt — her receipt style governs it")
            #expect(router.workspace.focusedSelection == resting, "no pane moved: a wing scopes listings")

            session.status.clear()
            #expect(await door.agentShow(request) == .navigate)
            #expect(session.status.quietLine == nil, "already there: nothing moves, nothing is said")

            #expect(await door.agentShow(.pin(.wing(wingID: "", name: "Home", shownBy: "codex"), dial: .moveAtOnce)) == .navigate)
            #expect(session.wing.currentID == "")
            #expect(session.status.quietLine?.text == "Now in Home \u{2014} codex showed you this wing.")
        }
    }

    // MARK: - Her words on the move's refusals; the activity lines

    @Test func theMovesRefusalsSpeakHerWords() {
        #expect(MCPDoor.wingMoveFrozenWords("parser notes", "launch notes")
                == WingCopy.frozen("parser notes", book: "launch notes"),
                "the wire's frozen refusal IS her Move to Wing door's sentence — one source")
        let changed = OpsRefusalCopy.message(for: OperationError.wingMoveChangedSince(postID: "n-1"))
        #expect(changed.contains(WingCopy.moveToWingVerb), "the way through is named")
        #expect(!changed.contains("wingMoveChangedSince") && !changed.contains("n-1"), "never the raw enum")
        #expect(StructuralUndoCopy.undoFailed(changed).hasPrefix("Undo failed: That note joined a book"))
    }

    @Test func theActivitySaysTheMoveAndTheShow() {
        func line(_ act: String, kind: String, title: String) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "claude-code", act: act, targetKind: kind, targetID: "x", targetTitle: title,
                allowed: true, count: 1, at: "2026-10-11T00:00:00.000Z"))
        }
        #expect(line("move_note_to_wing", kind: "note", title: "ch 7")
                == "claude-code moved \u{201C}ch 7\u{201D} to another wing")
        #expect(line("show_in_app", kind: "wing", title: "variorum")
                == "claude-code showed you \u{201C}variorum\u{201D}")
    }

    /// **W-UX-13 — the red:** Activity said raw
    /// tool ids — "ux-walk was refused read_note on “a letter”", "… create_note
    /// on “Home” (3 times)" — beside natural rows ("claude-code read “…”"),
    /// and a handful of allowed acts fell to "used save_version". Every tool
    /// in the catalog, allowed or refused, once or many times, speaks the act
    /// table's words: never a tool id.
    @Test func activitySpeaksEveryActInWordsNeverAToolID() {
        for tool in MCPToolFacts.toolNames {
            for allowed in [true, false] {
                for count in [1, 3] {
                    for kind in ["note", "book", "wing"] {
                        let said = MCPPaneCopy.activityLine(MCPActivityFace.Line(
                            id: 1, clientName: "ux-walk", act: tool, targetKind: kind, targetID: "x",
                            targetTitle: "a letter", allowed: allowed, count: count, at: "2026-10-11T00:00:00.000Z"))
                        // A tool id as a whole word ("searched" is a word, "search" alone the id).
                        let saysID = said.range(of: "\\b\(tool)\\b", options: .regularExpression) != nil
                        #expect(!saysID && !said.contains("_"),
                                "\(tool) (\(allowed ? "allowed" : "refused"), ×\(count), \(kind)) said: \(said)")
                    }
                }
            }
        }
    }

    /// **VX-392:** `list_wings` — a client listing the wings
    /// shared with it, logged target-less like every listing — says so in
    /// words. Red on the tree before it: the walk above stays green there (the
    /// fallback says "used list wings" — no underscore, no tool id), so the
    /// words get their own pin.
    @Test func listWingsSpeaksItsOwnWords() {
        func said(allowed: Bool, count: Int) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "claude-code", act: "list_wings", targetKind: nil, targetID: nil,
                targetTitle: nil, allowed: allowed, count: count, at: "2026-10-18T00:00:00.000Z"))
        }
        #expect(said(allowed: true, count: 1) == "claude-code listed its shared wings")
        #expect(said(allowed: true, count: 3) == "claude-code listed its shared wings (3 times)")
        #expect(said(allowed: false, count: 1) == "claude-code was refused listing its shared wings")
    }

    /// **VX-1064:** `list_arrivals` — a client listing what waits at a book's
    /// Arrivals, logged on the book it sent, untitled like every listing — says so
    /// in words (the table's fallback would say "used list arrivals", which the
    /// walk above lets pass).
    @Test func listArrivalsSpeaksItsOwnWords() {
        func said(allowed: Bool, count: Int) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "claude-code", act: "list_arrivals", targetKind: "book", targetID: "x",
                targetTitle: nil, allowed: allowed, count: count, at: "2026-10-14T00:00:00.000Z"))
        }
        #expect(said(allowed: true, count: 1) == "claude-code listed a book\u{2019}s Arrivals")
        #expect(said(allowed: true, count: 3) == "claude-code listed a book\u{2019}s Arrivals (3 times)")
        #expect(said(allowed: false, count: 1) == "claude-code was refused listing a book\u{2019}s Arrivals")
        #expect(MCPToolFacts.rung(of: "list_arrivals") == .read)
        #expect(MCPToolFacts.scopes(of: "list_arrivals") == [.book, .wing], "a note or a gathering reaches no book")
    }

    /// **VX-1066:** `list_tags` — a client listing the tags the notes it can read wear,
    /// logged on the wing it sent or on nothing — says so in the same words either way
    /// (the table's fallback would say "used list tags", which the walk above lets pass).
    @Test func listTagsSpeaksItsOwnWords() {
        func said(allowed: Bool, count: Int, wing: String? = nil) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "claude-code", act: "list_tags", targetKind: wing == nil ? nil : "wing",
                targetID: wing, targetTitle: nil, allowed: allowed, count: count, at: "2026-10-14T00:00:00.000Z"))
        }
        for wing in [nil, "", "x"] as [String?] {
            #expect(said(allowed: true, count: 1, wing: wing) == "claude-code listed the tags on its shared notes")
            #expect(said(allowed: true, count: 3, wing: wing) == "claude-code listed the tags on its shared notes (3 times)")
            #expect(said(allowed: false, count: 1, wing: wing) == "claude-code was refused listing the tags on its shared notes")
        }
        #expect(MCPToolFacts.rung(of: "list_tags") == .read)
        #expect(MCPToolFacts.scopes(of: "list_tags") == [.note, .book, .gathering, .wing], "any grant reaches a note")
    }

    /// **VX-261:** `list_my_activity` — a client reading its OWN
    /// recent acts, logged target-less like every read — says so in words.
    /// Red on the tree before it: the walk above stays green there (the
    /// table's fallback says "used list my activity" — no underscore, no tool
    /// id), so the words get their own pin.
    @Test func listMyActivitySpeaksItsOwnWords() {
        func said(allowed: Bool, count: Int) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "claude-code", act: "list_my_activity", targetKind: nil, targetID: nil,
                targetTitle: nil, allowed: allowed, count: count, at: "2026-10-14T00:00:00.000Z"))
        }
        #expect(said(allowed: true, count: 1) == "claude-code checked its recent activity")
        #expect(said(allowed: true, count: 3) == "claude-code checked its recent activity (3 times)")
        #expect(said(allowed: false, count: 1) == "claude-code was refused checking its recent activity")
    }

    /// **The red:** a TWO-SIDED act logs
    /// the side that refused — the wing move's DESTINATION wing, the add's and
    /// the filing's BOOK — and the line spoke it as the thing moved ("refused
    /// moving “research” to another wing", research being the wing). Each side
    /// is said as itself, the note left unnamed where the log never named it;
    /// and a target whose title did not resolve falls back on ITS kind's noun
    /// ("making a book in a wing", never "… in a note").
    @Test func aTwoSidedRefusalNamesTheSideThatRefused() {
        func said(_ act: String, kind: String, title: String?, allowed: Bool = false) -> String {
            MCPPaneCopy.activityLine(MCPActivityFace.Line(
                id: 1, clientName: "ux-walk", act: act, targetKind: kind, targetID: "x", targetTitle: title,
                allowed: allowed, count: 1, at: "2026-10-11T00:00:00.000Z"))
        }
        // The destination side.
        #expect(said("move_note_to_wing", kind: "wing", title: "research")
                == "ux-walk was refused moving a note to \u{201C}research\u{201D}")
        #expect(said("add_note_to_book", kind: "book", title: "diary")
                == "ux-walk was refused adding a note to \u{201C}diary\u{201D}")
        #expect(said("file_note_in_chapter", kind: "book", title: "diary")
                == "ux-walk was refused filing a note in a chapter of \u{201C}diary\u{201D}")
        // The note side keeps its words.
        #expect(said("move_note_to_wing", kind: "note", title: "ch 7")
                == "ux-walk was refused moving \u{201C}ch 7\u{201D} to another wing")
        #expect(said("add_note_to_book", kind: "note", title: "ch 7")
                == "ux-walk was refused adding \u{201C}ch 7\u{201D} to a book")
        #expect(said("file_note_in_chapter", kind: "note", title: "ch 7")
                == "ux-walk was refused filing \u{201C}ch 7\u{201D} in a chapter")
        // A title that did not resolve: the noun follows the logged kind.
        #expect(said("create_book", kind: "wing", title: nil) == "ux-walk was refused making a book in a wing")
        #expect(said("create_note", kind: "book", title: nil) == "ux-walk was refused making a note in a book")
        #expect(said("move_note_to_wing", kind: "wing", title: nil) == "ux-walk was refused moving a note to a wing")
        #expect(said("add_note_to_book", kind: "book", title: nil) == "ux-walk was refused adding a note to a book")
        #expect(said("show_in_app", kind: "wing", title: nil) == "ux-walk was refused showing you a wing")
        #expect(said("show_in_app", kind: "book", title: nil, allowed: true) == "ux-walk showed you a book")
        #expect(said("read_note", kind: "note", title: nil) == "ux-walk was refused reading a note")
    }

    // MARK: - The live round's staging (DEBUG-only, env-gated — `ScaleFixture`'s wing part)

    @Test func theScaleSeedsWingPartMintsTheLiveRoundsWorldOnce() async throws {
        try await withSession { (session: AppSession, db: AppDatabase) async throws in
            let ops = session.operations
            let client = try ops.recordMCPContact(name: "claude-code", version: "1")
            try ops.approveMCPClient(client.id, granting: nil)
            let request = ScaleFixture.Request(notes: 3, longBlocks: 1, wing: 1)
            #expect(ScaleFixture.Request.parse("notes=30,long=1,books=20,shelves=3,wing=1")
                    == ScaleFixture.Request(notes: 30, longBlocks: 1, books: 20, shelves: 3, wing: 1))
            #expect(try await ScaleFixture.seed(session: session, request: request))
            let (wing, gathering) = try await db.read { db in
                (try Wing.fetchOne(db, sql: "SELECT * FROM wing WHERE name = ?", arguments: [ScaleFixture.wingName]),
                 try Reading.fetchOne(db, sql: "SELECT * FROM reading WHERE name = ?",
                                      arguments: [ScaleFixture.gatheringName]))
            }
            let wingID = try #require(wing?.id)
            #expect(gathering?.kind == .gathering && gathering?.wingId == wingID)
            let members = try await db.read { try Queries.assembleReading($0, readingID: gathering!.id) }
            #expect(members.count == 3, "three #parser notes gathered")
            let fenced = try await db.read { db in
                try Queries.mcpNoteFacts(db, noteIDs: members.map(\.postID)).values.filter { $0.fence != nil }.count
            }
            #expect(fenced == 1, "one of them Private — the member a wing grant must never list")
            let grants = try await db.read { try Queries.mcpGrants($0, clientID: client.id) }
            #expect(grants.map { "\($0.rung.rawValue)·\($0.scopeKind.rawValue)·\($0.scopeID)" }.sorted()
                    == ["edit·wing·", "write_new·wing·\(wingID)"], "her sweep's two grants (staging)")
            #expect(try await ScaleFixture.seed(session: session, request: request) == false, "a relaunch mints nothing")
        }
    }
}
