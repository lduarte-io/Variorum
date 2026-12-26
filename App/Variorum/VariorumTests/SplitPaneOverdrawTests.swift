//
//  SplitPaneOverdrawTests.swift
//  VariorumTests
//
//  VX-1397 / VX-328 — NOTHING A PANE HOLDS DRAWS OUTSIDE THAT PANE. The first
//  sighting was the Library in the right pane, drawn past the divider over the
//  left pane's header; the Blocks workbench does the same in the left pane. The
//  fault is a class, so the pin states the invariant once, for every surface a
//  pane can hold, at both window sizes and with the divider even and at each
//  end of its travel (`PaneLayout.minimumFraction`).
//
//  WHAT CAN DRAW PAST A PANE: the shell gives each pane a fixed width
//  (`RootView.paneRow`) and does not clip it, so a surface whose narrowest
//  layout is wider than its pane is centred on it and spills over both edges.
//
//  TWO ORACLES:
//  - THE FRAME: the pane's own background (`PaneFocusCatcherView`) takes the
//    size the pane's content took, so content wider than its pane shows as a
//    rectangle that starts before the pane and ends after it.
//  - THE PIXELS: the other pane is drawn once beside each surface. Nothing in
//    it changes, so the strip of it next to the divider must not change either.
//    This sees what a frame cannot: something drawn outside its own frame.
//    Nothing may change in it but by a surface's hand, so the window stands
//    where the pointer is not, and a pointer that comes over it turns the case
//    red in the instrument's own name (`Rig.pointerCameIn`).
//
//  THE FLOOR printed for each surface is the narrowest pane it fits: the width
//  its content takes in the narrowest pane the divider allows, checked by then
//  giving it a pane of exactly that width.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Nothing a pane holds draws outside its pane (VX-328, VX-1397)", .serialized, .leftWindowsLetGo)
struct SplitPaneOverdrawTests {
    /// Which pane holds the surfaces, in which window, in which voice.
    struct Setting: Sendable, CustomTestStringConvertible {
        let side: Int
        let fit: SplitFit
        let voice: ThemeVoice
        var testDescription: String {
            "\(side == 0 ? "left" : "right") pane, \(fit.rawValue) window, \(voice.rawValue)"
        }
    }

    nonisolated static let settings = [
        Setting(side: 1, fit: .laptop, voice: .terminal), Setting(side: 1, fit: .laptop, voice: .study),
        Setting(side: 0, fit: .laptop, voice: .terminal), Setting(side: 1, fit: .large, voice: .terminal),
    ]

    /// Even, and as narrow and as wide as the divider lets the surface's pane be.
    enum Share: String, CaseIterable { case even, narrowest, widest
        func fraction(side: Int) -> Double {
            let low = PaneLayout.minimumFraction
            switch self {
            case .even: return 0.5
            case .narrowest: return side == 0 ? low : 1 - low
            case .widest: return side == 0 ? 1 - low : low
            }
        }
    }

    // MARK: - The pin

    /// Every surface, in one pane of a split beside a waiting note.
    @Test(arguments: settings)
    func nothingAPaneHoldsDrawsOutsideItsPane(_ setting: Setting) async throws {
        let faults = try await Self.faults(setting) { _ in true }
        #expect(faults.isEmpty, "\(setting): \(faults.count) faults. \(faults.joined(separator: " | "))")
    }

