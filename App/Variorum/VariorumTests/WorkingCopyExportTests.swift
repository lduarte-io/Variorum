//
//  WorkingCopyExportTests.swift
//  VariorumTests
//
//  Export Working Copy…: the file is `VariorumFile.data(for:)` of the note read
//  with the ticks as chosen, byte for byte; it writes no row; typing still
//  pending is in it; a cancel says nothing; a failed write says why. The words
//  the sheet says are pinned against their drawing
//  (`notes/plans/vx-24/sitting-2-the-screens.html` §2).
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

@MainActor
private func withCopySession<T>(
    _ body: @MainActor (AppSession) async throws -> T
) async throws -> T {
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 24))
    } operation: { @MainActor in
        try await body(AppSession(database: db))
    }
}

@MainActor
@Suite("Export Working Copy… writes the whole note as one file")
struct WorkingCopyExportTests {
    private typealias Counts = VariorumFile.Note.Counts

    private func scratchFile(_ name: String) throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("working-copy-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(name)
    }

    /// Two takes and an archived one, a commit, a comment, floating notes, a
    /// Lens, a block set aside and a saved Version.
    private func workedNote(_ session: AppSession) async throws -> (post: String, shown: String) {
        try await session.runner.run { ops in
            let post = try ops.createPost(title: "Platform").id
            let first = try ops.newBlock(in: post, text: "EARLY-DRAFT-09", registeringUndo: false)
            _ = try ops.commit(first.variant.id)
            try ops.autosave(first.variant.id, text: "A moth rests on the timetable.", charDelta: 20)
            let other = try ops.branchVariant(first.block.id, from: first.variant.id)
            try ops.autosave(other.id, text: "The timetable flutters.", charDelta: 20)
            try ops.archiveVariant(try ops.branchVariant(first.block.id, from: other.id).id)
            _ = try ops.addBlockComment(to: first.block.id, text: "Too early?")
            try ops.updateFloatingNotes(post, notes: "Read it aloud.")
            let night = try ops.createLens(post: post, name: "Night")
            try ops.setLensChoice(lens: night.id, block: first.block.id, variant: other.id)
            let aside = try ops.newBlock(in: post, text: "Mind the step.", registeringUndo: false)
            try ops.archiveBlock(aside.block.id)
            _ = try ops.saveNoteVersion(post)
            return (post, first.variant.id)
        }
    }

    // MARK: - The file

