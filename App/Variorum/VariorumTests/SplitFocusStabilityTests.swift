//
//  SplitFocusStabilityTests.swift
//  VariorumTests
//
//  VX-1397 / VX-582 — TWO NOTES SIDE BY SIDE HOLD STILL. The pins state what
//  is wanted, never how it is built: making the other pane active changes
//  nothing about where either pane's words stand, and coming back to a pane
//  finds the selection, Find and text undo it was left with. Each failure
//  message carries the measured numbers.
//
//  Every pin mounts the real shell with two long notes side by side and makes
//  the panes active in turn, A → B → A, five times, at two window sizes
//  (`SplitFit`), reading BOTH panes after every switch (`SplitShellHarness`).
//
//  THE ORACLE for the geometry pins is a subtraction of two readings of one
//  pane: what it showed before the first switch, and what it shows after each.
//  Nothing in them knows which surface a pane mounts or what a header is made
//  of, so they hold for any way of building it.
//
//  `SplitFocusMeasurements` below asserts nothing: it prints the readings the
//  record's tables are made of.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("Two notes side by side hold still when the active side changes (VX-582)", .serialized, .leftWindowsLetGo)
struct SplitFocusStabilityTests {
    /// How far a line may stand from where it stood and still be "as it was".
    private static let tolerance: CGFloat = 1
    private static let roundTrips = 5

    /// Five round trips from B active, `read` after every switch. The label
    /// says which pane was just made active.
    private func roundTrips(
        _ shell: SplitShell, _ read: (_ label: String, _ active: Int) -> Void
    ) async {
        for trip in 1...Self.roundTrips {
            await shell.activate(0)
            read("\(trip): A active", 0)
            await shell.activate(1)
            read("\(trip): B active", 1)
        }
    }

    // MARK: - 1. The header