    /// What draws outside its pane, among the surfaces `wanted` names.
    static func faults(_ setting: Setting, _ wanted: (String) -> Bool) async throws -> [String] {
        var faults: [String] = []
        try await SplitWorld.withStore(voice: setting.voice) { session in
            let library = try Library(session)
            defer { SplitWorld.forget([library.waiting], session) }
            let router = ShellRouter()
            let suite = "vx1397-overdraw-\(UUID().uuidString)"
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let catalog = LibraryCatalogModel(session: session, defaults: defaults)
            let pointer = NSEvent.mouseLocation
            let framed = UnconstrainedWindow.frameRect(
                forContentRect: NSRect(origin: .zero, size: setting.fit.size), styleMask: [.titled])
            let (window, hosting) = SplitWorld.mount(
                session: session, router: router, size: setting.fit.size,
                at: SplitWorld.originClear(
                    of: pointer, size: framed.size, screen: NSScreen.screens.first?.frame ?? .zero),
                catalog: catalog)
            defer { window.orderOut(nil); window.close() }
            print("[VX-1397 pointer] \(setting) · the window stands at \(window.frame), the pointer at \(pointer)")
            let rig = Rig(
                session: session, router: router, catalog: catalog, window: window, hosting: hosting,
                library: library, setting: setting)
            try await rig.open()
            var strips: [Share: [(surface: String, strip: Strip)]] = [:]
            for surface in rig.surfaces where wanted(surface.name) {
                try await surface.show(rig)
                await rig.rest(surface.settling)
                var floor: CGFloat?
                for share in Share.allCases {
                    rig.router.workspace.setSplitFraction(at: 0, to: share.fraction(side: setting.side))
                    await rig.rest(0.45)
                    let r = rig.reading()
                    print("[VX-1397 pane] \(setting) · \(surface.name) · \(share.rawValue) · \(r)")
                    if r.overflow > 0.5 {
                        faults.append("\(surface.name), \(share.rawValue): \(pt(r.content.width)) pt of surface in a \(pt(r.slot.width))-pt pane, \(pt(r.before)) pt past its left edge and \(pt(r.after)) pt past its right")
                    }
                    if share == .narrowest { floor = r.content.width }
                    if share != .widest, let strip = rig.otherPanesStrip() { strips[share, default: []].append((surface.name, strip)) }
                    if share == .even { rig.picture("pane-\(setting.testDescription)-\(surface.name)") }
                }
                if setting.side == 1, setting.fit == .laptop, let first = floor {
                    let found = await rig.floor(from: first)
                    print("[VX-1397 floor] \(setting.voice.rawValue) · \(surface.name) · \(found)")
                }
            }
            faults += Self.drawnOver(strips, setting)
            if let cameIn = rig.pointerCameIn {
                faults.insert("THE INSTRUMENT, not the app: \(cameIn); what the pictures show may be what it lit", at: 0)
            }
        }
        return faults
    }

    /// The other pane's strip beside each surface against the strip most of
    /// them leave: a surface that changes it has drawn there.
    private static func drawnOver(
        _ strips: [Share: [(surface: String, strip: Strip)]], _ setting: Setting
    ) -> [String] {
        var faults: [String] = []
        for (share, shown) in strips {
            let own = shown.max { a, b in
                shown.count { $0.strip == a.strip } < shown.count { $0.strip == b.strip }
            }
            guard let own else { continue }
            let agreeing = shown.count { $0.strip == own.strip }
            print("[VX-1397 strip] \(setting) · \(share.rawValue) · the other pane reads the same beside \(agreeing) of \(shown.count) surfaces")
            for (surface, strip) in shown where strip != own.strip {
                let changed = own.strip.difference(strip, dividerAtRight: setting.side == 1)
                print("[VX-1397 strip] \(setting) · \(share.rawValue) · \(surface) · \(changed.pixels) pixels differ, reaching \(pt(changed.reach)) pt from the divider")
                if changed.pixels > 0 {
                    faults.append("\(surface), \(share.rawValue): \(changed.pixels) pixels of the other pane drawn over, up to \(pt(changed.reach)) pt from the divider")
                }
            }
        }
        return faults
    }

    // MARK: - What is on the shelves

    /// One of everything a pane can show, with the furniture a used note has:
    /// takes, tags, a comment, a book, a version beside it, a saved lens.
    @MainActor
    struct Library {
        let waiting: SplitNote
        let note: String, saved: String, book: String, tag: String, snippets: String

