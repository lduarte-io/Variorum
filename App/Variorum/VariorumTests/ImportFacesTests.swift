//
//  ImportFacesTests.swift
//  VariorumTests
//
//  Phase 11b, Step B2 — the drop-in import faces: files/text through
//  ImportModel land via the import OPERATIONS (segmentation and undo are
//  core-pinned in ImportOperationTests); the dropped file is a ONE-WAY
//  source — bytes and mtime untouched, pinned here.
//
//  RED ON OLD, where each piece of dropped text was an import of its own and
//  its answer overwrote the one before it: `aDropOfSeveralPiecesOfTextIsOneImport`
//  ("Imported 1 note." for two, and an undo entry each) and
//  `whatADropRefusesIsSaidBesideWhatItLands`.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

@MainActor
private func withImportSession<T>(
    _ body: @MainActor (AppSession, ImportModel) async throws -> T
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
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 13))
    } operation: { @MainActor in
        let session = AppSession(database: db)
        return try await body(session, ImportModel(session: session))
    }
}

@MainActor
@Suite("Import faces (Phase 11b, B2)")
struct ImportFacesTests {
    private func tempFile(_ name: String, _ contents: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("variorum-import-\(UUID().uuidString)-\(name)")
        try Data(contents.utf8).write(to: url)
        return url
    }

    @Test func aDroppedFileBecomesAPostAndTheSourceIsUntouched() async throws {
        try await withImportSession { session, importer in
            let url = try tempFile("My Note.md", "Alpha.\n\nBeta.")
            defer { try? FileManager.default.removeItem(at: url) }
            let bytesBefore = try Data(contentsOf: url)
            let mtimeBefore = try FileManager.default
                .attributesOfItem(atPath: url.path)[.modificationDate] as? Date

            await importer.importFiles([url], into: .library)
            #expect(importer.lastError == nil)
            #expect(importer.lastReport == "Imported 1 note.")

            let posts = try await session.database.read { try Queries.library($0) }
            try #require(posts.count == 1)
            // Title from the filename (extension stripped); contents
            // segmented by the effective default and re-exportable.
            #expect(posts[0].title?.hasSuffix("My Note") == true)
            let exported = try await session.database.read {
                [postID = posts[0].postID] db in
                try Queries.exportPost(db, postID: postID)
            }
            #expect(exported == "Alpha.\n\nBeta.")

            // ONE-WAY source: bytes and mtime byte-identical after import.
            #expect(try Data(contentsOf: url) == bytesBefore)
            let mtimeAfter = try FileManager.default
                .attributesOfItem(atPath: url.path)[.modificationDate] as? Date
            #expect(mtimeAfter == mtimeBefore)
        }
    }

    @Test func multipleFilesMintOnePostEachAndNonTextSkipsVisibly() async throws {
        try await withImportSession { session, importer in
            let first = try tempFile("One.md", "First body.")
            let second = try tempFile("Two.txt", "Second body.")
            let binary = try tempFile("Photo.png", "not really text")
            defer {
                for url in [first, second, binary] {
                    try? FileManager.default.removeItem(at: url)
                }
            }
            await importer.importFiles([first, second, binary], into: .library)
            let report = importer.lastReport ?? ""
            #expect(report.contains("Imported 2 notes."))
            #expect(report.contains("(not plain text)"))
            let count = try await session.database.read {
                try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post'")
            }
            #expect(count == 2)
        }
    }

    @Test func droppedTextLandsInThePoolAsScraps() async throws {
        try await withImportSession { session, importer in
            let pool = try session.operations.createPool(title: "Pool")
            await importer.importText("Scrap one.\n\nScrap two.", into: .pool(pool.id))
            #expect(importer.lastError == nil)
            #expect(importer.lastReport == "Added to Snippets.", "a group its door did not name is said by the page's name")
            let texts = try await session.database.read { [poolID = pool.id] db in
                try Queries.renderPost(db, containerID: poolID).map { $0.text ?? "" }
            }
            #expect(texts == ["Scrap one.\n", "Scrap two."])
        }
    }

    // MARK: - Review round 1, NIT 4 (one gesture, one undo entry)