    /// Where the words start, from the pane's top, is the same whichever pane
    /// is active.
    @Test(arguments: SplitFit.allCases)
    func theHeaderKeepsItsHeight(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            let before = [shell.read(0), shell.read(1)]
            var seen: [[String]] = [[pt(before[0].firstLineTop)], [pt(before[1].firstLineTop)]]
            var worst: [CGFloat] = [0, 0]
            await roundTrips(shell) { _, _ in
                for i in 0...1 {
                    let now = shell.read(i)
                    seen[i].append(pt(now.firstLineTop))
                    worst[i] = max(worst[i], abs(now.firstLineTop - before[i].firstLineTop))
                }
            }
            for i in 0...1 {
                #expect(worst[i] <= Self.tolerance,
                        "\(fit): pane \(shell.name(i))'s first line of prose moved by up to \(pt(worst[i])) pt as the active side changed. From the pane's top, per switch: \(seen[i].joined(separator: " → "))")
            }
        }
    }

    // MARK: - 2. The first visible line

    /// The line at the top of each pane's page is the same line, at the same
    /// height, after every switch.
    @Test(arguments: SplitFit.allCases)
    func theFirstVisibleLineStaysWhereItIs(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            // Both notes read some way in: B while it is active, then A.
            await shell.scroll(1, by: 1_507)
            await shell.activate(0)
            await shell.scroll(0, by: 2_113)
            if let page = shell.wholeNoteView(in: 1)?.enclosingScrollView, page.contentView.bounds.minY < 100 {
                await shell.scroll(1, by: 1_507)
            }
            let before = [shell.read(0), shell.read(1)]
            for i in 0...1 {
                #expect((before[i].line?.block ?? 0) > 5, "the instrument scrolled pane \(shell.name(i)): \(String(describing: before[i].line))")
            }
            var story: [[String]] = [[], []]
            var held = [true, true]
            for trip in 1...Self.roundTrips {
                for active in [1, 0] {
                    await shell.activate(active)
                    for i in 0...1 {
                        let was = before[i].line, now = shell.read(i).line
                        let same = was != nil && now?.offset == was?.offset
                            && abs((now?.y ?? .infinity) - (was?.y ?? 0)) <= Self.tolerance
                        if !same { held[i] = false }
                        story[i].append("trip \(trip), \(shell.name(active)) active: \(now?.description ?? "no line read")")
                    }
                }
            }
            for i in 0...1 {
                #expect(held[i],
                        "\(fit): pane \(shell.name(i)) was reading \(before[i].line?.description ?? "-"). After each switch: \(story[i].joined(separator: " | "))")
            }
        }
    }

    /// The place she scrolls the OTHER pane to is the place it has when it
    /// becomes the active one: she reads one note while writing in the other,
    /// then goes to it.
    @Test(arguments: SplitFit.allCases)
    func thePlaceSheScrolledTheWaitingPaneToIsWhereItOpens(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.activate(0)
            await shell.scroll(1, by: 1_811)
            let waiting = shell.read(1)
            #expect((waiting.line?.block ?? 0) > 5, "the instrument scrolled the waiting pane: \(String(describing: waiting.line))")
            await shell.activate(1)
            let active = shell.read(1)
            #expect(active.line?.offset == waiting.line?.offset
                        && abs((active.line?.y ?? .infinity) - (waiting.line?.y ?? 0)) <= Self.tolerance,
                    "\(fit): waiting, pane B showed \(waiting.line?.description ?? "-"); made active, it shows \(active.line?.description ?? "-")")
        }
    }

    /// Each pane's column keeps its left edge and its measure, so its lines
    /// break where they broke.
    @Test(arguments: SplitFit.allCases)
    func theProseColumnKeepsItsEdgeAndItsMeasure(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            let before = [shell.read(0), shell.read(1)]
            @MainActor func say(_ r: SplitPaneReading) -> String { "\(pt(r.columnLeft)) + \(pt(r.columnWidth))" }
            var seen = [[say(before[0])], [say(before[1])]]
            var worst: [CGFloat] = [0, 0]
            await roundTrips(shell) { _, _ in
                for i in 0...1 {
                    let now = shell.read(i)
                    seen[i].append(say(now))
                    worst[i] = max(worst[i], abs(now.columnLeft - before[i].columnLeft),
                                   abs(now.columnWidth - before[i].columnWidth))
                }
            }
            for i in 0...1 {
                #expect(worst[i] <= Self.tolerance,
                        "\(fit): pane \(shell.name(i))'s column moved by up to \(pt(worst[i])) pt. Left edge + measure, per switch: \(seen[i].joined(separator: " → "))")
            }
        }
    }

    // MARK: - 3. The selection

    /// Words selected in a pane are still selected when she comes back to it,
    /// each pane keeping its own.
    @Test(arguments: SplitFit.allCases)
    func theSelectionIsThereWhenSheComesBack(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            @MainActor func select(_ i: Int, _ offsetInBlock: Int, _ length: Int) throws -> NSRange {
                let editor = try #require(shell.editor(in: i), "pane \(shell.name(i)) is live")
                let block = try #require(shell.read(i).line?.block)
                let range = NSRange(
                    location: shell.note(in: i).ranges[block].location + offsetInBlock, length: length)
                editor.setSelectedRange(range)
                return range
            }
            let inB = try select(1, 9, 31)
            await shell.activate(0)
            let inA = try select(0, 4, 24)
            var story: [String] = []
            for _ in 1...Self.roundTrips {
                await shell.activate(1)
                story.append("B \(shell.read(1).selection)")
                await shell.activate(0)
                story.append("A \(shell.read(0).selection)")
            }
            #expect(story.allSatisfy { $0 == "A \(inA)" || $0 == "B \(inB)" },
                    "\(fit): she had selected \(inA) in A and \(inB) in B. Coming back to each: \(story.joined(separator: " | "))")
        }
    }

    // MARK: - 4. Find

    /// The find bar is up, on the match she had stepped to, when she comes back.
    @Test(arguments: SplitFit.allCases)
    func findIsThereWhenSheComesBack(_ fit: SplitFit) async throws {
        try await SplitWorld.keepingTheFindPasteboard {
            try await SplitWorld.withSplit(fit) { shell in
                await shell.activate(0)
                let board = NSPasteboard(name: .find)
                board.clearContents()
                board.setString("harbor", forType: .string)
                // The find bar's own acts, asked of A's text view as Write's
                // find door asks them (`EditorViewModel.performFind`).
                let editor = try #require(shell.editor(in: 0))
                @MainActor func find(_ action: NSTextFinder.Action) async {
                    let item = NSMenuItem()
                    item.tag = action.rawValue
                    editor.performTextFinderAction(item)
                    await shell.rest(0.25)
                }
                await find(.showFindInterface)
                for _ in 1...3 { await find(.nextMatch) }
                @MainActor func say() -> String {
                    let r = shell.read(0)
                    let match = FindReadout.ranges(
                        of: .init(text: board.string(forType: .string) ?? "", options: TakesFindPlan.compareOptions),
                        in: shell.wholeNoteView(in: 0)?.string ?? "")
                    let place = match.firstIndex(of: r.selection).map { "match \($0 + 1) of \(match.count)" } ?? "no match"
                    return "bar \(r.findBarShown ? "up" : "gone"), on \(place)"
                }
                let before = say()
                #expect(before.hasPrefix("bar up, on match"), "the instrument put Find on a match: \(before)")
                await shell.activate(1)
                await shell.activate(0)
                let after = say()
                #expect(after == before, "\(fit): she left A with Find: \(before). Coming back: \(after)")
            }
        }
    }

    // MARK: - 5. Text undo

    /// ⌘Z still takes out what she typed before she looked at the other note.
    @Test(arguments: SplitFit.allCases)
    func commandZStillTakesOutWhatSheTypedBeforeSheLeft(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.activate(0)
            let editor = try #require(shell.editor(in: 0))
            let original = editor.string
            let at = shell.a.ranges[2].location + 6
            editor.setSelectedRange(NSRange(location: at, length: 0))
            editor.insertText("zebra ", replacementRange: editor.selectedRange())
            #expect(editor.string != original && editor.undoManager?.canUndo == true,
                    "the instrument typed, and ⌘Z would take it out before she leaves")
            await shell.rest(0.4)
            await shell.activate(1)
            await shell.activate(0)
            let back = try #require(shell.editor(in: 0), "A is live again")
            #expect(back.string != original, "the typed words were kept")
            let canUndo = back.undoManager?.canUndo ?? false
            back.undoManager?.undo()
            #expect(back.string == original,
                    "\(fit): back in A, ⌘Z had \(canUndo ? "something" : "nothing") to undo and left \"\((back.string as NSString).substring(with: NSRange(location: max(0, at - 6), length: 24)))\"")
        }
    }
}

