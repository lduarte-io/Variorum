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
import Foundation
import Testing
import UniformTypeIdentifiers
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