        init(_ session: AppSession) throws {
            let ops = session.operations
            waiting = try SplitWorld.seed(session, title: "The first note", mark: "A", count: 40, fanned: false)
            let subject = try SplitWorld.seed(
                session, title: "A note with everything on it", mark: "S", count: 30, fanned: true)
            note = subject.id
            let peer = try SplitWorld.seed(session, title: "Another way it went", mark: "V", count: 30, fanned: false)
            _ = try ops.markPostsAsVersions(note, peer.id)
            var tags: [String] = []
            for name in ["winter", "letters", "harbor"] { tags.append(try ops.createTag(name: name).id) }
            for tag in tags { _ = try ops.applyTag(tag, toPost: note) }
            tag = tags[2]
            _ = try ops.addBlockComment(to: subject.blocks[1], text: "say this sooner, and with less weather in it")
            _ = try ops.createLens(post: note, name: "the short one")
            saved = try ops.saveNoteVersion(note).post.id
            let reading = try ops.createReading(name: "the prince", kind: .book)
            book = reading.id
            let chapters = try ["one", "two"].map { try ops.createSection(in: reading.id, name: "chapter \($0)").id }
            for i in 0..<30 {
                let made = try ops.createPost(title: "a note called \(i)")
                _ = try ops.newBlock(in: made.id, text: SplitWorld.prose("N", i))
                if i < 8 {
                    _ = try ops.addPostToReading(made.id, to: reading.id)
                    try ops.assignPostToSection(made.id, in: reading.id, section: chapters[i % 2])
                }
                if i == 28 { try ops.archiveContainer(made.id) }
                if i == 29 { try ops.deleteContainer(made.id) }
            }
            _ = try ops.addPostToReading(note, to: reading.id)
            let pool = try ops.createPool(title: "loose ends")
            for i in 0..<6 { _ = try ops.newBlock(in: pool.id, text: SplitWorld.prose("P", i)) }
            snippets = pool.id
        }
    }

    // MARK: - The rig

    struct Surface {
        let name: String
        var settling: TimeInterval = 0.9
        let show: @MainActor (Rig) async throws -> Void
    }

    struct Reading: CustomStringConvertible {
        let content: CGRect
        let slot: CGRect
        var before: CGFloat { max(0, slot.minX - content.minX) }
        var after: CGFloat { max(0, content.maxX - slot.maxX) }
        var overflow: CGFloat { max(before, after) }
        var description: String {
            "pane \(pt(slot.width)) wide, surface \(pt(content.width)), past left \(pt(before)), past right \(pt(after))"
        }
    }

    @MainActor
    final class Rig {
        let session: AppSession
        let router: ShellRouter
        let catalog: LibraryCatalogModel
        let window: NSWindow
        let hosting: NSView
        let library: Library
        let setting: Setting
        /// The surfaces' pane.
        private(set) var pane: PaneID = .primary
        /// Where the pointer first stood over the window, if it ever did: from
        /// then on a picture may show what it lit.
        private(set) var pointerCameIn: String?

        init(session: AppSession, router: ShellRouter, catalog: LibraryCatalogModel, window: NSWindow,
             hosting: NSView, library: Library, setting: Setting) {
            self.session = session
            self.router = router
            self.catalog = catalog
            self.window = window
            self.hosting = hosting
            self.library = library
            self.setting = setting
        }

        func rest(_ seconds: TimeInterval) async {
            let deadline = Date().addingTimeInterval(seconds)
            repeat {
                await HostedEventWait.turn(window, hosting)
                notePointer()
            } while Date() < deadline
        }

        private func notePointer() {
            let pointer = NSEvent.mouseLocation
            guard pointerCameIn == nil, window.frame.contains(pointer) else { return }
            pointerCameIn = "the pointer came over the window, at \(pointer) in \(window.frame)"
            print("[VX-1397 pointer] \(setting) · \(pointerCameIn ?? "")")
        }

        /// The waiting note in one pane, the surfaces' pane active in the other.
        func open() async throws {
            #expect(await HostedEventWait.until(window, hosting) { self.router.workspace.history().current == .shelf })
            router.pendingSelection = setting.side == 1 ? .post(library.waiting.id) : .post(library.note)
            await rest(1)
            router.openBeside(setting.side == 1 ? .post(library.note) : .post(library.waiting.id))
            await rest(1)
            try #require(router.workspace.panes.count == 2)
            pane = router.workspace.panes[setting.side]
            router.workspace.focus(pane)
            await rest(1)
        }

        func adopt(_ selection: SidebarSelection) { router.adopt(selection, in: pane) }

