//
//  SplitShellHarness.swift
//  VariorumTests
//
//  The instrument the split's stability pins read through (VX-1397): the real
//  shell (`RootView`, its router, its window registry) holding two notes side
//  by side, and one reading per PANE that means the same thing whichever
//  surface the pane mounts — the live editor or the read tier.
//
//  A pane's rectangle is its `PaneFocusCatcherView`'s (the background every
//  `PaneHost` draws, so its frame is what the pane really took). A pane's
//  words are read off whichever text view holds the whole note, in the
//  window's own coordinates measured from the pane's top, so a reading of the
//  live editor and a reading of the read tier can be subtracted.
//
//  The harness mounts, reads and drives. It asserts nothing about the split.
//

import AppKit
import Dependencies
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

// MARK: - The two windows measured

/// The two window sizes the run's done line names.
///
/// - `laptop`: the app's own fresh window (`ShellSplit.defaultWindowSize`),
///   which fits every current Mac laptop's default display. Its detail is
///   1029 pt, so an even split gives each pane about 514: both text tiers sit
///   at their smallest gutters there.
/// - `large`: a window filling a 2560 × 1440 desktop display. An even split
///   gives each pane about 1159 pt, past Write's 680-pt column with its
///   gutters (736), where the column stops growing and centres.
///
/// The pane floor is a share of the row (`PaneLayout.minimumFraction`, 0.15),
/// not a number of points: about 154 pt in the laptop window. `atTheFloor`
/// puts the divider there.
enum SplitFit: String, CaseIterable, Sendable, CustomTestStringConvertible {
    case laptop, large

    var testDescription: String { rawValue }

    @MainActor var size: CGSize {
        switch self {
        case .laptop: ShellSplit<EmptyView, EmptyView>.defaultWindowSize
        case .large: CGSize(width: 2560, height: 1340)
        }
    }
}

/// A window AppKit never shrinks to the attached display, so a large-display
/// window measures the same on any machine.
final class UnconstrainedWindow: NSWindow {
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}

// MARK: - A seeded note

struct SplitNote {
    let id: String
    let title: String
    let blocks: [String]
    /// Each block's range in the rendered note.
    let ranges: [NSRange]
    let length: Int

    func block(containing offset: Int) -> Int {
        ranges.lastIndex { $0.location <= offset } ?? 0
    }
}

// MARK: - Readings

/// One line of prose and where it stands.
struct SplitLine: Equatable, CustomStringConvertible {
    /// The line's first character in the note (UTF-16).
    let offset: Int
    /// The block it belongs to (1-based) and the line within that paragraph.
    let block: Int
    let lineInBlock: Int
    /// The line's top, in points below the PANE's top edge.
    let y: CGFloat

    var description: String { "block \(block) line \(lineInBlock) (offset \(offset)) at y \(pt(y))" }
}

/// What a pane is showing, read the same way whichever surface it mounts.
struct SplitPaneReading {
    enum Surface: String { case write = "live editor", readProse = "read prose", other = "no whole-note text view" }
    let pane: CGRect
    let surface: Surface
    /// The top of the scrolling page, below the pane's top: the chrome's height.
    var pageTop: CGFloat = .nan
    /// Where the note's first line of prose stands with the page at its start,
    /// below the pane's top: everything above the words.
    var firstLineTop: CGFloat = .nan
    /// The prose column's left edge, from the pane's left, and its measure.
    var columnLeft: CGFloat = .nan
    var columnWidth: CGFloat = .nan
    /// The first line whose letters are on screen.
    var line: SplitLine?
    var selection = NSRange(location: NSNotFound, length: 0)
    var findBarShown = false
}

func pt(_ value: CGFloat) -> String { String(format: "%.1f", Double(value)) }

// MARK: - The shell

@MainActor
final class SplitShell {
    let session: AppSession
    let router: ShellRouter
    let window: NSWindow
    let hosting: NSView
    let fit: SplitFit
    let a: SplitNote
    let b: SplitNote
    /// The second pane's key; the first is `.primary`.
    private(set) var paneB: PaneID = .primary

