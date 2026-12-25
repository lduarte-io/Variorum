//
//  PanePressTests.swift
//  VariorumTests
//
//  A press in the pane that waits makes it the active one, and does there what
//  that press does: a click on a word puts the caret on it, a click on nothing
//  moves nothing, and a right press opens the menu of the note it was pressed
//  in. The real shell with two notes side by side.
//
//  The left press is a real one, queued to the app (`NSApp.postEvent`), so the
//  pane's own monitor hears it before the text view does — the order it has
//  under her hand. That needs the test app in front, and each case says so when
//  it is not. The right press is handed to the same monitor's body and the view
//  is then asked for its menu, with nothing awaited between: AppKit's own order
//  inside one dispatch, without a menu that would hold the main thread.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A press in the pane that waits", .serialized, .leftWindowsLetGo)
struct PanePressTests {
    // MARK: - The left press

    @Test(arguments: SplitFit.allCases)
    func aClickOnAWordPutsTheCaretOnItAndMovesNoPage(_ fit: SplitFit) async throws {
        try await SplitWorld.withSplit(fit) { shell in
            await shell.activate(0)
            await shell.scroll(0, by: 1_207)
            await shell.scroll(1, by: 1_811)
            let before = [shell.read(0), shell.read(1)]
            let line = try #require(before[1].line, "the waiting pane shows a line")
            #expect(line.block > 5, "the instrument scrolled the waiting pane: \(line)")
            let clicked = line.offset + 10
            let editor = try #require(shell.editor(in: 1))
            #expect(!editor.isEditable, "the premise: B waits")

            try await shell.click(try shell.point(ofCharacter: clicked, in: editor), in: 1)

            #expect(shell.router.workspace.focusedPane == shell.pane(1), "one click makes the pane the active one")
            #expect(shell.read(1).selection == NSRange(location: clicked, length: 0),
                    "\(fit): clicked offset \(clicked) · now caret \(shell.read(1).selection)")
            #expect(shell.window.firstResponder === editor && editor.isEditable, "and the next key lands there")
            for i in 0...1 {
                #expect(shell.read(i).line.stands(where: before[i].line),
                        "\(fit), pane \(shell.name(i)): \(String(describing: before[i].line)) → \(String(describing: shell.read(i).line))")
            }
            #expect(shell.commands.focusedBlock?.blockID == shell.b.blocks[shell.b.block(containing: clicked)],
                    "the block she clicked in is the note's current one")
            // A `String` first: `editor.string as NSString` is the view's own live
            // string, and it would hold the key by the time it is read.
            let text: String = editor.string
            (shell.window.firstResponder as? NSTextView)?
                .insertText("q", replacementRange: NSRange(location: NSNotFound, length: 0))
            let typed = editor.string == (text as NSString)
                .replacingCharacters(in: NSRange(location: clicked, length: 0), with: "q")
            #expect(typed, "\(fit): the key typed after the click did not land at \(clicked), and only there; the caret is at \(editor.selectedRange())")
        }
    }

    /// Pressed on nothing — the empty stretch of the pane's own bar — the pane
    /// wakes and its caret, its selection and its page are as she left them.
    @Test func aClickOnNothingWakesThePaneAndMovesNothing() async throws {
        try await SplitWorld.withSplit(.laptop) { shell in
            await shell.scroll(1, by: 1_811)
            let editor = try #require(shell.editor(in: 1))
            let block = try #require(shell.read(1).line?.block)
            let selected = NSRange(location: shell.b.ranges[block].location + 4, length: 15)
            editor.setSelectedRange(selected)
            await shell.activate(0)
            let before = [shell.read(0), shell.read(1)]
            let pane = shell.paneRect(1)
            try await shell.click(CGPoint(x: pane.midX, y: pane.minY + 11), in: 1)
            #expect(shell.router.workspace.focusedPane == shell.pane(1))
            #expect(editor.selectedRange() == selected)
            #expect(shell.window.firstResponder === editor)
            for i in 0...1 { #expect(shell.read(i).line.stands(where: before[i].line), "pane \(shell.name(i))") }
        }
    }

    // MARK: - The right press

    /// The verdict is delivered before the event goes on, so the menu AppKit
    /// asks for in the same dispatch is the live page's.
    @Test func aRightPressOpensTheMenuOfALivePage() async throws {
        #expect(PaneFocusCatcherView.presses.contains(.rightMouseDown), "the pane hears the other button")
        #expect(PaneFocusCatcherView.presses.contains(.leftMouseDown))
        try await SplitWorld.withSplit(.laptop) { shell in
            await shell.activate(0)
            let editor = try #require(shell.editor(in: 1))
            let at = try shell.point(ofCharacter: shell.b.ranges[1].location + 6, in: editor)
            let press = try shell.event(.rightMouseDown, at: at)
            @MainActor func acts() -> Int {
                editor.menu(for: press)?.items
                    .filter { $0.action.map(NSStringFromSelector) == "fire:" }.count ?? 0
            }
            let catcher = try #require(shell.catcher(in: 1))
            #expect(catcher.isWatching && !editor.isEditable, "the premise: B waits and hears a press")
            #expect(acts() == 0, "the premise: a page that waits offers no act")

            catcher.handleLocalMouseDown(press)
            let offered = acts()  // nothing has been awaited since the press
            #expect(offered > 0, "the menu opened over a page that did not yet know it was live")
            #expect(shell.router.workspace.focusedPane == shell.pane(1))
            #expect(shell.commands.activePostID == shell.b.id && shell.commands.handlerCount == 1,
                    "and its acts reach the note they were asked of")
            #expect(editor.isEditable)
        }
    }

    /// A right press does not make a window the key one, so it leaves the panes
    /// of one that is not as they are; a left press wakes a pane there as it
    /// always has.
    @Test func aRightPressLeavesAWindowThatIsNotTheKeyOneAlone() throws {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 300), styleMask: [.titled],
            backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let catcher = PaneFocusCatcherView(frame: NSRect(x: 0, y: 0, width: 400, height: 300))
        window.contentView?.addSubview(catcher)
        var woken = 0
        catcher.onFocus = { woken += 1 }
        catcher.active = true
        defer { catcher.remove() }
        @MainActor func press(_ type: NSEvent.EventType) throws {
            catcher.handleLocalMouseDown(try #require(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: 200, y: 100), modifierFlags: [], timestamp: 0,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        try press(.rightMouseDown)
        #expect(woken == 0, "a pane that draws the read tier is not woken by it")
        try press(.leftMouseDown)
        #expect(woken == 1)
        catcher.waits = true
        try press(.rightMouseDown)
        #expect(woken == 2, "a pane that waits is")
    }

    /// A board's pane keeps its own menu, whose acts run on its own note: the
    /// board is the live one by the time it is asked.
    @Test func aRightPressOnABoardMakesItsNoteTheActiveOneFirst() async throws {
        try await SplitWorld.withSplit(.laptop, blocks: 24, fanned: true) { shell in
            await shell.setMode(.takes, in: 1)
            await shell.activate(0)
            let pane = try #require(shell.inPane(PaneTextView.self, 1).first { !$0.string.isEmpty })
            let at = pane.convert(NSPoint(x: pane.bounds.midX, y: pane.bounds.midY), to: shell.hosting)
            #expect(shell.commands.activePostID == shell.a.id && !shell.commands.takesBoardAttached, "the premise")
            try #require(shell.catcher(in: 1)).handleLocalMouseDown(try shell.event(.rightMouseDown, at: at))
            #expect(shell.commands.activePostID == shell.b.id && shell.commands.takesBoardAttached,
                    "the board answers for the app before its menu is asked for")
            #expect(shell.livePanes(in: 1).count == 1, "and its ring is where she left it")
        }
    }
}

