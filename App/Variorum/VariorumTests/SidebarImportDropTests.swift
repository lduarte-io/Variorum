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
//  And the Open list stood in front of it. AppKit asks only the front drop
//  target under the pointer; an open note's row wore drops of its own, for the
//  list's reorder, which took no file and no words, so over the list and the
//  room under it the column was never asked: nothing lit, landed or was said.
//  The AI section's rows wore the same two drops at rest.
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
//  `aTextFileDroppedInSnippetsBecomesASnippet`,
//  `aDropOverTheOpenListIsTheColumnsImport`,
//  `aDropOverAnAISectionRowIsTheColumnsImport`. The two that hold the column
//  dark (`noDragThatBeginsInTheAppLightsTheColumn`,
//  `aFileTheDoorOnlySkipsLightsNothing`) and the AI section's own reorder
//  (`anAISectionRowLandsWhereItsLineShowed`) are guards, green on both sides.
//

import AppKit
import CoreTransferable
import Dependencies
import Foundation
import GRDB
import SwiftUI
import Testing
import UniformTypeIdentifiers
import VariorumCore
import VariorumMCP
@testable import Variorum

/// The AI section in the column's foot, composed as the root composes it
/// (`RootView.mcpTrailFooter`): a real door, whose trail holds what a client
/// changed. The row pitch the section is handed and where it is laid out are
/// read as the column composes it.
@MainActor
private final class TrailFooter {
    let door: MCPDoor
    /// Mounted through `ReachedTrailSection`, so that `drag` is known.
    let reached: Bool
    var rowHeight: CGFloat?
    /// The section as laid out, in SwiftUI's `.global`.
    var frame: CGRect?
    /// The mounted section's own drag.
    var drag: MCPTrailDragState?

    init(reached: Bool) {
        self.reached = reached
        door = MCPDoor(serverAllowed: false)
    }

    /// The section's rows, top first: one client's changes, so the trail's order.
    var rows: [UUID] { door.trail.trail.entries.map(\.id) }

    func section(_ theme: ThemeStore) -> SidebarView.FooterSection {
        SidebarView.FooterSection(
            rows: { self.door.trail.trail.drawnRowCount(showing: self.door.trailDial) },
            headers: { self.door.trail.trail.groups(showing: self.door.trailDial).count },
            content: { rowHeight in
                self.rowHeight = rowHeight
                let section = MCPTrailSection(door: self.door, rowHeight: rowHeight)
                let mounted = self.reached
                    ? AnyView(ReachedTrailSection(section: section, footer: self)) : AnyView(section)
                return AnyView(mounted
                    .environment(theme)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { self.frame = $0 })
            })
    }
}

/// SwiftUI installs the state and the environment of a view's own
/// `DynamicProperty` fields. This lets `ReachedTrailSection` hold the section as
/// one; a section mounted as a view of its own is not changed by it.
extension MCPTrailSection: @retroactive DynamicProperty {}

/// **The real section, with its own drag in reach.** The section keeps its drag
/// in private state and no drag can be started here (`SwiftUIDropDrive`), so
/// nothing outside it can say that one of its rows is in flight. This view holds
/// the section as a property SwiftUI installs, draws the section's body, and
/// reads the drag that body reads, found by its TYPE.
private struct ReachedTrailSection: View {
    var section: MCPTrailSection
    let footer: TrailFooter

    var body: some View {
        let _ = reach()
        section.body
    }

    private func reach() {
        footer.drag = Mirror(reflecting: section).children.lazy.compactMap { child in
            (child.value as? LazyState<MCPTrailDragState>)?.wrappedValue
                ?? (child.value as? State<MCPTrailDragState>)?.wrappedValue
        }.first
    }
}

/// The column as the root composes it, over a clear footer.
@MainActor
private struct ImportDropHost: View {
    let session: AppSession
    let workspace: WorkspaceModel
    let stars: StarsModel
    let theme: ThemeStore
    let trail: TrailFooter?

