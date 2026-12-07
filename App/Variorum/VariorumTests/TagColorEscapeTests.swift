//
//  TagColorEscapeTests.swift
//  VariorumTests (Mac)
//
//  ⎋ in Settings ▸ Tags' colour popover abandons the draft, held or not
//  (P-1151-R1-2), driven by a REAL key event: a ⎋ key-down posted to the
//  app's event queue (`NSApp.postEvent`), which the app's own main loop
//  dequeues through its local event monitors and then `sendEvent` — the road
//  a hardware key takes once the window server has addressed it. A direct
//  call to the reader's closure, or `NSApp.sendEvent`, would skip the
//  dequeue and with it the very question asked here: whether the reader's
//  monitor takes the key.
//
//  ADDRESSED as the live app addresses it: a SwiftUI popover's window is a
//  CHILD of the window it hangs from, and that parent stays KEY, so the
//  keyboard's events are addressed to the PARENT (VX-179's measurement, the
//  rule `CommentPanelKeys.delivers`; the When grid's popover met the same
//  shape — `LibraryWhenGridKeysTests`). A rig that addresses ⎋ to the
//  popover's own window drives a road no keyboard takes.
//
//  The door is the real `TagColorDoor`, its popover opened by its swatch's
//  own act (`TagColorDoorProbe`), the colour drafted by typing into the
//  popover's own hex field. Every claim reads the door's state after the
//  key: what was written, whether the selector abandoned or kept the draft,
//  and whether the popover closed.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("⎋ in the colour popover abandons the draft, held or not", .serialized, .leftWindowsLetGo)
struct TagColorEscapeTests {
    /// What the door wrote, in order.
    @MainActor
    private final class Writes {
        var all: [TagColorChoice?] = []
    }

    /// The real door, its popover up, a colour drafted.
    @MainActor
    private struct Shown {
        let tagID: String
        let window: NSWindow
        let hosting: NSHostingView<AnyView>
        let popover: NSWindow
        let well: TagColorWell.Well
        let selector: TagColorSelector
        let writes: Writes
        /// Whether the draft arrived through the hex field's own editing (the
        /// field editor's `insertText`, the binding's road) — else the brain's
        /// `hexEdited`, so the ⎋ claims are still read.
        let draftedInTheField: Bool

        func close() {
            hosting.rootView = AnyView(EmptyView())
            window.orderOut(nil)
            window.contentView = nil
            window.close()
            if NSColorPanel.sharedColorPanelExists { NSColorPanel.shared.orderOut(nil) }
        }
    }

    /// The drafted colour (the walk's own: `walk` → `#E0A030`).
    private static let drafted: UInt32 = 0xE0A030

    private static func turns(_ count: Int = 10) async {
        for _ in 0..<count { try? await Task.sleep(for: .milliseconds(10)) }
    }

    /// Every `TagColorWell.Well` in the app's visible windows — a popover's
    /// content stands in a window of its own.
    private static func visibleWells() -> [TagColorWell.Well] {
        func find(_ view: NSView?) -> [TagColorWell.Well] {
            guard let view else { return [] }
            if let well = view as? TagColorWell.Well { return [well] }
            return view.subviews.flatMap { find($0) }
        }
        return NSApp.windows.filter(\.isVisible).flatMap { find($0.contentView?.superview ?? $0.contentView) }
    }

    private static func views<T: NSView>(_ type: T.Type, in window: NSWindow) -> [T] {
        func find(_ view: NSView?) -> [T] {
            guard let view else { return [] }
            return ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { find($0) }
        }
        return find(window.contentView?.superview ?? window.contentView)
    }

    /// Whether an `EscapeKeyReader`'s key monitor is installed — the reader's
    /// own state, read without key routing (`LibraryWhenGridKeysTests`' road).
    private static func listening(_ reader: EscapeKeyReader.ReaderView) -> Bool? {
        guard let child = Mirror(reflecting: reader).children.first(where: { $0.label == "monitor" }) else {
            return nil
        }
        // An optional's mirror has one child when it holds a value.
        return !Mirror(reflecting: child.value).children.isEmpty
    }

