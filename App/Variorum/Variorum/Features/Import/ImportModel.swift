//
//  ImportModel.swift
//  Variorum
//
//  Phase 11b, Step B2 — the drop-in import faces (the KnownIssues row):
//  `.md`/plain text dropped on the library mints a new post; dropped on the
//  pool it lands as scraps in that pool. Everything flows through the
//  import OPERATIONS (one transaction per gesture, `bulkSegments` inside —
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

    /// One new post per readable file (library) or one scrap batch per file
    /// (pool). Reads under the drag's security scope; reports per-file
    /// skips instead of failing the whole drop. **One gesture = ONE undo
    /// entry** (review round 1, NIT 4): the whole batch registers under a
    /// single `withCompound`, with per-file failures caught INSIDE the
    /// compound body so one bad file never unwinds its siblings.
    @discardableResult
    func importFiles(_ urls: [URL], into destination: Destination) async -> Outcome? {
        // The reads run DETACHED (review round 2 — the same class as the
        // export writer's round-1 fix: the model is MainActor-isolated, so
        // N synchronous Data(contentsOf:) reads would hitch the run loop
        // for a large drop).
        let loaded = await Task.detached { Self.readFiles(urls) }.value
        let readable = loaded.readable
        var skipped = loaded.skipped

        // This gesture's own from here: a drop of files that are all skipped
        // runs no operation, and must not answer with the last one's error.
        lastError = nil
        var imported = 0
        if !readable.isEmpty {
            let stack = session.undoStack
            let files = readable
            let wing = session.wing.currentID  // 13i-d U5: this library's
            do {
                let outcome: (imported: Int, skipped: [String]) =
                    try await session.runner.run { ops in
                        var count = 0
                        var skips: [String] = []
                        try stack.withCompound(label: "Import", operations: ops) {
                            for file in files {
                                do {
                                    switch destination {
                                    case .library:
                                        // 13i-d U5: the current wing's library.
                                        _ = try ops.importPost(
                                            title: file.title, text: file.text, wingId: wing)
                                    case .pool(let poolID, _):
                                        _ = try ops.importBlocks(into: poolID, text: file.text)
                                    }
                                    count += 1
                                } catch {
                                    skips.append(
                                        "\(file.name) (\(PlainImportCopy.skipped(by: error)))")
                                }
                            }
                        }
                        return (count, skips)
                    }
                imported = outcome.imported
                skipped.append(contentsOf: outcome.skipped)
            } catch {
                lastError = OpsRefusalCopy.macPlainWords(for: error)
            }
        }
        report(imported: imported, skipped: skipped, into: destination)
        return outcome
    }

    /// Dropped text (a dragged selection, not a file).
    @discardableResult
    func importText(_ text: String, into destination: Destination) async -> Outcome? {
        if await run(text: text, title: nil, into: destination) {
            report(imported: 1, skipped: [], into: destination)
        }
        return outcome
    }

    /// The gesture just run, as it stands: an error first, else its report.
    private var outcome: Outcome? {
        if let lastError { return Outcome(words: lastError, refusing: true) }
        return lastReport.map { Outcome(words: $0, refusing: lastReportIsRefusal) }
    }

    /// The drop entry point: file URLs and plain text, the declared types.
    /// Returns whether anything was accepted; the loads complete async and
    /// the report lands on this observable. **All provider loads are
    /// COLLECTED FIRST, then imported as one batch** (review round 2,
    /// MINOR — a Finder drag delivers one provider per file, and the
    /// round-1 per-provider tasks made an N-file drop N gestures: N undo
    /// entries, N overwritten reports; the compound and the aggregated
    /// report only exist per `importFiles` CALL, so the door must call it
    /// once).
    ///
    /// `saying` hears the gesture's outcome ONCE, when everything it carried
    /// has landed or been refused — a drop taken whose items gave nothing to
    /// read included, which refuses rather than say nothing.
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
            var said: Outcome?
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
            if !urls.isEmpty {
                said = await importFiles(urls, into: destination)
            }
            for text in words {
                said = await importText(text, into: destination)
            }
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

    private func run(text: String, title: String?, into destination: Destination) async -> Bool {
        do {
            switch destination {
            case .library:
                let wing = session.wing.currentID  // 13i-d U5
                _ = try await session.runner.run { ops in
                    try ops.importPost(title: title, text: text, wingId: wing)
                }
            case .pool(let poolID, _):
                _ = try await session.runner.run { ops in
                    try ops.importBlocks(into: poolID, text: text)
                }
            }
            lastError = nil
            return true
        } catch {
            lastError = PlainImportCopy.refusal(for: error)
            return false
        }
    }

    private func report(imported: Int, skipped: [String], into destination: Destination) {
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
        lastReport = parts.isEmpty ? nil : parts.joined(separator: " ")
        // J29: nothing arrived, so nothing landed — whatever the skips say.
        lastReportIsRefusal = imported == 0
    }
}

/// **Why a drop did not land, in words** — the drop's own refusals first, then
/// the Mac's words for any other failure (`OpsRefusalCopy.macPlainWords`), never
/// the error's own text. The one thing a drop names that can go while it is in
/// the air is a snippets group, so a missing container is called a group.
nonisolated enum PlainImportCopy {
    static let nothingToImport = "nothing to import"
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

    /// One file's reason, inside "Skipped: a.md (…)." — a sentence of the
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