    var body: some View {
        SidebarView(
            session: session, model: LibraryViewModel(session: session),
            pool: PoolViewModel(session: session),
            workspace: workspace, stars: stars,
            selection: Binding(
                get: { workspace.selections[workspace.focusedPane] },
                set: { picked in if let picked { workspace.select(picked) } }),
            noteBox: nil,
            bottom: AnyView(Color.clear.frame(height: 64)),
            footerSection: trail?.section(theme))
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
    /// The notes open in this column, in the list's order.
    let open: [String]
    /// The AI section, in a column that has one.
    let trail: TrailFooter?

    private var key: String { SidebarGeometry.bodyKey(for: workspace) }

    /// The outline as drawn, or nil while the column is dark.
    var outline: CGRect? { SidebarGeometry.importOutlines[key] }

    /// The Open list's own drag, as its rows begin one.
    var listDrag: OpenListDragState? { SidebarGeometry.openListDrags[key] }

    /// Where on the Open list a drag is held, in the window's space. The list
    /// reports itself in SwiftUI's `.global`, which runs down from the WINDOW's
    /// top, title bar included.
    func point(over place: SidebarImportDropTests.OpenPlace) throws -> NSPoint {
        let list = try #require(SidebarGeometry.sectionDraws[key]?[.open]?.scroll, "the Open list is drawn")
        let half = try #require(SidebarGeometry.openListFirstRowHalves[key]?.upper.height, "its first row is laid out")
        let zone = try #require(SidebarGeometry.openListEndZones[key], "the room under its rows is laid out")
        let secondRow = list.minY + 2 * half
        let point = switch place {
        case .upperHalf: CGPoint(x: list.midX, y: secondRow + half / 2)
        case .lowerHalf: CGPoint(x: list.midX, y: secondRow + 1.5 * half)
        case .besideARow: CGPoint(x: list.minX + 4, y: secondRow + half / 2)
        case .underTheRows: CGPoint(x: zone.midX, y: zone.midY)
        }
        return NSPoint(x: point.x, y: window.frame.height - point.y)
    }

    /// A place on the AI section's row `index`, `offset` points under its
    /// middle, in the window's space. The section must show every row it holds,
    /// under its one header, so a row stands where its place in the list says.
    func point(onTrailRow index: Int, offset: CGFloat) throws -> NSPoint {
        let trail = try #require(trail, "the column has an AI section")
        let section = try #require(trail.frame, "it is laid out")
        let pitch = try #require(trail.rowHeight, "at the column's row pitch")
        let rows = trail.rows.count
        try #require(index < rows, "it holds a row \(index + 1) of \(rows)")
        let whole = SidebarLayout.aiSectionContentHeight(headers: 1, rows: rows, rowHeight: pitch)
        try #require(abs(section.height - whole) <= 0.5,
                     "one header and \(rows) rows, all in view: \(section) at pitch \(pitch)")
        let middle = section.minY + SidebarLayout.groupHeaderHeight + (CGFloat(index) + 0.5) * pitch
        return NSPoint(x: section.midX, y: window.frame.height - (middle + offset))
    }

    /// The target AppKit asks at `point`: the front one.
    func front(at point: NSPoint) throws -> NSView {
        try #require(SwiftUIDropDrive.targets(in: hosting, at: point).first, "a drop target stands at \(point)")
    }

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