    /// Mounts the real door, opens its popover by the swatch's own act, and
    /// drafts `drafted` by typing into the popover's hex field.
    private func present(_ tagID: String) async throws -> Shown {
        let stamp = Date(timeIntervalSince1970: 1_782_864_000)
        let tag = VariorumCore.Tag(
            id: tagID, name: "walk", path: "walk", color: "sea", createdAt: stamp, updatedAt: stamp)
        let writes = Writes()
        let hosting = NSHostingView(rootView: AnyView(
            TagColorDoor(tag: tag) { writes.all.append($0) }.padding(24)))
        let window = NSWindow(
            contentRect: NSRect(x: 140, y: 180, width: 240, height: 120),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        window.orderFrontRegardless()
        // Made key: in an active host that is the live app's state (Settings' window key, the
        // popover its child); an inactive host makes no window key, and the parent stands in as
        // the address (`liveAddress`).
        window.makeKey()
        await Self.turns(20)
        let door = try #require(TagColorDoorProbe.doors[tagID], "the premise: the door stands")
        let before = Set(Self.visibleWells().map(ObjectIdentifier.init))
        door.open()
        var opened: TagColorWell.Well?
        var waited = 0
        while opened == nil, waited < 200 {
            await Self.turns(1)
            waited += 1
            opened = Self.visibleWells().first { !before.contains(ObjectIdentifier($0)) }
        }
        let well = try #require(opened, "the premise: the swatch's act opened the popover with its well")
        let popover = try #require(well.window, "the premise: the popover's window")
        let selector = try #require(door.selector(), "the premise: the open popover's brain")
        // Her caret in the hex field, and her typing through its editor.
        var inField = false
        if let field = Self.views(NSTextField.self, in: popover).first(where: \.isEditable),
           popover.makeFirstResponder(field) {
            await Self.turns(3)
            if let editor = popover.firstResponder as? NSTextView {
                editor.insertText("E0A030", replacementRange: editor.selectedRange())
                await Self.turns(5)
                inField = selector.draft == .custom(Self.drafted)
            }
        }
        if !inField { selector.hexEdited("E0A030") }
        #expect(selector.draft == .custom(Self.drafted), "the premise: a drafted colour")
        #expect(writes.all.isEmpty, "the premise: nothing written yet")
        return Shown(
            tagID: tagID, window: window, hosting: hosting, popover: popover, well: well,
            selector: selector, writes: writes, draftedInTheField: inField)
    }

    /// What a key-down monitor installed beside the reader saw.
    @MainActor
    private final class Seen {
        var events: [(window: NSWindow?, number: Int, key: NSWindow?)] = []
        private var monitor: Any?

        func start() {
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                MainActor.assumeIsolated {
                    if event.keyCode == 53 {
                        self?.events.append((event.window, event.windowNumber, NSApp.keyWindow))
                    }
                }
                return event
            }
        }

        func stop() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
        }
    }

    /// ⎋ as a key-down posted to the app's queue, addressed to `window`.
    private static func escape(to window: NSWindow) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, characters: "\u{1B}", charactersIgnoringModifiers: "\u{1B}",
            isARepeat: false, keyCode: 53))
    }

    private static func describe(_ window: NSWindow?) -> String {
        guard let window else { return "none" }
        return "\(type(of: window))#\(window.windowNumber)(key=\(window.isKeyWindow) visible=\(window.isVisible))"
    }

    /// Posts ⎋ addressed to `target` and prints what every party saw: the
    /// windows, the reader and its monitor, the event as a monitor beside the
    /// reader received it, the reader's own guard over that event and the
    /// rule over it, and the door afterwards.
    private func pressEscape(_ shown: Shown, to target: NSWindow, label: String) async throws {
        let readers = Self.views(EscapeKeyReader.ReaderView.self, in: shown.popover)
        let reader = readers.first
        let seen = Seen()
        seen.start()
        NSApp.postEvent(try Self.escape(to: target), atStart: false)
        await Self.turns(30)
        seen.stop()
        let event = seen.events.first
        let oldGuard = event.map { $0.window != nil && $0.window === reader?.window }
        let rule = event.map {
            CommentPanelKeys.delivers(toPanelIn: shown.popover, keyWindow: $0.key, eventWindow: $0.window)
        }
        let staleAfter = reader.flatMap(Self.listening)
        print("TAG COLOUR ESCAPE \(label):",
              "active=\(NSApp.isActive)", "key=\(Self.describe(NSApp.keyWindow))",
              "parent=\(Self.describe(shown.window))", "popover=\(Self.describe(shown.popover))",
              "popover.parent=\(Self.describe(shown.popover.parent))",
              "childOfParent=\(shown.popover.parent === shown.window)",
              "responder=\(shown.popover.firstResponder.map { String(describing: type(of: $0)) } ?? "none")",
              "fieldDrafted=\(shown.draftedInTheField)",
              "readers=\(readers.count)", "readerWindow=\(Self.describe(reader?.window))",
              "| posted to #\(target.windowNumber)",
              "| seen=\(seen.events.map { "event=\(Self.describe($0.window))/#\($0.number) key=\(Self.describe($0.key))" })",
              "| old guard (event.window === reader.window)=\(String(describing: oldGuard))",
              "delivers=\(String(describing: rule))",
              "| after: writes=\(shown.writes.all) open=\(shown.selector.isOpen)",
              "draft=\(String(describing: shown.selector.draft)) held=\(shown.selector.holdsOpen)",
              "doorSelector=\(TagColorDoorProbe.doors[shown.tagID]?.selector() != nil)",
              "popoverVisible=\(shown.popover.isVisible) wellActive=\(shown.well.isActive)",
              "readerListeningAfter=\(String(describing: staleAfter))")
    }

    /// The delivery window a live keyboard would address: the key window when
    /// it is the popover's or its parent's; with no key window in an inactive
    /// host (nothing is key there) the parent, as the live app addresses it.
    /// Any other key window — or none in an active app — is not the door's,
    /// so the test stops there by name rather than send it a ⎋.
    private static func liveAddress(_ shown: Shown) throws -> NSWindow {
        let key = NSApp.keyWindow
        if key == nil, !NSApp.isActive { return shown.window }
        try #require(key === shown.window || key === shown.popover,
                     "the premise: the key window is the door's or its popover's — never the host app's own; it is \(describe(key)) and the app is \(NSApp.isActive ? "active" : "inactive")")
        return try #require(key)
    }

    /// **⎋ in the popover abandons the draft** — the walk's plain case
    /// (`walk`'s popover, `E0A030` typed in the hex field, ⎋): nothing is
    /// written, the selector cancels (its draft dropped — `dismiss`, the
    /// click-away's road, would keep it and write it) and the popover closes.
    /// RED ON OLD: the reader acted only on ⎋ addressed to the popover's OWN
    /// window, and the live keyboard addresses the key parent — the reader
    /// passed ⎋ on, the popover closed through its own close and WROTE the
    /// draft (the walk), or, where nothing routes the key on (this host),
    /// stayed open.
    @Test func escapeAbandonsTheDraft() async throws {
        let shown = try await present("t-escape-plain")
        defer { shown.close() }
        try await pressEscape(shown, to: try Self.liveAddress(shown), label: "plain")
        #expect(shown.writes.all.isEmpty, "⎋ wrote nothing: \(shown.writes.all)")
        #expect(!shown.selector.isOpen && shown.selector.draft == nil,
                "⎋ abandoned the draft (cancel, never the click-away's dismiss): open \(shown.selector.isOpen), draft \(String(describing: shown.selector.draft))")
        #expect(TagColorDoorProbe.doors[shown.tagID]?.selector() == nil && !shown.popover.isVisible,
                "…and the popover closed")
    }

    /// **⎋ while the colour panel holds the popover open** — the walk's held
    /// case: the panel took the well (the popover is non-transient, so its
    /// own ⎋ close is declined), then ⎋. The same claims, and the well lets
    /// the panel go. RED ON OLD: the reader passed the parent-addressed ⎋
    /// on, and the held popover declined its own close — nothing happened.
    @Test func escapeAbandonsTheHeldDraft() async throws {
        let shown = try await present("t-escape-held")
        defer { shown.close() }
        shown.well.activate(true)
        await Self.turns(5)
        try #require(shown.selector.holdsOpen, "the premise: the panel edits the well — the popover holds")
        try await pressEscape(shown, to: try Self.liveAddress(shown), label: "held")
        #expect(shown.writes.all.isEmpty, "⎋ wrote nothing: \(shown.writes.all)")
        #expect(!shown.selector.isOpen && shown.selector.draft == nil,
                "⎋ abandoned the held draft: open \(shown.selector.isOpen), draft \(String(describing: shown.selector.draft))")
        #expect(TagColorDoorProbe.doors[shown.tagID]?.selector() == nil && !shown.popover.isVisible,
                "…and the held popover closed")
        #expect(!shown.well.isActive, "…and its well let the panel go")
    }

    /// **A closed popover's reader stops listening; the next opening's
    /// listens.** SwiftUI never tears a dismissed popover's content down
    /// (`CommentPanelKeys.delivers`' measurement), so a reader that kept its
    /// key monitor would leave one installed per opening, run on every key
    /// the app sees for the session; its popover's closing releases it
    /// (`LibraryWhenKeyMonitor`'s road). The popover closed by ⎋ on the live
    /// address; then the swatch's act opens it again. RED ON OLD: the
    /// monitor outlived the close.
    @Test func aClosedPopoversReaderStopsListening() async throws {
        let shown = try await present("t-escape-reader-released")
        defer { shown.close() }
        let reader = try #require(Self.views(EscapeKeyReader.ReaderView.self, in: shown.popover).first,
                                  "the premise: the popover's reader")
        try #require(Self.listening(reader) == true, "the premise: while the popover is up, its reader listens")
        try await pressEscape(shown, to: try Self.liveAddress(shown), label: "released")
        try #require(!shown.popover.isVisible, "the premise: the popover closed")
        #expect(Self.listening(reader) == false, "its closing released the reader's key monitor")

        let door = try #require(TagColorDoorProbe.doors[shown.tagID], "the premise: the door stands")
        let before = Set(Self.visibleWells().map(ObjectIdentifier.init))
        door.open()
        var opened: TagColorWell.Well?
        var waited = 0
        while opened == nil, waited < 200 {
            await Self.turns(1)
            waited += 1
            opened = Self.visibleWells().first { !before.contains(ObjectIdentifier($0)) }
        }
        let again = try #require(opened?.window, "the premise: the swatch's act opened the popover again")
        let next = try #require(Self.views(EscapeKeyReader.ReaderView.self, in: again).first,
                                "the premise: the re-opened popover's reader")
        #expect(Self.listening(next) == true, "the next opening's reader listens")
    }

    /// **⎋ addressed to the popover's OWN window abandons the draft too** —
    /// the popover made key, which `CommentPanelKeys.delivers` counts as the
    /// popover's: nothing written and the selector closed (the click-away's
    /// road would have written the draft). A guard, green before and after
    /// the live address was taught to the reader: the address is the whole
    /// difference between the two roads. It runs in the normal (background)
    /// host only: in an active test app the harness cannot make the popover's
    /// own window key (`notes/plans/vx-1260/unit-3-active-host.md`).
    @Test(.disabled(
        if: ActiveHostRoad.requested,
        "in an active test app the harness cannot make the popover's own window key — makeKeyAndOrderFront with its field first responder and canBecomeKey true still leaves the door's window key — so this test runs in the normal-host pass"))
    func escapeAddressedToThePopoversOwnWindowAbandonsTheDraft() async throws {
        let shown = try await present("t-escape-own-window")
        defer { shown.close() }
        // The popover made key the way her click in its field makes it: the field first
        // responder in the popover's window, then that window key. An inactive host makes
        // nothing key, and the event's own window — the popover's — stands in.
        if let field = Self.views(NSTextField.self, in: shown.popover).first(where: \.isEditable) {
            shown.popover.makeFirstResponder(field)
        }
        shown.popover.makeKeyAndOrderFront(nil)
        await Self.turns(3)
        try #require(NSApp.keyWindow === shown.popover || (NSApp.keyWindow == nil && !NSApp.isActive),
                     "the premise: the popover is key (or the inactive host has none); the key window is \(Self.describe(NSApp.keyWindow)) and the app is \(NSApp.isActive ? "active" : "inactive"); the popover's window canBecomeKey=\(shown.popover.canBecomeKey), its first responder \(shown.popover.firstResponder.map { "\(type(of: $0))" } ?? "none")")
        try await pressEscape(shown, to: shown.popover, label: "own-window")
        #expect(shown.writes.all.isEmpty && !shown.selector.isOpen,
                "⎋ on the popover's own window abandoned the draft: writes \(shown.writes.all), open \(shown.selector.isOpen)")
    }
}
