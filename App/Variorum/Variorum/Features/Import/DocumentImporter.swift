//
//  DocumentImporter.swift
//  Variorum (Mac)
//
//  13n-a — THE IMPORT DOOR's face half (the sitting record's R-13n-6/8;
//  `notes/plans/phase-13n-a-document-format.md`). Two doors run it:
//  File ▸ Import… (a file or a folder, several at once) and a drop onto the
//  Bookcase. Both hand it URLs; it
//
//  1. READS them off the main thread under their security scope — a folder is
//     walked whole (hidden entries skipped), a file read alone. A file whose
//     bytes are a Variorum file (`VariorumFile`: a working copy or a published
//     file) is that, whatever it is named; any other is the text format's,
//     decoded as UTF-8, else lossily (one stray byte should not cost her the
//     import);
//  2. PLANS them through the pure core rules (`VariorumFile.open` checks a
//     Variorum file whole; `VariorumDocumentFolder` — a folder IS a book,
//     subfolders its chapters; a file IS a note), so every file is read and
//     checked BEFORE anything is minted: the first fault anywhere refuses the
//     WHOLE gesture, naming the file and what is wrong in it — never a silent
//     partial import;
//  3. RUNS every item in ONE runner turn inside ONE compound undo entry
//     (R-13n-6: "an imported book undoes in one press" — and a gesture that
//     picked three things is one press too); an op refusing mid-gesture (a
//     folder named like a live book) rolls the gesture's earlier items back,
//     so it is all-or-nothing as well;
//  4. SPEAKS what landed (a receipt) or why nothing did (a refusal), on the
//     one status seam, its kind decided here (18i).
//
//  The files are ONE-WAY sources: read, never written, never linked (the
//  import is bulk entry, never reconciled truth — the export pin, R-13n-8).
//

import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers
import VariorumCore

/// One thing a gesture picked, read and planned.
nonisolated enum DocumentImportItem: Equatable, Sendable {
    case note(VariorumDocument.NamedDocument)
    case book(VariorumDocument.Book)
    /// A Variorum file, checked whole. `fileName` is the name it was picked
    /// under, which is what a refusal calls it.
    case variorumFile(VariorumFile.Opened, fileName: String)
}

/// Why a gesture imported nothing — before any op ran.
nonisolated enum DocumentImportFailure: Error, Equatable, Sendable {
    /// A document refused (its file and line inside), or a folder held
    /// nothing importable. `folder` names the picked folder when the file
    /// was read inside one.
    case document(VariorumDocument.Failure, folder: String?)
    /// A picked FILE the door does not read (by its extension).
    case notADocument(String)
    /// A file that could not be read off the disk.
    case unreadable(String)
    /// A Variorum file with something wrong in it, found here or by the import
    /// operation's own check. The failure can carry the file's own text, so the
    /// door says its `importRefusal` and nothing else of it.
    case variorumFile(VariorumFile.Failure, fileName: String)
    /// A Variorum file cut short, or no longer whole JSON for another reason.
    case cutShort(String)
    /// A picked folder holds a Variorum file, whole or damaged: its path in the
    /// folder (P-24-4, `notes/plans/vx-24-execution-plan.md` §6g).
    case variorumFileInFolder(String, folder: String)
}

/// What the door says, and where it goes after.
nonisolated struct DocumentImportSpeech: Equatable, Sendable {
    enum Kind: Equatable, Sendable { case receipt, refusal }
    let kind: Kind
    let text: String
    /// Fire-and-DO for a lone item: the book or note it made.
    let opens: SidebarSelection?
}

/// What one item of a gesture minted — the receipt's facts and the landing.
nonisolated enum DocumentImportLanded: Equatable, Sendable {
    /// `collectedBy`: the books holding the note as a MEMBER once its tags
    /// were applied (a living book whose rule hears an imported tag seats it
    /// — IC-8), earliest first; EMPTY means it is bookless, in the Pool
    /// (ladder F3 — the receipt says "to the Pool" only then).
    case note(postID: String, title: String, collectedBy: [String])
    case book(readingID: String, name: String, notes: Int, chapters: Int)
    case variorumFile(ImportedVariorumFile)

    var selection: SidebarSelection {
        switch self {
        case .note(let postID, _, _): .post(postID)
        case .book(let readingID, _, _, _): .reading(readingID)
        case .variorumFile(let file): .post(file.postID)
        }
    }
}