    @Test func aMultiFileDropUnwindsWithOneUndo() async throws {
        try await withImportSession { session, importer in
            let urls = try (1...3).map { index in
                try tempFile("File \(index).md", "Body \(index).")
            }
            defer {
                for url in urls { try? FileManager.default.removeItem(at: url) }
            }
            await importer.importFiles(urls, into: .library)
            #expect(importer.lastReport == "Imported 3 notes.")

            // ONE drop gesture = ONE compound entry: a single undo unwinds
            // every imported post, and nothing is left on the stack.
            let stack = session.undoStack
            let label = try await session.runner.run { ops in
                try stack.undo(with: ops)
            }
            #expect(label == "Import")
            let live = try await session.database.read {
                try Int.fetchOne(
                    $0,
                    sql: "SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL")
            }
            #expect(live == 0)
            let second = try await session.runner.run { ops in
                try stack.undo(with: ops)
            }
            #expect(second == nil)
        }
    }

    // The pin drives the DROP DOOR itself: a Finder drag delivers one
    // NSItemProvider per file, and an array handed to `importFiles` would not
    // say that the door gathers them.
    @Test func aMultiProviderDropRegistersOneCompoundAndOneReport() async throws {
        try await withImportSession { session, importer in
            let urls = try (1...3).map { index in
                try tempFile("Drop \(index).md", "Body \(index).")
            }
            defer {
                for url in urls { try? FileManager.default.removeItem(at: url) }
            }
            // One provider per file, carrying public.file-url exactly as a
            // Finder drag does (the same registration shape the pool's own
            // drag provider uses).
            let providers = urls.map { provider(of: $0) }
            // The door has spoken, so the drop is over: a note stands in the
            // store before the report that counts it does.
            let heard = await said(of: providers, importer)
            #expect(try await liveNotes(session) == 3)

            // ONE drop = ONE aggregated report and ONE undo entry.
            #expect(heard.count == 1)
            #expect(importer.lastReport == "Imported 3 notes.")
            let stack = session.undoStack
            let label = try await session.runner.run { ops in
                try stack.undo(with: ops)
            }
            #expect(label == "Import")
            let after = try await session.database.read {
                try Int.fetchOne(
                    $0,
                    sql: "SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL")
            }
            #expect(after == 0)
            let second = try await session.runner.run { ops in
                try stack.undo(with: ops)
            }
            #expect(second == nil)
        }
    }

    private func provider(of words: String) -> NSItemProvider {
        NSItemProvider(object: words as NSString)
    }

    private func provider(of url: URL) -> NSItemProvider {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(
            forTypeIdentifier: UTType.fileURL.identifier, visibility: .all
        ) { completion in
            completion(url.dataRepresentation, nil)
            return nil
        }
        return provider
    }

    /// What a door tells her of a drop: the words, and whether they refuse. The
    /// undo entry that comes with them is the stack's own number, and the door
    /// that uses it has the pin for it (`SnippetsDropTests`).
    private struct Said: Equatable {
        let words: String
        let refusing: Bool

        init(words: String, refusing: Bool) {
            self.words = words
            self.refusing = refusing
        }

        @MainActor init(_ outcome: ImportModel.Outcome) {
            self.init(words: outcome.words, refusing: outcome.refusing)
        }
    }

    /// What the door says of one drop, and how often it says it.
    private func said(of providers: [NSItemProvider], _ importer: ImportModel) async -> [Said] {
        var said: [Said] = []
        #expect(importer.handleDrop(providers, into: .library) { said.append(Said($0)) }, "the door takes the drop")
        for _ in 0..<2000 where said.isEmpty { try? await Task.sleep(for: .milliseconds(2)) }
        try? await Task.sleep(for: .milliseconds(50))
        return said
    }

    private func liveNotes(_ session: AppSession) async throws -> Int {
        try await session.database.read {
            try Int.fetchOne(
                $0, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post' AND deleted_at IS NULL") ?? -1
        }
    }

    /// **RED ON OLD** ("Imported 1 note." for the two, and one press of undo
    /// took back only the last). Several pieces of text in one drop are one
    /// import, as several files are: one line that counts them, one undo entry.
    @Test func aDropOfSeveralPiecesOfTextIsOneImport() async throws {
        try await withImportSession { session, importer in
            let heard = await said(of: [provider(of: "The lamp is lit."), provider(of: "The tide is out.")], importer)
            #expect(heard == [.init(words: "Imported 2 notes.", refusing: false)], "\(heard)")
            #expect(try await liveNotes(session) == 2, "a note from each")

            let stack = session.undoStack
            let label = try await session.runner.run { ops in try stack.undo(with: ops) }
            #expect(label == "Import")
            #expect(try await liveNotes(session) == 0, "one undo takes back the drop")
        }
    }

    /// One drop that lands something and refuses something, or refuses twice.
    enum Mixed: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case aPictureBesideWords = "a picture beside words"
        case blankWordsFirst = "blank words, then words"
        case blankWordsLast = "words, then blank words"
        case nothingButBlanks = "two blank pieces"
        var testDescription: String { rawValue }

        /// What the door says, with the picture's own name in it.
        func words(_ picture: String) -> String {
            switch self {
            case .aPictureBesideWords: "Imported 1 note. Skipped: \(picture) (not plain text)."
            case .blankWordsFirst, .blankWordsLast: "Imported 1 note. Skipped: dropped text (nothing to import)."
            case .nothingButBlanks: "nothing to import"
            }
        }
    }

