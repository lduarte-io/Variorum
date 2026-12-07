//
//  TagColorWellTests.swift
//  VariorumTests (Mac)
//
//  Settings ▸ Tags' colour popover while the system colour panel edits its
//  well (R-1151-4). A popover closes on a click outside it, and the panel is
//  outside it: with SwiftUI's `ColorPicker` the popover had no way to know the
//  panel was editing its well, so her first click in the panel closed the
//  popover and every adjustment after it was lost. The well is now AppKit's
//  own (`TagColorWell` — a subclass, so it must be built by `init(frame:)`),
//  which says when the panel takes it and lets it go; the selector holds the
//  popover open meanwhile (`TagColorSelector.holdsOpen`, read by the
//  popover's `interactiveDismissDisabled`), and ⎋ is heard before the
//  popover's own close so it abandons the draft (P-1151-R1-2).
//
//  What a pin can reach here: the well's class and laid-out size, its own
//  activation and its action (AppKit's `activate`, the panel's colour handed
//  in by `takeColorFrom`, the well's action — the road the panel drives), the
//  panel's answer to the well's own colour, the panel's close, the popover's
//  teardown, the real door leaving while its popover is held, and the face's
//  wiring read from its source. That a real click in the panel leaves the
//  popover standing is the walk's to show.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("R-1151-4 — the colour popover holds while the panel edits its well; ⎋ abandons", .serialized, .leftWindowsLetGo)
struct TagColorWellTests {
    /// The well mounted the way the popover mounts it, over a live selector.
    @MainActor
    private struct Rig {
        let selector: TagColorSelector
        let window: NSWindow
        let hosting: NSHostingView<AnyView>
        let well: NSColorWell

        func close() {
            hosting.rootView = AnyView(EmptyView())
            window.orderOut(nil)
            window.contentView = nil
            window.close()
            if NSColorPanel.sharedColorPanelExists { NSColorPanel.shared.orderOut(nil) }
        }
    }

    /// The well as the popover's face draws it: its value read from the live
    /// selector in the body, so a draft reaches the well (`updateNSView`) the
    /// way it does in the popover.
    private struct Face: View {
        let selector: TagColorSelector

        var body: some View {
            TagColorWell(
                value: selector.wellValue,
                onChange: { selector.wellChanged($0) },
                onActive: { selector.wellActivity($0) })
                .lineLimit(1)
                .fixedSize()
                .padding(8)
        }
    }

    private func mount(stored: TagColorChoice?, writes: @escaping (TagColorChoice?) -> Void) throws -> Rig {
        let selector = TagColorSelector(stored: stored, wellStart: 0x2C6354, write: writes)
        let hosting = NSHostingView(rootView: AnyView(Face(selector: selector)))
        let window = NSWindow(
            contentRect: NSRect(x: 80, y: 80, width: 200, height: 120),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        window.orderFrontRegardless()
        hosting.layoutSubtreeIfNeeded()
        func find(_ view: NSView) -> NSColorWell? {
            if let well = view as? NSColorWell { return well }
            for sub in view.subviews { if let found = find(sub) { return found } }
            return nil
        }
        let well = try #require(find(hosting), "the popover's well is AppKit's own colour well")
        // RED ON OLD: the well was built by `init(style:)`, AppKit's class
        // factory, which returns a plain `NSColorWell` — no override of
        // `TagColorWell.Well` ran, so the selector never heard the panel.
        #expect(type(of: well) == TagColorWell.Well.self,
                "the well is the subclass that says when the panel takes it: \(type(of: well))")
        Self.expectDrawn(well)
        return Rig(selector: selector, window: window, hosting: hosting, well: well)
    }