/// The note a working copy or a published file became, and what the receipt
/// counts of it: the blocks the note reads, the takes and comments on those,
/// its Lenses and its saved Versions. What else a working copy brings (commits,
/// archived takes, blocks that are out of the note) is not counted.
nonisolated struct ImportedVariorumFile: Equatable, Sendable {
    let kind: VariorumFile.Kind
    let postID: String
    /// What the app calls the note: its title, else its day.
    let title: String
    let blocks: Int
    let takes: Int
    let lenses: Int
    let comments: Int
    let versions: Int
    /// `DocumentImportLanded.note`'s own.
    let collectedBy: [String]
}

@MainActor
enum DocumentImporter {
    // MARK: - The whole door

    /// Read, plan, run, and say — the act both doors fire. `shelfID` is the
    /// Bookcase drop's CONTEXT MINT (ladder F2 — the shelf the board is
    /// solo'd on, where a dropped folder's book lands); File ▸ Import…
    /// passes nil and the book lands unshelved.
    static func importURLs(
        _ urls: [URL], session: AppSession, shelfID: String? = nil
    ) async -> DocumentImportSpeech {
        let planned = await Task.detached { plan(urls) }.value
        let items: [DocumentImportItem]
        switch planned {
        case .failure(let failure):
            return DocumentImportSpeech(
                kind: .refusal, text: DocumentImportCopy.refusal(failure), opens: nil)
        case .success(let read):
            items = read
        }
        guard !items.isEmpty else {
            return DocumentImportSpeech(
                kind: .refusal, text: DocumentImportCopy.nothingToImport, opens: nil)
        }
        do {
            let landed = try await run(items, session: session, shelfID: shelfID)
            return DocumentImportSpeech(
                kind: .receipt, text: DocumentImportCopy.receipt(landed),
                opens: landed.count == 1 ? landed[0].selection : nil)
        } catch {
            return DocumentImportSpeech(
                kind: .refusal, text: DocumentImportCopy.refusal(operation: error), opens: nil)
        }
    }

    // MARK: - Run (one gesture, one undo entry)

    static func run(
        _ items: [DocumentImportItem], session: AppSession, shelfID: String? = nil
    ) async throws -> [DocumentImportLanded] {
        let stack = session.undoStack
        let wing = session.wing.currentID
        let database = session.database
        return try await session.runner.run { ops in
            // THE NAME PREFLIGHT (E13, before anything is minted): every
            // folder's book name must be free in the store AND distinct
            // within this gesture — so the one refusal a gesture can
            // realistically meet lands before item one, and a refused
            // gesture leaves nothing behind (not even a rolled-back book in
            // the Trash). `importBook` keeps its own in-transaction guard.
            var names = Set<String>()
            for case .book(let book) in items {
                let name = book.name.trimmingCharacters(in: .whitespacesAndNewlines)
                try ops.assertBookNameIsFree(name, inWing: wing)  // VX-816: the wing it imports into
                guard names.insert(BookNaming.key(name)).inserted else {
                    throw OperationError.duplicateBookName(name: name)
                }
            }
            return try stack.withCompound(label: Operations.importUndoLabel, operations: ops) {
                try items.map { item -> DocumentImportLanded in
                    switch item {
                    case .note(let named):
                        let result = try ops.importDocument(named, wingId: wing)
                        // Ladder F3: where the note IS once the tag road has
                        // run, read in this same runner turn — the membership
                        // truth the Pool itself reads (a live member row of a
                        // live BOOK), so the receipt never says "to the Pool"
                        // about a note a living book has seated.
                        let books = try database.read { db in
                            try Queries.noteMemberships(db, postID: result.post.id).map(\.book.name)
                        }
                        return .note(
                            postID: result.post.id,
                            title: result.post.title ?? named.fallbackTitle,
                            collectedBy: books)
                    case .book(let book):
                        let result = try ops.importBook(book, wingId: wing, shelfId: shelfID)
                        return .book(
                            readingID: result.reading.id, name: result.reading.name,
                            notes: result.postIDs.count, chapters: result.sectionIDs.count)
                    case .variorumFile(let file, let fileName):
                        return .variorumFile(try land(
                            file, fileName: fileName, wing: wing, with: ops, database: database))
                    }
                }
            }
        }
    }