    /// `aiRows`: the places a client changed this session, each through the
    /// door's own receipt, which is what puts a row in the AI section. (The
    /// section asks nothing about approved clients; an unapproved one has no
    /// tool to write with.)
    private func withColumn(
        openNotes: Int = 0, aiRows: Int = 0, reachingTheirDrag: Bool = false,
        _ body: @MainActor (ImportColumn) async throws -> Void
    ) async throws {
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
            for index in 0..<openNotes {
                workspace.visit(.post(try session.operations.createPost(title: "open \(index + 1)").id))
            }
            workspace.select(.library)
            let trail = aiRows > 0 ? TrailFooter(reached: reachingTheirDrag) : nil
            defer { trail?.door.detach() }
            if let trail {
                trail.door.attach(session: session)
                for index in 0..<aiRows {
                    let title = "changed \(index + 1)"
                    let note = try session.operations.createPost(title: title).id
                    trail.door.landReceipt(MCPWriteReceipt(
                        clientName: "claude-code", act: .take, targetID: note, targetTitle: title,
                        show: .note(noteID: note, blockID: nil, select: nil)))
                }
                try #require(trail.rows.count == aiRows, "each change is a row")
                session.status.clear()
            }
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
                theme: ThemeStore(session: session), trail: trail))
            window.contentView = hosting
            window.orderFront(nil)
            await SwiftUIDropDrive.turn(0.6)
            try await body(ImportColumn(
                session: session, workspace: workspace, window: window, hosting: hosting,
                open: workspace.openNotes.shown, trail: trail))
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

    /// A place on the Open list where one of the list's own drops takes a
    /// reordered row.
    enum OpenPlace: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case upperHalf = "a row's upper half"
        case lowerHalf = "a row's lower half"
        case besideARow = "the margin beside a row"
        case underTheRows = "the room under the rows"
        var testDescription: String { rawValue }
    }

    /// A text file, then words from another app, held and dropped on the target
    /// AppKit asks at `point`: each lights the column, lands one note and speaks
    /// one receipt.
    private static func expectTheColumnsImport(
        _ column: ImportColumn, at point: NSPoint, over place: String
    ) async throws {
        try await Self.withTextFile("harbour.md", "The lamp is lit.") { file in
            let words = Foreign.words.board
            defer { words.releaseGlobally() }
            for (what, board) in [("a text file", file), ("words from another app", words)] {
                let before = try await column.notes()
                column.session.status.clear()
                #expect(column.outline == nil, "at rest the column is dark")
                let target = try column.front(at: point)
                let info = DrivenDraggingInfo(board, in: column.window, at: point)
                let held = await SwiftUIDropDrive.hold(info, over: target)
                #expect(held == .copy, "\(what) over \(place): a drop there would act")
                #expect(column.outline != nil, "\(what) over \(place): so the column is lit")
                // A drag refused while it is held is never dropped.
                guard held != [] else {
                    await SwiftUIDropDrive.leave(info, target)
                    continue
                }
                #expect(await SwiftUIDropDrive.drop(info, on: target), "\(what) dropped on \(place) is taken")
                #expect(column.outline == nil, "dropped: dark again")
                _ = await SwiftUIDropDrive.wait(upTo: 3) { ((try? await column.notes()) ?? 0) > before }
                #expect(try await column.notes() == before + 1, "\(what): one note")
                _ = await SwiftUIDropDrive.wait(upTo: 1) { column.session.status.spoken != nil }
                #expect(column.session.status.quietLine?.text == "Imported 1 note."
                            && column.session.status.quietLine?.kind == .receipt,
                        "\(what): and one receipt: \(String(describing: column.session.status.spoken))")
            }
        }
    }

    /// **RED ON OLD** (the row's half, and the end zone, stood in front and
    /// refused both while they were held: no light, and no drop to land). Over
    /// an open note's row and in the room under the list, a text file and words
    /// are the column's import, held and dropped on the target AppKit asks
    /// there. The premise holds each place to the list: with a row of its own in
    /// flight, the front target there is one of the list's and takes the row.
    @Test(arguments: OpenPlace.allCases)
    func aDropOverTheOpenListIsTheColumnsImport(_ place: OpenPlace) async throws {
        try await withColumn(openNotes: 3) { column in
            try #require(column.open.count == 3, "three notes are open: \(column.open)")
            let point = try column.point(over: place)
            let drag = try #require(column.listDrag)
            drag.began(column.open[0])
            await SwiftUIDropDrive.turn(0.3)
            let own = try column.front(at: point)
            try #require(own.bounds.height < 60, "\(place.rawValue) is the list's: \(own.bounds.size)")
            drag.ended()
            await SwiftUIDropDrive.turn(0.3)

            try await Self.expectTheColumnsImport(column, at: point, over: place.rawValue)
            #expect(column.workspace.openNotes.shown == column.open, "the Open list is as it was")
        }
    }

    /// A place on an AI section row: one side of its middle, each side one of
    /// the row's two drops while a row of the section is dragged.
    enum TrailPlace: String, CaseIterable, Sendable, CustomTestStringConvertible {
        case above = "an AI section row, just above its middle"
        case below = "an AI section row, just below its middle"
        var testDescription: String { rawValue }
        var offset: CGFloat { self == .above ? -3 : 3 }
    }

    /// **RED ON OLD** (the row's half stood in front at rest and refused both
    /// while they were held). Over a row of the AI section, mounted as the root
    /// mounts it, a text file and words are the column's import, held and
    /// dropped on the target AppKit asks there. That the place is a row's is
    /// read from the section's own layout, and `anAISectionRowLandsWhereItsLineShowed`
    /// finds a row's half at a place read the same way.
    @Test(arguments: TrailPlace.allCases)
    func aDropOverAnAISectionRowIsTheColumnsImport(_ place: TrailPlace) async throws {
        try await withColumn(aiRows: 3) { column in
            let trail = try #require(column.trail)
            let rows = trail.rows
            let point = try column.point(onTrailRow: 1, offset: place.offset)
            try await Self.expectTheColumnsImport(column, at: point, over: place.rawValue)
            #expect(trail.rows == rows, "the section is as it was")
        }
    }

    /// **A guard: a row of the AI section dragged within it lands where its line
    /// showed**, from AppKit's own destination steps to the section's new order.
    /// With the first row in flight the front target on the last row's lower
    /// half is that half; it takes the row, the line is the last row's lower
    /// edge, and the column's import stays dark. `endFirst`: the drag's end is
    /// told before the drop's action runs, which may take the target down.
    @Test(arguments: [false, true])
    func anAISectionRowLandsWhereItsLineShowed(endFirst: Bool) async throws {
        try await withColumn(aiRows: 3, reachingTheirDrag: true) { column in
            let trail = try #require(column.trail)
            let drag = try #require(trail.drag, "the section's own drag is in reach")
            let rows = trail.rows
            try #require(rows.count == 3)
            let pitch = try #require(trail.rowHeight)
            let point = try column.point(onTrailRow: 2, offset: 3)
            let token = MCPTrailDragToken(entryID: rows[0].uuidString, listID: drag.listID)
            let payload = try await token.exported(as: MCPTrailDragToken.contentType)
            let board = SwiftUIDropDrive.board("ai-section-row") {
                $0.setData(payload, forType: .init(MCPTrailDragToken.contentType.identifier))
            }
            defer { board.releaseGlobally() }

            drag.began(rows[0])
            await SwiftUIDropDrive.turn(0.3)
            let target = try column.front(at: point)
            try #require(abs(target.bounds.height - pitch / 2) <= 1,
                         "the front target there is the row's half: \(target.bounds.size) at pitch \(pitch)")
            let info = DrivenDraggingInfo(board, in: column.window, at: point)
            #expect(await SwiftUIDropDrive.hold(info, over: target) == .copy, "it takes the row")
            #expect(drag.lineEdge(on: rows[2], in: trail.door.trail.trail) == .bottom,
                    "the line is the last row's lower edge: \(String(describing: drag.target))")
            #expect(column.outline == nil, "and the column's import is dark")

            try #require(target.prepareForDragOperation(info) && target.performDragOperation(info))
            target.concludeDragOperation(info)
            if endFirst {
                #expect(trail.rows == rows, "the premise: the drop's action has not run yet")
                drag.dragSessionUpdated(.ended(.copy), of: rows[0])
                column.hosting.layoutSubtreeIfNeeded()
                #expect(drag.dragging == nil, "the drag is over")
            }
            let wanted = [rows[1], rows[2], rows[0]]
            _ = await SwiftUIDropDrive.wait(upTo: 3) { trail.rows == wanted }
            #expect(trail.rows == wanted, "the first row landed after the last")
            #expect(drag.dragging == nil && drag.target == nil, "and the section's drag is over")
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
