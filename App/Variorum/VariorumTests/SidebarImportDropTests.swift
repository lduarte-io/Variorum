//
//  SidebarImportDropTests.swift
//  VariorumTests
//
//  **The sidebar's import lights while a drop there would act, and says what
//  it did on the one status seam** (VX-1337, VX-1338).
//
//  The mechanisms. Nothing heard whether the column's target held a drag, so it
//  took a file or words with nothing lit. And its words were the import
//  model's `lastReport`, drawn by the column's own foot: a property the next
//  import overwrites and nothing ever clears, on no clock, so "Imported 1
//  note." stood until the window closed.
//
//  And the file door imported no text file. A target that takes plain text is
//  handed a `.md` or a `.txt` as its CONTENT type, never as `public.file-url`,
//  and that item loads as an `NSURL` (measured:
//  `notes/plans/vx-1361/probes/dropped-file-provider.swift.txt`); the import
//  read it as words, knew only data and strings, and dropped it in silence.
//  The Snippets area's two drops share that read.
//
//  THE ORACLES. The real column is mounted and its own drop target driven
//  through AppKit's destination steps (`SwiftUIDropDrive`, which says what
//  that does not show). The light is the outline as drawn
//  (`SidebarGeometry.importOutlines`); the foot is the column's own picture,
//  compared with the one taken before the drop.
//
//  RED ON OLD: `theColumnLightsWhileADropThereWouldImport`,
//  `whatLandedIsAReceiptOnTheSeamAndNothingStaysInTheFoot`,
//  `whatDidNotLandIsARefusalOnTheSeam`, `theColumnReadsNoneOfTheImportsWords`,
//  `aTextFileDroppedOnTheColumnBecomesANote`,
//  `aTextFileDroppedInSnippetsBecomesASnippet`. The two that hold the column
//  dark (`noDragThatBeginsInTheAppLightsTheColumn`,
//  `aFileTheDoorOnlySkipsLightsNothing`) are guards, green on both sides.
//

import AppKit
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import UniformTypeIdentifiers
import VariorumCore
@testable import Variorum

/// The column as the root composes it, over a clear footer.
@MainActor
private struct ImportDropHost: View {
    let session: AppSession
    let workspace: WorkspaceModel
    let stars: StarsModel
    let theme: ThemeStore

    var body: some View {
        SidebarView(
            session: session, model: LibraryViewModel(session: session),
            pool: PoolViewModel(session: session),
            workspace: workspace, stars: stars,
            selection: Binding(
                get: { workspace.selections[workspace.focusedPane] },
                set: { picked in if let picked { workspace.select(picked) } }),
            noteBox: nil,
            bottom: AnyView(Color.clear.frame(height: 64)))
            .frame(width: 230)
            .environment(theme)
    }
}

@MainActor
private struct ImportColumn {
    let session: AppSession
    let workspace: WorkspaceModel
    let window: NSWindow
    let hosting: NSView

    /// The outline as drawn, or nil while the column is dark.
    var outline: CGRect? { SidebarGeometry.importOutlines[SidebarGeometry.bodyKey(for: workspace)] }

    /// The column's empty middle, under its areas (no note is open).
    var emptyPlace: NSPoint {
        hosting.convert(NSPoint(x: hosting.bounds.midX, y: hosting.bounds.height * 0.7), to: nil)
    }

    /// The column's own drop target: the only one under its empty middle.
    func target() throws -> NSView {
        let targets = SwiftUIDropDrive.targets(in: hosting, at: emptyPlace)
        #expect(targets.count == 1, "one drop target stands under the column's empty middle (\(targets.count))")
        return try #require(targets.first)
    }

    func info(_ board: NSPasteboard) -> DrivenDraggingInfo {
        DrivenDraggingInfo(board, in: window, at: emptyPlace)
    }

    func notes() async throws -> Int {
        try await session.database.read {
            try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM container WHERE kind = 'post'") ?? -1
        }
    }

    func picture() throws -> NSBitmapImageRep {
        hosting.layoutSubtreeIfNeeded()
        let picture = try #require(hosting.bitmapImageRepForCachingDisplay(in: hosting.bounds))
        hosting.cacheDisplay(in: hosting.bounds, to: picture)
        return picture
    }