        func mode(_ mode: PostMode) async {
            if session.commandRouter.activePostID != library.note {
                adopt(.post(library.note))
                #expect(await HostedEventWait.until(window, hosting) {
                    self.session.commandRouter.activePostID == self.library.note
                })
            }
            #expect(session.commandRouter.requestMode(mode, postID: library.note))
        }

        func catalogShown(_ mode: LibraryCatalogModel.Mode, panel: Bool) async {
            adopt(.library)
            catalog.closeInfo()
            catalog.mode = mode
            _ = await HostedEventWait.until(window, hosting) { !self.catalog.listedNoteIDs.isEmpty }
            guard panel, let first = catalog.listedNoteIDs.first else { return }
            catalog.clickNoteRow(first, modifiers: .none)
        }

        /// Every surface a pane can hold. A book is here in its
        /// Outline; its other modes are `SplitBookTests`'.
        var surfaces: [Surface] {
            var all = PostMode.allCases.map { mode in
                Surface(name: mode.rawValue, settling: 1.4) { rig in await rig.mode(mode) }
            }
            all.append(Surface(name: "Write, side panel open", settling: 1.4) { rig in
                await rig.mode(.write)
                await rig.rest(0.6)
                #expect(rig.session.commandRouter.requestNoteTray(TrayRequest(postID: rig.library.note)))
            })
            for (word, mode) in [("List", LibraryCatalogModel.Mode.list), ("Cards", .notes), ("Timeline", .timeline)] {
                all.append(Surface(name: "Library \(word)") { rig in await rig.catalogShown(mode, panel: false) })
            }
            all.append(Surface(name: "Library List, info panel") { rig in await rig.catalogShown(.list, panel: true) })
            all.append(Surface(name: "Library, searching") { rig in
                await rig.catalogShown(.list, panel: false)
                rig.catalog.query = "harbor"
                await rig.catalog.search()
            })
            all.append(Surface(name: "Bookcase") { rig in
                rig.catalog.query = ""
                rig.adopt(.shelf)
            })
            let places: [(String, SidebarSelection)] = [
                ("Pool", .poolPosts), ("Snippets", .blocks), ("a snippet group", .pool(library.snippets)),
                ("Archived", .archived), ("Trash", .recovery), ("a tag's notes", .tag(library.tag)),
                ("a saved version", .noteVersion(library.saved, of: library.note)),
                ("a book, Outline", .reading(library.book)),
            ]
            for (name, selection) in places {
                all.append(Surface(name: name) { rig in rig.adopt(selection) })
            }
            return all
        }

        func reading() -> Reading {
            let rects = SplitShell.paneRects(in: hosting)
            // The row starts at the sidebar's seam and runs to the window's
            // edge; the seam between the panes is 1 pt.
            let rowStart = ShellGeometry.dividerLineFrame?.maxX ?? 0
            let row = hosting.bounds.width - rowStart
            let widths = PaneLayout.widths(total: row - 1, fractions: router.workspace.splitFractions)
            let x = setting.side == 0 ? rowStart : rowStart + widths[0] + 1
            // Two rectangles in pane order: the one whose middle is nearer the
            // slot's (a surface's overflow is centred on its pane).
            let slot = CGRect(x: x, y: 0, width: widths[setting.side], height: hosting.bounds.height)
            let content = rects.min { abs($0.midX - slot.midX) < abs($1.midX - slot.midX) } ?? .null
            return Reading(content: content, slot: slot)
        }

        /// The narrowest pane this surface fits, by giving it what it took.
        func floor(from first: CGFloat) async -> String {
            var asked = first
            for _ in 0..<5 {
                let rowStart = ShellGeometry.dividerLineFrame?.maxX ?? 0
                let total = hosting.bounds.width - rowStart - 1
                let fraction = 1 - Double(min(asked + 0.5, total * (1 - PaneLayout.minimumFraction)) / total)
                router.workspace.setSplitFraction(at: 0, to: fraction)
                await rest(0.4)
                let r = reading()
                if r.overflow <= 0.5 {
                    let least = total * PaneLayout.minimumFraction
                    return r.content.width <= least + 1
                        ? "fits the narrowest pane the divider allows (\(pt(least)) pt)"
                        : "floor \(pt(r.content.width)) pt (in the narrowest pane it took \(pt(first)))"
                }
                if r.content.width <= asked + 0.5 { break }
                asked = r.content.width
            }
            return "no pane in this row fits it: \(reading()) (in the narrowest pane it took \(pt(first)))"
        }

        /// The 200 pt of the waiting pane next to the divider, as pixels.
        func otherPanesStrip() -> Strip? {
            notePointer()
            guard let rep = SplitShell.bitmap(of: hosting) else { return nil }
            let slot = reading().slot
            let width = min(200, setting.side == 1 ? slot.minX - 1 - (ShellGeometry.dividerLineFrame?.maxX ?? 0)
                                                   : hosting.bounds.width - slot.maxX - 1)
            let x = setting.side == 1 ? slot.minX - 1 - width : slot.maxX + 1
            return Strip(rep, of: hosting, CGRect(x: x, y: 0, width: width, height: hosting.bounds.height))
        }

        func picture(_ name: String) {
            guard let rep = SplitShell.bitmap(of: hosting) else { return }
            SplitShell.keep(rep, name)
        }
    }

    // MARK: - Pixels

    /// A piece of a picture as raw pixels.
    struct Strip: Equatable {
        let width: Int
        let pixels: [UInt32]
        let scale: CGFloat

        @MainActor init?(_ rep: NSBitmapImageRep, of view: NSView, _ rect: CGRect) {
            let scale = CGFloat(rep.pixelsWide) / view.bounds.width
            let crop = CGRect(
                x: (rect.minX * scale).rounded(.up), y: 0,
                width: (rect.width * scale).rounded(.down), height: (rect.height * scale).rounded(.down))
            guard crop.width > 0, let image = rep.cgImage?.cropping(to: crop) else { return nil }
            var words = [UInt32](repeating: 0, count: image.width * image.height)
            let drew = words.withUnsafeMutableBytes { raw -> Bool in
                guard let context = CGContext(
                    data: raw.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                    bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
                else { return false }
                context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                return true
            }
            guard drew else { return nil }
            self.scale = scale
            width = image.width
            pixels = words
        }

        /// How many pixels changed visibly, and how far the farthest stands
        /// from the divider, in points.
        func difference(_ other: Strip, dividerAtRight: Bool) -> (pixels: Int, reach: CGFloat) {
            guard width == other.width, pixels.count == other.pixels.count else { return (-1, 0) }
            var count = 0, reach = 0
            pixels.withUnsafeBufferPointer { mine in
                other.pixels.withUnsafeBufferPointer { theirs in
                    for i in 0..<mine.count where mine[i] != theirs[i] {
                        let a = mine[i], b = theirs[i]
                        let red = abs(Int(a & 0xFF) - Int(b & 0xFF))
                        let green = abs(Int((a >> 8) & 0xFF) - Int((b >> 8) & 0xFF))
                        let blue = abs(Int((a >> 16) & 0xFF) - Int((b >> 16) & 0xFF))
                        guard max(red, green, blue) > 24 else { continue }
                        count += 1
                        reach = max(reach, dividerAtRight ? width - i % width : i % width + 1)
                    }
                }
            }
            return (count, CGFloat(reach) / scale)
        }
    }
}