    init(session: AppSession, router: ShellRouter, window: NSWindow, hosting: NSView,
         fit: SplitFit, a: SplitNote, b: SplitNote) {
        self.session = session
        self.router = router
        self.window = window
        self.hosting = hosting
        self.fit = fit
        self.a = a
        self.b = b
    }

    var commands: CommandRouter { session.commandRouter }

    func note(in index: Int) -> SplitNote { index == 0 ? a : b }
    func pane(_ index: Int) -> PaneID { index == 0 ? .primary : paneB }
    func name(_ index: Int) -> String { index == 0 ? "A" : "B" }

    // MARK: Waiting

    /// Hosted turns for a fixed time: Write's settle hop is no clock
    /// (`HostedEventWait`'s header), and a lazy board's landing holds are.
    func rest(_ seconds: TimeInterval) async {
        let deadline = Date().addingTimeInterval(seconds)
        repeat { await HostedEventWait.turn(window, hosting) } while Date() < deadline
    }

    @discardableResult
    func wait(_ what: String, _ predicate: () -> Bool) async -> Bool {
        let held = await HostedEventWait.until(window, hosting, predicate)
        if !held { Issue.record("the instrument never saw: \(what)") }
        return held
    }

    // MARK: Driving

    /// The split, opened through the shell's own doors: A, then B beside it.
    func openSplit() async throws {
        await wait("the shell at the Bookcase") { self.router.workspace.history().current == .shelf }
        router.pendingSelection = .post(a.id)
        await arrive(0)
        router.openBeside(.post(b.id))
        try #require(router.workspace.panes.count == 2, "the split is on screen")
        paneB = router.workspace.panes[1]
        await arrive(1)
    }

    /// Makes a pane the active one, by the model's own door (the name line, the
    /// context bar and the pane's click catcher all call exactly this).
    func activate(_ index: Int) async {
        router.workspace.focus(pane(index))
        await arrive(index)
    }

    /// The pane is the active one and its surface holds its note, the other
    /// pane's words are drawn too, and every landing has been spent. In Write
    /// this asks the pane's own editor, never the app's routing, so it says the
    /// same thing however many surfaces are mounted.
    func arrive(_ index: Int, restFor seconds: TimeInterval = 0.8) async {
        let arriving = note(in: index), other = 1 - index
        await wait("pane \(name(index)) active with its note on screen") {
            guard self.router.workspace.focusedPane == self.pane(index) else { return false }
            if PostDetailView.rememberedMode(postID: arriving.id) == .write {
                guard let editor = self.editor(in: index), editor.string.utf16.count >= arriving.length
                else { return false }
            } else if self.commands.activePostID != arriving.id {
                return false
            }
            guard self.router.workspace.panes.count == 2,
                  PostDetailView.rememberedMode(postID: self.note(in: other).id) == .write
            else { return true }
            return self.wholeNoteView(in: other) != nil
        }
        await rest(seconds)
    }

    func setMode(_ mode: PostMode, in index: Int) async {
        #expect(commands.requestMode(mode, postID: note(in: index).id), "the mode door answered")
        await wait("pane \(name(index)) in \(mode.rawValue)") { self.commands.activeMode == mode }
        await rest(1.6)
    }

    // MARK: Finding views

    static func views<V: NSView>(_ type: V.Type, in view: NSView) -> [V] {
        var found: [V] = []
        if let match = view as? V { found.append(match) }
        for sub in view.subviews { found += views(type, in: sub) }
        return found
    }

    /// The panes' rectangles, left to right, in the hosting view's space (y down).
    static func paneRects(in hosting: NSView) -> [CGRect] {
        views(PaneFocusCatcherView.self, in: hosting)
            .filter { $0.window != nil }
            .map { $0.convert($0.bounds, to: hosting) }
            .sorted { $0.minX < $1.minX }
    }

    func paneRect(_ index: Int) -> CGRect {
        let rects = Self.paneRects(in: hosting)
        return rects.indices.contains(index) ? rects[index] : .null
    }