    /// How many bytes two pictures of the column differ in.
    static func difference(_ one: NSBitmapImageRep, _ other: NSBitmapImageRep) throws -> Int {
        let size = one.bytesPerRow * one.pixelsHigh
        try #require(size == other.bytesPerRow * other.pixelsHigh)
        let a = UnsafeBufferPointer(start: try #require(one.bitmapData), count: size)
        let b = UnsafeBufferPointer(start: try #require(other.bitmapData), count: size)
        return zip(a, b).count { $0 != $1 }
    }
}

@MainActor
@Suite("VX-1337, VX-1338 — the sidebar's import lights where it acts and speaks on the status seam",
       .serialized, .leftWindowsLetGo)
struct SidebarImportDropTests {

    private func withColumn(_ body: @MainActor (ImportColumn) async throws -> Void) async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            // Live ids: the DEBUG oracle's keys never meet another suite's.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1337))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            session.status.receiptStyle = .quiet
            let workspace = WorkspaceModel()
            workspace.select(.library)
            SidebarGeometry.forgetSections(for: workspace)
            defer { SidebarGeometry.forgetSections(for: workspace) }
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 230, height: 700),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(rootView: ImportDropHost(
                session: session, workspace: workspace, stars: StarsModel(session: session),
                theme: ThemeStore(session: session)))
            window.contentView = hosting
            window.orderFront(nil)
            await SwiftUIDropDrive.turn(0.6)
            try await body(ImportColumn(session: session, workspace: workspace, window: window, hosting: hosting))
        }
    }

    /// Something dragged in from outside the app.
    enum Foreign: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case file = "a file from Finder"
        case words = "words from another app"
        var testDescription: String { rawValue }

        @MainActor var board: NSPasteboard {
            SwiftUIDropDrive.board("sidebar-import") { board in
                switch self {
                case .file: board.writeObjects([URL(fileURLWithPath: "/tmp/a-page.md") as NSURL])
                case .words: board.setString("A line from elsewhere.", forType: .string)
                }
            }
        }
    }

    /// **RED ON OLD** (the target took the drag and drew nothing). The outline
    /// stands while the drag is held, around exactly the target that takes the
    /// drop, and goes when the drag leaves. The file is only held: none exists.
    @Test(arguments: Foreign.allCases)
    func theColumnLightsWhileADropThereWouldImport(_ foreign: Foreign) async throws {
        try await withColumn { column in
            let board = foreign.board
            defer { board.releaseGlobally() }
            let target = try column.target()
            #expect(column.outline == nil, "at rest the column is dark")

            let info = column.info(board)
            #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy, "a drop here would act")
            #expect(column.outline != nil, "so the column is lit while \(foreign.rawValue) is held over it")
            if let outline = column.outline {
                #expect(abs(outline.width - target.bounds.width) <= 0.5
                            && abs(outline.height - target.bounds.height) <= 0.5,
                        "around the target that takes the drop: \(outline.size) over \(target.bounds.size)")
            }

            await SwiftUIDropDrive.leave(info, target)
            #expect(column.outline == nil, "the drag left without a drop: dark again")
            #expect(try await column.notes() == 0, "and nothing was imported")
        }
    }

    /// The guard: every token a drag in the app carries, and a snippet's own
    /// type, is refused by the column and lights nothing. (The two boards'
    /// grips carry plain text, VX-1354, so they are not among these.)
    @Test func noDragThatBeginsInTheAppLightsTheColumn() async throws {
        try await withColumn { column in
            let target = try column.target()
            var drags = DragPayloadTests.tokens.map { (name: $0.name, types: $0.types.map(\.identifier)) }
            drags.append((name: "a snippet", types: [EditorTextView.poolBlockType.rawValue]))
            #expect(drags.count >= 9, "the app's own drags (\(drags.count))")
            for drag in drags {
                let board = SwiftUIDropDrive.board("sidebar-dark") { board in
                    for type in drag.types { board.setData(Data("{}".utf8), forType: .init(type)) }
                }
                defer { board.releaseGlobally() }
                let info = column.info(board)
                #expect(await SwiftUIDropDrive.hold(info, over: target) == [], "\(drag.name): the import takes no such drag")
                #expect(column.outline == nil, "\(drag.name): and the column stays dark")
                await SwiftUIDropDrive.leave(info, target)
            }
        }
    }

    /// A file the door takes only to refuse it by name.
    enum Skipped: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case picture = "Photo.png"
        case folder = "a folder"
        var testDescription: String { rawValue }
    }

    /// The guard: a picture and a folder are still taken (the refusal is the
    /// drop's own answer), and nothing lights, for nothing would be imported.
    @Test(arguments: Skipped.allCases)
    func aFileTheDoorOnlySkipsLightsNothing(_ skipped: Skipped) async throws {
        try await withColumn { column in
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + (skipped == .picture ? ".png" : ""))
            switch skipped {
            case .picture: try Data("not really a picture".utf8).write(to: url)
            case .folder: try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            }
            defer { try? FileManager.default.removeItem(at: url) }
            let board = SwiftUIDropDrive.board("sidebar-skipped") { $0.writeObjects([url as NSURL]) }
            defer { board.releaseGlobally() }
            let target = try column.target()
            let info = column.info(board)
            #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy, "the door takes it, to refuse it by name")
            #expect(column.outline == nil, "and lights nothing: the drop would import nothing")
            await SwiftUIDropDrive.leave(info, target)
        }
    }

    /// A text file on disk, on a pasteboard as Finder puts it there.
    private static func withTextFile(
        _ name: String, _ words: String, _ body: (NSPasteboard) async throws -> Void
    ) async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent(name)
        try Data(words.utf8).write(to: url)
        let board = SwiftUIDropDrive.board("text-file") { $0.writeObjects([url as NSURL]) }
        defer { board.releaseGlobally() }
        try await body(board)
    }

    /// **RED ON OLD** (no note: the file reached the import as its content
    /// type and was read as words it did not hold). The file becomes one note,
    /// named for it, and the receipt says so.
    @Test(arguments: ["harbour.md", "harbour.txt"])
    func aTextFileDroppedOnTheColumnBecomesANote(_ name: String) async throws {
        try await withColumn { column in
            try await Self.withTextFile(name, "The lamp is lit.") { board in
                let target = try column.target()
                let info = column.info(board)
                _ = await SwiftUIDropDrive.hold(info, over: target)
                #expect(await SwiftUIDropDrive.drop(info, on: target))
                _ = await SwiftUIDropDrive.wait(upTo: 3) { ((try? await column.notes()) ?? 0) > 0 }
                let (titles, texts) = try await column.session.database.read { db in
                    (try String.fetchAll(db, sql: "SELECT COALESCE(title, '') FROM container WHERE kind = 'post'"),
                     try String.fetchAll(db, sql: "SELECT working_text FROM variant"))
                }
                #expect(titles == ["harbour"], "one note, named for the file: \(titles)")
                #expect(texts == ["The lamp is lit."], "holding its words: \(texts)")
                _ = await SwiftUIDropDrive.wait(upTo: 1) { column.session.status.spoken != nil }
                #expect(column.session.status.quietLine?.text == "Imported 1 note.")
            }
        }
    }

    /// **RED ON OLD** (nothing landed on either). The Snippets area's listing
    /// and its dashed zone take the same file through the same read.
    @Test func aTextFileDroppedInSnippetsBecomesASnippet() async throws {
        let db = try AppDatabase.inMemory()
        try await withDependencies {
            $0.database = db
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1358))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            _ = try session.operations.createPool(title: "scraps")
            let window = NSWindow(
                contentRect: NSRect(x: 80, y: 80, width: 760, height: 640),
                styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            defer {
                window.orderOut(nil)
                window.close()
            }
            let hosting = NSHostingView(rootView:
                BlocksAreaView(session: session, model: PoolViewModel(session: session)) { _ in }
                    .environment(ThemeStore(session: session)))
            window.contentView = hosting
            window.orderFront(nil)
            await SwiftUIDropDrive.turn(1)

            try await Self.withTextFile("scrap.md", "A loose line.") { board in
                let targets = SwiftUIDropDrive.targets(in: hosting)
                #expect(targets.count == 2, "the listing and the dashed zone (\(targets.count))")
                for (landed, target) in targets.enumerated() {
                    let middle = target.convert(NSPoint(x: target.bounds.midX, y: target.bounds.midY), to: nil)
                    let info = DrivenDraggingInfo(board, in: window, at: middle)
                    #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy)
                    #expect(await SwiftUIDropDrive.drop(info, on: target))
                    var texts: [String] = []
                    _ = await SwiftUIDropDrive.wait(upTo: 3) {
                        texts = (try? await session.database.read {
                            try String.fetchAll($0, sql: "SELECT working_text FROM variant")
                        }) ?? []
                        return texts.count > landed
                    }
                    #expect(texts == Array(repeating: "A loose line.", count: landed + 1),
                            "a snippet from drop \(landed + 1): \(texts)")
                }
            }
        }
    }

    /// **RED ON OLD** (the words reached no seam, and the foot drew them until
    /// the window closed). A landed import speaks one receipt, where every
    /// receipt speaks; it goes on the seam's own clock; and the column's
    /// picture is, during and after, the one it had before the drop.
    @Test func whatLandedIsAReceiptOnTheSeamAndNothingStaysInTheFoot() async throws {
        try await withColumn { column in
            let status = column.session.status
            status.dismissAfter = .milliseconds(1_500)
            let target = try column.target()
            let before = try column.picture()
            let blank = try #require(NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: before.pixelsWide, pixelsHigh: before.pixelsHigh,
                bitsPerSample: before.bitsPerSample, samplesPerPixel: before.samplesPerPixel,
                hasAlpha: before.hasAlpha, isPlanar: before.isPlanar, colorSpaceName: before.colorSpaceName,
                bytesPerRow: before.bytesPerRow, bitsPerPixel: before.bitsPerPixel))
            #expect(try ImportColumn.difference(before, blank) > 1_000, "the premise: the column's picture shows its words")

            let board = Foreign.words.board
            defer { board.releaseGlobally() }
            let info = column.info(board)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            #expect(await SwiftUIDropDrive.drop(info, on: target), "the column takes the drop")
            let spoke = await SwiftUIDropDrive.wait(upTo: 1.2) { status.spoken != nil }
            #expect(spoke, "the import speaks on the seam")
            #expect(status.quietLine?.text == "Imported 1 note." && status.quietLine?.kind == .receipt,
                    "a receipt, in the quiet slot: \(String(describing: status.spoken))")
            #expect(try await column.notes() == 1, "one drop, one note")
            await SwiftUIDropDrive.turn(0.3)
            #expect(column.outline == nil, "the light went with the drop")
            #expect(try ImportColumn.difference(before, column.picture()) <= 40, "the sidebar's foot says nothing of it")

            #expect(await SwiftUIDropDrive.wait(upTo: 8) { status.spoken == nil }, "the receipt goes on the seam's clock")
            #expect(try ImportColumn.difference(before, column.picture()) <= 40, "and nothing is left standing in the sidebar")
        }
    }

    /// A drop the column takes and imports nothing from.
    enum Barren: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case picture = "a file that is not plain text"
        case blank = "words that are only spaces"
        var testDescription: String { rawValue }
        var words: String {
            switch self {
            case .picture: "Skipped: Photo.png (not plain text)."
            case .blank: "nothing to import"
            }
        }

        @MainActor var board: NSPasteboard {
            SwiftUIDropDrive.board("sidebar-barren") { board in
                switch self {
                case .picture: board.writeObjects([URL(fileURLWithPath: "/tmp/Photo.png") as NSURL])
                case .blank: board.setString(" \n ", forType: .string)
                }
            }
        }
    }

    /// **RED ON OLD** (the refusal reached no seam and stood in the foot). A
    /// drop that lands nothing refuses in words: the toast, whatever her
    /// receipt style.
    @Test(arguments: Barren.allCases)
    func whatDidNotLandIsARefusalOnTheSeam(_ barren: Barren) async throws {
        try await withColumn { column in
            let status = column.session.status
            status.receiptStyle = .off
            let target = try column.target()
            let before = try column.picture()
            let board = barren.board
            defer { board.releaseGlobally() }
            let info = column.info(board)
            _ = await SwiftUIDropDrive.hold(info, over: target)
            #expect(await SwiftUIDropDrive.drop(info, on: target))
            _ = await SwiftUIDropDrive.wait(upTo: 1.5) { status.spoken != nil }
            #expect(status.current?.kind == .refusal, "a refusal, on the toast: \(String(describing: status.spoken))")
            #expect(status.current?.text == barren.words)
            #expect(try await column.notes() == 0, "nothing was imported")
            await SwiftUIDropDrive.turn(0.3)
            #expect(try ImportColumn.difference(before, column.picture()) <= 40, "the sidebar's foot says nothing of it")
        }
    }

    /// **RED ON OLD** (the foot read `importer?.lastError` and
    /// `importer?.lastReport`).
    @Test func theColumnReadsNoneOfTheImportsWords() throws {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // VariorumTests
            .deletingLastPathComponent()  // App/Variorum
            .appendingPathComponent("Variorum/Features/Library/SidebarView.swift")
        let code = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
        #expect(code.contains { $0.contains(".handleDrop(providers, into: .library)") }, "the column still takes the import")
        let reads = code.filter { $0.contains("importer?.last") }
        #expect(reads.isEmpty, "the import's words are the status seam's to draw: \(reads)")
    }
}
