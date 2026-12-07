//
//  BookListAIMarksTests.swift
//  VariorumTests (Mac)
//
//  **VX-1108 — a book's List rows wear the AI marks, as Library rows do** (the
//  VX-1101 run, batch 2). Her words: *"i think that in the library view it
//  should show which items in the book have the AI mark - that doesn't need to
//  be present in any other view."* — RULED; it supersedes P-1036-B3-10's "no
//  AI marks" for List rows (QUESTIONS #285 L1-2); the Outline's cards stay
//  without them.
//
//  The laws are MCPSpec's and the Private mark's, UNCHANGED, and the faces
//  are the Library row's own (`CatalogNoteLine`'s `MCPSharedIcon`,
//  `PrivateMarkView`, `MCPAskGlyph`). These pins hold the NEW HOST to them:
//    · the HOLDS (the List's model, a real session, held by hand — the test
//      host's rule, the Book Panel pins' shape): an approved client's grant
//      reaches the row's note and a revoke takes it off; with no approved
//      client nothing reaches and nothing is marked, and one approval brings
//      both (the Library host's own gate pin, VX-272 / R-878-K3); a Private
//      note and a live Private book's members wear the mark;
//    · the HOST holds the gated reads over exactly the List's rows (a source
//      pin, the family's `everyHostHoldsTheMarksOfExactlyTheRowsItDraws`
//      shape) and declares the marks' doors (P-1);
//    · the FACE, one row mounted in a real window, both voices: a reached
//      row draws the icon, a Private one the eye, a waiting ask its glyph;
//      `ai_marks` off draws neither mark; the server off dims both; and the
//      row's measure does not move for a mark beyond what the Library's row
//      already does — a calm row measures exactly as the List's row did
//      before, a marked one exactly as the Library's row handed the same
//      marks, and the title's leading edge and baseline never move;
//    · the WHOLE BOOK mounted, the reads held: the List's rows draw the
//      marks — the shared icon on every note the grant reaches, the eye on
//      the Private one, which the grant never reaches — and the Outline's
//      cards draw neither.
//
//  A ruled feature: state and face pins, not red-on-old.
//
//  **The VX-1101 batch 2 fix pass** (two of these pins were wrong, the product
//  right — the run record's "BATCH 2 FIX PASS"): R-B2-1 — the face pin held a
//  marked row's HEIGHT to the calm row's, but in Terminal the shared icon's
//  glyph (W-UX-7's large, semibold scale) hangs below SF Mono's descent, so
//  the Library's own reached row stands about a point taller than its calm
//  one; the List's row is that row, and the brief bounds it by the Library's
//  row, so the oracle is now the Library's row handed the same marks.
//  R-B2-2 — the mounted pin expected the book grant to reach all four notes
//  and four icons, but its fourth note is Private, and a Private note is
//  fenced from every grant but a per-ask one naming it: three icons, one eye.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func marksSettle(_ condition: @MainActor () -> Bool) async throws -> Bool {
    for _ in 0..<300 {
        if condition() { return true }
        try await Task.sleep(for: .milliseconds(10))
    }
    return condition()
}

@MainActor
@discardableResult
private func approvedClient(_ ops: Operations, _ name: String = "claude-code") throws -> MCPClient {
    let client = try ops.recordMCPContact(name: name, version: "2")
    try ops.approveMCPClient(client.id, granting: nil)
    return client
}

private func alwaysGrant(
    _ rung: MCPGrantRule.Rung, _ kind: MCPGrantRule.ScopeKind, _ id: String
) -> Operations.MCPGrantSpec {
    .init(rung: rung, scopeKind: kind, scopeID: id, duration: .always)
}

/// A window's road as the windows build it (no sheet — the pins read faces).
@MainActor
private func listRoad(aiMarksOn: Bool = true, serverOn: Bool = true) -> MCPShareRoad {
    MCPShareRoad(
        canShare: true, serverOn: serverOn, aiMarksOn: aiMarksOn, open: { _ in },
        sheet: { _, _ in AnyView(EmptyView()) }, revoke: { _ in })
}

/// An approved client reaching a note through the open book.
private var openBookReach: [MCPPlaceReach] {
    [MCPPlaceReach(
        client: MCPClient(
            id: "vx1108-c", name: "claude-code", version: "2", state: .approved,
            firstSeenAt: "2026-07-01T00:00:00.000Z", lastSeenAt: "2026-07-01T00:00:00.000Z",
            decidedAt: nil),
        rung: .read, grant: nil, throughTitle: nil)]
}