    /// One Variorum file, landed in the runner's turn.
    nonisolated private static func land(
        _ file: VariorumFile.Opened, fileName: String, wing: String, with ops: Operations,
        database: AppDatabase
    ) throws -> ImportedVariorumFile {
        let kind: VariorumFile.Kind
        let result: Operations.WorkingCopyImport
        let takes: Int
        let comments: Int
        do {
            switch file {
            case .working(let note):
                kind = .working
                result = try ops.importWorkingCopy(note, wingId: wing)
                takes = note.blocks.reduce(0) { $0 + $1.takes.count(where: { !$0.archived }) }
                // The export sheet's own number (`VariorumFile.Note.counts`).
                comments = note.counts.comments
            case .published(let piece):
                kind = .published
                result = try ops.importPublished(piece, wingId: wing)
                takes = piece.passages.reduce(0) { $0 + $1.takes.count }
                comments = 0
            }
        } catch let failure as VariorumFile.Failure {
            // The operation checks the value again. What that finds is said as
            // the first check's is, never described.
            throw DocumentImportFailure.variorumFile(failure, fileName: fileName)
        }
        let postID = result.post.id
        // Where the note is, asked as a text note's is, once its tags have run.
        let (title, books) = try database.read { db in
            (try Queries.noteDisplayTitle(db, id: postID),
             try Queries.noteMemberships(db, postID: postID).map(\.book.name))
        }
        return ImportedVariorumFile(
            kind: kind, postID: postID, title: title ?? fileName, blocks: result.blockIDs.count,
            takes: takes, lenses: result.lensIDs.count, comments: comments,
            versions: result.versionIDs.count, collectedBy: books)
    }

    // MARK: - Read + plan (off the main thread; pure past the disk)

    nonisolated static func plan(_ urls: [URL]) -> Result<[DocumentImportItem], DocumentImportFailure> {
        var items: [DocumentImportItem] = []
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let isFolder = (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
            do {
                items.append(isFolder ? try readFolder(url) : try readFile(url))
            } catch let failure as DocumentImportFailure {
                return .failure(failure)
            } catch {
                return .failure(.unreadable(url.lastPathComponent))
            }
        }
        return .success(items)
    }

    nonisolated private static func readFile(_ url: URL) throws -> DocumentImportItem {
        let name = url.lastPathComponent
        guard let data = bytes(of: url) else { throw DocumentImportFailure.unreadable(name) }
        if let file = try variorumFile(in: data, named: name) { return .variorumFile(file, fileName: name) }
        // The extension is asked only of a file that is not a Variorum file.
        guard VariorumDocumentFolder.isImportable(name) else {
            throw DocumentImportFailure.notADocument(name)
        }
        do throws(VariorumDocument.Failure) {
            return .note(try VariorumDocumentFolder.note(named: name, contents: decoded(data)))
        } catch {
            throw DocumentImportFailure.document(error, folder: nil)
        }
    }

    /// The Variorum file these bytes are, or nil when they are none and the text
    /// format reads them. Anything else is a Variorum file with something wrong
    /// in it, and its bytes are never text.
    nonisolated private static func variorumFile(
        in data: Data, named name: String
    ) throws(DocumentImportFailure) -> VariorumFile.Opened? {
        do throws(VariorumFile.Failure) {
            return try VariorumFile.open(data)
        } catch {
            switch error {
            case .notJSON where opensAsAnObject(data): throw .cutShort(name)
            case .notJSON, .notAVariorumFile: return nil
            default: throw .variorumFile(error, fileName: name)
            }
        }
    }

    /// `{` and then `"`, whitespace and a byte-order mark passed over: how every
    /// Variorum file opens, and how no header line of the text format does
    /// (`{t:"…"}`, `{#…}`). Asked of bytes that are not JSON, it tells a file cut
    /// short from text. No field is looked for: the cut may have taken it.
    nonisolated private static func opensAsAnObject(_ data: Data) -> Bool {
        let byteOrderMark: [UInt8] = [0xEF, 0xBB, 0xBF]
        let text = data.starts(with: byteOrderMark) ? data.dropFirst(byteOrderMark.count) : data
        var opening = text.lazy.filter { ![0x20, 0x09, 0x0A, 0x0D].contains($0) }.makeIterator()
        return opening.next() == UInt8(ascii: "{") && opening.next() == UInt8(ascii: "\"")
    }