    @Test(arguments: [
        VariorumFile.Contents(), .init(comments: false), .init(history: false), .init(comments: false, history: false),
    ])
    func theFileIsTheNoteReadWithTheTicksAsChosen(contents: VariorumFile.Contents) async throws {
        try await withCopySession { session in
            let post = try await workedNote(session).post
            try await session.database.write { try $0.execute(sql: "DELETE FROM sync_outbox") }
            let target = try scratchFile("Sent.variorum")
            var offered: String?
            await WorkingCopyExport.export(postID: post, contents: contents, session: session) { name in
                offered = name
                return target
            }
            let written = try Data(contentsOf: target)
            let note = try #require(try await session.database.read {
                try Queries.workingCopy($0, postID: post, contents: contents)
            })
            #expect(written == (try VariorumFile.data(for: note)))
            #expect(try VariorumFile.open(written) == .working(note), "it opens as what it is")
            let text = String(decoding: written, as: UTF8.self)
            #expect(text.contains("Too early?") == contents.comments && text.contains("Read it aloud.") == contents.comments)
            #expect(text.contains("EARLY-DRAFT-09") == contents.history && text.contains("Mind the step.") == contents.history)
            #expect(offered == "Platform.variorum", "the panel offers the note's own name")
            #expect(session.status.spoken?.text == "Exported \u{201C}Sent.variorum\u{201D}.")
            #expect(session.status.spoken?.kind == .receipt)
            let queued = try await session.database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM sync_outbox") }
            #expect(queued == 0, "an export writes no row")
        }
    }

    /// Words still waiting to be written are in the file.
    @Test func typingStillPendingIsInTheFile() async throws {
        try await withCopySession { session in
            let (post, take) = try await workedNote(session)
            // A wait far longer than the test, so nothing but the act lands it.
            let typing = session.autosave(forPost: post, debounce: .seconds(600))
            typing.record(variantID: take, text: "A moth, still being typed.", charDelta: 3)
            #expect(typing.isUnlanded(take), "the premise: it is not in the library yet")
            let target = try scratchFile("Pending.variorum")
            await WorkingCopyExport.export(postID: post, contents: .everything, session: session) { _ in target }
            #expect(String(decoding: try Data(contentsOf: target), as: UTF8.self).contains("A moth, still being typed."))
        }
    }

    @Test func aCancelWritesNothingAndSaysNothing() async throws {
        try await withCopySession { session in
            let post = try await workedNote(session).post
            var asked = false
            await WorkingCopyExport.export(postID: post, contents: .everything, session: session) { _ in
                asked = true
                return nil
            }
            #expect(asked)
            #expect(session.status.spoken == nil)
        }
    }

    @Test func aFailedWriteSaysWhy() async throws {
        try await withCopySession { session in
            let post = try await workedNote(session).post
            let nowhere = try scratchFile("never-made").appendingPathComponent("Platform.variorum")
            var reason = ""
            do { try Data("x".utf8).write(to: nowhere, options: .atomic) } catch { reason = error.localizedDescription }
            #expect(!reason.isEmpty, "the premise: the write fails")
            await WorkingCopyExport.export(postID: post, contents: .everything, session: session) { _ in nowhere }
            let said = try #require(session.status.spoken)
            #expect(said.kind == .refusal)
            #expect(said.text.contains("\u{201C}Platform.variorum\u{201D}") && said.text.contains(reason), "\(said.text)")
        }
    }

    // MARK: - What the sheet is shown with

    @Test func theOfferNamesTheNoteAndItsNumbers() async throws {
        try await withCopySession { session in
            let post = try await workedNote(session).post
            let offer = try #require(await WorkingCopyExport.offer(postID: post, session: session))
            #expect(offer.postID == post && offer.title == "Platform")
            #expect(offer.counts.comments == 1 && offer.counts.hasFloatingNotes && offer.counts.lenses == 1)
            #expect(offer.counts.archivedTakes == 1 && offer.counts.earlierBlocks == 1 && offer.counts.versions == 1)
            #expect(offer.counts.commits > 0)
            #expect(session.status.spoken == nil)
        }
    }

    /// A note whose only words are still being typed has something to send.
    @Test func typingStillPendingIsSomethingToSend() async throws {
        try await withCopySession { session in
            let (bare, take) = try await session.runner.run { ops in
                let bare = try ops.createPost(title: nil).id
                return (bare, try ops.newBlock(in: bare, text: "", registeringUndo: false).variant.id)
            }
            let typing = session.autosave(forPost: bare, debounce: .seconds(600))
            typing.record(variantID: take, text: "A moth.", charDelta: 7)
            #expect(await WorkingCopyExport.offer(postID: bare, session: session) != nil)
            #expect(session.status.spoken == nil)
        }
    }

    /// Only a note that holds nothing at all is refused; one with a title and
    /// no words is a note.
    @Test func aNoteThatHoldsNothingIsRefusedBeforeTheSheet() async throws {
        try await withCopySession { session in
            let (bare, titled) = try await session.runner.run { ops in
                (try ops.createPost(title: nil).id, try ops.createPost(title: "Platform").id)
            }
            #expect(await WorkingCopyExport.offer(postID: bare, session: session) == nil)
            #expect(session.status.spoken?.text == NoteExport.nothingToExport)
            #expect(session.status.spoken?.kind == .refusal)
            #expect(await WorkingCopyExport.offer(postID: titled, session: session) != nil)
        }
    }

    @Test func aNoteThatIsGoneIsRefused() async throws {
        try await withCopySession { session in
            let post = try await workedNote(session).post
            try await session.runner.run { try $0.deleteContainer(post) }
            #expect(await WorkingCopyExport.offer(postID: post, session: session) == nil)
            #expect(session.status.spoken?.kind == .refusal)
        }
    }

    // MARK: - The sheet and its window

    /// Both ticks on at every open; Export… hands on what is ticked, and a
    /// sheet closed any other way hands on nothing.
    @Test func theSheetOpensWithBothTicksOnAndHandsOnWhatIsTicked() {
        let offer = WorkingCopyExport.Offer(
            postID: "p", title: "Platform", counts: Counts(hasCommentsInHistory: true, commits: 1, earlierBlocks: 1))
        let model = WorkingCopyExportModel(offer)
        #expect(model.contents == .everything && model.chosen == nil)
        #expect(model.commentsAdd && model.historyAdds)
        // The only comment is on an earlier block, which goes with history.
        model.contents.history = false
        #expect(!model.commentsAdd && model.historyAdds)
        model.choose()
        #expect(model.chosen == .init(comments: true, history: false))
        #expect(WorkingCopyExportModel(offer).contents == .everything, "nothing is remembered")
    }

    /// A door asks its own window's router, and every press is a new request.
    @Test func aDoorAsksItsOwnWindow() throws {
        let one = ShellRouter(), other = ShellRouter()
        WorkingCopyDoor(router: one).open("p")
        let first = try #require(one.workingCopyRequest)
        #expect(first.postID == "p" && other.workingCopyRequest == nil)
        WorkingCopyDoor(router: one).open("p")
        #expect(one.workingCopyRequest != first)
        #expect(WorkingCopyDoor(router: one) == WorkingCopyDoor(router: one))
        #expect(WorkingCopyDoor(router: one) != WorkingCopyDoor(router: other))
    }

    /// Every window that shows a note can show the sheet, through the one
    /// modifier.
    @Test func bothKindsOfWindowPresentTheSheet() throws {
        let app = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Variorum")
        for window in ["RootView.swift", "Workspace/NoteWindowView.swift"] {
            let source = try String(contentsOf: app.appendingPathComponent(window), encoding: .utf8)
            #expect(source.components(separatedBy: ".workingCopyExport(").count == 2, "\(window) presents it once")
        }
    }

    // MARK: - The door (P-1)

    /// Declared once, with the doors that are drawn and no key, under Export
    /// Note's own availability rule.
    @Test func theDoorIsDeclaredOnceAndDrawnWhereItIsDeclared() {
        let door = CapabilityRegistry.capability(.exportWorkingCopy)
        let note = CapabilityRegistry.capability(.exportNote)
        #expect(door.verb == "Export Working Copy\u{2026}")
        #expect(door.scope == .post && door.shortcutLabel == nil)
        #expect(door.doors == [.menuBar, .palette, .bottomBar])
        // Right after Export Note… wherever the two are listed.
        for listed in [
            CapabilityRegistry.all.map(\.id), EditorCommands.menuRendered, ShellActions.paletteActs,
            CommitBar.renderedCapabilities, TakesBottomBar.renderedCapabilities,
        ] {
            let at = listed.firstIndex(of: .exportNote).map { listed[$0 + 1] }
            #expect(at == .exportWorkingCopy)
        }
        for context in [
            CapabilityContext(mode: .write), CapabilityContext(mode: .takes), CapabilityContext(mode: .read),
            CapabilityContext(mode: nil, writeEditorAttached: true), CapabilityContext(mode: nil),
        ] {
            #expect(door.availability(context) == note.availability(context))
        }
        #expect(door.availability(CapabilityContext(mode: nil)) == .unavailable)
    }

    /// File's and ⌘K's act with no note in reach says so, and asks nothing of
    /// the window.
    @Test func withNoNoteInReachTheDoorSpeaks() async throws {
        try await withCopySession { session in
            let window = ShellRouter()
            ShellActions(session: session, shell: window).exportWorkingCopy()
            #expect(window.workingCopyRequest == nil)
            #expect(session.status.spoken?.text == WorkingCopyExportCopy.unavailableNote)
            #expect(session.status.spoken?.kind == .refusal)
        }
    }

    // MARK: - The words

    @Test func theDrawnLinesAreWhatTheSheetSays() {
        typealias Copy = WorkingCopyExportCopy
        let drawn = Counts(
            lenses: 1, comments: 1, hasFloatingNotes: true, hasCommentsInHistory: true, commits: 4, archivedTakes: 1,
            earlierBlocks: 2, versions: 2, hasLinks: true)
        #expect(Copy.lead(noteTitle: "Platform")
            == "\u{201C}Platform\u{201D}, whole, for someone to open in their own Variorum and keep working on.")
        #expect(Copy.always(lenses: 1)
            == "Every block in order \u{00B7} every take, blank ones too, with its label \u{00B7} which take is chosen "
                + "\u{00B7} 1 Lens \u{00B7} block names, callouts and locks \u{00B7} the title, tags and date "
                + "\u{00B7} links to web pages")
        #expect(Copy.comments(drawn, withHistory: true) == "1 comment and the note\u{2019}s floating notes")
        #expect(Copy.history(drawn)
            == "4 commits \u{00B7} 1 archived take \u{00B7} 2 earlier blocks \u{00B7} 2 saved Versions")
    }

    /// A count of nothing is left out of its line, and a tick says it adds
    /// nothing only when it adds nothing.
    @Test func aLineLeavesOutWhatThereIsNoneOf() {
        typealias Copy = WorkingCopyExportCopy
        #expect(!Copy.always(lenses: 0).contains("Lens") && Copy.always(lenses: 3).contains("3 Lenses"))
        #expect(Copy.comments(Counts(comments: 2), withHistory: false) == "2 comments")
        #expect(Copy.comments(Counts(hasFloatingNotes: true), withHistory: false) == "the note\u{2019}s floating notes")
        #expect(Copy.comments(Counts(), withHistory: true) == Copy.nothingToAdd)
        let buried = Counts(hasCommentsInHistory: true, earlierBlocks: 1)
        #expect(Copy.comments(buried, withHistory: true) == "only on earlier blocks and in saved Versions")
        #expect(Copy.comments(buried, withHistory: false) == Copy.nothingToAdd)
        #expect(Copy.history(Counts(commits: 1, versions: 1)) == "1 commit \u{00B7} 1 saved Version")
        #expect(Copy.history(Counts()) == Copy.nothingToAdd)
        #expect(Copy.history(Counts(hasLinks: true)) == "which of its blocks came from which")
    }
}