// MARK: - The holds (the List's model, a real session)

@MainActor
@Suite("VX-1108 — the List's rows hold their AI marks (the gated reads, the window's notes)", .serialized, .leftWindowsLetGo)
struct BookListAIMarksHoldTests {
    @Test func anApprovedClientsGrantReachesTheRowsNoteAndARevokeTakesItOff() async throws {
        try await withMintLandingBook(posts: 3) { session, _, readingID, postIDs, _ in
            let ops = session.operations
            let claude = try approvedClient(ops)
            let list = BookListModel()
            let hold = Task { await list.holdReach(session: session, ids: postIDs) }
            defer { hold.cancel() }

            let granted = try ops.grantMCPAccess(claude.id, alwaysGrant(.edit, .note, postIDs[1]))
            #expect(try await marksSettle { list.reach[postIDs[1]]?.first?.grant?.id == granted },
                    "the row's note holds its reach")
            #expect(list.reach[postIDs[0]] == nil && list.reach[postIDs[2]] == nil, "…and no other row's")
            _ = try ops.grantMCPAccess(claude.id, alwaysGrant(.read, .book, readingID))
            #expect(try await marksSettle { list.reach[postIDs[0]]?.first?.throughTitle == "the allotment year" },
                    "a book grant reaches every row, the why naming the book")
            try ops.revokeMCPGrant(granted)
            #expect(try await marksSettle { list.reach[postIDs[1]]?.first?.grant?.id != granted },
                    "a revoke takes that grant off the row")
        }
    }

    /// The Library host's own gate pin, on the List: with no approved client
    /// (one denied holding a wing grant, one still asking, the open book on)
    /// no row is reached and none is marked; one approval brings both.
    @Test func noApprovedClientMeansNoRowWearsAMarkThenApprovalBringsThem() async throws {
        try await withMintLandingBook(posts: 2) { session, _, _, postIDs, _ in
            let ops = session.operations
            let denied = try approvedClient(ops, "denied")
            _ = try ops.grantMCPAccess(denied.id, alwaysGrant(.edit, .wing, ""))
            try ops.denyMCPClient(denied.id)
            _ = try ops.recordMCPContact(name: "asking", version: nil)
            try ops.setMCPSwitch(.openBook, on: true)
            _ = try ops.setNotePrivate(postIDs[0], true)

            let list = BookListModel()
            let reach = Task { await list.holdReach(session: session, ids: postIDs) }
            let marks = Task { await list.holdPrivateMarks(session: session, ids: postIDs) }
            defer {
                reach.cancel()
                marks.cancel()
            }
            try await Task.sleep(for: .milliseconds(300))
            // GUARD (green on any tree by nature) …
            #expect(list.reach.isEmpty, "no approved client: no row is reached")
            #expect(list.privateMarks.isEmpty, "…and none wears the eye (R-878-K3 — the gated read)")

            // … paired with its positive control: one approved client.
            try approvedClient(ops)
            #expect(try await marksSettle { list.reach[postIDs[1]]?.map(\.clientName) == ["claude-code"] },
                    "the open book reaches the rows once a client is approved")
            #expect(try await marksSettle { list.privateMarks[postIDs[0]]?.own == true },
                    "…and the Private note wears its mark")
        }
    }

    @Test func aPrivateNoteAndAPrivateBooksMembersWearTheMark() async throws {
        try await withMintLandingBook(posts: 3) { session, _, readingID, postIDs, _ in
            let ops = session.operations
            try approvedClient(ops)
            let list = BookListModel()
            let marks = Task { await list.holdPrivateMarks(session: session, ids: postIDs) }
            defer { marks.cancel() }
            _ = try ops.setNotePrivate(postIDs[2], true)
            #expect(try await marksSettle { list.privateMarks[postIDs[2]]?.own == true }, "its own mark")
            #expect(PrivateMarkFace.note(list.privateMarks[postIDs[2]]) == .ownNote(alsoVia: []))
            _ = try ops.setBookPrivate(readingID, true)
            #expect(try await marksSettle { list.privateMarks.count == 3 },
                    "a live Private book marks every member — via the book")
            #expect(PrivateMarkFace.note(list.privateMarks[postIDs[0]])
                    == .viaBooks([Queries.BookRef(id: readingID, name: "the allotment year")]),
                    "inside the book's own List the via-book eye names the book she is in (P-1101-B2-5)")
        }
    }
}