// MARK: - The mode

/// A pane keeps its mode and its page too. A type of its own because these ask
/// the app's mode door, where the pins above ask only the panes. The pane under
/// test is B, the one `Open Beside` made last: the mode door answers for it
/// whether one pane is mounted or both are.
@MainActor
@Suite("A pane keeps its mode and its page while the other is active (VX-582)", .serialized, .leftWindowsLetGo)
struct SplitModeStabilityTests {
    private static let tolerance: CGFloat = 1
    private static let pane = 1

    /// Pane B in `mode`, scrolled well into its page, and what it shows.
    private func leaveScrolled(
        _ shell: SplitShell, in mode: PostMode, _ how: SplitShell.HerScroll = .jump
    ) async throws -> Page {
        if mode != .write { await shell.setMode(mode, in: Self.pane) }
        let page = try #require(shell.mainPage(in: Self.pane), "the mode's page scrolls")
        let range = max(0, (page.documentView?.frame.height ?? 0) - page.contentView.bounds.height)
        await shell.scroll(page, by: (min(range * 0.4, 2_400)).rounded(), how)
        await shell.rest(1.2)
        let shown = Page(shell, Self.pane)
        #expect(shown.offset > 100, "the instrument scrolled \(mode.rawValue): \(shown)")
        return shown
    }