    /// The text view in `pane` that holds the WHOLE note: the live editor, or
    /// the read tier's one surface. nil where the pane draws something else.
    static func wholeNoteView(
        in pane: CGRect, of hosting: NSView, note: SplitNote
    ) -> (NSTextView & ProseGutterSurface)? {
        func holds(_ view: NSTextView) -> Bool {
            guard view.window != nil, view.string.utf16.count * 10 >= note.length * 9 else { return false }
            let frame = (view.enclosingScrollView ?? view).convert(
                (view.enclosingScrollView ?? view).bounds, to: hosting)
            return frame.midX > pane.minX && frame.midX < pane.maxX
        }
        if let editor = views(EditorTextView.self, in: hosting).first(where: holds) { return editor }
        return views(PaneTextView.self, in: hosting).first(where: holds)
    }

    func wholeNoteView(in index: Int) -> (NSTextView & ProseGutterSurface)? {
        Self.wholeNoteView(in: paneRect(index), of: hosting, note: note(in: index))
    }

    func editor(in index: Int) -> EditorTextView? { wholeNoteView(in: index) as? EditorTextView }

    // MARK: Reading

    func read(_ index: Int) -> SplitPaneReading {
        Self.read(pane: paneRect(index), of: hosting, note: note(in: index))
    }

    static func read(pane: CGRect, of hosting: NSView, note: SplitNote) -> SplitPaneReading {
        guard let view = wholeNoteView(in: pane, of: hosting, note: note),
              let scroll = view.enclosingScrollView, let document = scroll.documentView
        else { return SplitPaneReading(pane: pane, surface: .other) }
        var reading = SplitPaneReading(
            pane: pane, surface: view is EditorTextView ? .write : .readProse)
        let page = scroll.convert(scroll.bounds, to: hosting)
        reading.pageTop = page.minY - pane.minY
        let firstLineInDocument = view.convert(NSPoint(x: 0, y: view.textContainerOrigin.y), to: document).y
        reading.firstLineTop = reading.pageTop + firstLineInDocument
        reading.columnLeft = view.convert(NSPoint(x: view.proseLeft, y: 0), to: hosting).x - pane.minX
        reading.columnWidth = view.proseRight - view.proseLeft
        reading.selection = view.selectedRange()
        reading.findBarShown = scroll.isFindBarVisible
        reading.line = firstLineOnScreen(of: view, page: page, pane: pane, hosting: hosting, note: note)
        return reading
    }

    /// The first line whose baseline is at or below the page's top edge, in a
    /// paragraph with text — the app's own reading-line rule
    /// (`FragmentLines.readingLineIndex`), read without forcing layout.
    private static func firstLineOnScreen(
        of view: NSTextView, page: CGRect, pane: CGRect, hosting: NSView, note: SplitNote
    ) -> SplitLine? {
        guard let layout = view.textLayoutManager, let content = layout.textContentManager else { return nil }
        let origin = view.textContainerOrigin
        let edge = view.convert(NSPoint(x: page.midX, y: page.minY), from: hosting).y - origin.y
        let start = layout.textLayoutFragment(for: CGPoint(x: 4, y: max(edge + 1, 0)))?.rangeInElement.location
            ?? content.documentRange.location
        var found: SplitLine?
        layout.enumerateTextLayoutFragments(from: start, options: []) { fragment in
            let base = content.offset(from: content.documentRange.location, to: fragment.rangeInElement.location)
            for (i, line) in fragment.textLineFragments.enumerated() where line.characterRange.length > 0 {
                let top = fragment.layoutFragmentFrame.minY + line.typographicBounds.minY
                guard top + line.glyphOrigin.y >= edge else { continue }
                let offset = base + line.characterRange.location
                let y = view.convert(NSPoint(x: 0, y: top + origin.y), to: hosting).y - pane.minY
                found = SplitLine(offset: offset, block: note.block(containing: offset) + 1, lineInBlock: i + 1, y: y)
                return false
            }
            return true
        }
        return found
    }