// MARK: - The host's reads and doors (source and registry)

@Suite("VX-1108 — the List holds the gated reads over its rows and declares the marks' doors", .leftWindowsLetGo)
struct BookListAIMarksHostTests {
    @Test func theListHoldsTheGatedReadsOverExactlyItsRows() throws {
        let app = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Variorum")
        let list = try String(
            contentsOf: app.appendingPathComponent("Features/BookView/BookListView.swift"), encoding: .utf8)
        #expect(list.contains("await list.holdReach(session: session, ids: model.entries.map(\\.postID))"),
                "the reach is held over the List's rows — the window's notes")
        #expect(list.contains("await list.holdPrivateMarks(session: session, ids: model.entries.map(\\.postID))"),
                "…and the marks over the same ids")
        #expect(list.contains("try Queries.mcpNoteReaches($0, noteIDs: ids)"), "the ONE rule's batched read")
        #expect(list.contains("await PrivateMarkHold.notes(session, ids)"), "the GATED marks hold (R-878-K3)")
        #expect(!list.contains("Queries.privateMarks("), "no ungated read")
    }

    @MainActor
    @Test func theBookDeclaresTheMarksDoorsItsListRenders() {
        let declared = Set(BookView.surfaceCapabilities)
        #expect(Set(MCPSharedIcon.surfaceCapabilities).isSubset(of: declared), "the icon and its popover's doors")
        #expect(Set(PrivateMarkView.noteSurfaceCapabilities).isSubset(of: declared), "the eye's doors")
        #expect(declared.contains(.mcpOpenAsk), "the waiting ask's glyph beside them")
    }
}

// MARK: - The face (one row, mounted)

@MainActor
@Suite("VX-1108 — a List row's AI marks, drawn", .serialized, .leftWindowsLetGo)
struct BookListAIMarksFaceTests {
    private func pump(_ seconds: TimeInterval = 0.03) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private struct Mounted {
        let window: NSWindow
        let hosting: NSHostingView<AnyView>
        @MainActor func close() {
            window.orderOut(nil)
            window.close()
        }
    }

