//
//  RefusalFaceWordsTests.swift
//  VariorumTests
//
//  **What the Bookcase, a book's page and the import say when an act or a read
//  fails** (VX-1362): a sentence, never a Swift case with its ids in it and
//  never the store's own words with their SQL.
//
//  Each pin drives the real model. A refusal is a real one, the operation asked
//  for something that has just gone. A failure of the store itself is made by
//  renaming one of its tables, so the read or the write throws what the store
//  throws. What is read is the line the view draws: the status seam's toast for
//  the Bookcase, the model's line for the rest.
//
//  RED ON OLD, each with the raw text in the failure's own words: the two
//  chapter pins ("Refused: sectionNotFound(id: …)"), the two of a group that has
//  gone ("containerNotFound(id: …)"), and the four of a store that cannot do or
//  read what is asked ("SQLite error 1: no such table: …").
//  `theCasesWithNoSentenceAreNamed` is red there by the three chapter cases.
//  `aRefusalThatHadWordsKeepsThem` and `theSharedRoadsAnswerAsTheyDid` are
//  guards, green on both sides.
//

import Dependencies
import Foundation
import GRDB
import Testing
import VariorumCore
@testable import Variorum

/// The Mac's plain sentence for an act that failed.
private let plain = "That couldn't be done."
/// …and for a page's own read.
private let unread = "This couldn't be read just now."

@MainActor
private func withFaces<T>(
    _ body: @MainActor (AppSession, AppDatabase) async throws -> T
) async throws -> T {
    let db = try AppDatabase.inMemory()
    let start = Date(timeIntervalSince1970: 1_782_864_000)
    let tick = LockIsolated(0)
    return try await withDependencies {
        $0.database = db
        // Live ids: a DEBUG probe of the book page keys on them.
        $0.uuid = UUIDGenerator { UUID() }
        $0.date = DateGenerator {
            let seconds = tick.withValue { value -> Int in
                defer { value += 1 }
                return value
            }
            return start.addingTimeInterval(Double(seconds))
        }
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1362))
    } operation: { @MainActor in
        try await body(AppSession(database: db), db)
    }
}

/// The store with one table out from under it: what reads or writes it next
/// throws the store's own error.
private func takeAway(_ tables: [String], from db: AppDatabase) async throws {
    try await db.write { db in
        for table in tables {
            try db.execute(sql: "ALTER TABLE \(table) RENAME TO \(table)_gone")
        }
    }
}

@MainActor
@Suite("VX-1362 — the Bookcase, a book's page and the import say a failure in words", .serialized)
struct RefusalFaceWordsTests {

    // MARK: - A chapter that has gone

    private static let chapterGone = "That chapter isn't in this book any more \u{2014} nothing changed."

