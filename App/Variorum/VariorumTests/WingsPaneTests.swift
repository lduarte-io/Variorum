//
//  WingsPaneTests.swift
//  VariorumTests (Mac)
//
//  VX-1088 — Settings ▸ Wings (`Features/Settings/WingsPane.swift`): its place
//  among the panes, its searchable rows, its declared doors; the reorder
//  drag's pure rule (`WingsPaneDrag.swift` — the Open list's idiom: two
//  half-card drops per card naming one gap per boundary, the dragged card's own
//  slots offering nothing, an end zone, a line placed from the cards' measured
//  frames, a drop acting only on its own pane's drag); the header's geometry
//  in the widest voice; and the switcher's colour dot (`WingDot` — a menu
//  image that keeps its colour).
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("VX-1088 — Settings ▸ Wings: the pane, its drag and the dots")
struct WingsPaneTests {
    // MARK: - The pane's place and rows

    @Test func wingsIsTheTwelfthPaneAfterTags() throws {
        let panes = SettingsPane.allCases
        #expect(panes.count == 12)
        let index = try #require(panes.firstIndex(of: .wings))
        #expect(panes[index - 1] == .tags && panes[index + 1] == .mcp)
        #expect(SettingsPane.wings.title == "Wings")
        #expect(SettingsPane.wings.blurb == WingsPaneCopy.blurb)
        #expect(AppSettingsView.rowIDsRendered[.wings]
                    == ["wingsStarred", "wingsOrder", "wingsColour", "wingsAllSearch", "wingsAllStarred", "wingsDoors"])
        #expect(SettingsCatalog.title("wingsStarred") == "Starred in the sidebar shows")
        #expect(SettingsCatalog.title("wingsAllSearch") == "Take part in all-wings search")
        #expect(SettingsCatalog.title("wingsAllStarred") == "Show in all-wings Starred")
    }

    @Test func theSearchFindsThePaneByItsWords() {
        func firstSetting(_ word: String) -> SettingsFinding? {
            SettingsSearch.findings(matching: word, in: SettingsSearch.settingsEntries).first { $0.kind == .setting }
        }
        for word in ["wings", "wing order", "all-wings search", "all wings", "wing colour"] {
            #expect(firstSetting(word)?.pane == .wings, "“\(word)” lands on Settings ▸ Wings")
        }
        #expect(SettingsSearch.findings(matching: "starred", in: SettingsSearch.settingsEntries)
                    .contains { $0.pane == .wings }, "“starred” finds the Starred choice")
    }

    /// **The header's geometry oracle** (the MCP pane's W-UX-18 measure): the
    /// pane's line fits the Settings header's two lines in Terminal's mono —
    /// the widest voice — at the detail column's room.
    @Test func thePanesLineFitsTheHeadersTwoLinesInTerminal() {
        let room: CGFloat = AppSettingsView.detailWidth - 2 * 18
        let mono = NSFont.monospacedSystemFont(ofSize: 11.5, weight: .regular)
        let text = NSAttributedString(string: SettingsPane.wings.blurb, attributes: [.font: mono])
        let rect = text.boundingRect(
            with: NSSize(width: room, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading])
        let lineHeight = NSLayoutManager().defaultLineHeight(for: mono)
        #expect((rect.height / lineHeight).rounded() <= 2,
                "\(rect.height / lineHeight) lines at \(room) pt: \(SettingsPane.wings.blurb)")
    }

    @Test func thePaneDeclaresItsDoorsOnce() {
        for id in [CapabilityID.reorderWing, .setWingColor, .setWingInAllWings, .setWingInAllStarred,
                   .setStarredScope] {
            #expect(CapabilityRegistry.all.filter { $0.id == id }.count == 1, "\(id) declared once")
            #expect(CapabilityRegistry.capability(id).doors.contains(.surface))
            #expect(WingsPane.surfaceCapabilities.contains(id), "\(id): the pane renders it")
        }
        for id in [CapabilityID.newWing, .renameWing, .deleteWing, .moveWingContents] {
            #expect(WingsPane.surfaceCapabilities.contains(id), "\(id): the switcher's act joins as a door")
        }
        #expect(WingsPane.contextMenuCapabilities == [.reorderWing])
    }

    @Test func theChordIsSaidForTheFirstNinePlacesOnly() {
        #expect(WingsPaneCopy.chord(place: 0) == "\u{2318}1")
        #expect(WingsPaneCopy.chord(place: 8) == "\u{2318}9")
        #expect(WingsPaneCopy.chord(place: 9) == nil)
        #expect(WingsPaneCopy.holds(Queries.WingContents(notes: 0, books: 0, gatherings: 0, tags: 0)) == "Empty")
        #expect(WingsPaneCopy.holds(Queries.WingContents(notes: 41, books: 3, gatherings: 2, tags: 12))
                    == "3 books, 2 gatherings, 41 notes and 12 tags", "the frame's own words")
    }

    // MARK: - The drag's rule

    private let rows = ["", "w-a", "w-b", "w-c"]

    /// One boundary's two halves name ONE gap, so the line never flickers
    /// between them; the end zone names the last slot.
    @Test func oneBoundarysTwoHalvesNameOneGap() {
        #expect(WingsPaneDrop.gap(.after("w-a"), rows: rows, dragged: "") == 2)
        #expect(WingsPaneDrop.gap(.before("w-b"), rows: rows, dragged: "") == 2)
        #expect(WingsPaneDrop.gap(.end, rows: rows, dragged: "") == 4)
        #expect(WingsPaneDrop.gap(.after("w-c"), rows: rows, dragged: "") == 4)
    }

    /// The dragged card's own slots offer nothing — no line and no move.
    @Test func theDraggedCardsOwnSlotsOfferNothing() {
        for target in [WingsPaneDrop.Target.before("w-b"), .after("w-b"), .after("w-a"), .before("w-c")] {
            #expect(WingsPaneDrop.gap(target, rows: rows, dragged: "w-b") == nil, "\(target)")
            #expect(WingsPaneDrop.placement(target, rows: rows, dragged: "w-b") == nil)
        }
        #expect(WingsPaneDrop.gap(.before("gone"), rows: rows, dragged: "w-b") == nil, "a card no longer listed")
        #expect(WingsPaneDrop.gap(.end, rows: rows, dragged: "gone") == nil, "a drag of no listed card")
    }

    @Test func aDropNamesThePlaceOperationsPlacement() {
        #expect(WingsPaneDrop.placement(.before("w-a"), rows: rows, dragged: "w-c") == .before("w-a"))
        #expect(WingsPaneDrop.placement(.after("w-a"), rows: rows, dragged: "w-c") == .before("w-b"))
        #expect(WingsPaneDrop.placement(.end, rows: rows, dragged: "") == .after("w-c"))
        #expect(WingsPaneDrop.placement(.before(""), rows: rows, dragged: "w-c") == .before(""))
    }

    /// The line is placed from the cards' MEASURED frames — centred in the gap
    /// a target names, half a gap outside the first and last card — and is
    /// absent where nothing would move or nothing is measured.
    @Test func theLineSitsInTheGapItNames() throws {
        let frames = [
            CGRect(x: 0, y: 0, width: 400, height: 90),
            CGRect(x: 0, y: 100, width: 400, height: 120),
            CGRect(x: 0, y: 230, width: 400, height: 120),
            CGRect(x: 0, y: 360, width: 400, height: 120),
        ]
        let half = WingsPaneDrop.lineThickness / 2
        let between = try #require(WingsPaneDrop.lineTop(
            .after("w-a"), rows: rows, dragged: "", frames: frames, spacing: 10))
        #expect(between == 225 - half, "between w-a's bottom (220) and w-b's top (230)")
        #expect(WingsPaneDrop.lineTop(.before("w-b"), rows: rows, dragged: "", frames: frames, spacing: 10)
                    == between, "the boundary's other half: the same line")
        #expect(WingsPaneDrop.lineTop(.before(""), rows: rows, dragged: "w-c", frames: frames, spacing: 10)
                    == -5 - half, "half a gap above the first card")
        #expect(WingsPaneDrop.lineTop(.end, rows: rows, dragged: "", frames: frames, spacing: 10)
                    == 485 - half, "half a gap below the last card")
        #expect(WingsPaneDrop.lineTop(.after("w-a"), rows: rows, dragged: "w-b", frames: frames, spacing: 10)
                    == nil, "the dragged card's own slot: no line")
        #expect(WingsPaneDrop.lineTop(nil, rows: rows, dragged: "", frames: frames, spacing: 10) == nil)
        #expect(WingsPaneDrop.lineTop(.end, rows: rows, dragged: nil, frames: frames, spacing: 10) == nil,
                "no drag of this pane's in flight")
        #expect(WingsPaneDrop.lineTop(.end, rows: rows, dragged: "", frames: [], spacing: 10) == nil,
                "nothing measured yet")
    }

    /// A drop acts only on a drag that began in THIS pane, and ends the drag
    /// either way.
    @Test func aDropActsOnlyOnItsOwnPanesDrag() {
        let state = WingsPaneDragState()
        let other = WingsPaneDragState()
        state.began("w-c")
        #expect(state.dragInFlight(among: rows) && !state.dragInFlight(among: ["", "w-a"]))
        state.targeted(.before("w-a"), true)
        #expect(state.target == .before("w-a"))
        state.targeted(.before("w-b"), false)
        #expect(state.target == .before("w-a"), "an un-target clears only its own")
        let foreign = WingCardDragToken(wingID: "w-c", paneID: other.paneID)
        #expect(state.placement([foreign], onto: .before("w-a"), rows: rows) == nil)
        #expect(state.dragging == nil && state.target == nil, "the drop ended the drag")
        state.began("w-c")
        let own = WingCardDragToken(wingID: "w-c", paneID: state.paneID)
        let move = state.placement([own], onto: .before("w-a"), rows: rows)
        #expect(move?.wingID == "w-c" && move?.placement == .before("w-a"))
    }

    // MARK: - The dot

    /// Draws `image` into an sRGB bitmap under `appearance` and reads the
    /// centre of the dot back as the numbers the canvas holds.
    ///
    /// The canvas's samples ARE sRGB, so they are read as they stand. Asking
    /// the bitmap for an `NSColor` (`colorAt`) and converting that to sRGB
    /// reads them through the device space the bitmap was made in — numbers
    /// already sRGB re-read as another space's, about twenty a channel
    /// lighter than the ink drawn (plum's light ink #724B7C came back
    /// #86608F) — while the real menu's dot matches the pane's swatch on
    /// screen.
    private static func dotPixel(_ image: NSImage, appearance: NSAppearance.Name) throws -> UInt32 {
        let scale: CGFloat = 2
        let rep = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(image.size.width * scale),
            pixelsHigh: Int(image.size.height * scale), bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
        rep.size = image.size
        let srgb = try #require(rep.retagging(with: .sRGB), "an sRGB canvas, so the ink reads back as drawn")
        let context = try #require(NSGraphicsContext(bitmapImageRep: srgb))
        let drawn = try #require(NSAppearance(named: appearance))
        drawn.performAsCurrentDrawingAppearance {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = context
            image.draw(in: NSRect(origin: .zero, size: image.size))
            NSGraphicsContext.restoreGraphicsState()
        }
        let x = Int(WingDot.diameter / 2 * scale)
        let y = Int(image.size.height / 2 * scale)
        var sample = [Int](repeating: 0, count: 4)
        srgb.getPixel(&sample, atX: x, y: y)
        let color = NSColor(srgbRed: CGFloat(sample[0]) / 255, green: CGFloat(sample[1]) / 255, blue: CGFloat(sample[2]) / 255, alpha: 1)
        func byte(_ c: CGFloat) -> UInt32 { UInt32((c * 255).rounded()) }
        return byte(color.redComponent) << 16 | byte(color.greenComponent) << 8 | byte(color.blueComponent)
    }

    private static func near(_ a: UInt32, _ b: UInt32) -> Bool {
        [16, 8, 0].allSatisfy { shift in abs(Int((a >> shift) & 0xFF) - Int((b >> shift) & 0xFF)) <= 3 }
    }

    /// The ▾ list's image keeps its colour (a template would be drawn in the
    /// menu's one ink) and draws the wing's ink for the appearance it is drawn
    /// in; a row's mark rides after the dot in the same image.
    @Test func theMenuDotKeepsTheWingsColourInBothAppearances() throws {
        let image = WingDot.menuImage(.token(.plum), mark: nil)
        #expect(!image.isTemplate)
        #expect(image.size.width == WingDot.diameter)
        let light = try Self.dotPixel(image, appearance: .aqua)
        let dark = try Self.dotPixel(image, appearance: .darkAqua)
        #expect(Self.near(light, TagColorInk.value(.plum, dark: false)), "light: \(String(light, radix: 16))")
        #expect(Self.near(dark, TagColorInk.value(.plum, dark: true)), "dark: \(String(dark, radix: 16))")
        let custom = WingDot.menuImage(.custom(0x2F5CCF), mark: nil)
        #expect(Self.near(try Self.dotPixel(custom, appearance: .aqua),
                          TagColorInk.value(.custom(0x2F5CCF), dark: false)))
        let marked = WingDot.menuImage(.token(.plum), mark: MCPSharedIcon.symbol)
        #expect(marked.size.width > WingDot.diameter + WingDot.markGap, "the mark rides after the dot")
        #expect(!marked.isTemplate)
    }
}
