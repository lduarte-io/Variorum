//
//  ImportModel.swift
//  Variorum
//
//  Phase 11b, Step B2 — the drop-in import faces (the KnownIssues row):
//  `.md`/plain text dropped on the library mints a new post; dropped on the
//  pool it lands as scraps in that pool. Everything flows through the
//  import OPERATIONS (one undo entry per gesture, `bulkSegments` inside —
//  the same pipeline as paste, so the spacing ruling rides). The dropped
//  file is a ONE-WAY SOURCE: this model only ever READS the URL — never
//  writes, never links, never re-opens it (in-place file editing is the
//  rejected diff-recovered-blob model, OverallModel §8).
//

import AppKit
import Foundation
import Observation
import SwiftUI
import UniformTypeIdentifiers
import VariorumCore

@MainActor
@Observable
final class ImportModel {
    /// Where a drop lands: the library mints a post per file/drop; a pool
    /// appends scraps to itself.
    enum Destination: Equatable, Sendable {
        case library
        /// A snippets group, and its name as the page says it.
        case pool(String, named: String? = nil)
    }

    @ObservationIgnored private let session: AppSession
    private(set) var lastError: String?
    private(set) var lastReport: String?

    /// **WHETHER `lastReport` REPORTS A NO-OP** (the 18i ladder round 1, J29's
    /// second member). A report that names only SKIPS — every picked file
    /// refused, which an empty `.md` produces on its own (`importPost` throws
    /// `emptyImport`) — says that nothing happened, and a door that says
    /// nothing happened is a REFUSAL: it must reach her whatever her
    /// confirmations setting is (P-2).
    ///
    /// ONE predicate with one home, the `SplitAtNewlinesCopy.acted` shape; a
    /// gesture's `Outcome` carries it to the door that speaks.
    private(set) var lastReportIsRefusal = false

    /// **What one gesture came to, in words, and whether they refuse** — for
    /// the door it was dropped on to say, once
    /// (`StatusCenter.say(_:refusing:)`).
    struct Outcome: Equatable, Sendable {
        let words: String
        let refusing: Bool
        /// The undo entry of what landed: its token on the session's
        /// `UndoStack`, for a door whose words must go when that entry is
        /// undone. Nil where nothing landed.
        var undoEntry: Int?
    }

    /// Plain-prose files only — the pipeline treats contents verbatim
    /// (headings stay Markdown in block text, AppSpec §6; nothing is
    /// parsed). Anything else is skipped with a visible note.
    /// Nonisolated: the detached file reader filters by it.
    nonisolated static let importableExtensions: Set<String> = ["md", "markdown", "txt", "text"]

    init(session: AppSession) {
        self.session = session
    }

    // MARK: - The gestures

    /// Files alone, awaited to the gesture's end: the pins' entry. A drop comes
    /// through `handleDrop`.
    @discardableResult
    func importFiles(_ urls: [URL], into destination: Destination) async -> Outcome? {
        await importGesture(files: urls, words: [], into: destination)
    }

    /// One piece of text alone: the pins' entry, as `importFiles` is.
    @discardableResult
    func importText(_ text: String, into destination: Destination) async -> Outcome? {
        await importGesture(files: [], words: [text], into: destination)
    }

    /// What one gesture brings, a file's words or a piece of dropped text
    /// (which has no name and gives its note no title).
    nonisolated private struct Piece: Sendable {
        var file: String?
        var title: String?
        let text: String
    }