    /// Her scroll, by the wheel's own amount: the page moved `points` down.
    func scroll(_ index: Int, by points: CGFloat) async {
        guard let scroll = wholeNoteView(in: index)?.enclosingScrollView else {
            Issue.record("pane \(name(index)) has no page to scroll")
            return
        }
        Self.scroll(scroll, by: points)
        await rest(0.5)
    }

    static func scroll(_ scroll: NSScrollView, by points: CGFloat) {
        let clip = scroll.contentView
        clip.scroll(to: NSPoint(x: clip.bounds.minX, y: clip.bounds.minY + points))
        scroll.reflectScrolledClipView(clip)
    }

    /// The tallest scrolling page in a pane — a board's article, whatever the
    /// mode draws it with.
    func mainPage(in index: Int) -> NSScrollView? {
        let pane = paneRect(index)
        return Self.views(NSScrollView.self, in: hosting)
            .filter { scroll in
                let frame = scroll.convert(scroll.bounds, to: hosting)
                return scroll.window != nil && !scroll.isHiddenOrHasHiddenAncestor
                    && frame.midX > pane.minX && frame.midX < pane.maxX && frame.height > 80
            }
            .max { ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0) }
    }

    // MARK: Pictures

    /// The window as it draws, kept with the run's results.
    func picture(_ name: String) {
        guard let rep = Self.bitmap(of: hosting) else { return }
        Self.keep(rep, name)
    }

    static func bitmap(of view: NSView) -> NSBitmapImageRep? {
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    static func keep(_ rep: NSBitmapImageRep, _ name: String) {
        guard let png = rep.representation(using: .png, properties: [:]) else { return }
        Attachment.record(png, named: "\(name).png")
    }
}

// MARK: - The world

@MainActor
enum SplitWorld {
    /// Deterministic prose: paragraphs of one to five sentences, so lines wrap
    /// at both widths and no two blocks read alike. Every fourth paragraph
    /// holds the word the find pins look for.
    static func prose(_ note: String, _ i: Int) -> String {
        let sentences = [
            "\(note)\(i) begins here, in plain words that say what the morning was like before anyone spoke.",
            "The road went down past the mill and the light came up slowly behind the trees on the ridge.",
            "Nobody had asked for the story, and so it was told properly, one small thing after another.",
            "There was a boat at the harbor with its name painted out and a dog asleep on the ropes.",
            "It was not until much later that the letter turned up, folded twice, in the wrong drawer.",
        ]
        let count = 1 + (i * 7) % 5
        let kept = i % 4 == 0 ? count : min(count, 3)
        return sentences.prefix(max(1, kept)).joined(separator: " ")
            + (i % 4 == 0 && kept < 4 ? " The harbor was quiet." : "")
    }

    /// A note of `count` blocks; every ninth carries two more takes when `fanned`.
    static func seed(
        _ session: AppSession, title: String, mark: String, count: Int, fanned: Bool
    ) throws -> SplitNote {
        let post = try session.operations.createPost(title: title)
        var blocks: [String] = []
        for i in 1...count {
            let made = try session.operations.newBlock(
                in: post.id, text: prose(mark, i), registeringUndo: false)
            blocks.append(made.block.id)
            guard fanned, i % 9 == 0 else { continue }
            for take in ["a second try at it", "a third, shorter"] {
                let variant = try session.operations.branchVariant(made.block.id, from: made.variant.id)
                try session.operations.autosave(
                    variant.id, text: "\(mark)\(i), \(take): the harbor again, said another way.", charDelta: 40)
            }
        }
        let slots = try session.database.read { db in try Queries.renderPost(db, containerID: post.id) }
        let index = BlockRangeIndex(slots: slots, tail: nil)
        return SplitNote(
            id: post.id, title: title, blocks: blocks, ranges: index.entryRanges(),
            length: index.documentLength)
    }

