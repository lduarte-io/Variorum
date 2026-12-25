//
//  DragPayloadTests.swift
//  VariorumTests
//
//  **No drag that begins in the app publishes plain text unless plain text is
//  what it carries** (VX-1336). A `String` handed to `draggable` exports
//  `public.utf8-plain-text`, and plain text is taken by every text receiver on
//  the Mac: an editor types it, the sidebar's import mints a note of it, the
//  Snippets area a snippet. So a row's drag hands a declared token
//  (`DragTypeDeclarationTests`), and no target in the app reads a dropped
//  string as an id. The system's own text drags (selected words in an editor,
//  a field, a PDF, a web page) are text and are none of this suite's business:
//  no code of ours starts them.
//
//  THE ORACLES. A SwiftUI drag cannot be started by a synthetic event in this
//  host, so:
//  · the SOURCES are walked — every spelling that starts a drag and every
//    spelling that takes a drop, in the Mac app's and the shared sources, is
//    on a named list with the declaration that fixes its type; a site no
//    entry names fails;
//  · what the Library's and the Pool's rows publish is rebuilt from the value
//    their own source hands `draggable`, exported by its own `Transferable`
//    conformance, and dropped on the two real receivers: a mounted editor
//    (AppKit's whole four-step sequence) and the import doors.
//
//  RED ON OLD, where the two rows handed `.draggable(hit.id)` and
//  `.draggable(item.postID)` and the Bookcase's book row took
//  `.onDrop(of: [.plainText])`: `everyDragHandsADeclaredToken`,
//  `everyTargetThatTakesTextIsNamed`, `aBooksRowTakesANotesTokenThroughItsOneHandler`,
//  `aNotesRowSaysItsNoteWheneverItIsDragged` and
//  `whatIsInFlightIsSaidByTheDragsSession` (the payload's closure said it),
//  `aNotesRowDroppedInANotesTextLeavesItsWordsAlone` (the id stood in the
//  text) and `aNotesRowDroppedOnAnImportDoorMintsNothing` (a note, and a
//  snippet, whose whole text was the id). `noTokenIsText` and
//  `aNoteDroppedOnABooksRowJoinsTheBook` are guards, green on both sides.
//

import AppKit
import CoreTransferable
import Dependencies
import Foundation
import GRDB
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

@Suite("VX-1336 — no drag that begins in the app publishes plain text", .leftWindowsLetGo)
struct DragPayloadTests {

    // MARK: - The walk

    /// One place in the sources: the call's argument (or the brace body after
    /// it) and what follows, whitespace squeezed.
    private struct Site {
        let file: String
        let line: Int
        let argument: String
        let after: String
        var place: String { "\(file):\(line)" }
    }

