//
//  BookDragPayloadTests.swift
//  VariorumTests
//
//  **A book's own drags never travel as plain text** (R-1233-18; the sweep's
//  suspect 9, VX-1276 — the walk's leg E: a book card dropped on the sidebar
//  minted a note titled with its payload, and dropped into Write's text it
//  typed the payload as words). Every drag a book's surfaces start carries a
//  declared type (`BookDragToken`, the Book Panel's and the reorder lists'
//  precedent), so no text receiver takes it; every one of a book's drop
//  targets takes that type.
//
//  THE ORACLE: the sources themselves (a SwiftUI drag cannot be started by a
//  synthetic event in this host) — every `.draggable(` under
//  `Features/BookView/` hands a declared token, and no target there takes a
//  `String` — plus the token's own exported types. RED ON OLD: the two
//  source claims (the page's, the navigator's and the List's drags handed
//  `String`s, and the book's one target took `String`). The token's claim is
//  a guard, green on both sides.
//

import CoreTransferable
import Dependencies
import Foundation
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

@Suite("R-1233-18 — a book's own drags carry a declared type, never plain text")
struct BookDragPayloadTests {
    private static var bookView: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .appendingPathComponent("Variorum/Features/BookView")
    }

    /// Every code line under `Features/BookView/` (comment lines dropped),
    /// with its file and line number.
    private static func codeLines() throws -> [(file: String, line: Int, text: String)] {
        let files = try FileManager.default.contentsOfDirectory(at: bookView, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
        #expect(files.count > 20, "the scan reaches the book's sources (\(files.count) files)")
        var out: [(String, Int, String)] = []
        for file in files {
            let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
            for (i, text) in lines.enumerated() where !text.trimmingCharacters(in: .whitespaces).hasPrefix("//") {
                out.append((file.lastPathComponent, i + 1, text))
            }
        }
        return out
    }

    /// **RED ON OLD.** Every drag a book's surfaces start hands a declared
    /// token (`BookDragToken` through `bookDrag`, the panel's `dragToken`,
    /// or a reorder list's token) — never a `String`.
    @Test func everyBookDragHandsADeclaredToken() throws {
        let drags = try Self.codeLines().filter { $0.text.contains(".draggable(") }
        #expect(!drags.isEmpty, "the scan finds the book's drags")
        for drag in drags {
            #expect(drag.text.contains("Token"),
                    "\(drag.file):\(drag.line) drags something that is not a declared token: \(drag.text.trimmingCharacters(in: .whitespaces))")
        }
        let bookDrags = try Self.codeLines().filter { $0.text.contains(".bookDrag(") }
        #expect(bookDrags.count >= 5,
                "the page's cards and chapter headings, the navigator's rows and the List's rows drag through bookDrag (\(bookDrags.count) found)")
    }

    /// **RED ON OLD.** No book target takes a `String` — the book's own
    /// targets take its token, so no other drag in the app lights them.
    @Test func noBookTargetTakesAString() throws {
        let stringTargets = try Self.codeLines().filter {
            $0.text.contains("dropDestination(for: String.self)") || $0.text.contains(".onDrop(of: [.plainText")
        }
        #expect(stringTargets.isEmpty, "string targets: \(stringTargets.map { "\($0.file):\($0.line)" })")
        let tokenTargets = try Self.codeLines().filter { $0.text.contains("dropDestination(for: BookDragToken.self)") }
        #expect(tokenTargets.count == 1, "the book's one drop target takes its token (\(tokenTargets.count) found)")
    }

    /// **RED ON OLD** (`notes/plans/vx-1232/batch-4-fixes.md` — a book
    /// drag's flight was cleared only by a drop landing on the book: a
    /// cancelled drag, or one dropped in another window, left the note or
    /// chapter recorded in flight until the next drag overwrote it). The
    /// drag's session END ends the flight — the book's (`inFlight`) and the
    /// Book Panel's — wherever the release fell.
    @MainActor
    @Test func aDragsSessionEndEndsItsFlight() async throws {
        let db = try AppDatabase.inMemory()
        let (structure, panel): (BookStructureModel, BookPanelModel) = await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
        } operation: { @MainActor in
            await Task.yield()
            let session = AppSession(database: db)
            return (BookStructureModel(session: session, readingID: "b"),
                    BookPanelModel(session: session, postID: "p"))
        }
        _ = structure.postDragPayload("p")
        #expect(structure.inFlight == .post("p"), "the premise: the note is in flight")
        structure.dragEnded()
        #expect(structure.inFlight == nil, "the session ended: the note is no longer in flight")
        _ = structure.chapterDragPayload("c")
        structure.dragEnded()
        #expect(structure.inFlight == nil, "a chapter's flight ends the same way")

        _ = panel.dragToken(.note("p"))
        #expect(panel.inFlight == .note("p"), "the premise: the panel's note is in flight")
        panel.dragEnded()
        #expect(panel.inFlight == nil, "the panel's flight ends with its session")
    }

    /// **RED ON OLD** (`notes/plans/vx-1232/batch-4-fixes.md` — no source
    /// reached the session's end). Every book drag source hands its session's
    /// end to the flight's owner: the one modifier (`bookDrag`) watches the
    /// session, every call names `ended:`, and each of the Book Panel's drags
    /// is followed by its session watch.
    @Test func everyBookDragEndsItsFlightAtItsSessionsEnd() throws {
        let lines = try Self.codeLines()
        let calls = lines.filter { $0.text.contains(".bookDrag(") }
        #expect(calls.count >= 5, "the scan finds the book's drags (\(calls.count))")
        for call in calls {
            #expect(call.text.contains("ended:"),
                    "\(call.file):\(call.line) starts a book drag whose session's end reaches nothing")
        }
        let token = try String(
            contentsOf: Self.bookView.appendingPathComponent("BookDragToken.swift"), encoding: .utf8)
        #expect(token.contains(".onDragSessionUpdated {") && token.contains("if case .ended = session.phase { ended() }"),
                "the one modifier watches the drag's session")
        let panel = lines.filter { $0.file == "BookPanelView.swift" }
        let panelDrags = panel.indices.filter { panel[$0].text.contains(".draggable(model.dragToken(") }
        #expect(panelDrags.count == 2, "the panel's two drags (\(panelDrags.count))")
        for index in panelDrags {
            let next = index + 1 < panel.count ? panel[index + 1].text : ""
            #expect(next.contains(".onDragSessionUpdated {"),
                    "BookPanelView.swift:\(panel[index].line) — the panel's drag watches its session")
        }
        #expect(panel.contains { $0.text.contains("if case .ended = session.phase { model.dragEnded() }") })
    }

    /// The guard: the token exports one declared data type that is not text.
    @Test func theTokenIsNeverText() {
        let types = BookDragToken.exportedContentTypes()
        #expect(types == [BookDragToken.contentType])
        for type in types {
            #expect(type.conforms(to: .data), "\(type.identifier) is data")
            #expect(!type.conforms(to: .text), "\(type.identifier) is never text")
        }
    }
}
