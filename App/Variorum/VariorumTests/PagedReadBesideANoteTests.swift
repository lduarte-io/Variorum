//
//  PagedReadBesideANoteTests.swift
//  VariorumTests
//
//  Read, then `read`, then `pages`, in a note that stands beside another one:
//  the app goes on answering (VX-1435,
//  `notes/plans/fixes/vx-1397-split-holds-still.md`, batch V1435). And the same
//  for a book's Read ▸ Pages, which has the same bar beside the same column.
//
//  The fault is a row that never comes to rest: its side column takes a new
//  width, the page beside it answers with another, and the main thread never
//  comes back. `ColumnTurns` counts the places the column's line is drawn at and
//  stops a row that will not rest, so a case fails by name and the next one runs.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Paged Read beside a second note", .serialized, .leftWindowsLetGo)
struct PagedReadBesideANoteTests {
    /// One try: where she is when she presses, and how her panes stand.
    struct Try: Sendable, CustomTestStringConvertible {
        var voice: ThemeVoice
        var pane = 1
        var blocks = 60
        var keepsWaiting = false
        var fit: SplitFit = .laptop
        /// The first pane's share of the row; nil is the even split.
        var share: Double?
        /// The contents column's remembered width; nil is its first one.
        var column: Double?

        var testDescription: String {
            "\(voice), pane \(pane == 0 ? "A" : "B"), \(blocks) blocks, \(fit)"
                + (share.map { ", divider at \($0)" } ?? "") + (column.map { ", column at \(Int($0))" } ?? "")
                + (keepsWaiting ? ", the other pane waiting" : "")
        }

        static let all: [Try] = [
            Try(voice: .study), Try(voice: .terminal),
            Try(voice: .study, pane: 0), Try(voice: .terminal, pane: 0),
            Try(voice: .study, blocks: 3), Try(voice: .terminal, blocks: 3),
            Try(voice: .study, keepsWaiting: true), Try(voice: .terminal, pane: 0, keepsWaiting: true),
            Try(voice: .study, fit: .large), Try(voice: .terminal, fit: .large),
            // The divider at its floor, then where it gives a large window's pane
            // a laptop pane's width.
            Try(voice: .study, share: 0.85), Try(voice: .terminal, share: 0.85),
            Try(voice: .study, fit: .large, share: 0.77), Try(voice: .terminal, fit: .large, share: 0.76),
            // The column at its least, and dragged wide.
            Try(voice: .study, column: 240), Try(voice: .terminal, column: 240),
            Try(voice: .study, column: 500), Try(voice: .terminal, column: 500),
        ]
    }

    @Test(arguments: Try.all)
    func theThreePressesLeaveTheAppAnswering(_ one: Try) async throws {
        try await inRead(one) { shell, turns in
            try shell.press(segment: 1, ofSwitch: 1, in: one.pane)
            let drawn = await HostedEventWait.until(shell.window, shell.hosting) { !shell.leaves(in: one.pane).isEmpty }
            await turns.settle(shell.window, shell.hosting)
            Self.judge(turns, "note · \(one.testDescription) · pane \(pt(shell.paneRect(one.pane).width))")
            #expect(drawn, "the leaves are drawn")
        }
    }

    /// The contents column folded away before the press, and brought back over
    /// the pages.
    @Test(arguments: [ThemeVoice.study, .terminal])
    func theColumnBroughtBackOverThePagesRests(_ voice: ThemeVoice) async throws {
        let one = Try(voice: voice)
        let shown = "readModeOutlineShown"
        try await inRead(one, settings: [shown: false]) { shell, turns in
            try shell.press(segment: 1, ofSwitch: 1, in: one.pane)
            await turns.settle(shell.window, shell.hosting)
            Self.judge(turns, "note, column folded away · \(voice)")
            let drawn = !shell.leaves(in: one.pane).isEmpty
            #expect(drawn, "the leaves are drawn")
            turns.forget()
            UserDefaults.standard.set(true, forKey: shown)
            await turns.settle(shell.window, shell.hosting)
            Self.judge(turns, "note, column brought back · \(voice)")
        }
    }