    /// One new post per readable file and per piece of dropped text (library),
    /// or one scrap batch for each (pool). Reads under the drag's security
    /// scope. **One gesture = ONE batch, ONE report, ONE undo entry**: all of
    /// it registers under a single `withCompound`, with each piece's failure
    /// caught INSIDE the compound body so one bad piece never unwinds its
    /// siblings, and named beside what landed.
    private func importGesture(
        files urls: [URL], words: [String], into destination: Destination
    ) async -> Outcome? {
        // The reads run DETACHED: the model is MainActor-isolated, so N
        // synchronous Data(contentsOf:) reads would hitch the run loop for a
        // large drop.
        let loaded = await Task.detached { Self.readFiles(urls) }.value
        let pieces = loaded.readable.map { Piece(file: $0.name, title: $0.title, text: $0.text) }
            + words.map { Piece(text: $0) }
        // Two gestures can be in flight at once, so what this one comes to is
        // its own until it is over.
        var skipped = loaded.skipped
        var refusal: String?
        var imported = 0
        var undoEntry: Int?
        if !pieces.isEmpty {
            let stack = session.undoStack
            let wing = session.wing.currentID  // 13i-d U5: this library's
            do {
                let outcome: (imported: Int, skipped: [String], refused: [any Error], entry: Int?) =
                    try await session.runner.run { ops in
                        let before = stack.newestEntryID
                        var count = 0
                        var skips: [String] = []
                        var refused: [any Error] = []
                        try stack.withCompound(label: "Import", operations: ops) {
                            for piece in pieces {
                                do {
                                    switch destination {
                                    case .library:
                                        // 13i-d U5: the current wing's library.
                                        _ = try ops.importPost(
                                            title: piece.title, text: piece.text, wingId: wing)
                                    case .pool(let poolID, _):
                                        _ = try ops.importBlocks(into: poolID, text: piece.text)
                                    }
                                    count += 1
                                } catch {
                                    if let file = piece.file {
                                        skips.append("\(file) (\(PlainImportCopy.skipped(by: error)))")
                                    } else {
                                        refused.append(error)
                                    }
                                }
                            }
                        }
                        return (count, skips, refused, stack.entryIDs(newerThan: before).last)
                    }
                imported = outcome.imported
                undoEntry = outcome.entry
                skipped.append(contentsOf: outcome.skipped)
                // Dropped text that is all the gesture brought says its refusal
                // as the whole line; beside anything else it is one of the
                // skipped.
                let refusals = Set(outcome.refused.map(PlainImportCopy.refusal(for:)))
                if imported == 0, skipped.isEmpty, refusals.count == 1 {
                    refusal = refusals.first
                } else {
                    skipped.append(contentsOf: outcome.refused.map {
                        "\(PlainImportCopy.droppedText) (\(PlainImportCopy.skipped(by: $0)))"
                    })
                }
            } catch {
                refusal = OpsRefusalCopy.macPlainWords(for: error)
            }
        }
        let report = Self.report(imported: imported, skipped: skipped, into: destination)
        // J29: nothing arrived, so nothing landed — whatever the skips say.
        let nothingLanded = imported == 0
        lastError = refusal
        lastReport = report
        lastReportIsRefusal = nothingLanded
        if let refusal { return Outcome(words: refusal, refusing: true) }
        return report.map { Outcome(words: $0, refusing: nothingLanded, undoEntry: undoEntry) }
    }