    /// A pane left in a mode comes back in it, on the page it was left on.
    @Test(arguments: SplitFit.allCases, [PostMode.write, .takes, .read, .lenses, .compare, .blocks])
    func aPaneComesBackInItsModeOnItsPage(_ fit: SplitFit, _ mode: PostMode) async throws {
        try await comesBack(fit, mode, after: .steps) { left, back in
            #expect(back.stands(where: left, within: Self.tolerance),
                    "\(fit), \(mode.rawValue): left at \(left); came back at \(back)")
        }
    }

    /// The same, after one jump far into a Compare whose columns are narrow: it
    /// lands among rows that were never drawn.
    @Test func aCompareSheJumpedFarIntoComesBackOnItsPage() async throws {
        try await comesBack(.laptop, .compare, after: .jump) { left, back in
            #expect(back.stands(where: left, within: Self.tolerance),
                    "laptop, Compare, after a jump: left at \(left); came back at \(back)")
        }
    }

    private func comesBack(
        _ fit: SplitFit, _ mode: PostMode, after how: SplitShell.HerScroll,
        _ judge: @MainActor (_ left: Page, _ back: Page) -> Void
    ) async throws {
        try await SplitWorld.withSplit(fit, fanned: true) { shell in
            let left = try await leaveScrolled(shell, in: mode, how)
            if how == .jump { shell.sayTopPane(in: Self.pane, beside: left, "\(fit), \(mode.rawValue), jumped while active") }
            await shell.activate(0)
            await shell.activate(Self.pane)
            await shell.rest(1)
            let back = Page(shell, Self.pane)
            #expect(shell.commands.activeMode == mode,
                    "\(fit): the pane was left in \(mode.rawValue) and came back in \(shell.commands.activeMode?.rawValue ?? "nothing")")
            judge(left, back)
        }
    }

    /// **A WAITING pane shows its own mode's page, where she left it** (the
    /// requirement Q-5): the page is the same rectangle of the pane, as long as
    /// it was, in the same column, at the same place. Geometry only, never which
    /// view draws it, so a perfect double of the mode would pass; the length is
    /// what tells one mode's page from another's where neither draws its words
    /// in text views. What marks the pane as not the active one is a colour's
    /// business and is not read here.
    @Test(arguments: SplitFit.allCases, [PostMode.write, .takes, .read, .lenses, .compare, .blocks])
    func aWaitingPaneShowsItsOwnModeWhereSheLeftIt(_ fit: SplitFit, _ mode: PostMode) async throws {
        try await SplitWorld.withSplit(fit, fanned: true) { shell in
            let active = try await leaveScrolled(shell, in: mode)
            await shell.activate(0)
            await shell.rest(0.6)
            let waiting = Page(shell, Self.pane)
            print("[VX-1397] waiting \(mode.rawValue) \(fit) · active: \(active) · waiting: \(waiting)")
            #expect(waiting.fills(sameRectangleAs: active, within: Self.tolerance),
                    "\(fit), \(mode.rawValue): active, its page filled \(active.rectangle); waiting, \(waiting.rectangle)")
            #expect(abs(waiting.height - active.height) <= active.height / 20,
                    "\(fit), \(mode.rawValue): active, its page was \(pt(active.height)) pt long; waiting, \(pt(waiting.height))")
            #expect(waiting.stands(where: active, within: Self.tolerance),
                    "\(fit), \(mode.rawValue): active, it stood at \(active); waiting, at \(waiting)")
        }
    }

    /// Where a mode's page stands in its pane. The place is read off what she
    /// sees, never off the scroll offset where something better exists: the
    /// first line of prose on screen where one text view holds the whole note
    /// (Write), the topmost text pane where the mode draws its words in panes
    /// (Takes, Lenses, Compare) — of those nothing hides: a lazy column leaves
    /// the panes of rows it has taken off the page in the view tree, hidden,
    /// where they last stood. TextKit and a lazy column both re-estimate the
    /// text above the page, so an offset can move with the page standing still.
    /// Read and Blocks draw their words in neither, and there the offset is all
    /// this can read.
    struct Page: CustomStringConvertible {
        var offset: CGFloat = .nan
        var height: CGFloat = .nan
        /// The page's frame, from the pane's top left.
        var frame: CGRect = .null
        var line: SplitLine?
        var top: (name: String, y: CGFloat, x: CGFloat, width: CGFloat)?

        @MainActor init(_ shell: SplitShell, _ index: Int) {
            guard let page = shell.mainPage(in: index) else { return }
            let pane = shell.paneRect(index)
            offset = page.contentView.bounds.minY
            height = page.documentView?.frame.height ?? .nan
            let shown = page.convert(page.bounds, to: shell.hosting)
            frame = shown.offsetBy(dx: -pane.minX, dy: -pane.minY)
            let whole = shell.read(index)
            if whole.surface != .other {
                line = whole.line
                top = (name: "the note's own column", y: 0, x: whole.columnLeft, width: whole.columnWidth)
                return
            }
            top = SplitShell.views(PaneTextView.self, in: page)
                .compactMap { view -> (name: String, y: CGFloat, x: CGFloat, width: CGFloat)? in
                    let r = view.convert(view.bounds, to: shell.hosting)
                    guard view.window != nil, !view.isHiddenOrHasHiddenAncestor,
                          r.maxY > shown.minY + 1, r.minY < shown.maxY, !view.string.isEmpty
                    else { return nil }
                    return (name: String(view.string.prefix(24)), y: r.minY - pane.minY,
                            x: r.minX - pane.minX, width: r.width)
                }
                .min { ($0.y, $0.x) < ($1.y, $1.x) }
        }

        /// The same thing at the top of the page, at the same height in the pane.
        func stands(where other: Page, within tolerance: CGFloat) -> Bool {
            if line != nil || other.line != nil {
                guard let line, let theirs = other.line else { return false }
                return line.offset == theirs.offset && abs(line.y - theirs.y) <= tolerance
            }
            if top != nil || other.top != nil {
                guard let top, let theirs = other.top else { return false }
                return top.name == theirs.name && abs(top.y - theirs.y) <= tolerance
            }
            return abs(offset - other.offset) <= tolerance
        }

        /// The same rectangle of the pane, and the words in the same column.
        func fills(sameRectangleAs other: Page, within tolerance: CGFloat) -> Bool {
            func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) <= tolerance }
            guard near(frame.minX, other.frame.minX), near(frame.minY, other.frame.minY),
                  near(frame.width, other.frame.width), near(frame.height, other.frame.height)
            else { return false }
            guard let top, let theirs = other.top else { return top == nil && other.top == nil }
            return near(top.x, theirs.x) && near(top.width, theirs.width)
        }

        var rectangle: String {
            "\(pt(frame.width)) x \(pt(frame.height)) at \(pt(frame.minX)), \(pt(frame.minY))"
                + (top.map { ", words from \(pt($0.x)) for \(pt($0.width))" } ?? "")
        }

        var description: String {
            "offset \(pt(offset)) of \(pt(height))" + (line.map { ", \($0)" } ?? "")
                + (line == nil ? top.map { ", top pane \"\($0.name)\" at \(pt($0.y))" } ?? "" : "")
        }
    }
}