    nonisolated private static func readFolder(_ url: URL) throws -> DocumentImportItem {
        let folderName = url.lastPathComponent
        let base = url.resolvingSymlinksInPath().standardizedFileURL.pathComponents
        var files: [VariorumDocumentFolder.File] = []
        var subfolders: [String] = []
        var variorumFiles: [String] = []
        let walker = FileManager.default.enumerator(
            at: url, includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants])
        while let item = walker?.nextObject() as? URL {
            let components = item.resolvingSymlinksInPath().standardizedFileURL.pathComponents
            guard components.count > base.count, Array(components.prefix(base.count)) == base
            else { continue }
            let relative = components.dropFirst(base.count).joined(separator: "/")
            let values = try? item.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
            // A PACKAGE (an `.rtfd`, a `.textbundle` where an app declares
            // one) is neither a chapter nor a file (ladder F7): the walk
            // already skips its contents, and the package itself must not
            // become an empty chapter named after it — it is passed over.
            if values?.isPackage == true { continue }
            if values?.isDirectory == true {
                subfolders.append(relative)
                continue
            }
            // Only what the door reads is read off the disk at all.
            guard VariorumDocumentFolder.isImportable(relative) else { continue }
            guard let data = bytes(of: item) else {
                throw DocumentImportFailure.unreadable("\(folderName)/\(relative)")
            }
            if isVariorumFile(data, named: relative) {
                variorumFiles.append(relative)
            } else {
                files.append(.init(relativePath: relative, contents: decoded(data)))
            }
        }
        // The first in the order the folder's files would take in the book, so
        // the same folder always names the same file.
        if let first = variorumFiles.min(by: { $0.localizedStandardCompare($1) == .orderedAscending }) {
            throw DocumentImportFailure.variorumFileInFolder(first, folder: folderName)
        }
        do throws(VariorumDocument.Failure) {
            return .book(try VariorumDocumentFolder.plan(
                folderName: folderName, files: files, subfolders: subfolders))
        } catch {
            throw DocumentImportFailure.document(error, folder: folderName)
        }
    }

    /// Whole or damaged, bytes that are a Variorum file.
    nonisolated private static func isVariorumFile(_ data: Data, named name: String) -> Bool {
        do { return try variorumFile(in: data, named: name) != nil } catch { return true }
    }

    /// Mapped: the panel offers every file, and one that is no Variorum file and
    /// no text is told by its first bytes, whatever its size.
    nonisolated private static func bytes(of url: URL) -> Data? {
        try? Data(contentsOf: url, options: .mappedIfSafe)
    }

    /// UTF-8, else lossy — the shipped import's forgiving decode.
    nonisolated private static func decoded(_ data: Data) -> String {
        String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
    }
}

// MARK: - The File-menu door's panel

@MainActor
enum DocumentImportPanel {
    /// Every file, whatever it is called, and every folder. A Variorum file is
    /// told by its bytes, so the panel cannot grey one out for its name; a file
    /// the door does not read is refused by name after the pick.
    nonisolated static let contentTypes: [UTType] = [.data, .folder]

    /// A file or a FOLDER (a folder is a book), several at once.
    static func choose() -> [URL] {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = contentTypes
        panel.prompt = "Import"
        panel.message = DocumentImportCopy.panelMessage
        return panel.runModal() == .OK ? panel.urls : []
    }
}

// MARK: - The Bookcase's drop (folder = book, file = note)

/// The Bookcase's file drop: it lights ONLY while the drag carries files
/// (§12's false-offer rule — a book row or a note dragged over the board is
/// the board's own business and never lights this), and fires the one door.
struct BookcaseImportDrop: DropDelegate {
    let session: AppSession
    /// The shelf the board is solo'd on (`ShelfViewModel.mintShelfID`), nil
    /// from All.
    let shelfID: String?
    @Binding var targeted: Bool
    let deliver: @MainActor (DocumentImportSpeech) -> Void

    static let types: [UTType] = [.fileURL]

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: Self.types)
    }

    func dropEntered(info: DropInfo) {
        targeted = validateDrop(info: info)
    }

    func dropExited(info: DropInfo) {
        targeted = false
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: validateDrop(info: info) ? .copy : .forbidden)
    }

    func performDrop(info: DropInfo) -> Bool {
        targeted = false
        let providers = info.itemProviders(for: Self.types)
        guard !providers.isEmpty else { return false }
        let drop = self
        Task { @MainActor in
            var urls: [URL] = []
            for provider in providers {
                if let url = await Self.loadFileURL(provider) { urls.append(url) }
            }
            guard !urls.isEmpty else {
                drop.deliver(DocumentImportSpeech(
                    kind: .refusal, text: DocumentImportCopy.nothingToImport, opens: nil))
                return
            }
            drop.deliver(await drop.land(urls))
        }
        return true
    }

    /// What the drop does with the files it carried — the import door, as a
    /// CONTEXT MINT (ladder F2; AppSpec §12): a folder's book lands on the
    /// shelf the board is solo'd on, so it appears where she dropped it.
    func land(_ urls: [URL]) async -> DocumentImportSpeech {
        await DocumentImporter.importURLs(urls, session: session, shelfID: shelfID)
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
}

// (Copy for AI — the format's EXPORT side, consumed by three features — lives
// in the shared home: `Core/Views/CopyForAI.swift`, ladder round 1, F8.)