    /// **The well draws at a size she can press.** Under `.fixedSize()` a
    /// representable takes its own ideal size, which `TagColorWell` leaves to
    /// the `NSColorWell`; a well reporting no size of its own would lay out at
    /// zero — invisible, the popover's door to the colour panel gone, while
    /// every pin that calls `activate` on it still passes. The message carries
    /// what AppKit reports, for the size the representable would then give it.
    private static func expectDrawn(_ well: NSColorWell) {
        #expect(well.frame.width >= 20 && well.frame.height >= 16,
                "the well draws: \(well.frame) — intrinsic \(well.intrinsicContentSize), fitting \(well.fittingSize)")
    }

    /// The panel's colour handed to the well the way the panel hands it: the
    /// well takes the panel's colour and sends its action.
    private func panelMoves(_ well: NSColorWell, to value: UInt32) {
        NSColorPanel.shared.color = NSColor(TagColorInk.literal(value))
        well.takeColorFrom(NSColorPanel.shared)
        _ = well.sendAction(well.action, to: well.target)
    }

    /// Within one step per channel of `value` — the panel may carry the colour
    /// through its own colour space.
    private func near(_ choice: TagColorChoice?, _ value: UInt32) -> Bool {
        guard case .custom(let got) = choice else { return false }
        return [16, 8, 0].allSatisfy { shift in
            abs(Int((got >> shift) & 0xFF) - Int((value >> shift) & 0xFF)) <= 1
        }
    }

    /// **The panel taking the well holds the popover; its changes draft.**
    /// Activated (her press — AppKit's own `activate`), the selector holds the
    /// popover open; the panel moving the well drafts its colour and writes
    /// nothing; the panel closing lets the well go, and the hold with it.
    @Test func thePanelTakingTheWellHoldsThePopoverAndItsChangesDraft() throws {
        var writes: [TagColorChoice?] = []
        let rig = try mount(stored: .token(.sea)) { writes.append($0) }
        defer { rig.close() }
        #expect(!rig.selector.holdsOpen, "the premise: at rest, a click away closes")
        rig.well.activate(true)
        #expect(rig.well.isActive, "the premise: the panel took the well")
        #expect(rig.selector.holdsOpen, "the panel edits the well: the popover holds")
        panelMoves(rig.well, to: 0x3E8C77)
        #expect(near(rig.selector.draft, 0x3E8C77), "the panel's colour drafts: \(String(describing: rig.selector.draft))")
        #expect(rig.selector.isOpen && writes.isEmpty, "…and writes nothing")
        NSColorPanel.shared.close()
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        #expect(!rig.well.isActive, "the panel closing lets the well go")
        #expect(!rig.selector.holdsOpen, "…and the hold with it: a click away closes again")
    }

    /// Lets AppKit and SwiftUI deliver what they queued: the panel's answer
    /// to an activation or a set colour, and the face's update of the well.
    private func spin(_ seconds: TimeInterval = 0.1) {
        RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    }

    /// **Opening the panel drafts nothing** — on the AppKit road, where the
    /// well hands its colour to the panel as it activates and the panel may
    /// hand it back through the well's action. The selector's echo guard
    /// compares exactly; a panel that carries the colour through its own
    /// colour space would hand back a neighbour, which would draft a custom
    /// colour one step from the default — and a click away would then write
    /// it over the default and lose its designed dark ink.
    @Test func openingThePanelDraftsNothingAndAClickAwayWritesNothing() throws {
        var writes: [TagColorChoice?] = []
        let rig = try mount(stored: .token(.sea)) { writes.append($0) }
        defer { rig.close() }
        rig.well.activate(true)
        #expect(rig.selector.holdsOpen, "the premise: the panel took the well")
        spin()
        #expect(rig.selector.draft == nil,
                "the panel's answer to the well's own colour is an echo, never a draft: \(String(describing: rig.selector.draft)) — hex \(rig.selector.hexText)")
        rig.selector.dismiss()
        #expect(writes.isEmpty, "a click away after only opening the panel keeps the default: \(writes)")
    }

    /// **Typing in the hex field while the panel holds the well keeps her
    /// text** — her draft reaches the well (the face's update sets its
    /// colour), and the panel answering that set must not rewrite the field
    /// under her (her lowercase digits into the canonical spelling) or move
    /// the draft.
    @Test func typingWhileThePanelHoldsTheWellKeepsHerText() throws {
        let rig = try mount(stored: nil) { _ in }
        defer { rig.close() }
        rig.well.activate(true)
        #expect(rig.selector.holdsOpen, "the premise: the panel took the well")
        spin()
        rig.selector.hexEdited("3e8c77")
        spin()
        #expect(near(.custom(TagColorInk.srgb(Color(nsColor: rig.well.color))), 0x3E8C77),
                "the premise: her draft reached the well")
        #expect(rig.selector.hexText == "3e8c77", "her text stands: \(rig.selector.hexText)")
        #expect(rig.selector.draft == .custom(0x3E8C77),
                "her draft stands: \(String(describing: rig.selector.draft))")
    }

    /// **The popover closing lets go of the panel**: its well is deactivated
    /// as it leaves (`TagColorWell.dismantleNSView`), so the panel — which
    /// stays open — edits nothing of this tag, and the closed selector hears
    /// nothing. The close runs in the face's order: the selector dismisses,
    /// then the popover's content (the well with it) goes.
    @Test func thePopoverClosingLetsGoOfThePanel() throws {
        var writes: [TagColorChoice?] = []
        let rig = try mount(stored: nil) { writes.append($0) }
        defer { rig.close() }
        rig.well.activate(true)
        #expect(rig.selector.holdsOpen, "the premise: the panel took the well")
        rig.selector.dismiss()
        #expect(rig.well.isActive, "the premise: dismissing the selector alone leaves the well with the panel")
        rig.hosting.rootView = AnyView(EmptyView())
        rig.hosting.layoutSubtreeIfNeeded()
        #expect(!rig.well.isActive, "the well left with the popover and let the panel go")
        #expect(writes.isEmpty && !rig.selector.holdsOpen)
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

    /// **The door leaving while the popover is held settles the draft once**,
    /// as a click away does (P-1151-R2-1). A held popover does not
    /// close on a click outside it, but that click still lands on what it hits
    /// — a Settings pane switch, the row's delete, the window's close — and
    /// those remove the door itself. The real door, mounted; its popover
    /// opened by the swatch's own act; the panel takes its well and drafts;
    /// the host then removes the door. RED ON OLD if SwiftUI tears the
    /// popover down without writing `false` through its `isPresented` binding
    /// (the only road to `close()` before the door's own `onDisappear`): the
    /// draft would be dropped silently. And the well lets the panel go: the
    /// popover's content is not torn down with the door (the well's own
    /// teardown did not run — measured), so the door's close road releases
    /// it (`TagColorWell.Handle`); RED ON OLD without that release.
    @Test func theDoorLeavingWhileHeldSettlesTheDraftOnce() throws {
        let stamp = Date(timeIntervalSince1970: 1_782_864_000)
        let tag = VariorumCore.Tag(
            id: "t-r2-door-leaving", name: "week", path: "week", color: "sea",
            createdAt: stamp, updatedAt: stamp)
        var writes: [TagColorChoice?] = []
        let hosting = NSHostingView(rootView: AnyView(
            TagColorDoor(tag: tag) { writes.append($0) }.padding(24)))
        let window = NSWindow(
            contentRect: NSRect(x: 120, y: 160, width: 240, height: 120),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        window.orderFrontRegardless()
        defer {
            hosting.rootView = AnyView(EmptyView())
            window.orderOut(nil)
            window.contentView = nil
            window.close()
            if NSColorPanel.sharedColorPanelExists { NSColorPanel.shared.orderOut(nil) }
        }
        spin(0.2)
        let door = try #require(TagColorDoorProbe.doors[tag.id], "the premise: the door stands")
        let before = Set(Self.visibleWells().map(ObjectIdentifier.init))
        door.open()
        var opened: TagColorWell.Well?
        let deadline = Date().addingTimeInterval(2)
        while opened == nil, Date() < deadline {
            spin(0.05)
            opened = Self.visibleWells().first { !before.contains(ObjectIdentifier($0)) }
        }
        let well = try #require(opened, "the premise: the swatch's act opened the popover with its well")
        Self.expectDrawn(well)
        let selector = try #require(door.selector(), "the premise: the open popover's brain")
        well.activate(true)
        #expect(selector.holdsOpen, "the premise: the panel edits the well — the popover holds")
        panelMoves(well, to: 0x3E8C77)
        #expect(near(selector.draft, 0x3E8C77) && writes.isEmpty, "the premise: a drafted colour, nothing written yet")
        hosting.rootView = AnyView(EmptyView())
        spin(0.3)
        #expect(TagColorDoorProbe.doors[tag.id] == nil, "the premise: the door left")
        #expect(writes.count == 1 && near(writes.first ?? nil, 0x3E8C77),
                "the door leaving settles the drafted colour exactly once: \(writes)")
        #expect(!well.isActive,
                "…and its well lets the panel go (the well still shown: \(Self.visibleWells().contains { $0 === well }))")
    }

    /// **The row's own swatch pressed while its popover is held changes
    /// nothing** (P-1151-R4-1). A held popover does not close on a click
    /// outside it, and the swatch it hangs from is outside it, so that press
    /// lands on the door. Starting a fresh selector there drops the draft
    /// unwritten, and the fresh one does not hold while the panel still edits
    /// the well — her next click in the panel closes the popover. The real
    /// door, its popover opened by the swatch's own act, the panel holding a
    /// drafted colour; then the swatch's act again. RED ON OLD: a new brain,
    /// not holding, over a well still the panel's, nothing written.
    @Test func pressingTheOpenDoorAgainChangesNothing() throws {
        let stamp = Date(timeIntervalSince1970: 1_782_864_000)
        let tag = VariorumCore.Tag(
            id: "t-r4-door-pressed-again", name: "week", path: "week", color: "sea",
            createdAt: stamp, updatedAt: stamp)
        var writes: [TagColorChoice?] = []
        let hosting = NSHostingView(rootView: AnyView(
            TagColorDoor(tag: tag) { writes.append($0) }.padding(24)))
        let window = NSWindow(
            contentRect: NSRect(x: 120, y: 160, width: 240, height: 120),
            styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        window.orderFrontRegardless()
        defer {
            hosting.rootView = AnyView(EmptyView())
            window.orderOut(nil)
            window.contentView = nil
            window.close()
            if NSColorPanel.sharedColorPanelExists { NSColorPanel.shared.orderOut(nil) }
        }
        spin(0.2)
        let door = try #require(TagColorDoorProbe.doors[tag.id], "the premise: the door stands")
        let before = Set(Self.visibleWells().map(ObjectIdentifier.init))
        door.open()
        var opened: TagColorWell.Well?
        let deadline = Date().addingTimeInterval(2)
        while opened == nil, Date() < deadline {
            spin(0.05)
            opened = Self.visibleWells().first { !before.contains(ObjectIdentifier($0)) }
        }
        let well = try #require(opened, "the premise: the swatch's act opened the popover with its well")
        let selector = try #require(door.selector(), "the premise: the open popover's brain")
        well.activate(true)
        #expect(selector.holdsOpen, "the premise: the panel edits the well — the popover holds")
        panelMoves(well, to: 0x3E8C77)
        #expect(near(selector.draft, 0x3E8C77) && writes.isEmpty, "the premise: a drafted colour, nothing written yet")
        door.open()
        spin(0.3)
        // Read through the door, as the face reads it: its brain now.
        let after = door.selector()
        #expect(after === selector, "the press left the open popover's brain in place")
        #expect(after?.holdsOpen == true, "…the popover still holding while the panel edits the well")
        #expect(near(after?.draft, 0x3E8C77) && writes.isEmpty,
                "…its draft kept and nothing written: \(String(describing: after?.draft)), \(writes)")
        #expect(well.isActive, "…and the well still the panel's")
    }

    /// **The face's wiring, read**: the popover's content holds while the
    /// selector says so, and ⎋ — heard by the popover's own key reader — takes
    /// the abandoning road, never the click-away's.
    @Test func theHeldPopoverAndEscapeAreWiredInTheFace() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Variorum")
        let source = try String(
            contentsOf: root.appendingPathComponent("Features/Settings/TagColorDoor.swift"), encoding: .utf8)
        #expect(source.contains(".interactiveDismissDisabled(selector.holdsOpen)"),
                "the popover's content holds while the panel edits the well")
        #expect(source.contains(".background(EscapeKeyReader { cancel() })"),
                "⎋ takes the abandoning road")
        let cancel = try #require(source.range(of: "private func cancel() {"))
        let next = try #require(source.range(of: "}", range: cancel.upperBound..<source.endIndex))
        #expect(source[cancel.upperBound..<next.lowerBound].contains("selector?.cancel()"),
                "…which abandons the draft (never `dismiss`, the click-away's)")
        #expect(!source.contains("ColorPicker("), "the well is AppKit's own, which says when the panel takes it")
    }

    /// ⎋ is ⎋ with no command, option or control held.
    @Test func escapeIsTheBareEscapeKey() {
        #expect(EscapeKeyReader.isEscape(keyCode: 53, modifiers: []))
        #expect(EscapeKeyReader.isEscape(keyCode: 53, modifiers: [.shift]))
        #expect(!EscapeKeyReader.isEscape(keyCode: 53, modifiers: [.command]))
        #expect(!EscapeKeyReader.isEscape(keyCode: 36, modifiers: []), "⏎ is not ⎋")
    }
}