// MARK: - The measurements (asserts nothing about the split)

/// The readings the record's tables are made of, printed with the prefix
/// `[VX-1397]`. A measurement fails only when the instrument could not read.
@MainActor
@Suite("What a change of the active side does today, measured (VX-1397)", .serialized, .leftWindowsLetGo)
struct SplitFocusMeasurements {
    private func say(_ words: String) { print("[VX-1397] \(words)") }

    private func row(_ r: SplitPaneReading) -> String {
        "\(r.surface.rawValue) · page top \(pt(r.pageTop)) · first line \(pt(r.firstLineTop)) · column \(pt(r.columnLeft)) + \(pt(r.columnWidth)) · \(r.line?.description ?? "no line") · selection \(r.selection) · find \(r.findBarShown ? "up" : "no")"
    }

    /// Header, column and first visible line per switch, both voices, both sizes.
    @Test(arguments: SplitFit.allCases, [ThemeVoice.terminal, .study])
    func geometryPerSwitch(_ fit: SplitFit, _ voice: ThemeVoice) async throws {
        try await SplitWorld.withSplit(fit, voice: voice) { shell in
            let tag = "geometry \(fit) \(voice.rawValue)"
            say("\(tag) · window \(fit.size) · panes \(shell.paneRect(0)) \(shell.paneRect(1))")
            await shell.scroll(1, by: 1_507)
            say("\(tag) · B active, B scrolled 1507 · A \(row(shell.read(0)))")
            say("\(tag) · B active, B scrolled 1507 · B \(row(shell.read(1)))")
            shell.picture("\(fit)-\(voice.rawValue)-1-B-active")
            for trip in 1...5 {
                await shell.activate(0)
                if trip == 1 { await shell.scroll(0, by: 2_113) }
                say("\(tag) · trip \(trip), A active · A \(row(shell.read(0)))")
                say("\(tag) · trip \(trip), A active · B \(row(shell.read(1)))")
                if trip == 1 { shell.picture("\(fit)-\(voice.rawValue)-2-A-active") }
                await shell.activate(1)
                say("\(tag) · trip \(trip), B active · A \(row(shell.read(0)))")
                say("\(tag) · trip \(trip), B active · B \(row(shell.read(1)))")
                if trip == 1 { shell.picture("\(fit)-\(voice.rawValue)-3-B-active-again") }
            }
        }
    }