// MARK: - A book beside a note

/// A book in a pane. The shell reaches a book's List, Index, Book and Read only
/// by a press on its mode row, so a book is read here in a pane of the shell's
/// own shape (a fixed width, never clipped, beside a sibling, told whether it is
/// the active pane) rather than in the shell itself.
@MainActor
@Suite("A book in a pane (VX-1397)", .serialized, .leftWindowsLetGo)
struct SplitBookTests {
    @MainActor
    private final class Rig {
        let model: BookViewModel
        let structure: BookStructureModel
        let share = PaneShare()
        let theme: ThemeStore
        let window: NSWindow
        let hosting: NSView

        init(_ session: AppSession, _ book: String, _ mode: BookViewMode, expanding: Set<String> = []) {
            let model = BookViewModel(session: session, readingID: book)
            let structure = BookStructureModel(session: session, readingID: book)
            structure.nameModeBeforeTheSeed(mode)
            self.model = model
            self.structure = structure
            let share = share
            let theme = ThemeStore(session: session)
            self.theme = theme
            let size = SplitFit.laptop.size
            hosting = NSHostingView(rootView: PaneOfThisWidth(share: share) {
                BookView(
                    session: session, readingID: book, model: model, structure: structure,
                    initiallyExpanded: expanding, paneFocused: share.focused)
            }.environment(theme).task { await theme.start() })
            hosting.frame = NSRect(origin: .zero, size: size)
            window = UnconstrainedWindow(
                contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled],
                backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = hosting
            window.makeKeyAndOrderFront(nil)
        }

