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
//  comes back. No test can report that by itself, so `ColumnTurns` counts the
//  places the column's line is drawn at. Past a limit it writes the column's
//  least width, at which the row rests, and the case fails by name with the host
//  still answering. Should a main thread stop for any other reason, the host
//  ends itself after a few seconds.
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
            let drawn = await HostedEventWait.until(shell.window, shell.hosting) {
                turns.answered()
                return !shell.leaves(in: one.pane).isEmpty
            }
            await turns.settle(shell.window, shell.hosting)
            print("[VX-1435] note · \(one.testDescription) · pane \(pt(shell.paneRect(one.pane).width)) · \(turns)")
            #expect(drawn, "the leaves are drawn")
            #expect(!turns.endless, "the column never came to rest: \(turns)")
        }
    }

    /// The contents column folded away before the press, and brought back over
    /// the pages.
    @Test(arguments: [ThemeVoice.study, .terminal])
    func theColumnBroughtBackOverThePagesRests(_ voice: ThemeVoice) async throws {
        let one = Try(voice: voice)
        let shown = "readModeOutlineShown"
        try await Self.keeping(shown) {
            UserDefaults.standard.set(false, forKey: shown)
            try await inRead(one) { shell, turns in
                try shell.press(segment: 1, ofSwitch: 1, in: one.pane)
                await turns.settle(shell.window, shell.hosting)
                print("[VX-1435] note, column folded away · \(voice) · \(turns)")
                #expect(!turns.endless && !shell.leaves(in: one.pane).isEmpty, "folded away: \(turns)")
                turns.forget()
                UserDefaults.standard.set(true, forKey: shown)
                await turns.settle(shell.window, shell.hosting)
                print("[VX-1435] note, column brought back · \(voice) · \(turns)")
                #expect(!turns.endless, "brought back: \(turns)")
            }
        }
    }

    /// A book's pages in a pane of a split, its navigator at its first width and
    /// dragged wider.
    @Test(arguments: [ThemeVoice.study, .terminal], [nil, 250, 300, 360] as [Double?])
    func aBooksPagesLeaveTheAppAnswering(_ voice: ThemeVoice, _ navigator: Double?) async throws {
        let key = BookNavigatorLayout.widthKey
        try await Self.keeping(key) {
            if let navigator { UserDefaults.standard.set(navigator, forKey: key) }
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
                defer { window.orderOut(nil); window.close() }
                for _ in 1...30 { await HostedEventWait.turn(window, hosting) }

                let turns = ColumnTurns(key, least: 190)
                defer { turns.stop() }
                for width in [CGFloat(519), 560, 600] {
                    structure.readForm = .flow
                    if navigator == nil { UserDefaults.standard.removeObject(forKey: key) } else { UserDefaults.standard.set(navigator, forKey: key) }
                    share.width = width
                    await turns.settle(window, hosting)
                    turns.forget()
                    structure.readForm = .pages
                    await turns.settle(window, hosting)
                    print("[VX-1435] book · \(voice), navigator \(navigator.map { "at \(Int($0))" } ?? "at its first width") · pane \(pt(width)) · \(turns)")
                    #expect(!turns.endless, "pane \(pt(width)): the navigator never came to rest: \(turns)")
                }
            }
        }
    }

    // MARK: - The rig

    /// Two notes side by side, one of them in Read's `read`, its second switch on
    /// screen; and the count of the contents column's places from here on.
    private func inRead(_ one: Try, _ body: @MainActor (SplitShell, ColumnTurns) async throws -> Void) async throws {
        let key = ReadModeView.indexColumnWidthKey
        try await Self.keeping(key) {
            if let column = one.column { UserDefaults.standard.set(column, forKey: key) }
            try await SplitWorld.withStore(voice: one.voice) { session in
                let a = try SplitWorld.seed(session, title: "The first note", mark: "A", count: one.blocks, fanned: false)
                let b = try SplitWorld.seed(session, title: "The second note", mark: "B", count: one.blocks, fanned: false)
                defer { SplitWorld.forget([a, b], session) }
                let router = ShellRouter()
                router.workspace.keepsWaitingSurfaces = one.keepsWaiting
                let (window, hosting) = SplitWorld.mount(session: session, router: router, size: one.fit.size)
                defer { window.orderOut(nil); window.close() }
                let shell = SplitShell(
                    session: session, router: router, window: window, hosting: hosting, fit: one.fit, a: a, b: b)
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
                let turns = ColumnTurns(key, least: 240)
                defer { turns.stop() }
                try await body(shell, turns)
            }
        }
    }

    /// A remembered setting of the app's, taken away for the test and put back.
    private static func keeping(_ key: String, _ body: @MainActor () async throws -> Void) async throws {
        let kept = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
        defer {
            if let kept { UserDefaults.standard.set(kept, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
        try await body()
    }
}

/// The places a side column's line is drawn at, counted where they are drawn.
@MainActor
final class ColumnTurns: CustomStringConvertible {
    /// A row that rests needs a few dozen at the most: a column that grows a
    /// point at a time grows a hundred.
    static let limit = 400
    private(set) var places: [CGFloat] = []
    private(set) var endless = false
    private let key: String
    private let least: Double
    private let silence = SilenceEndsTheHost(after: 5)

    /// Hears every column remembered under `key`; `least` is the width that lets
    /// an endless one rest.
    init(_ key: String, least: Double) {
        self.key = key
        self.least = least
        SeamGeometry.onLine = { [weak self] seam, frame in
            guard let self, seam.hasPrefix(self.key + "|"), self.places.last != frame.minX else { return }
            self.places.append(frame.minX)
            guard self.places.count >= Self.limit, !self.endless else { return }
            self.endless = true
            UserDefaults.standard.set(self.least, forKey: self.key)
        }
    }

    func answered() { silence.heard() }
    func forget() { places = []; endless = false }
    func stop() {
        SeamGeometry.onLine = nil
        silence.stop()
    }

    /// Turns enough for a press to land and a row to rest.
    func settle(_ window: NSWindow, _ hosting: NSView) async {
        for _ in 1...30 {
            await HostedEventWait.turn(window, hosting)
            answered()
        }
    }

    nonisolated var description: String {
        MainActor.assumeIsolated {
            guard endless else { return "\(places.count) places: \(places.prefix(24).map(pt).joined(separator: " "))" }
            let round = places.prefix(Self.limit).suffix(200)
            return "NEVER RESTS (\(Self.limit) places and stopped): \(places.prefix(24).map(pt).joined(separator: " ")) … "
                + "\(Set(round).count) places come round: \(Set(round).sorted().map(pt).joined(separator: " "))"
        }
    }
}

/// Hears the main thread, from another one. Silent for `seconds`, the main
/// thread is gone for good and so is the test host: it ends itself, which fails
/// the case by name and frees the machine.
private final class SilenceEndsTheHost: @unchecked Sendable {
    private let lock = NSLock()
    private var last = Date()
    private var stopped = false

    init(after seconds: TimeInterval) {
        Thread.detachNewThread { [weak self] in
            while let silent = self?.silence {
                if silent > seconds {
                    print("[VX-1435] the main thread has not answered for \(Int(seconds)) s: this test host ends itself")
                    fflush(stdout)
                    _exit(86)
                }
                Thread.sleep(forTimeInterval: 0.1)
            }
        }
    }

    /// nil once nobody is listening any more.
    private var silence: TimeInterval? {
        lock.lock()
        defer { lock.unlock() }
        return stopped ? nil : Date().timeIntervalSince(last)
    }

    func heard() { lock.lock(); last = Date(); lock.unlock() }
    func stop() { lock.lock(); stopped = true; lock.unlock() }
}