    /// With the divider at its floor, each pane in turn: about 154 pt of a
    /// laptop window's row.
    @Test(arguments: [0.15, 0.85])
    func atTheDividersFloor(_ fraction: Double) async throws {
        try await SplitWorld.withSplit(.laptop) { shell in
            shell.router.workspace.setSplitFraction(at: 0, to: fraction)
            await shell.rest(0.8)
            let tag = "floor \(fraction)"
            for active in [1, 0, 1] {
                await shell.activate(active)
                for i in 0...1 {
                    say("\(tag) · \(shell.name(active)) active · pane \(shell.name(i)) \(shell.paneRect(i)) · \(row(shell.read(i)))")
                }
            }
            shell.picture("laptop-floor-\(fraction)")
        }
    }

    /// What pane A draws while B is active, for each mode A was left in.
    @Test(arguments: SplitFit.allCases, [PostMode.write, .takes, .read, .lenses, .compare, .blocks])
    func theWaitingPanesFace(_ fit: SplitFit, _ mode: PostMode) async throws {
        try await SplitWorld.withSplit(fit, fanned: true) { shell in
            await shell.activate(0)
            if mode != .write { await shell.setMode(mode, in: 0) }
            if let page = shell.mainPage(in: 0) { SplitShell.scroll(page, by: 900) }
            await shell.rest(1)
            @MainActor func face() -> String {
                let pane = shell.paneRect(0)
                @MainActor func count<V: NSView>(_ type: V.Type) -> Int {
                    SplitShell.views(type, in: shell.hosting).filter {
                        let r = $0.convert($0.bounds, to: shell.hosting)
                        return $0.window != nil && r.midX > pane.minX && r.midX < pane.maxX
                    }.count
                }
                let page = SplitModeStabilityTests.Page(shell, 0)
                return "whole-note view: \(shell.read(0).surface.rawValue) · editors \(count(EditorTextView.self)) · text panes \(count(PaneTextView.self)) · page \(page)"
            }
            say("mode \(mode.rawValue) \(fit) · active: \(face())")
            shell.picture("\(fit)-mode-\(mode.rawValue)-1-active")
            await shell.activate(1)
            let line = WorkspaceNaming.paneLine(
                shell.router.workspace.label(for: .post(shell.a.id)),
                mode: PostDetailView.rememberedMode(postID: shell.a.id))
            say("mode \(mode.rawValue) \(fit) · waiting: \(face()) · takes projection: \(ReadTakesView.holdsTakes(postID: shell.a.id, defaults: NoteMemoryDefaults.store)) · its line says \"\(line)\"")
            shell.picture("\(fit)-mode-\(mode.rawValue)-2-waiting")
            await shell.activate(0)
            say("mode \(mode.rawValue) \(fit) · back: mode \(shell.commands.activeMode?.rawValue ?? "-") · \(face())")
        }
    }

