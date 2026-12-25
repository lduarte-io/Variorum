//
//  PublishAct.swift
//  Variorum (Mac)
//
//  Publish…: the note as a file for readers, and a web page with the reader
//  built in where the author asks for one. What goes into either is
//  `Publishing.edition(of:_:)`'s, and nothing here shapes it.
//
//  The ONE act, in the two halves its sheet divides: `offer` reads what the
//  sheet opens on, `publish` saves what the sheet showed. The window shows the
//  sheet between them (`PublishSheet`). It lives beside `WorkingCopyExport`,
//  and says a failed write in `NoteExport`'s words.
//
//  Reads only; writes no row.
//

import AppKit
import Foundation
import GRDB  // Database in the read
import UniformTypeIdentifiers
import VariorumCore

@MainActor
enum PublishAct {
    /// What the sheet opens on: one read's note with its key, and the choices
    /// that read starts with. The choices name the note's ids, and those are
    /// numbered at each read, so the sheet keeps this one and nothing reads the
    /// note again.
    nonisolated struct Offer: Equatable, Sendable {
        let postID: String
        /// What the app calls the note, for the sheet and the files' names.
        let title: String
        let note: VariorumFile.Note
        let key: Publishing.Key
        let start: Publishing.Start
    }

    /// What the sheet hands on at Publish…: the edition it was showing, and the
    /// choices that made it.
    nonisolated struct Order: Equatable, Sendable {
        let edition: Publishing.Edition
        let choices: Publishing.Choices
        /// Whether the web page is saved beside the edition.
        let withPage: Bool
    }

    /// Everything the second half asks of the Mac. A test hands in its own, so
    /// no panel opens.
    struct Desk {
        /// Where the edition goes, offered its name. Nil is a cancel.
        var saveFile: @MainActor (String) -> URL?
        /// The folder both files go into. Nil is a cancel.
        var chooseFolder: @MainActor () -> URL?
        /// Whether to replace what is there already, by name.
        var replace: @MainActor ([String], URL) -> Bool
        var write: @Sendable (Data, URL) throws -> Void

        static let live = Desk(
            saveFile: { ExportPanels.saveFile(defaultName: $0, type: .json) },
            chooseFolder: { ExportPanels.chooseFolder(prompt: PublishCopy.chooseFolder) },
            replace: { names, folder in
                let alert = NSAlert()
                alert.messageText = PublishCopy.alreadyThere(names, folder: folder.lastPathComponent)
                alert.informativeText = PublishCopy.replacing(names)
                alert.addButton(withTitle: PublishCopy.replace)
                alert.addButton(withTitle: PublishCopy.cancel)
                return alert.runModal() == .alertFirstButtonReturn
            },
            write: { try $0.write(to: $1, options: .atomic) })
    }

    /// **The first half.** The note's pending typing lands, then the note is
    /// read once. Nil once a refusal has been spoken: the note is gone.
    ///
    /// A note with nothing to publish still opens the sheet, which says so.
    static func offer(postID: String, session: AppSession, memory: PublishMemoryStore) async -> Offer? {
        _ = await session.flushExistingAutosave(forPost: postID)
        let remembered = memory.memory(for: postID)
        do {
            return try await session.database.read { db in
                guard let (note, key) = try Queries.noteAndKeyForPublishing(db, postID: postID) else {
                    throw OperationError.containerNotFound(id: postID)
                }
                return Offer(
                    postID: postID, title: try Queries.noteDisplayTitle(db, id: postID) ?? DisplayTitle.placeholder,
                    note: note, key: key, start: Publishing.start(for: note, key, remembering: remembered))
            }
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
            return nil
        }
    }

    /// **The second half.** Ask where, write, say so, and remember the choices.
    /// The bytes are the ones the sheet showed. A cancel is an answer, not a
    /// refusal, and neither it nor a failed edition is remembered.
    ///
    /// With the web page a FOLDER is asked for: a save panel lets the app write
    /// the one file it names, and nothing beside it.
    static func publish(
        _ order: Order, of offer: Offer, session: AppSession, memory: PublishMemoryStore, desk: Desk = .live
    ) async {
        let edition: URL
        var page: URL?
        let editionName = NoteExport.defaultFileName(displayTitle: offer.title, extension: editionExtension)
        if order.withPage {
            guard let folder = desk.chooseFolder() else { return }
            let pageName = NoteExport.defaultFileName(displayTitle: offer.title, extension: pageExtension)
            let there = [editionName, pageName].filter {
                FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
            }
            guard there.isEmpty || desk.replace(there, folder) else { return }
            edition = folder.appendingPathComponent(editionName)
            page = folder.appendingPathComponent(pageName)
        } else {
            guard let chosen = desk.saveFile(editionName) else { return }
            edition = chosen
        }

        if let why = await failure(writing: order.edition.data, to: edition, desk) {
            session.status.refuse(NoteExport.couldNotWrite(fileName: edition.lastPathComponent, reason: why))
            return
        }
        if let page, let why = await failure(writing: order.edition.page, to: page, desk) {
            session.status.refuse(PublishCopy.pageNotSaved(
                edition: edition.lastPathComponent, page: page.lastPathComponent, reason: why))
        } else {
            session.status.receipt(PublishCopy.published([edition, page].compactMap { $0?.lastPathComponent }))
        }
        memory.remember(Publishing.Memory(order.choices, for: offer.note, offer.key), for: offer.postID)
    }

    /// Writes off the main thread. The system's reason where it would not.
    private static func failure(writing data: Data, to url: URL, _ desk: Desk) async -> String? {
        let write = desk.write
        do {
            try await Task.detached { try write(data, url) }.value
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    /// PROVISIONAL, with the names of the two files
    /// (`notes/plans/vx-24/sitting-2-the-screens.html` §5).
    nonisolated static let editionExtension = "edition.json"
    nonisolated static let pageExtension = "html"
}