    /// The real shell in a real window with two long notes open side by side,
    /// B active (`Open Beside`'s own landing), in one voice.
    static func withSplit(
        _ fit: SplitFit, voice: ThemeVoice = .terminal, blocks: Int = 120, fanned: Bool = false,
        _ body: @MainActor (SplitShell) async throws -> Void
    ) async throws {
        try await withStore(voice: voice) { session in
            let a = try seed(session, title: "The first note", mark: "A", count: blocks, fanned: fanned)
            let b = try seed(session, title: "The second note", mark: "B", count: blocks, fanned: fanned)
            defer { forget([a, b], session) }
            let router = ShellRouter()
            let (window, hosting) = mount(session: session, router: router, size: fit.size)
            defer {
                window.orderOut(nil)
                window.close()
            }
            let shell = SplitShell(
                session: session, router: router, window: window, hosting: hosting, fit: fit, a: a, b: b)
            try await shell.openSplit()
            try await body(shell)
        }
    }

    static func withStore(
        voice: ThemeVoice, _ body: @MainActor (AppSession) async throws -> Void
    ) async throws {
        let db = try AppDatabase.inMemory()
        let typography = EditorTypography.current
        let adopted = EditorTypography.isAdopted
        defer {
            EditorTypography.current = typography
            EditorTypography.isAdopted = adopted
        }
        EditorTypography.current = EditorTypography.resolve(voice: voice, inlineComments: false)
        EditorTypography.isAdopted = false
        try await withDependencies {
            $0.database = db
            // Random ids: the per-note memories are keyed by note id, and two
            // tests' notes must never share a key.
            $0.uuid = UUIDGenerator { UUID() }
            $0.date = .constant(Date(timeIntervalSince1970: 1_782_864_000))
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(SeededGenerator(seed: 1397))
        } operation: { @MainActor in
            let session = AppSession(database: db)
            try session.operations.setThemeVoice(voice)
            try await body(session)
        }
    }

    /// `origin` is the content's bottom left on the screen: `.zero` for every
    /// suite but one that compares pictures (`originClear`).
    static func mount(
        session: AppSession, router: ShellRouter, registry: WindowRegistry = WindowRegistry(),
        size: CGSize, at origin: CGPoint = .zero, catalog: LibraryCatalogModel? = nil
    ) -> (NSWindow, NSView) {
        let window = UnconstrainedWindow(
            contentRect: NSRect(origin: origin, size: size),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: RootView(
            session: session, services: nil, router: router, windows: registry, catalog: catalog))
        hosting.frame = NSRect(origin: .zero, size: size)
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        return (window, hosting)
    }

    /// Where a window of this size stands so that the pointer is not over it: a
    /// page draws what the pointer lights (a block's grip, a button's ground),
    /// and two pictures of it would differ by that. It is `.zero`, where every
    /// other window of these suites stands, when the pointer is clear of it
    /// there; else just past the pointer, on the side with more of the screen,
    /// so about half a screen of it stays in view.
    nonisolated static func originClear(of pointer: CGPoint, size: CGSize, screen: CGRect) -> CGPoint {
        let margin: CGFloat = 8
        let home = CGRect(origin: .zero, size: size).insetBy(dx: -margin, dy: -margin)
        guard home.contains(pointer) else { return .zero }
        return pointer.x < screen.midX
            ? CGPoint(x: (pointer.x + margin).rounded(.up), y: 0)
            : CGPoint(x: (pointer.x - margin - size.width).rounded(.down), y: 0)
    }

    static func forget(_ notes: [SplitNote], _ session: AppSession) {
        for note in notes {
            session.commandRouter.forgetCurrentBlock(for: note.id)
            for key in ["postMode.\(note.id)", ReadModeView.faceKey(note.id)] {
                NoteMemoryDefaults.store.removeObject(forKey: key)
            }
        }
    }

    /// The machine's find pasteboard, put back as found.
    static func keepingTheFindPasteboard(_ body: () async throws -> Void) async rethrows {
        let board = NSPasteboard(name: .find)
        let saved = board.string(forType: .string)
        defer {
            board.clearContents()
            if let saved { board.setString(saved, forType: .string) }
        }
        try await body()
    }
}