        func rest(_ seconds: TimeInterval) async {
            let deadline = Date().addingTimeInterval(seconds)
            repeat { await HostedEventWait.turn(window, hosting) } while Date() < deadline
        }

        func close() { window.orderOut(nil); window.close() }

        /// The width the book took in the pane it was given.
        var took: CGFloat {
            SplitShell.views(PaneFocusCatcherView.self, in: hosting).first?.bounds.width ?? .nan
        }
    }

    /// A book's five modes, even and at each end of the divider's travel.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func aBooksModesStayInsideTheirPane(_ voice: ThemeVoice) async throws {
        var faults: [String] = []
        try await SplitWorld.withStore(voice: voice) { session in
            let library = try SplitPaneOverdrawTests.Library(session)
            defer { SplitWorld.forget([library.waiting], session) }
            let row = SplitFit.laptop.size.width - CGFloat(ShellSplit<EmptyView, EmptyView>.idealWidth) - 2
            for mode in BookModeTabs.order {
                let rig = Rig(session, library.book, mode)
                defer { rig.close() }
                await rig.rest(1.2)
                let name = "a book, \(BookModeTabs.label(mode))"
                var narrow: CGFloat = 0
                for (share, width) in [("even", row * 0.5), ("narrowest", row * 0.15), ("widest", row * 0.85)] {
                    rig.share.width = width
                    await rig.rest(0.5)
                    let took = rig.took
                    print("[VX-1397 pane] book rig, \(voice.rawValue) (wearing \(rig.theme.settings.voice.rawValue)) · \(name) · \(share) · pane \(pt(width)) wide, surface \(pt(took)), past each edge \(pt(max(0, (took - width) / 2)))")
                    if share == "narrowest" { narrow = took }
                    if took > width + 0.5 {
                        faults.append("\(name), \(share): \(pt(took)) pt of surface in a \(pt(width))-pt pane")
                    }
                }
                // Its floor: the pane it asks for, until a pane of that width fits it.
                var asked = narrow, fits = false
                for _ in 0..<8 where !fits {
                    rig.share.width = asked + 0.5
                    await rig.rest(0.4)
                    fits = rig.took <= rig.share.width + 0.5
                    if !fits { asked = rig.took }
                }
                print("[VX-1397 floor] book rig, \(voice.rawValue) · \(name) · \(fits ? "floor \(pt(rig.took)) pt" : "no pane up to \(pt(asked)) pt fits it") (in the narrowest pane it took \(pt(narrow)))")
            }
        }
        #expect(faults.isEmpty, "\(voice.rawValue): \(faults.joined(separator: " | "))")
    }

    /// MEASURED ONLY: a note live inside a book's Outline, while the book's pane
    /// waits and when it is active again.
    @Test func aBooksLiveNoteAcrossASwitch() async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let library = try SplitPaneOverdrawTests.Library(session)
            defer { SplitWorld.forget([library.waiting], session) }
            let rig = Rig(session, library.book, .outline, expanding: [library.note])
            defer { rig.close() }
            rig.share.width = 700
            await rig.rest(1.2)
            rig.model.focus(library.note)
            #expect(await HostedEventWait.until(rig.window, rig.hosting) {
                SplitShell.views(EditorTextView.self, in: rig.hosting).contains { $0.window != nil && $0.string.count > 100 }
            }, "the instrument made the book's note live")
            await rig.rest(1)
            @MainActor func editor() -> EditorTextView? {
                SplitShell.views(EditorTextView.self, in: rig.hosting).first { $0.window != nil && $0.string.count > 100 }
            }
            @MainActor func place() -> String {
                let page = SplitShell.views(NSScrollView.self, in: rig.hosting)
                    .max { ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0) }
                return "page offset \(pt(page?.contentView.bounds.minY ?? .nan)) of \(pt(page?.documentView?.frame.height ?? .nan))"
            }
            let live = try #require(editor())
            live.setSelectedRange(NSRange(location: 40, length: 0))
            live.insertText("zebra ", replacementRange: live.selectedRange())
            live.setSelectedRange(NSRange(location: 60, length: 24))
            await rig.rest(0.6)
            print("[VX-1397] book · active: live editor yes · selection \(live.selectedRange()) · undo \(live.undoManager?.canUndo ?? false) · \(place())")
            rig.share.focused = false
            await rig.rest(1.2)
            print("[VX-1397] book · waiting: live editor \(editor() == nil ? "no" : "yes") · \(place())")
            rig.share.focused = true
            await rig.rest(1.6)
            let back = editor()
            print("[VX-1397] book · active again: live editor \(back == nil ? "no" : "yes") · the same one \(back === live) · selection \(back.map { "\($0.selectedRange())" } ?? "-") · undo \(back?.undoManager?.canUndo ?? false) · \(place())")
        }
    }
}

