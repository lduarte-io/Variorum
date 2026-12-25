//
//  PaneHeaderSignTests.swift
//  VariorumTests
//
//  Which of two panes is the active one is said by the header's ink, and by
//  nothing else (P-1397-1, PROVISIONAL): the same header, in the voice's full
//  ink where she is and in its muted ink where she is not. Read off the drawn
//  pixels of the real shell; the roles themselves are pinned as roles.
//
//  Beside them, what a pane says for the app only while it is the active one: a
//  receipt, and a ring of the tour.
//

import AppKit
import Foundation
import SwiftUI
import Testing
import VariorumCore
@testable import Variorum

@MainActor
@Suite("The active pane is shown by its header's ink", .serialized, .leftWindowsLetGo)
struct PaneHeaderSignTests {
    @Test(arguments: [ThemeVoice.terminal, .study], [false, true])
    func theSignIsTheVoicesOwnRoles(_ voice: ThemeVoice, _ dark: Bool) {
        let tokens = VoiceTokens.resolve(voice: voice, dark: dark)
        for pane in [PaneMount.Kind.live, .readCheap] {
            #expect(tokens.headerInk(pane) == tokens.ink && tokens.headerAccent(pane) == tokens.accent)
            #expect(tokens.headerStandIn(pane) == tokens.muted)
        }
        #expect(tokens.headerInk(.waiting) == tokens.muted && tokens.headerAccent(.waiting) == tokens.muted)
        #expect(tokens.headerStandIn(.waiting) == tokens.faint, "a note with no name says it too")
    }

    /// Five changes of pane in each voice. The ink follows the active pane; what
    /// is drawn stands where it stood, to the point.
    @Test(arguments: [ThemeVoice.terminal, .study])
    func theInkFollowsTheActivePaneAndNothingElseMoves(_ voice: ThemeVoice) async throws {
        try await SplitWorld.withSplit(.laptop, voice: voice) { shell in
            let dark = shell.hosting.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let settings = try await shell.session.database.read { try Queries.themeSettings($0) }
            let tokens = VoiceTokens.resolve(settings: settings, dark: dark)
            var stood: [CGRect?] = [nil, nil]
            var heights: [CGFloat] = [.nan, .nan]
            for active in [1, 0, 1, 0, 1] {
                await shell.activate(active)
                for i in 0...1 {
                    let reading = shell.read(i)
                    let pane = shell.paneRect(i)
                    let header = try #require(Pixels(
                        of: shell.hosting, CGRect(x: pane.minX, y: 0, width: pane.width, height: reading.pageTop - 2)))
                    let toInk = header.nearest(to: tokens.ink), toMuted = header.nearest(to: tokens.muted)
                    let where_ = "\(voice), \(shell.name(active)) active, pane \(shell.name(i)): ink \(toInk), muted \(toMuted)"
                    if i == active {
                        #expect(toInk <= 28, "its name is in full ink — \(where_)")
                    } else {
                        #expect(toInk >= 48, "nothing of its header is in full ink — \(where_)")
                        #expect(toMuted <= 28, "its name is in the muted one — \(where_)")
                    }
                    let drawn = header.drawn(on: header.commonest())
                    if let before = stood[i] {
                        #expect(abs(drawn.minX - before.minX) <= 1 && abs(drawn.minY - before.minY) <= 1
                                    && abs(drawn.maxX - before.maxX) <= 1 && abs(drawn.maxY - before.maxY) <= 1,
                                "\(where_): the header is drawn in \(drawn), and it was in \(before)")
                        #expect(abs(reading.firstLineTop - heights[i]) <= 0.5)
                    }
                    stood[i] = drawn
                    heights[i] = reading.firstLineTop
                }
            }
        }
    }

    /// The pane's own bar is the header of every pane, a list's too: its lit
    /// doors are lit where she is.
    @Test func aLitDoorOfTheBarIsLitOnlyInTheActivePane() async throws {
        try await SplitWorld.withSplit(.laptop) { shell in
            let dark = shell.hosting.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let settings = try await shell.session.database.read { try Queries.themeSettings($0) }
            let accent = VoiceTokens.resolve(settings: settings, dark: dark).accent
            @MainActor func bar() throws -> Int {
                let pane = shell.paneRect(0)
                return try #require(Pixels(
                    of: shell.hosting, CGRect(x: pane.minX, y: 0, width: 120, height: 22))).nearest(to: accent)
            }
            #expect(shell.router.workspace.history(.primary).canGoBack, "the premise: the ← of pane A is lit")
            await shell.activate(0)
            let active = try bar()
            await shell.activate(1)
            let waiting = try bar()
            #expect(active + 24 <= waiting, "nearest to the accent: \(active) active, \(waiting) waiting")
        }
    }

    // MARK: - What only the active pane says

    /// Two bars on screen, one act: the receipt is said once, under the note it
    /// happened to, and the other bar does not move for it.
    @Test func aReceiptIsSaidByTheActivePanesBarAlone() async throws {
        // A large window: in a laptop's pane the bar has no room for the words.
        try await SplitWorld.withSplit(.large) { shell in
            shell.session.status.receiptStyle = .quiet
            for active in [0, 1] {
                await shell.activate(active)
                shell.session.status.clear()
                await shell.rest(0.5)
                @MainActor func bars() throws -> [Pixels] {
                    try (0...1).map { i in
                        let pane = shell.paneRect(i)
                        return try #require(Pixels(of: shell.hosting, CGRect(
                            x: pane.minX, y: shell.hosting.bounds.height - 26, width: pane.width, height: 24)))
                    }
                }
                let quiet = try bars()
                shell.session.status.receipt("Blocks joined")
                #expect(shell.session.status.quietLine != nil, "the premise: a receipt is speaking")
                await shell.rest(0.6)
                let speaking = try bars()
                #expect(speaking[active].differs(from: quiet[active]) > 60, "pane \(shell.name(active))'s bar says it")
                #expect(speaking[1 - active].differs(from: quiet[1 - active]) == 0,
                        "pane \(shell.name(1 - active))'s bar changed for an act that was not its note's")
            }
        }
    }

    /// Two panes in one mode draw the same control twice, and a step of the tour
    /// points at one.
    @Test func aStepOfTheTourLightsTheActivePanesControlAlone() async throws {
        let spotlight = TourSpotlight()
        spotlight.setGroups([[.readFaceSwitch]])
        let panes = TwoPanes()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 200), styleMask: [.titled],
            backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView: TwoControls(panes: panes).environment(spotlight))
        window.contentView = hosting
        window.makeKeyAndOrderFront(nil)
        defer {
            window.orderOut(nil)
            window.close()
        }
        for active in [0, 1, 0] {
            panes.active = active
            _ = await HostedEventWait.until(window, hosting, within: 2) {
                spotlight.presence[.readFaceSwitch] == 1
                    && (spotlight.frames[.readFaceSwitch]?.midX ?? -1) > (active == 0 ? 0 : 300)
                    && (spotlight.frames[.readFaceSwitch]?.midX ?? 900) < (active == 0 ? 300 : 600)
            }
            #expect(spotlight.presence[.readFaceSwitch] == 1, "one control answers to the step")
            let lit = try #require(spotlight.frames[.readFaceSwitch], "and it says where it is")
            #expect((lit.midX < 300) == (active == 0), "pane \(active)'s, not \(lit)")
        }
    }
}