    /// A side panel open in the active pane (the tray, whose column the scraps,
    /// references, versions and book panels share), across a switch and back.
    @Test(arguments: SplitFit.allCases)
    func aSidePanelAcrossASwitch(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.activate(0)
            await shell.scroll(0, by: 2_113)
            @MainActor func say2(_ when: String) {
                for i in 0...1 { say("panel \(fit) · \(when) · pane \(shell.name(i)) \(shell.paneRect(i)) · \(row(shell.read(i)))") }
                say("panel \(fit) · \(when) · panel \(String(describing: PostDetailOracle.inspectorPanel)) · its divider \(String(describing: PostDetailOracle.sideColumnDividerFrame))")
            }
            say2("no panel")
            #expect(shell.commands.requestNoteTray(TrayRequest(postID: shell.a.id)))
            await shell.rest(1.2)
            say2("tray open in A")
            shell.picture("\(fit)-panel-1-open")
            await shell.activate(1)
            say2("B active")
            shell.picture("\(fit)-panel-2-B-active")
            await shell.activate(0)
            say2("A active again")
        }
    }

    /// A click on a word in the waiting pane: where the caret and the page are
    /// once the pane is the active one.
    @Test(arguments: SplitFit.allCases)
    func aClickOnAWordInTheWaitingPane(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.activate(0)
            await shell.scroll(1, by: 1_811)
            let waiting = shell.read(1)
            let line = try #require(waiting.line, "the waiting pane shows a line")
            let clicked = line.offset + 10
            guard let words = shell.wholeNoteView(in: 1) as? PaneTextView else {
                say("click \(fit) · the waiting pane has no read surface to click")
                return
            }
            words.plainClick(at: clicked)
            await shell.arrive(1)
            say("click \(fit) · waiting pane at \(line), clicked offset \(clicked) · now caret \(shell.read(1).selection), page at \(shell.read(1).line?.description ?? "-")")
        }
    }

    /// The same readings when the other WINDOW becomes the key one: one pane
    /// each, two notes.
    @Test(arguments: SplitFit.allCases)
    func theOtherWindowBecomingKey(_ fit: SplitFit) async throws {
        try await SplitWorld.withStore(voice: .terminal) { session in
            let notes = [
                try SplitWorld.seed(session, title: "The first note", mark: "A", count: 120, fanned: false),
                try SplitWorld.seed(session, title: "The second note", mark: "B", count: 120, fanned: false),
            ]
            defer { SplitWorld.forget(notes, session) }
            let registry = WindowRegistry()
            let routers = [ShellRouter(), ShellRouter()]
            let mounts = routers.map {
                SplitWorld.mount(session: session, router: $0, registry: registry, size: fit.size)
            }
            defer { for (window, _) in mounts { window.orderOut(nil); window.close() } }
            @MainActor func rest(_ seconds: TimeInterval) async {
                let deadline = Date().addingTimeInterval(seconds)
                repeat { for (window, hosting) in mounts { await HostedEventWait.turn(window, hosting) } }
                    while Date() < deadline
            }
            @MainActor func read(_ i: Int) -> SplitPaneReading {
                let hosting = mounts[i].1
                return SplitShell.read(
                    pane: SplitShell.paneRects(in: hosting).first ?? .null, of: hosting, note: notes[i])
            }
            await rest(1)
            for i in 0...1 { routers[i].pendingSelection = .post(notes[i].id) }
            await rest(2)
            @MainActor func page(_ i: Int) -> NSScrollView? {
                let hosting = mounts[i].1
                return SplitShell.wholeNoteView(
                    in: SplitShell.paneRects(in: hosting).first ?? .null, of: hosting, note: notes[i])?
                    .enclosingScrollView
            }
            if let first = page(0) { SplitShell.scroll(first, by: 2_113) }
            await rest(0.8)
            @MainActor func tell(_ when: String) {
                for i in 0...1 { say("windows \(fit) · \(when) · window \(i + 1): \(row(read(i)))") }
            }
            tell("window 1 key")
            for (when, i) in [("window 2 key", 1), ("window 1 key again", 0), ("window 2 key again", 1)] {
                NotificationCenter.default.post(
                    name: NSWindow.didBecomeKeyNotification, object: mounts[i].0)
                await rest(1.6)
                tell(when)
            }
        }
    }
}