    private static var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
    }

    /// Every Swift file of the Mac app's and the shared sources, comment lines
    /// blanked (line numbers kept).
    private static func files() throws -> [(name: String, text: String)] {
        var out: [(String, String)] = []
        for rootName in ["Variorum", "Shared"] {
            let root = appRoot.appendingPathComponent(rootName)
            let walker = try #require(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
            for case let file as URL in walker where file.pathExtension == "swift" {
                let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
                    .map { $0.trimmingCharacters(in: .whitespaces).hasPrefix("//") ? "" : $0 }
                out.append((file.lastPathComponent, lines.joined(separator: "\n")))
            }
        }
        #expect(out.count > 300, "the walk reaches the app's sources (\(out.count) files)")
        return out
    }

    private static func squeezed(_ text: Substring) -> String {
        text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Every site `pattern` matches. The pattern ends at the call's opening
    /// bracket, `(` or `{`; the argument runs to its closing partner.
    private static func sites(_ pattern: String) throws -> [Site] {
        let regex = try NSRegularExpression(pattern: pattern)
        var out: [Site] = []
        for file in try files() {
            for match in regex.matches(in: file.text, range: NSRange(file.text.startIndex..., in: file.text)) {
                let range = try #require(Range(match.range, in: file.text))
                let line = file.text[..<range.lowerBound].count(where: { $0 == "\n" }) + 1
                let open = file.text[file.text.index(before: range.upperBound)]
                let close: Character = open == "(" ? ")" : "}"
                var depth = 1
                var end = range.upperBound
                while end < file.text.endIndex {
                    if file.text[end] == open { depth += 1 }
                    if file.text[end] == close { depth -= 1 }
                    if depth == 0 { break }
                    end = file.text.index(after: end)
                }
                let rest = end < file.text.endIndex ? file.text[file.text.index(after: end)...] : ""
                out.append(Site(
                    file: file.name, line: line,
                    argument: squeezed(file.text[range.upperBound..<end]),
                    after: squeezed(rest.prefix(300))))
            }
        }
        return out
    }

    // MARK: - The sources

    /// Every spelling that starts a drag, or builds what one carries.
    private static let sourceSpellings = [
        #"\bdraggable\s*\("#, #"\.onDrag\s*[\({]"#, #"\bChipDragSource\s*\("#,
        #"\bNSItemProvider\s*\("#, #"\bbeginDraggingSession\s*\("#, #"\.itemProvider\s*[\({]"#,
        #"\bdragContainer\s*\("#, #"\bNSPasteboardItem\s*\("#,
    ]

    /// A drag source: where it stands, what it hands (a phrase of the
    /// argument), how many times, and the declaration that fixes that value's
    /// type.
    private struct Source {
        let file: String
        let hands: String
        var count = 1
        let typedBy: (file: String, words: String)
        /// Set on a source that still publishes plain text: the ticket that
        /// owns it. An entry leaves with its ticket (the site it names is
        /// gone, and the walk says so).
        var plainText: String?
    }

    private static let sources: [Source] = [
        // A note's rows.
        Source(file: "LibraryCatalogView.swift", hands: "NoteDragToken(noteID: hit.id)",
               typedBy: ("NoteDragToken.swift", "struct NoteDragToken: Codable, Transferable")),
        Source(file: "PoolPostsView.swift", hands: "NoteDragToken(noteID: item.postID)",
               typedBy: ("NoteDragToken.swift", "struct NoteDragToken: Codable, Transferable")),
        // The chip source, and what its three callers hand it.
        Source(file: "DragChipCanvas.swift", hands: "payload()",
               typedBy: ("DragChipCanvas.swift", "struct ChipDragSource<Payload: Transferable, Chip: View>")),
        Source(file: "ReorderLineList.swift", hands: "state.began(index)",
               typedBy: ("ReorderLineList.swift", "func began(_ index: Int) -> ReorderRowToken")),
        Source(file: "SidebarView.swift", hands: "OpenNoteDragToken(noteID: noteID, listID: openListDrag.listID)",
               typedBy: ("SidebarView.swift", "struct OpenNoteDragToken: Codable, Transferable")),
        Source(file: "ShelfView.swift", hands: "payload: payload",
               typedBy: ("ShelfView.swift", "let payload: () -> BookcaseDragToken")),
        // The rest hand their tokens to `draggable` themselves.
        Source(file: "BookcaseStrip.swift", hands: "model.beginDrag(.shelf(shelf.id))", count: 2,
               typedBy: ("ShelfViewModel.swift", "func beginDrag(_ drag: BookcaseDrag) -> BookcaseDragToken")),
        Source(file: "BookDragToken.swift", hands: "token()",
               typedBy: ("BookDragToken.swift", "_ token: @autoclosure @escaping () -> BookDragToken")),
        Source(file: "BookPanelView.swift", hands: "model.dragToken(", count: 2,
               typedBy: ("BookPanelModel.swift", "func dragToken(_ drag: BookPanelDrag) -> BookPanelDragToken")),
        Source(file: "MCPTrailSection.swift", hands: "beginDrag()",
               typedBy: ("MCPTrailSection.swift", "func beginDrag() -> MCPTrailDragToken")),
        Source(file: "WingsPane.swift", hands: "token(row.id)", count: 2,
               typedBy: ("WingsPane.swift", "func token(_ id: String) -> WingCardDragToken")),
        // A snippet: the block's id under the editor's own pasteboard type
        // (`PoolDragTests.theDragPayloadIsTheBlockIDNeverTheText`).
        Source(file: "BlocksAreaView.swift", hands: "PoolViewModel.dragProvider(blockID: item.block.blockID)",
               typedBy: ("PoolSection.swift", "static func dragProvider(blockID: String) -> NSItemProvider")),
        Source(file: "ScrapsPanel.swift", hands: "PoolViewModel.dragProvider(blockID: item.block.blockID)",
               typedBy: ("PoolSection.swift", "static func dragProvider(blockID: String) -> NSItemProvider")),
        Source(file: "PoolSection.swift", hands: "",
               typedBy: ("PoolSection.swift", "forTypeIdentifier: EditorTextView.poolBlockType.rawValue")),
        // STILL PLAIN TEXT: the two boards' reorder grips.
        Source(file: "LensesBoardView.swift", hands: "beginDrag(blockID)",
               typedBy: ("LensesBoardView.swift", "func beginDrag(_ blockID: String) -> String"),
               plainText: "VX-1354"),
        Source(file: "CompareBoardView.swift", hands: "beginDrag()",
               typedBy: ("CompareBoardView.swift", "func beginDrag() -> String"),
               plainText: "VX-1354"),
    ]

    /// **RED ON OLD** (the Library's and the Pool's rows).
    @Test func everyDragHandsADeclaredToken() throws {
        let found = try Self.sourceSpellings.flatMap { try Self.sites($0) }
        var counts = [Int](repeating: 0, count: Self.sources.count)
        for site in found {
            let entry = Self.sources.firstIndex {
                $0.file == site.file
                    && ($0.hands == site.argument || (!$0.hands.isEmpty && site.argument.contains($0.hands)))
            }
            if let entry {
                counts[entry] += 1
            } else {
                Issue.record("""
                    \(site.place) starts a drag no entry names, handing `\(site.argument)`. A drag hands a \
                    declared token; a `String` is plain text to every text receiver on the Mac.
                    """)
            }
        }
        let text = Dictionary(try Self.files().map { ($0.name, $0.text) }, uniquingKeysWith: { $0 + $1 })
        for (index, source) in Self.sources.enumerated() {
            #expect(counts[index] == source.count,
                    "\(source.file) hands `\(source.hands)` \(counts[index]) times (\(source.count) named)")
            #expect(text[source.typedBy.file]?.contains(source.typedBy.words) == true,
                    "\(source.typedBy.file) no longer says `\(source.typedBy.words)`: what \(source.file) hands is untyped here")
        }
        #expect(Set(Self.sources.compactMap(\.plainText)) == ["VX-1354"],
                "the only drags still carrying plain text are the two boards' grips")
    }

    // MARK: - The targets

    /// The tokens a target may take by type (each measured by `noTokenIsText`).
    static let tokens: [(name: String, types: [UTType])] = [
        ("NoteDragToken", NoteDragToken.exportedContentTypes()),
        ("BookcaseDragToken", BookcaseDragToken.exportedContentTypes()),
        ("BookPanelDragToken", BookPanelDragToken.exportedContentTypes()),
        ("OpenNoteDragToken", SidebarView.OpenNoteDragToken.exportedContentTypes()),
        ("MCPTrailDragToken", MCPTrailDragToken.exportedContentTypes()),
        ("ReorderRowToken", ReorderRowToken.exportedContentTypes()),
        ("BookDragToken", BookDragToken.exportedContentTypes()),
        ("WingCardDragToken", WingCardDragToken.exportedContentTypes()),
    ]

    /// Every spelling that takes a drop.
    private static let targetSpellings = [
        #"\bdropDestination\s*\("#, #"\.onDrop\s*\("#, #"\bregisterForDraggedTypes\s*\("#,
    ]

    /// A target that takes anything but a declared token, and why it may.
    private struct Taker {
        let file: String
        let takes: String
        let count: Int
        let why: String
    }

    private static let takers: [Taker] = [
        Taker(file: "SidebarView.swift", takes: "of: PlainImportDrop.types", count: 1,
              why: "a foreign-text door: words or a file from another app become a note"),
        Taker(file: "BlocksAreaView.swift", takes: "of: PlainImportDrop.types", count: 2,
              why: "a foreign-text door: words or a file from another app become snippets"),
        Taker(file: "EditorTextView.swift", takes: "textView.registeredDraggedTypes + [poolBlockType]", count: 2,
              why: "an editor's own text drop, and a snippet's own type"),
        Taker(file: "ShelfView.swift", takes: "of: BookcaseImportDrop.types", count: 1,
              why: "files only: the Bookcase's import"),
        Taker(file: "OnBoardDrop.swift", takes: "of: drop.types", count: 1,
              why: "what stands on the Bookcase's board: the declared tokens it names, and a file for the board's import"),
        Taker(file: "LensesBoardView.swift", takes: "for: String.self", count: 3,
              why: "VX-1354: the board's grips still carry plain text"),
        Taker(file: "CompareBoardView.swift", takes: "for: String.self", count: 2,
              why: "VX-1354: the board's grips still carry plain text"),
    ]

    /// **RED ON OLD** (the Bookcase's book row read any dropped string as a
    /// note's id). Outside this list every target takes a declared token.
    @Test func everyTargetThatTakesTextIsNamed() throws {
        let found = try Self.targetSpellings.flatMap { try Self.sites($0) }
        #expect(found.count >= 20, "the walk finds the app's drop targets (\(found.count))")
        var counts = [Int](repeating: 0, count: Self.takers.count)
        for site in found {
            if Self.tokens.contains(where: {
                site.argument == "for: \($0.name).self" || site.argument.hasSuffix(".\($0.name).self")
            }) { continue }
            if let entry = Self.takers.firstIndex(where: {
                $0.file == site.file && site.argument.hasPrefix($0.takes)
            }) {
                counts[entry] += 1
            } else {
                Issue.record("""
                    \(site.place) takes `\(site.argument)`, which no entry names. A target takes a declared \
                    token; one that takes text says why on the list, and never reads it as an id.
                    """)
            }
        }
        for (index, taker) in Self.takers.enumerated() {
            #expect(counts[index] == taker.count,
                    "\(taker.file) takes `\(taker.takes)` \(counts[index]) times (\(taker.count) named: \(taker.why))")
        }
    }

    /// **RED ON OLD.** The Bookcase's book row takes a note's token and hands
    /// it to its one handler, `ShelfViewModel.acceptNotes`. What stands on the
    /// board names what it takes as `.token(…, hover:)` (`OnBoardDrop`), each a
    /// declared token, in whatever file the target stands; the hover, which a
    /// take cannot leave out, tells it from the app's other `.token(…)`s.
    @Test func aBooksRowTakesANotesTokenThroughItsOneHandler() throws {
        let onBoard = try Self.sites(#"\.token\s*\("#).filter { $0.argument.contains("hover:") }
        #expect(!onBoard.isEmpty, "the walk finds what stands on the board")
        for site in onBoard {
            #expect(Self.tokens.contains { site.argument.hasPrefix("\($0.name).self,") },
                    "\(site.place) takes `\(site.argument.prefix(60))`, which is no declared token")
        }
        let takers = try Self.sites(#"\bdropDestination\s*\("#).filter { $0.argument == "for: NoteDragToken.self" }
            + onBoard.filter { $0.argument.hasPrefix("NoteDragToken.self") }
        #expect(takers.map(\.file) == ["ShelfView.swift"], "one target takes a note's row (\(takers.map(\.place)))")
        #expect(takers.first?.after.contains("model.acceptNotes(tokens, onto: readingID)") == true,
                "the row's drop is its handler: \(takers.first?.after ?? "no such target")")
    }

    /// The guard, and the premise: a token exports data that is never text,
    /// where a `String` exports plain text.
    @MainActor
    @Test func noTokenIsText() {
        #expect(String.exportedContentTypes().contains { $0.conforms(to: .plainText) },
                "the premise: a String payload is plain text")
        for token in Self.tokens {
            #expect(!token.types.isEmpty, "\(token.name) exports a type")
            for type in token.types {
                #expect(type.conforms(to: .data), "\(token.name): \(type.identifier) is data")
                #expect(!type.conforms(to: .text), "\(token.name): \(type.identifier) is never text")
            }
        }
        let snippet = PoolViewModel.dragProvider(blockID: "b")
        #expect(snippet.registeredTypeIdentifiers == [EditorTextView.poolBlockType.rawValue])
        #expect(!snippet.hasItemConformingToTypeIdentifier(UTType.text.identifier), "a snippet's drag is never text")
    }

    // MARK: - What the two rows publish, dropped where text is taken

    /// The rows a note is dragged by.
    enum NoteRow: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case library = "LibraryCatalogView.swift"
        case pool = "PoolPostsView.swift"
        var testDescription: String { self == .library ? "a Library row" : "a Pool row" }
    }

    private static let noteID = "00000000-0000-4000-8000-000000000001"

    /// **The value the row's own source hands `draggable`**, made for
    /// `noteID`: its token, or — where it hands the bare id — a `String`.
    private static func payload(of row: NoteRow) throws -> any Transferable & Sendable {
        let site = try #require(try sites(#"\bdraggable\s*\("#).first { $0.file == row.rawValue },
                                "\(row.testDescription) is a drag source")
        return site.argument.hasPrefix("NoteDragToken") ? NoteDragToken(noteID: noteID) : noteID
    }

    /// **RED ON OLD** (the note was said by the closure that makes the payload,
    /// which SwiftUI may not run again for a row's next drag (`NoteDragToken`):
    /// the board went on judging by what it had heard before). Each row says its
    /// own note through its drag's SESSION, and nothing else says one. That a
    /// session speaks at a drag whose payload was kept was measured on a driven
    /// screen (`notes/plans/vx-1361/walk-2-note-row-light.md`), and is not shown
    /// here.
    @Test func aNotesRowSaysItsNoteWheneverItIsDragged() throws {
        for (row, id) in [(NoteRow.library, "hit.id"), (.pool, "item.postID")] {
            let site = try #require(try Self.sites(#"\bdraggable\s*\("#).first { $0.file == row.rawValue })
            #expect(site.after.hasPrefix(".saysNoteInFlight(\(id))"),
                    "\(row.testDescription)'s drag is followed by `\(site.after.prefix(60))`")
        }
        let words = try Self.sites(#"\bonDragSessionUpdated\s*\{"#).filter { $0.file == "NoteDragToken.swift" }
        #expect(words.count == 1 && words.first?.argument.contains("case .initial, .active: NoteDragToken.announce(noteID)") == true,
                "the session's words say the note: \(words.map(\.argument))")
        let said = try Self.sites(#"\bannounce\s*\("#).filter { $0.argument == "noteID" }
        #expect(said.count == 1, "and nothing else says one (\(said.map(\.place)))")
    }

    /// **RED ON OLD** (the Open row's and the AI section's rows said they were in
    /// flight as their payload was made, and nowhere else). What a held drag is
    /// judged by, and what lets a list's own drops stand, is said by the drag's
    /// session at every word. The two lists' payloads say nothing; the
    /// Bookcase's still do, beside its session.
    @Test func whatIsInFlightIsSaidByTheDragsSession() throws {
        let text = Dictionary(try Self.files().map { ($0.name, $0.text) }, uniquingKeysWith: { $0 + $1 })
        for (file, words, count) in [
            ("SidebarView.swift", "openListDrag.dragSessionUpdated(session.phase, of: noteID)", 1),
            ("MCPTrailSection.swift", "drag.dragSessionUpdated(session.phase, of: entry.id)", 1),
            ("BookcaseStrip.swift", ".saysBookcaseDrag(.shelf(shelf.id), to: model)", 2),
            ("ShelfView.swift", ".saysBookcaseDrag(.book(reading.id), to: model)", 1),
            ("SidebarView.swift", "openListDrag.began(", 0),
            ("MCPTrailSection.swift", "drag.began(", 0),
        ] {
            let found = (text[file] ?? "").components(separatedBy: words).count - 1
            #expect(found == count, "\(file) says `\(words)` \(found) times (\(count) wanted)")
        }
    }

    /// The pasteboard a drag of `payload` offers: its own exported types.
    private static func board(_ payload: some Transferable) async throws -> NSPasteboard {
        let board = NSPasteboard(name: NSPasteboard.Name("io.lduarte.variorum.tests.noterow.\(UUID().uuidString)"))
        board.clearContents()
        for type in payload.exportedContentTypes() {
            board.setData(try await payload.exported(as: type), forType: NSPasteboard.PasteboardType(type.identifier))
        }
        return board
    }

    private static func provider<T: Transferable & Sendable>(_ payload: T) -> NSItemProvider {
        let provider = NSItemProvider()
        provider.register(payload)
        return provider
    }

    /// **RED ON OLD** (the id stood in the note's text, and in the store).
    /// AppKit's whole destination sequence — entered, updated, prepare,
    /// perform — on a mounted editor, every step sent whatever the one before
    /// it answered: a real drag stops at the first "no", and here not even the
    /// last step may write.
    @MainActor
    @Test(arguments: NoteRow.allCases)
    func aNotesRowDroppedInANotesTextLeavesItsWordsAlone(_ row: NoteRow) async throws {
        let payload = try Self.payload(of: row)
        let board = try await Self.board(payload)
        defer { board.releaseGlobally() }
        try await withEditor(seedBlocks: ["alpha", "beta"]) { h in
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 600, height: 400),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = try #require(h.textView.enclosingScrollView)
            window.orderFront(nil)
            defer { window.orderOut(nil); window.close() }

            let taken = Set(h.textView.acceptableDragTypes + h.textView.registeredDraggedTypes)
            #expect(taken.isDisjoint(with: board.types ?? []),
                    "the editor takes none of the types \(row.testDescription) drags (\((board.types ?? []).map(\.rawValue)))")
            let info = FakePoolDraggingInfo(pasteboard: board)
            let entered = h.textView.draggingEntered(info)
            let updated = h.textView.draggingUpdated(info)
            let prepared = h.textView.prepareForDragOperation(info)
            let performed = h.textView.performDragOperation(info)
            #expect(entered == [] && updated == [] && !prepared && !performed,
                    "every step refuses: entered \(entered.rawValue), updated \(updated.rawValue), prepare \(prepared), perform \(performed)")

            #expect(h.documentText == "alpha\nbeta", "the note's text is as it was")
            await h.flush()
            #expect(try h.storeSlots().map(\.text) == ["alpha", "beta"], "and so are its blocks")
        }
    }

    /// **RED ON OLD** (each door took the bare id: a note, and a snippet,
    /// whose whole text was the id). The import doors behind the sidebar and
    /// the Snippets area, handed what the row's drag provides.
    @MainActor
    @Test(arguments: NoteRow.allCases)
    func aNotesRowDroppedOnAnImportDoorMintsNothing(_ row: NoteRow) async throws {
        let payload = try Self.payload(of: row)
        try await withStore { session in
            let pool = try session.operations.createPool(title: "scraps")
            for (door, destination) in [("the sidebar", ImportModel.Destination.library),
                                        ("the Snippets area", .pool(pool.id))] {
                let model = ImportModel(session: session)
                let took = model.handleDrop([Self.provider(payload)], into: destination)
                #expect(!took, "\(door) takes nothing from \(row.testDescription)")
                // A door that took it mints off this turn; one that did not has nothing to wait for.
                for _ in 0..<200 where took && model.lastReport == nil {
                    try? await Task.sleep(for: .milliseconds(5))
                }
                #expect(model.lastReport == nil, "\(door) says nothing landed")
            }
            let (notes, texts) = try await session.database.read { db in
                (try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post'") ?? -1,
                 try String.fetchAll(db, sql: "SELECT working_text FROM variant"))
            }
            #expect(notes == 0, "no note was minted")
            #expect(texts.isEmpty, "no text was minted (\(texts))")
        }
    }

    /// The guard: the one target that is meant to take a note's row still
    /// does. The token crosses as the drag sends it (exported, then read
    /// back), and the row's own handler joins the note to the book.
    @MainActor
    @Test func aNoteDroppedOnABooksRowJoinsTheBook() async throws {
        try await withStore { session in
            let note = try session.operations.createPost(title: "floating")
            let book = try session.operations.createReading(name: "orbit", kind: .book)
            let model = ShelfViewModel(session: session)
            let sent = try await NoteDragToken(noteID: note.id).exported(as: NoteDragToken.contentType)
            let landed = try await NoteDragToken(importing: sent, contentType: NoteDragToken.contentType)
            #expect(landed == NoteDragToken(noteID: note.id), "the id crosses whole")

            #expect(!model.acceptNotes([], onto: book.id), "a drop carrying no note is not taken")
            #expect(model.acceptNotes([landed], onto: book.id), "the row takes the note")
            var books: [Reading] = []
            for _ in 0..<400 where books.isEmpty {
                try? await Task.sleep(for: .milliseconds(5))
                books = try await session.database.read { try Queries.readingsContaining($0, postID: note.id) }
            }
            #expect(books.map(\.id) == [book.id], "the note joined the book")
            #expect(model.lastError == nil)
        }
    }

    @MainActor
    private func withStore<T>(_ body: @MainActor (AppSession) async throws -> T) async throws -> T {
        let db = try AppDatabase.inMemory()
        return try await withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 7))
        } operation: { @MainActor in
            try await body(AppSession(database: db))
        }
    }
}