    private func mount<V: View>(_ content: V) -> Mounted {
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 720, height: 90),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: AnyView(content.frame(width: 720, alignment: .topLeading)))
        hosting.frame = NSRect(x: 0, y: 0, width: 720, height: 90)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        for _ in 0..<14 {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
        }
        return Mounted(window: window, hosting: hosting)
    }

    /// One List row, wired as `BookListView.row` wires it.
    private func row(
        _ session: AppSession, _ entry: Queries.ReadingEntry, list: BookListModel,
        structure: BookStructureModel, tags: BookCardTagsModel, tokens: VoiceTokens
    ) -> BookListNoteRow {
        BookListNoteRow(
            session: session, entry: entry, tokens: tokens, tags: tags, list: list,
            selected: false, badge: nil, structure: structure,
            noteDoors: BookNoteTitleDoors(), noteRoads: BookNoteRoads(),
            onSelect: {}, onOpen: {})
    }

    /// **The two oracles — the shared line as the LIBRARY hands it.** With no
    /// mark (`marked: nil`): the List's row as it was drawn before VX-1108,
    /// the shared line with no mark arguments at all — the "pixel-same as
    /// today" oracle. With marks: the line handed exactly the three mark
    /// arguments a Library row is handed (`LibraryCatalogView`'s row —
    /// `askTarget: .note(id)`, `reach`, `privateMark`) — the "beyond what the
    /// Library's row already does" oracle (the VX-1101 batch 2 fix pass,
    /// R-B2-1: in Terminal the shared icon's glyph hangs below SF Mono's
    /// descent, so the Library's own reached row stands about a point taller
    /// than its calm one; the List's row is that row, and the brief bounds it
    /// by the Library's, never by zero).
    private func librarysRow(
        _ session: AppSession, _ entry: Queries.ReadingEntry, tokens: VoiceTokens,
        marked: (reach: [MCPPlaceReach], privateMark: Queries.PrivateMark)? = nil
    ) -> some View {
        LibraryListRow {
            CatalogNoteRowShell(
                postID: entry.postID, onClick: { _ in }, onDoubleClick: {}, recordsLibraryProbe: false
            ) {
                if let marked {
                    CatalogNoteLine(
                        tokens: tokens, title: entry.displayTitle, date: entry.entryDate,
                        tags: [], allTags: [], onTitleTap: nil, onApply: { _ in }, onRemove: { _ in },
                        stamp: CatalogRowStampFace(subject: .edited, stamp: nil),
                        badge: nil, badgePostID: entry.postID,
                        askTarget: .note(entry.postID),
                        reach: marked.reach,
                        privateMark: PrivateMarkFace.note(marked.privateMark)
                            .map { PrivateMarkDoor(mark: $0, subjectID: entry.postID, session: session) },
                        showsTags: false, tagUses: [:], appliedPaths: [])
                } else {
                    CatalogNoteLine(
                        tokens: tokens, title: entry.displayTitle, date: entry.entryDate,
                        tags: [], allTags: [], onTitleTap: nil, onApply: { _ in }, onRemove: { _ in },
                        stamp: CatalogRowStampFace(subject: .edited, stamp: nil),
                        badge: nil, badgePostID: entry.postID,
                        showsTags: false, tagUses: [:], appliedPaths: [])
                }
            }
        } background: {
            LibraryListRowPick(tokens: tokens, picked: false, subject: false)
        }
    }

    private struct Measure: Equatable, CustomStringConvertible {
        let height: CGFloat
        let titleLeading: CGFloat
        let titleBaseline: CGFloat
        var description: String { "h \(height) · title x \(titleLeading) · baseline \(titleBaseline)" }
    }

    #if DEBUG
    private func measure(_ mounted: Mounted) throws -> Measure {
        Measure(
            height: mounted.hosting.fittingSize.height,
            titleLeading: try #require(BaselineProbe.leadings["note.title"], "the title reported its edge"),
            titleBaseline: try #require(BaselineProbe.baseline("note.title"), "the title reported its baseline"))
    }
    #endif

    @Test(arguments: [ThemeVoice.terminal, .study])
    func aReachedRowDrawsTheIconAPrivateOneTheEyeAndMeasuresAsTheLibrarysRow(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 1) { session, db, readingID, postIDs, _ in
            let tokens = voice == .terminal ? VoiceTokens.terminalLight : VoiceTokens.studyLight
            let entries = try await db.read { try Queries.assembleReading($0, readingID: readingID) }
            let entry = try #require(entries.first)
            let structure = BookStructureModel(session: session, readingID: readingID)
            let suite = "BookListAIMarksFaceTests.\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let tags = BookCardTagsModel(readingID: readingID, defaults: defaults)

            // Today's row: the oracle.
            BaselineProbe.reset()
            let before = mount(librarysRow(session, entry, tokens: tokens))
            let today = try measure(before)
            before.close()

            // A calm List row now (no client reaches it, nothing Private).
            BaselineProbe.reset()
            PrivateMarkProbe.reset()
            let calmList = BookListModel()
            let calm = mount(row(session, entry, list: calmList, structure: structure, tags: tags, tokens: tokens))
            let calmMeasure = try measure(calm)
            #expect(MCPSharedIconProbe.frames(in: calm.window).isEmpty, "\(voice): a calm row draws no icon")
            #expect(PrivateMarkProbe.drawn[entry.postID] == nil, "\(voice): …and no eye")
            calm.close()
            #expect(abs(calmMeasure.height - today.height) <= 0.5
                    && abs(calmMeasure.titleLeading - today.titleLeading) <= 0.5
                    && abs(calmMeasure.titleBaseline - today.titleBaseline) <= 0.5,
                    "\(voice): a row with no mark measures as the List's row did (\(calmMeasure) vs \(today))")

            // A marked row: reached, Private.
            BaselineProbe.reset()
            PrivateMarkProbe.reset()
            let reached = openBookReach
            let mark = Queries.PrivateMark(own: true, viaBooks: [])
            let marked = BookListModel()
            marked.adoptReach([entry.postID: reached])
            marked.adoptPrivateMarks([entry.postID: mark])
            let drawn = mount(row(session, entry, list: marked, structure: structure, tags: tags, tokens: tokens))
            let markedMeasure = try measure(drawn)
            #expect(MCPSharedIconProbe.frames(in: drawn.window).count == 1, "\(voice): the reached row draws the icon")
            #expect(PrivateMarkProbe.drawn[entry.postID] == .ownNote(alsoVia: []), "\(voice): …and the eye")
            let shared = try #require(BaselineProbe.baseline("note.shared"), "\(voice): the icon reported its baseline")
            #expect(abs(shared - markedMeasure.titleBaseline) <= 1, "\(voice): the icon sits on the title's baseline")
            drawn.close()

            // The Library's own row handed the same marks — mounted AFTER the
            // List's marked row's probes are read, so its eye (the same mark
            // on the same id) can never touch them.
            BaselineProbe.reset()
            let library = mount(librarysRow(session, entry, tokens: tokens, marked: (reached, mark)))
            let libraryMeasure = try measure(library)
            library.close()

            // The row's measure does not move for a mark BEYOND what the
            // Library's row already does (the brief's line): the List's marked
            // row measures exactly as the Library's marked row — its height,
            // the title's leading edge and its baseline.
            let libraryMoves = libraryMeasure.height - today.height
            #expect(abs(markedMeasure.height - libraryMeasure.height) <= 0.5,
                    "\(voice): a marked row is exactly as tall as the Library's marked row (\(markedMeasure) vs \(libraryMeasure); the Library's own row moves \(libraryMoves) pt for its marks)")
            #expect(abs(markedMeasure.titleLeading - libraryMeasure.titleLeading) <= 0.5
                    && abs(markedMeasure.titleBaseline - libraryMeasure.titleBaseline) <= 0.5,
                    "\(voice): …its title where the Library's marked row puts it (\(markedMeasure) vs \(libraryMeasure))")
            // And the title itself never moves for a mark, in either voice.
            #expect(abs(markedMeasure.titleLeading - calmMeasure.titleLeading) <= 0.5,
                    "\(voice): the title's leading edge does not move for a mark (\(markedMeasure) vs \(calmMeasure))")
            #expect(abs(markedMeasure.titleBaseline - calmMeasure.titleBaseline) <= 0.5,
                    "\(voice): …nor its baseline (\(markedMeasure) vs \(calmMeasure))")
            _ = postIDs
        }
        #endif
    }

    @Test func theAIMarksSwitchOffDrawsNeitherAndTheServerOffDimsBoth() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 1) { session, db, readingID, _, _ in
            let tokens = VoiceTokens.fallback(for: .light)
            let entry = try #require(try await db.read { try Queries.assembleReading($0, readingID: readingID) }.first)
            let structure = BookStructureModel(session: session, readingID: readingID)
            let suite = "BookListAIMarksFaceTests.\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let tags = BookCardTagsModel(readingID: readingID, defaults: defaults)
            let list = BookListModel()
            list.adoptReach([entry.postID: openBookReach])
            list.adoptPrivateMarks([entry.postID: Queries.PrivateMark(own: true, viaBooks: [])])

            // `ai_marks` OFF: neither mark draws (a face rule — the reads stand).
            PrivateMarkProbe.reset()
            let off = mount(row(session, entry, list: list, structure: structure, tags: tags, tokens: tokens)
                .environment(\.mcpShareRoad, listRoad(aiMarksOn: false)))
            #expect(MCPSharedIconProbe.frames(in: off.window).isEmpty, "ai_marks off: no icon")
            #expect(PrivateMarkProbe.drawn[entry.postID] == nil, "ai_marks off: no eye")
            off.close()

            // The SERVER off: both still draw, both dimmed, the hover saying so.
            PrivateMarkProbe.reset()
            let dim = mount(row(session, entry, list: list, structure: structure, tags: tags, tokens: tokens)
                .environment(\.mcpShareRoad, listRoad(serverOn: false)))
            let icon = try #require(MCPSharedIconProbe.faces(in: dim.window).first, "the server off: the icon still draws")
            #expect(icon.dimmed, "…dimmed")
            let eye = try #require(PrivateMarkProbe.faces[entry.postID], "the server off: the eye still draws")
            #expect(eye.dimmed, "…dimmed too")
            #expect(icon.help.contains("The MCP server is off.") && eye.help.contains("The MCP server is off."),
                    "both hovers say why")
            dim.close()

            // And ON: both drawn, neither dimmed.
            PrivateMarkProbe.reset()
            let on = mount(row(session, entry, list: list, structure: structure, tags: tags, tokens: tokens)
                .environment(\.mcpShareRoad, listRoad()))
            #expect(MCPSharedIconProbe.faces(in: on.window).first?.dimmed == false, "the server on: the icon's full ink")
            #expect(PrivateMarkProbe.faces[entry.postID]?.dimmed == false, "…and the eye's")
            on.close()
        }
        #endif
    }
}