/// The switch between its two settled pages, and what it costs.
@MainActor
@Suite("The switch itself, measured (VX-1397)", .serialized, .leftWindowsLetGo)
struct SplitSwitchMeasurements {
    private func say(_ words: String) { print("[VX-1397] \(words)") }

    /// What both panes show between the switch and the settled page: every
    /// distinct state a turn could see, with its time.
    @Test(arguments: SplitFit.allCases)
    func theSwitchItself(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.scroll(1, by: 1_507)
            await shell.activate(0)
            await shell.scroll(0, by: 2_113)
            await shell.activate(1)
            for target in [0, 1, 0] {
                let start = Date()
                shell.router.workspace.focus(shell.pane(target))
                var last = ["", ""]
                _ = await HostedEventWait.poll(shell.window, shell.hosting, within: 1.5) {
                    for i in 0...1 {
                        let r = shell.read(i)
                        let now = "\(r.surface.rawValue), first line \(pt(r.firstLineTop)), \(r.line?.description ?? "no line")"
                        if now != last[i] {
                            last[i] = now
                            say("switch to \(shell.name(target)) \(fit) · +\(HostedEventWait.ms(since: start)) ms · pane \(shell.name(i)): \(now)")
                        }
                    }
                    return false
                }
                say("switch to \(shell.name(target)) \(fit) · the keyboard is with \(shell.window.firstResponder.map { String(describing: type(of: $0)) } ?? "nothing")")
            }
        }
    }

    /// How long a switch takes to put both panes' words up, by note length.
    @Test(arguments: [120, 1_200])
    func whatASwitchCosts(_ blocks: Int) async throws {
        try await SplitWorld.withSplit(.large, blocks: blocks) { shell in
            var times: [String] = []
            for target in [0, 1, 0, 1, 0, 1] {
                let start = Date()
                shell.router.workspace.focus(shell.pane(target))
                let came = await HostedEventWait.poll(shell.window, shell.hosting, within: 20) {
                    (shell.editor(in: target)?.string.utf16.count ?? 0) >= shell.note(in: target).length
                        && shell.wholeNoteView(in: 1 - target) != nil
                }
                times.append(came ? "\(HostedEventWait.ms(since: start))" : "never")
                await shell.rest(0.8)
            }
            say("cost · \(blocks) blocks, \(shell.a.length) characters · ms per switch until both panes hold their words: \(times.joined(separator: ", "))")
        }
    }
}