/// VX-328's own case, apart from the class's so it can be asked by itself: the
/// Library, in each state it is used in, beside a waiting note.
@MainActor
@Suite("The Library stays inside its pane (VX-328)", .serialized, .leftWindowsLetGo)
struct SplitLibraryOverdrawTests {
    @Test(arguments: SplitPaneOverdrawTests.settings)
    func theLibraryStaysInsideItsPane(_ setting: SplitPaneOverdrawTests.Setting) async throws {
        let faults = try await SplitPaneOverdrawTests.faults(setting) { $0.hasPrefix("Library") }
        #expect(faults.isEmpty, "\(setting): \(faults.joined(separator: " | "))")
    }

    /// The rig's own premise, as arithmetic: wherever the pointer rests, its
    /// window is not under it and is still in view.
    @Test func theRigsWindowStandsWhereThePointerIsNot() {
        for screen in [CGRect(x: 0, y: 0, width: 1728, height: 1117), CGRect(x: 0, y: 0, width: 1440, height: 900)] {
            for fit in SplitFit.allCases {
                var wrong: [String] = []
                for x in stride(from: CGFloat(0), through: screen.maxX, by: 24) {
                    for y in stride(from: CGFloat(0), through: screen.maxY, by: 24) {
                        let pointer = CGPoint(x: x + 0.5, y: y + 0.5)
                        let window = CGRect(
                            origin: SplitWorld.originClear(of: pointer, size: fit.size, screen: screen), size: fit.size)
                        if window.contains(pointer) || window.intersection(screen).width < screen.width / 2 - 40 {
                            wrong.append("\(window) for a pointer at \(pointer)")
                        }
                    }
                }
                #expect(wrong.isEmpty, "\(fit) on \(screen.size): \(wrong.count) places, the first \(wrong.first ?? "")")
                let clear = CGPoint(x: 10, y: fit.size.height + 20)
                #expect(SplitWorld.originClear(of: clear, size: fit.size, screen: screen) == .zero)
            }
        }
    }
}

@MainActor @Observable
final class PaneShare {
    var width: CGFloat = 400
    /// Whether the pane is the active one, as the shell tells a book.
    var focused = true
}

/// The shell's own arrangement of one pane: a sibling, then the surface in a
/// column of a fixed width, its background reporting the width it took.
struct PaneOfThisWidth<Surface: View>: View {
    let share: PaneShare
    @ViewBuilder let surface: () -> Surface

    var body: some View {
        HStack(spacing: 0) {
            Color.clear.frame(maxWidth: .infinity)
            VStack(spacing: 0) { surface() }
                .background { PaneFocusCatcher(active: false, onFocus: {}) }
                .frame(width: share.width)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