@MainActor
@Observable
private final class TwoPanes {
    var active = 0
}

private struct TwoControls: View {
    let panes: TwoPanes

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<2, id: \.self) { i in
                Text("edit · read")
                    .tourAnchor(.readFaceSwitch)
                    .frame(width: 300, height: 200)
                    .environment(\.paneMount, panes.active == i ? .live : .waiting)
            }
        }
    }
}

// MARK: - Pixels

/// A piece of the window as it is drawn, in sRGB.
struct Pixels {
    private let bytes: [UInt8]
    private let width: Int
    private let height: Int
    private let scale: CGFloat

    @MainActor init?(of view: NSView, _ rect: CGRect) {
        guard let rep = SplitShell.bitmap(of: view) else { return nil }
        let scale = CGFloat(rep.pixelsWide) / view.bounds.width
        let crop = CGRect(
            x: (rect.minX * scale).rounded(), y: (rect.minY * scale).rounded(),
            width: (rect.width * scale).rounded(.down), height: (rect.height * scale).rounded(.down))
        guard let image = rep.cgImage?.cropping(to: crop), let space = CGColorSpace(name: CGColorSpace.sRGB)
        else { return nil }
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let drew = bytes.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(
                data: raw.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        guard drew else { return nil }
        (self.bytes, width, height, self.scale) = (bytes, image.width, image.height, scale)
    }

    private func apart(_ i: Int, _ red: Int, _ green: Int, _ blue: Int) -> Int {
        max(abs(Int(bytes[i]) - red), abs(Int(bytes[i + 1]) - green), abs(Int(bytes[i + 2]) - blue))
    }

    /// How near the nearest pixel comes to a colour, 0 to 255 in its worst
    /// channel.
    @MainActor func nearest(to color: Color) -> Int {
        guard let c = NSColor(color).usingColorSpace(.sRGB) else { return 255 }
        let (r, g, b) = (Int(c.redComponent * 255), Int(c.greenComponent * 255), Int(c.blueComponent * 255))
        return stride(from: 0, to: bytes.count, by: 4).lazy.map { apart($0, r, g, b) }.min() ?? 255
    }

    /// The ground: the colour most of the piece is.
    func commonest() -> (Int, Int, Int) {
        var seen: [UInt32: Int] = [:]
        for i in stride(from: 0, to: bytes.count, by: 4) {
            seen[UInt32(bytes[i]) << 16 | UInt32(bytes[i + 1]) << 8 | UInt32(bytes[i + 2]), default: 0] += 1
        }
        let most = seen.max { $0.value < $1.value }?.key ?? 0
        return (Int(most >> 16 & 0xFF), Int(most >> 8 & 0xFF), Int(most & 0xFF))
    }

    /// The rectangle everything drawn on `ground` stands in, in points.
    func drawn(on ground: (Int, Int, Int)) -> CGRect {
        var (left, right, top, bottom) = (width, -1, height, -1)
        for y in 0..<height {
            for x in 0..<width where apart((y * width + x) * 4, ground.0, ground.1, ground.2) > 40 {
                left = min(left, x); right = max(right, x)
                top = min(top, y); bottom = max(bottom, y)
            }
        }
        guard right >= left else { return .null }
        return CGRect(x: CGFloat(left) / scale, y: CGFloat(top) / scale,
                      width: CGFloat(right - left + 1) / scale, height: CGFloat(bottom - top + 1) / scale)
    }

    /// How many pixels are not what they were.
    func differs(from other: Pixels) -> Int {
        guard bytes.count == other.bytes.count else { return -1 }
        return stride(from: 0, to: bytes.count, by: 4).count { i in
            other.apart(i, Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2])) > 24
        }
    }
}
