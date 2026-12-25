//
//  WorkingCopyExport.swift
//  Variorum (Mac)
//
//  Export Working Copy…: the whole note as one file, for someone to open in
//  their own Variorum and go on working with. The bytes are
//  `VariorumFile.data(for:)`'s, over `Queries.workingCopy`, and nothing here
//  shapes them; File ▸ Import… reads them back.
//
//  The ONE act, in the two halves its sheet divides: `offer` answers what the
//  sheet says, `export` writes with the two ticks as chosen. The window shows
//  the sheet between them (`WorkingCopyExportSheet`). It lives beside
//  `NoteExport`, whose name rule, receipt and failed-write refusal it says as
//  its own.
//
//  Reads only; writes no row.
//

import AppKit
import Foundation
import GRDB  // Database in the reads
import UniformTypeIdentifiers
import VariorumCore

@MainActor
enum WorkingCopyExport {
    /// What the sheet is shown with: whose note, what the app calls it, and the
    /// numbers. Never the note's text.
    nonisolated struct Offer: Equatable, Sendable {
        let postID: String
        let title: String
        let counts: VariorumFile.Note.Counts
    }

    /// **The first half.** The note's pending typing lands, then the whole copy
    /// is read for its counts. Nil once a refusal has been spoken: the note is
    /// gone, or it holds nothing at all.
    static func offer(postID: String, session: AppSession) async -> Offer? {
        _ = await session.flushExistingAutosave(forPost: postID)
        do {
            let (note, name) = try await session.database.read { db in
                (try read(db, postID: postID, contents: .everything), try Queries.noteDisplayTitle(db, id: postID))
            }
            guard !note.holdsNothing else {
                session.status.refuse(NoteExport.nothingToExport)
                return nil
            }
            return Offer(postID: postID, title: name ?? DisplayTitle.placeholder, counts: note.counts)
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
            return nil
        }
    }

    /// **The second half.** The note is read again with the ticks as chosen,
    /// since a file's ids are numbered over what is in it, and what was typed
    /// since the sheet opened lands first. Then ask where, write, and say so. A
    /// cancel is an answer, not a refusal.
    ///
    /// `destination` is the tests' seam, as `NoteExport.export`'s is.
    static func export(
        postID: String, contents: VariorumFile.Contents, session: AppSession,
        destination: ((String) -> URL?)? = nil
    ) async {
        _ = await session.flushExistingAutosave(forPost: postID)
        let note: VariorumFile.Note
        let name: String
        do {
            (note, name) = try await session.database.read { db in
                (try read(db, postID: postID, contents: contents),
                 NoteExport.defaultFileName(
                    displayTitle: try Queries.noteDisplayTitle(db, id: postID), extension: fileExtension))
            }
        } catch {
            session.status.refuse(OpsRefusalCopy.message(for: error))
            return
        }
        // Off the main thread: a saved Version is the whole note again, so the
        // file can be many times the note's size.
        guard let bytes = await Task.detached(operation: { try? VariorumFile.data(for: note) }).value else {
            session.status.refuse(WorkingCopyExportCopy.couldNotMake)
            return
        }
        let choose = destination ?? { ExportPanels.saveFile(defaultName: $0, type: .variorumFile) }
        guard let url = choose(name) else { return }
        do {
            try await Task.detached { try bytes.write(to: url, options: .atomic) }.value
            session.status.receipt(NoteExport.exported(fileName: url.lastPathComponent))
        } catch {
            session.status.refuse(NoteExport.couldNotWrite(
                fileName: url.lastPathComponent, reason: error.localizedDescription))
        }
    }

    /// The working copy's extension. PROVISIONAL, with the names of the two
    /// files (`notes/plans/vx-24/sitting-2-the-screens.html` §5).
    nonisolated static let fileExtension = "variorum"

    nonisolated private static func read(
        _ db: GRDB.Database, postID: String, contents: VariorumFile.Contents
    ) throws -> VariorumFile.Note {
        guard let note = try Queries.workingCopy(db, postID: postID, contents: contents) else {
            throw OperationError.containerNotFound(id: postID)
        }
        return note
    }
}

extension UTType {
    /// The working copy's type for the save panel. The app declares none, so
    /// this is the one the system makes for the extension.
    static var variorumFile: UTType {
        UTType(filenameExtension: WorkingCopyExport.fileExtension) ?? .json
    }
}
