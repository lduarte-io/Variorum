//
//  DeadGatheringFacesTests.swift
//  VariorumTests
//
//  A deleted tag's leftover gathering and an archived one, and an open book
//  that is gone (VX-1327):
//
//  - The Outline draws the page's sentence whole, at the page's width, in
//    both voices. Read on the mounted face through the empty state's oracle
//    (`BookEmptyStateProbe`): the words as drawn against the same words with
//    no line limit at the same width. RED ON OLD: drawn in the controls row's
//    width, one line, cut off.
//  - List, Read ▸ Pages and Book draw the longest sentence whole too, each
//    face read under its own key. RED ON OLD: cut after two lines.
//  - An open book's page leaves for the Bookcase when its book is gone,
//    whatever the road (her tag delete, the page's own door, an operation
//    any client or sync lands), and stays while the book is still there. The
//    page's model reports a reading it had been showing that went; the shell
//    wires it through `BookView`'s own `onBookDeleted`. RED ON OLD: nothing
//    heard a tombstone that did not come through the page's own door.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

/// A face that draws the empty state's line in flow, by the name its site
/// passes `BookEmptyStateLine` (the line's key in the oracle).
enum EmptyLineFace: String, CaseIterable, Sendable {
    case outline, list, pages, book

    var mode: BookViewMode {
        switch self {
        case .outline: .outline
        case .list: .list
        case .pages: .read
        case .book: .spread
        }
    }

    var readForm: BookStructureModel.ReadForm { self == .pages ? .pages : .flow }

    /// How wide the real app lays the longest sentence out on this face in
    /// an 880-point window with the sidebar and the book's panel showing
    /// (measured).
    func widthAtAnOrdinaryWindow(_ voice: ThemeVoice) -> CGFloat {
        switch (self, voice) {
        case (.outline, .terminal): 234
        case (.outline, _): 281
        case (.list, .terminal): 242
        case (.list, _): 292
        case (.pages, .terminal), (.book, .terminal): 280
        case (.pages, _), (.book, _): 324
        }
    }
}

@MainActor
@Suite(
    "VX-1327 — the Outline's empty sentence drawn whole; an open book's page leaves when its book is gone, whatever the road",
    .serialized, .leftWindowsLetGo)