// MARK: - Pressing

extension SplitLine? {
    /// The same line of the note, at the same height in its pane.
    func stands(where other: SplitLine?, within tolerance: CGFloat = 1) -> Bool {
        guard let line = self, let other else { return false }
        return line.offset == other.offset && abs(line.y - other.y) <= tolerance
    }
}

@MainActor
extension SplitShell {
    /// The catcher of one pane.
    func catcher(in index: Int) -> PaneFocusCatcherView? {
        Self.views(PaneFocusCatcherView.self, in: hosting)
            .filter { $0.window != nil }
            .sorted { $0.convert($0.bounds, to: hosting).minX < $1.convert($1.bounds, to: hosting).minX }
            .dropFirst(index).first
    }

    /// Just inside the left edge of a character, in the hosting view's space: a
    /// press there puts the caret before it.
    func point(ofCharacter offset: Int, in view: NSTextView) throws -> CGPoint {
        let onScreen = view.firstRect(forCharacterRange: NSRange(location: offset, length: 1), actualRange: nil)
        try #require(onScreen.width > 0 && onScreen.height > 0, "the character at \(offset) is drawn")
        let inWindow = window.convertPoint(fromScreen: CGPoint(x: onScreen.minX + 1, y: onScreen.midY))
        return hosting.convert(inWindow, from: nil)
    }

    func event(_ type: NSEvent.EventType, at point: CGPoint, after: TimeInterval = 0) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(
            with: type, location: hosting.convert(point, to: nil), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime + after, windowNumber: window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
    }

    /// Her click: a press and its release queued to the app, which dispatches
    /// them on its own turn — the pane's monitor first, then the view under it.
    func click(_ point: CGPoint, in index: Int) async throws {
        try #require(NSApp.isActive, "a queued click reaches its view only in the app that is in front")
        let catcher = try #require(self.catcher(in: index))
        let heard = catcher.focusRequests, watching = catcher.isWatching
        NSApp.postEvent(try event(.leftMouseDown, at: point), atStart: false)
        NSApp.postEvent(try event(.leftMouseUp, at: point, after: 0.06), atStart: false)
        if watching {
            await wait("the click heard by pane \(name(index))") { catcher.focusRequests == heard + 1 }
        }
        await arrive(index)
    }
}