    /// What she can ask of a chapter that another window has just deleted.
    enum ChapterAsk: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case rename, delete, move, fileANote, newNote, newEntry
        var testDescription: String { rawValue }
    }

    /// **RED ON OLD.** The book's foot, for each door that names a chapter.
    @Test(arguments: ChapterAsk.allCases)
    func aChapterGoneSinceTheAskIsSaidInWords(_ ask: ChapterAsk) async throws {
        try await withFaces { session, db in
            let ops = session.operations
            let book = try ops.createReading(name: "orbit", kind: .book)
            let chapter = try ops.createSection(in: book.id, name: "one")
            try ops.createSection(in: book.id, name: "two")
            let note = try ops.createPost(title: "first light")
            try ops.addPostToReading(note.id, to: book.id)
            let page = BookStructureModel(session: session, readingID: book.id)
            page.adopt(try await Self.snapshot(db, book.id))
            try #require(page.sections.count == 2, "premise: the page shows both chapters")

            try ops.deleteSection(chapter.id)
            let there = BookMintPlacement.Placement(anchor: .end, sectionID: chapter.id)
            switch ask {
            case .rename: await page.renameChapter(chapter.id, to: "a better name")
            case .delete: await page.deleteChapter(chapter.id)
            case .move: await page.moveChapter(chapter.id, up: false)
            case .fileANote: await page.assign(note.id, to: chapter.id)
            case .newNote: _ = await page.newPost(placedAt: there)
            case .newEntry: _ = await page.newEntry(day: "2026-07-01", placedAt: there)
            }
            #expect(page.lastError == Self.chapterGone, "\(page.lastError ?? "nothing was said")")
        }
    }

    /// **RED ON OLD.** Restore Last Deleted Chapter pressed again before the
    /// page has read that the chapter is back.
    @Test func aChapterRestoredTwiceIsSaidInWords() async throws {
        try await withFaces { session, db in
            let ops = session.operations
            let book = try ops.createReading(name: "orbit", kind: .book)
            let chapter = try ops.createSection(in: book.id, name: "one")
            try ops.deleteSection(chapter.id)
            let page = BookStructureModel(session: session, readingID: book.id)
            page.adopt(try await Self.snapshot(db, book.id))
            try #require(page.deletedSections.map(\.id) == [chapter.id], "premise: the page offers it back")

            await page.restoreLastDeletedChapter()
            #expect(page.lastError == nil, "the first press brings it back")
            await page.restoreLastDeletedChapter()
            #expect(page.lastError == "That chapter is already back.", "\(page.lastError ?? "nothing was said")")
        }
    }

    // MARK: - A drop whose group has gone

    /// **RED ON OLD.** A group deleted while the drop was in the air: the page
    /// calls it a group, never a note.
    @Test func wordsDroppedOnAGroupThatIsGoneCallItAGroup() async throws {
        try await withFaces { session, _ in
            let group = try session.operations.createPool(title: "scraps")
            try session.operations.deleteContainer(group.id)
            let importer = ImportModel(session: session)
            let said = await importer.importText("a loose line", into: .pool(group.id, named: "scraps"))
            #expect(said == ImportModel.Outcome(
                words: "That group isn't there any more \u{2014} nothing changed.", refusing: true),
                "\(said?.words ?? "nothing was said")")
        }
    }

    /// **RED ON OLD.** The same, for a file: its reason sits in the brackets.
    @Test func aFileDroppedOnAGroupThatIsGoneIsSkippedInWords() async throws {
        try await withFaces { session, _ in
            let group = try session.operations.createPool(title: "scraps")
            try session.operations.deleteContainer(group.id)
            let said = try await Self.drop(named: "a.md", into: .pool(group.id, named: "scraps"), session)
            #expect(said == ImportModel.Outcome(
                words: "Skipped: a.md (its group isn't there any more).", refusing: true),
                "\(said?.words ?? "nothing was said")")
        }
    }

    /// **RED ON OLD.** A file the store itself could not take.
    @Test func aFileTheStoreCannotTakeIsSkippedInWords() async throws {
        try await withFaces { session, db in
            try await takeAway(["container_block"], from: db)
            let said = try await Self.drop(named: "a.md", into: .library, session)
            #expect(said == ImportModel.Outcome(
                words: "Skipped: a.md (couldn't be imported).", refusing: true),
                "\(said?.words ?? "nothing was said")")
        }
    }

    // MARK: - A store that cannot do what is asked

    enum BookcaseAct: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case bind, makeABook, dropANote, renameAShelf, makeAShelf, deleteAShelf, reshelveABook, starABook,
             placeABookByHand
        var testDescription: String { rawValue }
    }

    /// **RED ON OLD.** The Bookcase's toast, at each road its model says a
    /// failure by: Bind, a new book, a dropped note, the one runner (the
    /// shelf's name stands for the acts it carries), and the five acts that
    /// share one helper.
    @Test(arguments: BookcaseAct.allCases)
    func aBookcaseActTheStoreCannotDoSaysThePlainSentence(_ act: BookcaseAct) async throws {
        try await withFaces { session, db in
            let ops = session.operations
            let gathering = try Self.gathering(ops)
            let book = try ops.createReading(name: "orbit", kind: .book)
            let note = try ops.createPost(title: "first light")
            let other = try ops.createReading(name: "tides", kind: .book)
            let shelf = try ops.createShelf(name: "essays")
            let board = ShelfViewModel(session: session)
            // A star and a place are asked of a book the board shows; its own
            // read is over before the store fails.
            let watching = Task { await board.start() }
            for _ in 0..<500 where board.books.count < 3 { try? await Task.sleep(for: .milliseconds(4)) }
            watching.cancel()
            await watching.value
            try #require(board.books.count == 3, "premise: the board shows the three books")
            try await takeAway(["reading", "shelf"], from: db)

            switch act {
            case .bind: await board.bind(gathering.id)
            case .makeABook: _ = await board.spawnBook(from: gathering.id, named: "a book of it")
            case .dropANote: await board.addPost(note.id, to: book.id)
            case .renameAShelf: await board.renameShelf(shelf.id, to: "letters")
            case .makeAShelf: _ = await board.createShelf(named: "letters")
            case .deleteAShelf: await board.deleteShelf(shelf.id)
            case .reshelveABook: await board.reshelve(book.id, to: shelf.id)
            case .starABook: await board.starBook(book.id)
            case .placeABookByHand: await board.dropBook(book.id, before: other.id)
            }
            // The toast is what she reads; the model's own line is drawn nowhere.
            let toast = try #require(session.status.current, "the Bookcase said nothing")
            #expect(toast.kind == .refusal)
            #expect(toast.text == plain, "\(toast.text)")
        }
    }

    enum BookPageAct: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case bind, newNote, newEntry, newNoteInAGathering, renameAChapter
        var testDescription: String { rawValue }
    }

    /// **RED ON OLD.** The same at the book's foot.
    @Test(arguments: BookPageAct.allCases)
    func aBookPagesActTheStoreCannotDoSaysThePlainSentence(_ act: BookPageAct) async throws {
        try await withFaces { session, db in
            let ops = session.operations
            let gathering = try Self.gathering(ops)
            let book = try ops.createReading(name: "orbit", kind: .book)
            let chapter = try ops.createSection(in: book.id, name: "one")
            let gatheringPage = BookStructureModel(session: session, readingID: gathering.id)
            let bookPage = BookStructureModel(session: session, readingID: book.id)
            try await takeAway(["reading", "reading_section"], from: db)

            let page: BookStructureModel
            switch act {
            case .bind:
                page = gatheringPage
                _ = await page.bind()
            case .newNote:
                page = bookPage
                _ = await page.newPost()
            case .newEntry:
                page = bookPage
                _ = await page.newEntry(day: "2026-07-01")
            case .newNoteInAGathering:
                page = gatheringPage
                _ = await page.newPostInGathering()
            case .renameAChapter:
                page = bookPage
                await page.renameChapter(chapter.id, to: "a better name")
            }
            #expect(page.lastError == plain, "\(page.lastError ?? "nothing was said")")
        }
    }

    /// A page's own reads, each with the table only a failed read of it needs.
    enum PageRead: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case theBook, itsNotes, aSearchInIt, theReadersPages, oneNoteInTheReader
        var testDescription: String { rawValue }
        var table: String {
            switch self {
            case .theBook: "reading_section"
            case .itsNotes: "reading_post"
            case .aSearchInIt: "search_doc"
            case .theReadersPages: "container_block"
            // The pages' lengths never read it; a note's own page does.
            case .oneNoteInTheReader: "block_comment"
            }
        }
    }

    /// **RED ON OLD.** She pressed nothing, so the line speaks of the read.
    @Test(arguments: PageRead.allCases)
    func aBookPageThatCannotBeReadSaysSo(_ read: PageRead) async throws {
        try await withFaces { session, db in
            let ops = session.operations
            let book = try ops.createReading(name: "orbit", kind: .book)
            let note = try ops.createPost(title: "first light")
            _ = try ops.newBlock(in: note.id, text: "a lantern in the window")
            try ops.addPostToReading(note.id, to: book.id)
            let entries = try await db.read { [readingID = book.id] db in
                try Queries.assembleReading(db, readingID: readingID)
            }
            try #require(entries.count == 1, "premise: the book holds the note")
            try await takeAway([read.table], from: db)

            let said: String?
            switch read {
            case .theBook:
                let page = BookStructureModel(session: session, readingID: book.id)
                said = await Self.line({ page.lastError }, of: { await page.start() })
            case .itsNotes:
                let page = BookViewModel(session: session, readingID: book.id)
                said = await Self.line({ page.lastError }, of: { await page.start() })
            case .aSearchInIt:
                let search = BookSearchModel(session: session, readingID: book.id)
                search.open()
                await search.setText("lantern ")
                said = search.lastError
            case .theReadersPages, .oneNoteInTheReader:
                let pages = PagedReadModel(session: session)
                await pages.adopt(entries: entries, chapterOpeners: [:])
                said = pages.lastError
            }
            #expect(said == unread, "\(said ?? "nothing was said")")
        }
    }

    // MARK: - The words that were there, and the roads this leaves alone

    /// The guard: a refusal that already had its sentence at these doors keeps
    /// it, the books' own words before the table's.
    @Test func aRefusalThatHadWordsKeepsThem() async throws {
        try await withFaces { session, _ in
            let ops = session.operations
            let note = try ops.createPost(title: "first light")
            let full = try ops.createReading(name: "full", kind: .book)
            try ops.addPostToReading(note.id, to: full.id)
            try ops.setReadingMaxPosts(full.id, maxPosts: 1)
            let finished = try ops.createReading(name: "finished", kind: .book)
            try ops.lockReading(finished.id)
            let empty = try ops.createReading(name: "empty", kind: .book)
            let gathering = try Self.gathering(ops)

            @MainActor func page(_ reading: Reading) -> BookStructureModel {
                BookStructureModel(session: session, readingID: reading.id)
            }
            let atItsLimit = page(full)
            _ = await atItsLimit.newPost()
            #expect(atItsLimit.lastError == "This book is at its note limit.")
            let closed = page(finished)
            _ = await closed.newPost()
            #expect(closed.lastError
                    == "This book is finished \u{2014} reopen it first; if it\u{2019}s sealed, unseal it.")
            let without = page(empty)
            await without.assign(note.id, to: nil)
            #expect(without.lastError == "That note isn't in this book.")
            let rule = page(gathering)
            await rule.createChapter(named: "one")
            #expect(rule.lastError == "Only hand-shaped (curated) books hold a note list you pick by hand.")

            let board = ShelfViewModel(session: session)
            await board.bind(empty.id)
            #expect(session.status.current?.text == "That's already a book \u{2014} only a gathering binds into one.")
            let shelf = try ops.createShelf(name: "essays")
            await board.renameShelf(shelf.id, to: "   ")
            #expect(session.status.current?.text == "A shelf needs a name.")
            session.status.refuse("")
            _ = await board.createShelf(named: "   ")
            #expect(session.status.current?.text == "A shelf needs a name.")
            try ops.deleteShelf(shelf.id)
            await board.deleteShelf(shelf.id)
            #expect(session.status.current?.text == "That shelf isn't there any more \u{2014} nothing changed.")
            await board.reshelve("no-such-book", to: nil)
            #expect(session.status.current?.text
                    == "That book can't be found \u{2014} it may have been deleted, or removed on another device.")
        }
    }

    /// The operations' refusals that no Mac sentence words. Each ends in the
    /// plain sentence at the doors above and raw at the doors VX-1434 owns; a
    /// case leaves this list with its sentence.
    private static let unworded: Set<String> = [
        "alreadyTagged", "arrivalNotFound", "blockAlreadyArchived", "blockNotArchived", "blockNotInPool",
        "cannotVersionLinkBlockToItself", "canvasPositionNotFound", "commentNotFound", "containerNotDeleted",
        "dailyJournalMovesOnlyByHand", "emptyImport", "invalidEntryDate", "invalidLensName",
        "invalidPresentationKind", "invalidTagName", "lensChoiceNotFound", "lensNotFound",
        "mcpClientNotApproved", "mcpClientNotFound", "mcpGrantNotFound", "mcpGrantScopeFenced",
        "mcpGrantScopeNotFound", "mcpInvalidClientName", "mcpRebindRequestNotFound", "noMarkedVariants",
        "noOwnerIdentity", "notVersionHistory", "postNotInReading", "readingHasNoAutoTag",
        "referenceNotFound", "smartFilterUnsatisfiable", "spanNotExtractable", "tagNotApplied",
        "versionLinkExists", "wrongContainerKind",
    ]

    /// The chapter cases, worded at the doors above and nowhere else yet.
    private static let chapterCases: Set<String> = ["sectionNotDeleted", "sectionNotFound", "sectionNotInReading"]

    /// **RED ON OLD** (the three chapter cases fell to it too). Every refusal of
    /// the operations layer, through the words these doors end in: those that
    /// come out as the plain sentence are exactly the list, so a new case is
    /// looked at before it can ship without its own.
    @Test func theCasesWithNoSentenceAreNamed() {
        let fell = Self.names { OpsRefusalCopy.macPlainWords(for: $0) == plain }
        #expect(fell.subtracting(Self.unworded).sorted() == [], "a case with no sentence that nobody has looked at")
        #expect(Self.unworded.subtracting(fell).sorted() == [], "a case that has its sentence now")
        for error in MCPWireRefusalSweepTests.samples {
            let words = OpsRefusalCopy.macPlainWords(for: error)
            #expect(!words.contains("Refused:") && !words.contains(Self.name(error) + "("),
                    "\(Self.name(error)): \(words)")
        }
    }

    /// The guard: the Mac's `message(for:)`, which every other face and the
    /// wire's hook read, still ends raw for exactly the cases it did, and so do
    /// the books' own words but for the one they word themselves.
    @Test func theSharedRoadsAnswerAsTheyDid() {
        let raw = Self.unworded.union(Self.chapterCases)
        #expect(Self.names { OpsRefusalCopy.message(for: $0) == "Refused: \($0)" } == raw)
        #expect(Self.names { ReadingsViewModel.message($0) == "Refused: \($0)" }
                == raw.subtracting(["postNotInReading"]))
    }

    // MARK: - Rig

    /// The names of the refusals `test` is true of.
    private static func names(where test: (OperationError) -> Bool) -> Set<String> {
        Set(MCPWireRefusalSweepTests.samples.filter { test($0) }.map { name($0) })
    }

    private static func name(_ error: OperationError) -> String {
        String(String(describing: error).prefix { $0 != "(" })
    }

    /// A gathering whose rule one note answers.
    private static func gathering(_ ops: Operations) throws -> Reading {
        let tag = try ops.createTag(name: "dream")
        let note = try ops.createPost(title: "tagged")
        try ops.applyTag(tag.id, toPost: note.id)
        return try ops.createReading(
            name: "dreams", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag.id)))
    }

    /// The book page's own read, taken once.
    private static func snapshot(
        _ db: AppDatabase, _ readingID: String
    ) async throws -> BookStructureModel.Snapshot {
        try await db.read { db in
            BookStructureModel.Snapshot(
                reading: try Queries.reading(db, id: readingID),
                sections: try Queries.readingSections(db, readingID: readingID),
                deletedSections: try Queries.deletedReadingSections(db, readingID: readingID),
                assignments: try Queries.sectionAssignments(db, readingID: readingID))
        }
    }

    /// Drop one real file through the import's file road.
    private static func drop(
        named name: String, into destination: ImportModel.Destination, _ session: AppSession
    ) async throws -> ImportModel.Outcome? {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-refusal-words-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent(name)
        try Data("Alpha.\n\nBeta.".utf8).write(to: file)
        return await ImportModel(session: session).importFiles([file], into: destination)
    }

    /// What a page's standing read leaves on its line. One that did not fail
    /// would hold for the page's lifetime, so it is stopped either way.
    private static func line(
        _ line: () -> String?, of read: @escaping @MainActor () async -> Void
    ) async -> String? {
        let reading = Task { await read() }
        defer { reading.cancel() }
        for _ in 0..<1_000 where line() == nil {
            try? await Task.sleep(for: .milliseconds(5))
        }
        return line()
    }
}