    /// The drop entry point: file URLs and plain text, the declared types.
    /// Returns whether anything was accepted; the loads complete async and
    /// the report lands on this observable. **All provider loads are
    /// COLLECTED FIRST, then imported as one batch**: a drag delivers one
    /// provider per file or piece of text, and the compound and the one report
    /// exist per `importGesture` CALL, so the door calls it once, with all of
    /// them.
    ///
    /// `saying` hears the gesture's outcome ONCE, when everything it gave to
    /// read has landed or been refused. A drop taken whose items gave nothing
    /// to read refuses rather than say nothing.
    func handleDrop(
        _ providers: [NSItemProvider], into destination: Destination,
        saying: (@MainActor (Outcome) -> Void)? = nil
    ) -> Bool {
        var urlProviders: [NSItemProvider] = []
        var textProviders: [NSItemProvider] = []
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                urlProviders.append(provider)
            } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                textProviders.append(provider)
            }
        }
        guard !urlProviders.isEmpty || !textProviders.isEmpty else { return false }

        // One task (created HERE, so the caller's task-locals ride along),
        // awaiting every load before the single batched import call.
        Task { @MainActor in
            var urls: [URL] = []
            for provider in urlProviders {
                if let url = await Self.loadFileURL(provider) {
                    urls.append(url)
                }
            }
            var words: [String] = []
            for provider in textProviders {
                switch await Self.loadPlainText(provider) {
                case .file(let url): urls.append(url)
                case .words(let text): words.append(text)
                case nil: break
                }
            }
            let said = await importGesture(files: urls, words: words, into: destination)
            saying?(said ?? Outcome(
                words: PlainImportCopy.nothingToImport, refusing: true))
        }
        return true
    }

    /// The file-reading half, off-main: extension filter, security-scoped
    /// read, forgiving decode (UTF-8, else lossy — an import should not
    /// die on one stray byte; the author sees the result immediately).
    nonisolated private static func readFiles(
        _ urls: [URL]
    ) -> (readable: [(name: String, title: String, text: String)], skipped: [String]) {
        var readable: [(name: String, title: String, text: String)] = []
        var skipped: [String] = []
        for url in urls {
            guard importableExtensions.contains(url.pathExtension.lowercased()) else {
                skipped.append("\(url.lastPathComponent) (not plain text)")
                continue
            }
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            guard let data = try? Data(contentsOf: url) else {
                skipped.append("\(url.lastPathComponent) (unreadable)")
                continue
            }
            let text = String(data: data, encoding: .utf8)
                ?? String(decoding: data, as: UTF8.self)
            readable.append(
                (url.lastPathComponent, url.deletingPathExtension().lastPathComponent, text))
        }
        return (readable, skipped)
    }

    nonisolated private static func loadFileURL(_ provider: NSItemProvider) async -> URL? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier) { item, _ in
                let url: URL? = switch item {
                case let data as Data: URL(dataRepresentation: data, relativeTo: nil)
                case let url as URL: url
                default: nil
                }
                continuation.resume(returning: url)
            }
        }
    }

    /// What an item of plain text turns out to be.
    private enum PlainTextItem: Sendable {
        case words(String)
        case file(URL)
    }

    /// TK(macOS 27.0.1; pin: SidebarImportDropTests.aTextFileDroppedOnTheColumnBecomesANote — pins the consequence)
    /// **A text FILE arrives here too.** A target that takes plain text beside
    /// file URLs is handed a `.md` or a `.txt` as its content type, with no
    /// `public.file-url`, and the item it loads is the file's URL (measured:
    /// `notes/plans/vx-1361/probes/dropped-file-provider.swift.txt`). It goes
    /// down the file road, for its name, its extension's check and its one
    /// batch.
    nonisolated private static func loadPlainText(_ provider: NSItemProvider) async -> PlainTextItem? {
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) { item, _ in
                let loaded: PlainTextItem? = switch item {
                case let data as Data: String(data: data, encoding: .utf8).map(PlainTextItem.words)
                case let string as String: .words(string)
                case let string as NSString: .words(string as String)
                case let url as URL where url.isFileURL: .file(url)
                default: nil
                }
                continuation.resume(returning: loaded)
            }
        }
    }

    // MARK: - Internals

    private static func report(imported: Int, skipped: [String], into destination: Destination) -> String? {
        var parts: [String] = []
        if imported > 0 {
            switch destination {
            case .library:
                parts.append("Imported \(imported) note\(imported == 1 ? "" : "s").")
            case .pool(_, let name):
                parts.append(SnippetsCopy.added(to: name ?? SnippetsCopy.pageTitle))
            }
        }
        if !skipped.isEmpty {
            parts.append("Skipped: \(skipped.joined(separator: ", ")).")
        }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}

/// **Why a drop did not land, in words** — the drop's own refusals first, then
/// the Mac's words for any other failure (`OpsRefusalCopy.macPlainWords`), never
/// the error's own text. The one thing a drop names that can go while it is in
/// the air is a snippets group, so a missing container is called a group.
nonisolated enum PlainImportCopy {
    static let nothingToImport = "nothing to import"
    /// A piece of dropped text among the skipped, where a file has its name.
    static let droppedText = "dropped text"
    static let sealed = "the destination is sealed — unseal it first"

    /// Dropped words that did not land: the whole line.
    static func refusal(for error: Error) -> String {
        switch error {
        case OperationError.emptyImport: nothingToImport
        case OperationError.lockedPost: sealed
        case OperationError.containerNotFound:
            "That group isn't there any more \u{2014} nothing changed."
        default: OpsRefusalCopy.macPlainWords(for: error)
        }
    }

    /// One piece's reason, inside "Skipped: a.md (…)." — a sentence of the
    /// table's gives up its full stop there.
    static func skipped(by error: Error) -> String {
        switch error {
        case OperationError.emptyImport: return nothingToImport
        case OperationError.lockedPost: return sealed
        case OperationError.containerNotFound: return "its group isn't there any more"
        default:
            let words = OpsRefusalCopy.macPlainWords(for: error, plain: "couldn't be imported")
            return words.hasSuffix(".") ? String(words.dropLast()) : words
        }
    }
}

// (The File-menu door's panel LEFT this file at 13n-a: File ▸ Import… is the
// Variorum document format's door now — `DocumentImportPanel`, beside
// `DocumentImporter`. This model keeps the sidebar's Library drop and a
// pool's scraps drop, which stay plain-text imports.)