// MARK: - The whole book: the List draws them, the Outline does not

@MainActor
@Suite("VX-1108 — the List's rows wear the marks and the Outline's cards do not", .serialized, .leftWindowsLetGo)
struct BookListAIMarksMountedTests {
    private func pump(_ seconds: TimeInterval = 0.02) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    private func settle(_ window: NSWindow, _ hosting: NSView, turns: Int = 150, until done: () -> Bool = { false }) async {
        for _ in 0..<turns {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(10))
            if done() { return }
        }
    }

    @Test func theListsRowsDrawTheMarksAndTheOutlinesCardsDrawNeither() async throws {
        #if DEBUG
        try await withMintLandingBook(posts: 4) { session, db, readingID, postIDs, _ in
            let ops = session.operations
            let claude = try approvedClient(ops)
            _ = try ops.grantMCPAccess(claude.id, alwaysGrant(.read, .book, readingID))
            _ = try ops.setNotePrivate(postIDs[2], true)

            // The List's reads, held by hand (the test host's rule).
            let list = BookListModel()
            let reach = Task { await list.holdReach(session: session, ids: postIDs) }
            let marks = Task { await list.holdPrivateMarks(session: session, ids: postIDs) }
            defer {
                reach.cancel()
                marks.cancel()
            }
            // The premise (the VX-1101 batch 2 fix pass, R-B2-2): the book
            // grant reaches the THREE notes the fence leaves open — a Private
            // note is reached only by a per-ask grant naming it, never by a
            // book grant (`MCPGrantRule.reaches`) — and the Private one wears
            // the eye instead: the twins are opposite facts on one gate.
            let openNotes = postIDs.filter { $0 != postIDs[2] }
            #expect(try await marksSettle {
                Set(list.reach.keys) == Set(openNotes) && list.privateMarks[postIDs[2]] != nil
            }, "the premise: the book grant reaches the three open notes and the Private one wears its mark (reached \(list.reach.count), marked \(list.privateMarks.count))")
            #expect(list.reach[postIDs[2]] == nil, "…and never reaches the Private note (the fence)")

            let model = BookViewModel(session: session, readingID: readingID)
            await model.adopt(try await db.read { try Queries.assembleReading($0, readingID: readingID) })
            let structure = BookStructureModel(session: session, readingID: readingID)
            structure.adopt(try await db.read { db in
                .init(
                    reading: try Queries.reading(db, id: readingID),
                    sections: [], deletedSections: [], assignments: [:])
            })
            structure.mode = .outline
            PrivateMarkProbe.reset()
            BookListProbe.reset()
            let window = NSWindow(
                contentRect: NSRect(x: 60, y: 60, width: 1100, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: .aqua)
            defer {
                window.orderOut(nil)
                window.contentView = nil
                window.close()
            }
            let hosting = NSHostingView(
                rootView: BookView(
                    session: session, readingID: readingID, model: model, structure: structure, list: list)
                    .environment(ThemeStore(session: session))
                    .environment(\.mcpShareRoad, listRoad()))
            hosting.frame = NSRect(x: 0, y: 0, width: 1100, height: 700)
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
            await settle(window, hosting, turns: 60)
            #expect(MCPSharedIconProbe.frames(in: window).isEmpty, "the Outline's cards wear no shared icon")
            #expect(postIDs.allSatisfy { PrivateMarkProbe.drawn[$0] == nil }, "…and no Private eye")

            structure.mode = .list
            await settle(window, hosting, until: {
                Set(postIDs).isSubset(of: BookListProbe.appeared)
                    && MCPSharedIconProbe.frames(in: window).count == openNotes.count
                    && PrivateMarkProbe.drawn[postIDs[2]] != nil
            })
            #expect(Set(postIDs).isSubset(of: BookListProbe.appeared),
                    "the List's four rows stand (\(BookListProbe.appeared.count) appeared)")
            let icons = MCPSharedIconProbe.frames(in: window)
            #expect(icons.count == openNotes.count,
                    "the three open notes' rows each wear the icon, the Private note's none (\(icons.count) drawn)")
            #expect(Set(icons.map { Int($0.midY.rounded()) }).count == icons.count, "…one icon per row")
            #expect(PrivateMarkProbe.drawn[postIDs[2]] == .ownNote(alsoVia: []), "…and the Private note its eye")
            #expect(openNotes.allSatisfy { PrivateMarkProbe.drawn[$0] == nil }, "…and only it")
        }
        #endif
    }
}