struct DeadGatheringFacesTests {
    private func pump() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.02))
    }

    /// A gathering whose four tags were all deleted — the longest shape of
    /// the sentence ("…tags its rule needs, #alpha-walk, #beta-walk and 2
    /// more, were deleted.").
    private func withDeadGathering(
        voice: ThemeVoice,
        _ body: @MainActor (AppSession, AppDatabase, Reading, ThemeStore) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            // Live uuids: the oracle keys on the gathering's id.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1327))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let tags = try ["alpha-walk", "beta-walk", "gamma-walk", "delta-walk"].map { try ops.createTag(name: $0) }
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.and(tags.map { .tag($0.id) })))
            for tag in tags { try ops.deleteTag(tag.id, removing: .empty) }
            try ops.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            try await body(session, db, gathering, theme)
        }
    }

    /// The longest sentence the app can say: two whole long paths and a count
    /// of the rest, 147 characters.
    private static let longestSentence = "This gathering can never show a note: tags its rule needs, "
        + "#projects/novel/chapter-drafts, #projects/novel/revision-notes and 2 more, were deleted."

    /// A gathering whose rule needs four sub-tags of one parent, the parent
    /// deleted (one delete takes the subtree): its page says
    /// `longestSentence`.
    private func withLongestSentenceGathering(
        voice: ThemeVoice, _ body: @MainActor (AppSession, Reading, ThemeStore) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1404))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let projects = try ops.createTag(name: "projects")
            let novel = try ops.createTag(parent: projects.id, name: "novel")
            let needs = try ["chapter-drafts", "revision-notes", "research-notes", "outline-notes"]
                .map { try ops.createTag(parent: novel.id, name: $0) }
            let gathering = try ops.createReading(
                name: "the novel", kind: .gathering,
                querySpec: try RuleGrammar.encode(.and(needs.map { .tag($0.id) })))
            try ops.deleteTag(projects.id, removing: .empty)
            try ops.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            try await body(session, gathering, theme)
        }
    }

    // MARK: - The empty line drawn whole, on every face

    /// What the oracle settled on for one mount: the line on screen, or nil,
    /// and every line that stood under the key at the end. On the main actor,
    /// as the oracle's records are.
    @MainActor
    private struct EmptyLineReading {
        var line: BookEmptyStateProbe.Drawn?
        var held: [BookEmptyStateProbe.Drawn]

        /// What the oracle held, for a failing `#require`: how many lines
        /// stood under the key, and each one's words' length, size and whole
        /// height.
        var heldWords: String {
            "the oracle held \(held.count) line(s) under the key" + held.map {
                "; \($0.words.count) characters drawn \($0.shown.width) × \($0.shown.height), whole \($0.whole)"
            }.joined()
        }
    }

    /// The empty-state line `face` draws for `reading` — the page's own layout,
    /// mounted in `theme` in a window `width` points wide, the book in `mode`
    /// (and `readForm`): the ONE line standing under that face's key that
    /// reads `expected` with its whole height, once it holds still for ten
    /// turns. While two lines stand the reading waits (a hand-over midway:
    /// the leaving line is laid out once more with the new words before it
    /// leaves); two still standing at the end is refused, never picked from.
    private func drawnEmptyLine(
        _ session: AppSession, _ reading: Reading, _ theme: ThemeStore, voice: ThemeVoice, expected: String,
        width: CGFloat = 1100, face: EmptyLineFace = .outline
    ) async -> EmptyLineReading {
        let model = BookViewModel(session: session, readingID: reading.id)
        let structure = BookStructureModel(session: session, readingID: reading.id)
        structure.mode = face.mode
        structure.readForm = face.readForm
        let observe = [Task { await model.start() }, Task { await structure.start() }]
        let window = NSWindow(
            contentRect: NSRect(x: 60, y: 60, width: width, height: 760),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .aqua)
        let hosting = NSHostingView(rootView: BookView(
            session: session, readingID: reading.id, model: model, structure: structure)
            .environment(theme))
        hosting.frame = NSRect(x: 0, y: 0, width: width, height: 760)
        window.contentView = hosting
        window.orderFrontRegardless()
        defer {
            for task in observe { task.cancel() }
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
        let key = BookEmptyStateProbe.key(reading.id, face: face.rawValue)
        // A line of an earlier mount of this book is not this mount's.
        BookEmptyStateProbe.forget(key)
        var drawn: BookEmptyStateProbe.Drawn?
        var held: [BookEmptyStateProbe.Drawn] = []
        var still = 0
        for _ in 0..<250 {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            // The book's first reading seeds its default mode once; the face
            // asked for is put back.
            if structure.mode != face.mode { structure.mode = face.mode }
            if structure.readForm != face.readForm { structure.readForm = face.readForm }
            held = BookEmptyStateProbe.lines(key)
            guard theme.settings.voice == voice, held.count == 1, let now = held.first,
                  now.words == expected, now.whole > 0
            else {
                still = 0
                continue
            }
            still = now == drawn ? still + 1 : 0
            drawn = now
            if still >= 10 { break }
        }
        return EmptyLineReading(line: held.count == 1 && held.first == drawn ? drawn : nil, held: held)
    }

    /// `drawnEmptyLine`, the window narrowed (from 760 points, by the
    /// overshoot, up to five mounts) until the line is laid out no wider than
    /// `narrowest`. Answers the last mount's reading and its window's width.
    private func narrowedEmptyLine(
        _ session: AppSession, _ reading: Reading, _ theme: ThemeStore, voice: ThemeVoice, expected: String,
        face: EmptyLineFace, narrowest: CGFloat
    ) async -> (reading: EmptyLineReading, width: CGFloat) {
        var width: CGFloat = 760
        var drawn = EmptyLineReading(line: nil, held: [])
        for _ in 0..<5 {
            drawn = await drawnEmptyLine(
                session, reading, theme, voice: voice, expected: expected, width: width, face: face)
            guard let shown = drawn.line?.shown, shown.width > narrowest else { break }
            width -= shown.width - narrowest + 4
        }
        return (drawn, width)
    }

    @Test(arguments: [ThemeVoice.study, .terminal])
    func theOutlineDrawsTheWholeSentence(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withDeadGathering(voice: voice) { session, _, gathering, theme in
            let expected = "This gathering can never show a note: tags its rule needs, #alpha-walk, #beta-walk "
                + "and 2 more, were deleted."
            let reading = await drawnEmptyLine(session, gathering, theme, voice: voice, expected: expected)
            let line = try #require(
                reading.line, "(\(voice)) the Outline drew the dead gathering's sentence — \(reading.heldWords)")
            #expect(line.shown.height >= line.whole - 0.5,
                    "(\(voice)) the sentence is drawn whole, not cut off: drawn \(line.shown), whole \(line.whole)")
            #expect(line.shown.width > 300, "(\(voice)) it is given the page's width, not the controls row's: \(line.shown)")
        }
        #endif
    }

    /// **The longest sentence at an ordinary narrow page, drawn whole.** A
    /// gathering whose rule needs four sub-tags of one parent, the parent
    /// deleted (one delete takes the subtree): the sentence names the first
    /// two by their whole paths and counts the rest — 147 characters with two
    /// long unbroken paths. The window narrows until the sentence is laid out
    /// no wider than 240 points, in both voices: an ordinary page, since the
    /// real app lays this sentence 205 to 281 points wide in an 800 to
    /// 880-point window with the sidebar and the book's panel showing. There
    /// it needs five lines (13 pt system, 16 pt a line, measured). RED ON
    /// OLD: the in-flow line was limited to four lines, and the fifth was cut.
    @Test(arguments: [ThemeVoice.study, .terminal])
    func theOutlineDrawsTheLongestSentenceWholeAtTheNarrowestPage(voice: ThemeVoice) async throws {
        #if DEBUG
        try await withLongestSentenceGathering(voice: voice) { session, gathering, theme in
            let narrowest: CGFloat = 240
            let (reading, width) = await narrowedEmptyLine(
                session, gathering, theme, voice: voice, expected: Self.longestSentence,
                face: .outline, narrowest: narrowest)
            let line = try #require(reading.line, "(\(voice)) the Outline drew the sentence — \(reading.heldWords)")
            try #require(line.shown.width <= narrowest,
                         "(\(voice)) premise: laid out at the narrowest usable page, \(line.shown) at a \(width)-point window")
            // `whole` above four lines (64 points) is what makes the old limit
            // cut; at four or fewer the finding is hollow and this is green on
            // both trees.
            #expect(line.shown.height >= line.whole - 0.5,
                    "(\(voice)) the sentence is drawn whole, not cut off: drawn \(line.shown), whole \(line.whole)")
        }
        #endif
    }

    /// **The longest sentence on List, Read ▸ Pages and Book, drawn whole.**
    /// The same gathering, each face mounted through the page's own layout and
    /// read under its own key; the window narrows until the sentence is laid
    /// out no wider than the real app lays it out on that face in an
    /// 880-point window, with the sidebar and the book's panel showing (List
    /// 292 points in Study and 242 in Terminal; Pages and Book 324 and 280).
    /// There it needs more than two lines. RED ON OLD: the three faces limited
    /// the line to two lines, and the rest was cut.
    @Test(arguments: [ThemeVoice.study, .terminal], [EmptyLineFace.list, .pages, .book])
    func theOtherFacesDrawTheLongestSentenceWhole(voice: ThemeVoice, face: EmptyLineFace) async throws {
        #if DEBUG
        try await withLongestSentenceGathering(voice: voice) { session, gathering, theme in
            let narrowest = face.widthAtAnOrdinaryWindow(voice)
            let (reading, width) = await narrowedEmptyLine(
                session, gathering, theme, voice: voice, expected: Self.longestSentence,
                face: face, narrowest: narrowest)
            let line = try #require(
                reading.line, "(\(voice), \(face)) the face drew the sentence — \(reading.heldWords)")
            try #require(line.shown.width <= narrowest,
                         "(\(voice), \(face)) premise: laid out at an ordinary window's width, \(line.shown) at a \(width)-point window")
            #expect(line.shown.height >= line.whole - 0.5,
                    "(\(voice), \(face)) the sentence is drawn whole, not cut off: drawn \(line.shown), whole \(line.whole)")
        }
        #endif
    }

    /// **An ARCHIVED gathering's sentence** (P-1232-B5-3's line): it
    /// sat in the same out-of-flow line under the controls row, at that row's
    /// width, and was cut off; like a dead gathering's it is drawn whole. No
    /// note can arrive under an archived gathering until she unarchives it,
    /// which redraws the page. RED ON OLD: one line in the controls row's width.
    @Test(arguments: [ThemeVoice.study, .terminal])
    func theOutlineDrawsTheArchivedGatheringsSentenceWhole(voice: ThemeVoice) async throws {
        #if DEBUG
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1375))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let gathering = try ops.createReading(
                name: "walks", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            let note = try ops.createPost(title: "a walk")
            _ = try ops.applyTag(walk.id, toPost: note.id)
            try ops.archiveReading(gathering.id)
            try ops.setThemeVoice(voice)
            let theme = ThemeStore(session: session)
            let observing = Task { await theme.start() }
            defer { observing.cancel() }
            let reading = await drawnEmptyLine(
                session, gathering, theme, voice: voice, expected: BookEmptyStateCopy.archivedGathering)
            let line = try #require(
                reading.line, "(\(voice)) the Outline drew the archived gathering's sentence — \(reading.heldWords)")
            #expect(line.shown.height >= line.whole - 0.5,
                    "(\(voice)) the sentence is drawn whole, not cut off: drawn \(line.shown), whole \(line.whole)")
        }
        #endif
    }

    /// **The oracle's record is the line's that wrote it.** The Outline draws
    /// its empty line from two sites under one key, and when the page's
    /// reading lands the in-flow line records BEFORE the overlay's line leaves
    /// (a SwiftUI order, measured): the leaving line must not clear the drawn
    /// line's record, and the drawn line's record holds nothing of the other's.
    /// Pure over the probe, no view. RED ON OLD: the release cleared whatever
    /// the key held, so the sentence pins above read nil.
    @Test func aLineLeavingKeepsTheRecordAnotherLineWrote() {
        #if DEBUG
        let key = BookEmptyStateProbe.key("oracle-\(UUID().uuidString)", face: "outline")
        defer { BookEmptyStateProbe.forget(key) }
        let overlay = UUID()
        let inFlow = UUID()
        BookEmptyStateProbe.record(
            key, owner: overlay, words: "This book has no notes yet.", shown: CGSize(width: 108, height: 32))
        BookEmptyStateProbe.record(key, owner: overlay, whole: 32)

        BookEmptyStateProbe.record(
            key, owner: inFlow, words: "the in-flow sentence", shown: CGSize(width: 525, height: 16))
        #expect(BookEmptyStateProbe.lines(key).last
                    == .init(words: "the in-flow sentence", shown: CGSize(width: 525, height: 16), whole: 0),
                "the new line's record starts fresh: the other line's whole is not in it")
        BookEmptyStateProbe.record(key, owner: inFlow, whole: 16)

        BookEmptyStateProbe.release(key, owner: overlay)
        #expect(BookEmptyStateProbe.lines(key)
                    == [.init(words: "the in-flow sentence", shown: CGSize(width: 525, height: 16), whole: 16)],
                "the overlay's line leaving keeps the in-flow line's record")

        BookEmptyStateProbe.release(key, owner: inFlow)
        #expect(BookEmptyStateProbe.lines(key).isEmpty, "the drawn line leaving clears its own record")
        #endif
    }

    /// **A leaving line never writes over the record of a line that stays.**
    /// The hosted page's own order, measured at an 1100-point window: the
    /// out-of-flow line records the book's line; the in-flow line records the
    /// sentence, 543 × 32, whole 32; the out-of-flow line, on its way out, is
    /// laid out once more with the sentence, squeezed: drawn 26.5 × 16, whole
    /// 512, and records that; then it leaves. What a reader gets is
    /// the in-flow line's record, its whole height included. Pure over the
    /// probe, no view. RED ON OLD: the key held one record, so the leaving
    /// line's last layout started it afresh as its own and its release
    /// cleared it, and the sentence pins above read nothing.
    @Test func aLeavingLineNeverWritesOverTheRecordOfALineThatStays() {
        #if DEBUG
        let key = BookEmptyStateProbe.key("oracle-\(UUID().uuidString)", face: "outline")
        defer { BookEmptyStateProbe.forget(key) }
        let outOfFlow = UUID()
        let inFlow = UUID()
        let sentence = "This gathering can never show a note: tags its rule needs, #alpha-walk, #beta-walk "
            + "and 2 more, were deleted."
        let staying = BookEmptyStateProbe.Drawn(words: sentence, shown: CGSize(width: 543, height: 32), whole: 32)

        BookEmptyStateProbe.record(
            key, owner: outOfFlow, words: "This book has no notes yet.", shown: CGSize(width: 165, height: 16))
        BookEmptyStateProbe.record(key, owner: outOfFlow, whole: 16)
        BookEmptyStateProbe.record(key, owner: inFlow, words: sentence, shown: staying.shown)
        BookEmptyStateProbe.record(key, owner: inFlow, whole: staying.whole)

        BookEmptyStateProbe.record(key, owner: outOfFlow, words: sentence, shown: CGSize(width: 26.5, height: 16))
        BookEmptyStateProbe.record(key, owner: outOfFlow, whole: 512)
        #expect(BookEmptyStateProbe.lines(key).contains(staying),
                "the leaving line's last layout writes its own record, never the staying line's")

        BookEmptyStateProbe.release(key, owner: outOfFlow)
        #expect(BookEmptyStateProbe.lines(key) == [staying],
                "a reader gets the line that stays, whole height included: \(BookEmptyStateProbe.lines(key))")
        #endif
    }

    // MARK: - The page leaves when its book is gone, whatever the road

    /// A LIVE gathering on `walk` with a note it shows, its page standing in a
    /// workspace's first pane, the Library beside it, and the page's model
    /// wired as the shell wires it: through `BookView`'s own `onBookDeleted`
    /// (RootView hands it `booksDeleted`), never a callback set on the model.
    private func withOpenPage(
        kind: ReadingKind = .gathering,
        _ body: @MainActor (AppSession, AppDatabase, Reading, VariorumCore.Tag, WorkspaceModel,
                            BookStructureModel) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1328))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            let ops = session.operations
            let walk = try ops.createTag(name: "walk")
            let reading = try ops.createReading(
                name: "walks", kind: kind, querySpec: try RuleGrammar.encode(.tag(walk.id)))
            let note = try ops.createPost(title: "a walk")
            _ = try ops.applyTag(walk.id, toPost: note.id)
            let workspace = WorkspaceModel()
            workspace.select(.reading(reading.id))
            workspace.openBeside(.library)
            workspace.focus(.primary)
            let structure = BookStructureModel(session: session, readingID: reading.id)
            _ = BookView(
                session: session, readingID: reading.id, structure: structure,
                onBookDeleted: { workspace.booksDeleted([$0]) })
            let observing = Task { await structure.start() }
            defer { observing.cancel() }
            await settle { structure.reading != nil }
            try #require(structure.reading?.id == reading.id, "premise: the page shows its book")
            try await body(session, db, reading, walk, workspace, structure)
        }
    }

    private func settle(_ done: @MainActor () -> Bool) async {
        for _ in 0..<150 {
            pump()
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
            if done() { return }
        }
    }

    /// Her tag delete in Settings ▸ Tags, its plan listing the open gathering
    /// (R-1186-1 sends it to the Trash): the page leaves for the Bookcase, the
    /// other pane stays, and her focus stays in that other pane, where she
    /// put it. Red on old: nothing heard a tombstone that did not come through
    /// the page's own door.
    @Test func herTagDeleteLeavesTheOpenGatheringsPage() async throws {
        try await withOpenPage { session, db, gathering, walk, workspace, _ in
            let plan = try await db.read {
                try Queries.tagDeletionPlan($0, tagID: walk.id, now: Date(timeIntervalSince1970: 1_782_864_000))
            }
            #expect(plan.gatheringsToTrash.map(\.id) == [gathering.id], "premise: the confirm lists it")
            let library = try #require(workspace.panes.first { workspace.selections[$0] == .library })
            workspace.focus(library)
            try #require(workspace.focusedPane == library, "premise: her focus is in the other pane")
            try session.operations.deleteTag(walk.id, removing: plan)
            await settle { workspace.selections[.primary] == .shelf }
            #expect(workspace.selections[.primary] == .shelf, "the page left for the Bookcase")
            #expect(workspace.selections[library] == .library, "the other pane stays")
            #expect(workspace.focusedPane == library, "her focus stays where it was, in the other pane")
        }
    }

    /// **The leaving never takes her focus** (P-1323-L3-1), on the workspace
    /// alone, so no other mechanism stands between the act and the
    /// expectation: a book's page in one pane, her focus in the other; the
    /// book goes; its pane shows the Bookcase and her focus has not moved.
    /// RED when the leaving selects the Bookcase taking focus (the focus
    /// jumps to the pane that left).
    @Test func thePagesLeavingNeverTakesHerFocus() throws {
        let workspace = WorkspaceModel()
        workspace.select(.reading("a book"))
        workspace.openBeside(.library)
        let library = try #require(workspace.panes.first { workspace.selections[$0] == .library })
        workspace.focus(library)
        #expect(workspace.booksDeleted(["a book"]), "a pane was showing it")
        #expect(workspace.selections[.primary] == .shelf, "its pane shows the Bookcase")
        #expect(workspace.focusedPane == library, "her focus stays in the other pane")
    }

    /// The page's own Delete Gathering… (its confirm's act): the page leaves
    /// by the same road.
    @Test func thePagesOwnDoorLeavesThePage() async throws {
        try await withOpenPage { _, db, gathering, _, workspace, structure in
            #expect(await structure.stateDoors.perform(.deleteBook, readingID: gathering.id))
            let row = try await db.read { try Reading.fetchOne($0, key: gathering.id) }
            #expect(row?.deletedAt != nil, "premise: the gathering went to the Trash")
            await settle { workspace.selections[.primary] == .shelf }
            #expect(workspace.selections[.primary] == .shelf, "the page left for the Bookcase")
        }
    }

    /// A delete from any other road — here the book deleted straight through
    /// its operation, as an AI client's `delete_book` or a sync apply lands it
    /// — leaves the page the same way.
    @Test func aDeleteFromAnyRoadLeavesThePage() async throws {
        try await withOpenPage(kind: .book) { session, _, book, _, workspace, _ in
            _ = try session.operations.deleteReading(book.id)
            await settle { workspace.selections[.primary] == .shelf }
            #expect(workspace.selections[.primary] == .shelf, "the page left for the Bookcase")
        }
    }

    /// The controls: a book renamed, finished or archived is still there, so
    /// its page stays; and a page whose book was already gone when it opened
    /// (never seen live) reports nothing — asserted only once its observation
    /// has delivered (the dead book's chapter, tombstoned with it, arrives in
    /// the snapshot's `deletedSections`, adopted after the report's check).
    @Test func aBookThatIsStillThereKeepsItsPage() async throws {
        try await withOpenPage(kind: .book) { session, db, book, _, workspace, structure in
            let ops = session.operations
            try ops.renameReading(book.id, name: "strolls")
            try ops.lockReading(book.id)
            try ops.archiveReading(book.id)
            await settle { structure.reading?.archivedAt != nil }
            #expect(structure.reading?.name == "strolls" && structure.reading?.archivedAt != nil,
                    "premise: the page read all three changes")
            for _ in 0..<10 { pump(); await Task.yield() }
            #expect(workspace.selections[.primary] == .reading(book.id), "a book still there keeps its page")

            // A dead id opened cold.
            let gone = try ops.createReading(name: "gone", kind: .book)
            try ops.createSection(in: gone.id, name: "one")
            _ = try ops.deleteReading(gone.id)
            var heard: [String] = []
            let cold = BookStructureModel(session: session, readingID: gone.id)
            _ = BookView(session: session, readingID: gone.id, structure: cold, onBookDeleted: { heard.append($0) })
            let observing = Task { await cold.start() }
            defer { observing.cancel() }
            await settle { !cold.deletedSections.isEmpty }
            try #require(!cold.deletedSections.isEmpty, "premise: the observation delivered")
            #expect(cold.reading == nil && heard.isEmpty, "never seen live: nothing reports")
            _ = db
        }
    }
}