    /// **RED ON OLD** but for the two blanks, a guard (the picture's name was
    /// lost; the blank piece was lost, or took the line of the one that landed).
    @Test(arguments: Mixed.allCases)
    func whatADropRefusesIsSaidBesideWhatItLands(_ mixed: Mixed) async throws {
        try await withImportSession { session, importer in
            let picture = try tempFile("Photo.png", "not really text")
            defer { try? FileManager.default.removeItem(at: picture) }
            let (words, blank) = (provider(of: "The lamp is lit."), provider(of: " \n "))
            let carried = switch mixed {
            case .aPictureBesideWords: [provider(of: picture), words]
            case .blankWordsFirst: [blank, words]
            case .blankWordsLast: [words, blank]
            case .nothingButBlanks: [blank, provider(of: "\n")]
            }
            let heard = await said(of: carried, importer)
            let nothingLands = mixed == .nothingButBlanks
            #expect(heard == [.init(words: mixed.words(picture.lastPathComponent), refusing: nothingLands)], "\(heard)")
            #expect(try await liveNotes(session) == (nothingLands ? 0 : 1))
        }
    }

    /// **RED ON OLD** (the second drop was told "nothing to import", refusing,
    /// over the note it had just made: the first one's words stood where both
    /// gestures looked). Two drops can be in flight on one door, the second
    /// waiting for the store behind the first; each is told what IT came to.
    ///
    /// The store's one runner is held by a turn of its own, so both drops come
    /// to it and wait, in the order they were made. Nothing outside the runner
    /// says who waits there, so after each drop another one goes the same way on
    /// a door beside this one, over a runner of its own, and is heard to its
    /// end: begun later and with further to go, it says that the drop before it
    /// is waiting. Should it ever say so too soon, this is green on the old code
    /// and never red on the new.
    @Test func aDropThatLandsIsNotToldAnEarlierDropsRefusal() async throws {
        try await withImportSession { session, importer in
            let beside = ImportModel(session: AppSession(database: session.database))
            let (turn, held) = (DispatchSemaphore(value: 0), LockIsolated(false))
            let holder = Task {
                try await session.runner.run { _ in
                    held.setValue(true)
                    _ = turn.wait(timeout: .now() + 30)
                }
            }
            defer { turn.signal() }
            for _ in 0..<2000 where !held.value { try? await Task.sleep(for: .milliseconds(2)) }
            try #require(held.value, "premise: the store's runner is held")

            var (first, second): ([Said], [Said]) = ([], [])
            #expect(importer.handleDrop([provider(of: " \n ")], into: .library) { first.append(Said($0)) })
            _ = await said(of: [provider(of: " ")], beside)
            #expect(importer.handleDrop([provider(of: "The lamp is lit.")], into: .library) { second.append(Said($0)) })
            _ = await said(of: [provider(of: " ")], beside)
            try #require(first.isEmpty && second.isEmpty, "premise: neither drop is over while the runner is held")

            turn.signal()
            try await holder.value
            for _ in 0..<2000 where second.isEmpty { try? await Task.sleep(for: .milliseconds(2)) }
            #expect(first == [.init(words: "nothing to import", refusing: true)], "\(first)")
            #expect(second == [.init(words: "Imported 1 note.", refusing: false)], "the second drop's own words: \(second)")
            #expect(importer.lastError == nil, "and nothing of the first stands on the model")
            #expect(try await liveNotes(session) == 1, "the second drop's note")
        }
    }

    @Test func anEmptyDropReportsInsteadOfMinting() async throws {
        try await withImportSession { session, importer in
            let blank = try tempFile("Blank.md", " \n \n")
            defer { try? FileManager.default.removeItem(at: blank) }
            await importer.importFiles([blank], into: .library)
            #expect(importer.lastReport?.contains("Skipped") == true)
            let count = try await session.database.read {
                try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post'")
            }
            #expect(count == 0)
        }
    }
}
