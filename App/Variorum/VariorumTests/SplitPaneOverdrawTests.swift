//
//  SplitPaneOverdrawTests.swift
//  VariorumTests
//
//  VX-328 — THE LIBRARY IN THE RIGHT PANE STAYS IN ITS PANE. The sighting: with
//  a split open, the Library in the right pane drew past the divider and
//  clipped the left pane's header ("click to edit" read "clicl"), in both
//  voices.
//
//  WHAT CAN DRAW PAST A PANE: the shell gives each pane a fixed width
//  (`RootView.paneRow`) and does not clip it, so a surface whose narrowest
//  layout is wider than its pane is centred on it and spills over both edges.
//
//  TWO ORACLES, one per half of the sighting:
//  - THE FRAME: the pane's own background (`PaneFocusCatcherView`) takes the
//    size the pane's content took, so a content wider than its pane shows as a
//    rectangle that starts left of the divider.
//  - THE PIXELS: the left pane is drawn once with each destination in the right
//    pane. Nothing about the left pane changes, so its picture must not.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("A pane's surface stays inside its pane (VX-328)", .serialized, .leftWindowsLetGo)
struct SplitPaneOverdrawTests {
    /// Where the divider stands: even, and as far right as it can be dragged.
    nonisolated static let dividers: [Double] = [0.5, 0.85]

    /// What the right pane can show beside a note.
    static let destinations: [(name: String, selection: SidebarSelection)] = [
        ("Bookcase", .shelf), ("Library", .library), ("Pool", .poolPosts), ("Snippets", .blocks),
        ("Trash", .recovery), ("Archived", .archived),
    ]

    struct Reading {
        let destination: String
        /// How far the content reaches past the pane's left edge, by its frame.
        let past: CGFloat
        let content: CGRect
        let slot: CGRect
        let left: NSBitmapImageRep?
    }

    /// A long note on the left, waiting, and each destination in turn on the
    /// right, active — the sighting's own state.
    private func readings(
        voice: ThemeVoice, divider: Double, picture: Bool,
        _ body: ([Reading]) throws -> Void
    ) async throws {
        try await SplitWorld.withSplit(.laptop, voice: voice, blocks: 40) { shell in
            for i in 0..<30 {
                let note = try shell.session.operations.createPost(title: "a note called \(i)")
                _ = try shell.session.operations.newBlock(in: note.id, text: "words of note \(i)")
            }
            for name in ["the prince", "field guide", "quicknotes"] {
                _ = try shell.session.operations.createReading(name: name, kind: .book)
            }
            shell.router.workspace.setSplitFraction(at: 0, to: divider)
            await shell.rest(0.6)
            var found: [Reading] = []
            for destination in Self.destinations {
                shell.router.adopt(destination.selection, in: shell.paneB)
                await shell.rest(1.4)
                // The row starts where the sidebar's divider ends and runs to
                // the window's edge; the seam between the panes is 1 pt.
                let rowStart = shell.paneRect(0).minX
                let row = shell.hosting.bounds.width - rowStart
                let widths = PaneLayout.widths(total: row - 1, fractions: shell.router.workspace.splitFractions)
                let slot = CGRect(
                    x: rowStart + widths[0] + 1, y: 0, width: widths[1], height: shell.hosting.bounds.height)
                let content = shell.paneRect(1)
                let whole = SplitShell.bitmap(of: shell.hosting)
                if picture, let whole {
                    SplitShell.keep(whole, "vx328-\(voice.rawValue)-\(divider)-\(destination.name)")
                }
                found.append(Reading(
                    destination: destination.name, past: max(0, slot.minX - content.minX),
                    content: content, slot: slot,
                    left: whole.flatMap { Self.crop($0, of: shell.hosting, to: CGRect(
                        x: rowStart, y: 0, width: widths[0], height: shell.hosting.bounds.height)) }))
            }
            try body(found)
        }
    }

    /// The Library, at an even split and at the narrowest pane the divider
    /// allows: its frame starts at the divider, and the left pane's picture is
    /// the one it has beside every other surface that fits.
    @Test(arguments: [ThemeVoice.terminal, .study], dividers)
    func theLibraryStaysInsideThePane(_ voice: ThemeVoice, _ divider: Double) async throws {
        try await readings(voice: voice, divider: divider, picture: true) { found in
            let library = try #require(found.first { $0.destination == "Library" })
            #expect(library.past <= 0.5,
                    "\(voice.rawValue), divider \(divider): the Library is \(pt(library.content.width)) pt wide in a \(pt(library.slot.width))-pt pane and reaches \(pt(library.past)) pt past the divider")
            for reading in found {
                print("[VX-328] \(voice.rawValue) divider \(divider) · \(reading.destination) · content x \(pt(reading.content.minX)) w \(pt(reading.content.width)) · pane x \(pt(reading.slot.minX)) w \(pt(reading.slot.width)) · past \(pt(reading.past))")
            }
            // The picture beside a surface whose frame fits is the left pane's own.
            guard let fits = found.first(where: { $0.destination != "Library" && $0.past <= 0.5 }),
                  let own = fits.left, let beside = library.left
            else { return }
            for reading in found {
                guard let left = reading.left else { continue }
                let changed = Self.difference(own, left)
                print("[VX-328] \(voice.rawValue) divider \(divider) · left pane beside \(reading.destination) vs beside \(fits.destination) · \(changed.pixels) pixels differ, reaching \(pt(changed.reach)) pt from the divider")
            }
            let changed = Self.difference(own, beside)
            #expect(changed.pixels == 0,
                    "\(voice.rawValue), divider \(divider): \(changed.pixels) pixels of the left pane are drawn over, up to \(pt(changed.reach)) pt from the divider")
        }
    }

    // MARK: - Pixels

    /// The part of a hosting view's picture inside `rect` (the view's space, y down).
    private static func crop(_ rep: NSBitmapImageRep, of view: NSView, to rect: CGRect) -> NSBitmapImageRep? {
        let scale = CGFloat(rep.pixelsWide) / view.bounds.width
        let pixels = CGRect(
            x: (rect.minX * scale).rounded(), y: (rect.minY * scale).rounded(),
            width: (rect.width * scale).rounded(.down), height: (rect.height * scale).rounded(.down))
        return rep.cgImage?.cropping(to: pixels).map(NSBitmapImageRep.init(cgImage:))
    }

    /// How many pixels differ, and how far the farthest one stands from the
    /// right edge, in points.
    private static func difference(
        _ one: NSBitmapImageRep, _ two: NSBitmapImageRep
    ) -> (pixels: Int, reach: CGFloat) {
        guard one.pixelsWide == two.pixelsWide, one.pixelsHigh == two.pixelsHigh,
              let a = rgba(one), let b = rgba(two)
        else { return (-1, 0) }
        let width = one.pixelsWide
        var count = 0
        var leftmost = width
        for i in stride(from: 0, to: a.count, by: 4) {
            let far = (0..<3).contains { abs(Int(a[i + $0]) - Int(b[i + $0])) > 24 }
            guard far else { continue }
            count += 1
            leftmost = min(leftmost, (i / 4) % width)
        }
        return (count, count == 0 ? 0 : CGFloat(width - leftmost) / 2)
    }

    private static func rgba(_ rep: NSBitmapImageRep) -> [UInt8]? {
        guard let image = rep.cgImage else { return nil }
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let drew = bytes.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(
                data: raw.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        return drew ? bytes : nil
    }
}