    /// A book's pages in a pane of a split, its navigator at its first width and
    /// dragged wider.
    @Test(arguments: [ThemeVoice.study, .terminal], [nil, 250, 300, 360] as [Double?])
    func aBooksPagesLeaveTheAppAnswering(_ voice: ThemeVoice, _ navigator: Double?) async throws {
        let key = BookNavigatorLayout.widthKey
        try await ColumnTurns.counted(key, least: Double(BookNavigatorLayout.minimumWidth), at: navigator) { turns in
            try await SplitWorld.withStore(voice: voice) { session in
                let library = try SplitPaneOverdrawTests.Library(session)
                defer { SplitWorld.forget([library.waiting], session) }
                let model = BookViewModel(session: session, readingID: library.book)
                let structure = BookStructureModel(session: session, readingID: library.book)
                structure.nameModeBeforeTheSeed(.read)
                let share = PaneShare()
                share.width = 519
                let theme = ThemeStore(session: session)
                let window = UnconstrainedWindow(
                    contentRect: NSRect(origin: .zero, size: SplitFit.laptop.size), styleMask: [.titled],
                    backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                let hosting = NSHostingView(rootView: PaneOfThisWidth(share: share) {
                    BookView(session: session, readingID: library.book, model: model, structure: structure)
                }.environment(theme).task { await theme.start() })
                hosting.frame = NSRect(origin: .zero, size: SplitFit.laptop.size)
                window.contentView = hosting
                window.makeKeyAndOrderFront(nil)
                turns.begin(in: window)
                defer { turns.takeDown(window) }
                await turns.settle(window, hosting)

                for width in [CGFloat(519), 560, 600] {
                    structure.readForm = .flow
                    await turns.settle(window, hosting)
                    if let navigator { UserDefaults.standard.set(navigator, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
                    share.width = width
                    await turns.settle(window, hosting)
                    turns.forget()
                    structure.readForm = .pages
                    await turns.settle(window, hosting)
                    Self.judge(turns, "book · \(voice), navigator \(navigator.map { "at \(Int($0))" } ?? "at its first width") · pane \(pt(width))")
                }
            }
        }
    }

    private static func judge(_ turns: ColumnTurns, _ what: String) {
        let endless = turns.endless, said = turns.said
        print("[VX-1435] \(what) · \(said)")
        #expect(!endless, "\(what): the column never came to rest: \(said)")
    }

    // MARK: - The rig

    /// Two notes side by side, one of them in Read's `read`, its second switch on
    /// screen; and the count of the contents column's places from here on.
    private func inRead(
        _ one: Try, settings: [String: Bool] = [:],
        _ body: @MainActor (SplitShell, ColumnTurns) async throws -> Void
    ) async throws {
        try await ColumnTurns.counted(
            ReadModeView.indexColumnWidthKey, least: Double(NoteIndexColumn.minimumWidth), at: one.column, settings: settings
        ) { turns in
            try await SplitWorld.withStore(voice: one.voice) { session in
                let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: one.blocks, fanned: false)
                let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: one.blocks, fanned: false)
                defer { SplitWorld.forget([a, b], session) }
                let router = ShellRouter()
                router.workspace.keepsWaitingSurfaces = one.keepsWaiting
                let (window, hosting) = SplitWorld.mount(session: session, router: router, size: one.fit.size)
                let shell = SplitShell(
                    session: session, router: router, window: window, hosting: hosting, fit: one.fit, a: a, b: b)
                turns.begin(in: window)
                defer { turns.takeDown(window) }
                try await shell.openSplit()
                if let share = one.share {
                    router.workspace.setSplitFraction(at: 0, to: share)
                    await shell.rest(0.5)
                }
                if one.pane == 0 { await shell.activate(0) }
                await shell.setMode(.read, in: one.pane)
                try shell.press(segment: 1, ofSwitch: 0, in: one.pane)
                try #require(await shell.wait("the page, with its own switch") {
                    shell.segmented(in: one.pane).count == 2
                })
                turns.forget()
                try await body(shell, turns)
            }
        }
    }
}
