//
//  SideColumnRestsTests.swift
//  VariorumTests
//
//  A row with a side column comes to rest, whatever stands beside the column.
//
//  The case that did not: a page that is as wide as its bottom bar lets it be,
//  the bar's label cut to whole characters. Every width the column took gave
//  that page another width, the page gave the row another, and the row gave the
//  column another; the app never answered again (VX-1435,
//  `notes/plans/fixes/vx-1397-split-holds-still.md`, batch V1435).
//
//  The page here is the test's own and it can end the loop: past a limit of
//  layouts it asks for no more than it is offered, so a column that never rests
//  fails this suite and does not hang the host.
//

import AppKit
import SwiftUI
import Testing
@testable import Variorum

@MainActor
@Suite("A row with a side column comes to rest", .serialized, .leftWindowsLetGo)
struct SideColumnRestsTests {
    private static let widthKey = "sideColumnRestsTests"

    /// Read's contents column (leading, 340, down to 240) and the note's side
    /// panel (trailing, 420, down to 280), held at every width a pane of a split
    /// can have in a laptop window and well past it.
    @Test(arguments: [HorizontalEdge.leading, .trailing])
    func atEveryWidthAPaneCanHave(_ edge: HorizontalEdge) async {
        let silence = SilenceEndsTheHost(after: 20)
        silence.listen()
        defer { silence.stop() }
        var restless: [String] = []
        for (n, pane) in stride(from: CGFloat(300), through: 1_000, by: 7).enumerated() {
            // A run whose log stands still is taken for one that hangs.
            if n % 20 == 0 { print("[VX-1435] the column alone, \(edge) · from pane \(Int(pane)) · \(restless.count) restless so far") }
            let page = PageAsWideAsItsLabel()
            await mount(edge, in: pane, beside: page)
            if page.gaveUp {
                restless.append("\(Int(pane)): the page was offered \(page.lastOffered.map { pt($0) }.joined(separator: ", "))")
            }
        }
        #expect(restless.isEmpty, "\(edge): \(restless.count) widths never came to rest\n\(restless.joined(separator: "\n"))")
    }

    // MARK: - The rig

    /// The nesting a pane of a split gives the row: held at the pane's width,
    /// with one frame between that takes its content's own width.
    private func mount(_ edge: HorizontalEdge, in pane: CGFloat, beside page: PageAsWideAsItsLabel) async {
        UserDefaults.standard.removeObject(forKey: Self.widthKey)
        defer { UserDefaults.standard.removeObject(forKey: Self.widthKey) }
        let size = CGSize(width: 1_200, height: 500)
        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let hosting = NSHostingView(rootView:
            SideColumn(
                tokens: .fallback(for: .light), shown: true,
                widthKey: Self.widthKey, subjectKey: "rests", edge: edge,
                ideal: edge == .leading ? NoteIndexColumn.width : 420,
                minimum: edge == .leading ? NoteIndexColumn.minimumWidth : 280
            ) {
                page.layout { Color.clear }
            } panel: {
                Color.clear
            }
            .frame(maxWidth: .infinity)
            .frame(width: pane))
        hosting.frame = CGRect(origin: .zero, size: size)
        window.contentView = hosting
        for _ in 1...4 { await HostedEventWait.turn(window, hosting) }
        window.contentView = nil
        window.close()
    }
}

/// What the bottom bar of Read's pages asks for, and how often it was asked.
@MainActor
private final class PageAsWideAsItsLabel {
    /// Far past what a row that rests needs, and reached in well under a second.
    private static let limit = 600
    private(set) var asked = 0
    private(set) var lastOffered: [CGFloat] = []
    var gaveUp: Bool { asked > Self.limit }

    /// The bar's fixed parts take 236 pt; its label takes half the room past the
    /// first 116, a whole 7-pt character at a time. So the page is 313 wide, or
    /// 320, and never the 319 at which the column would leave it alone.
    func width(offered: CGFloat) -> CGFloat {
        asked += 1
        guard !gaveUp else { return offered }
        lastOffered = lastOffered.suffix(7) + [offered]
        let characters = max(1, ((offered - 116) / 14).rounded(.down))
        return max(offered, 236 + 7 * characters)
    }

    var layout: PageLayout { PageLayout(page: self) }

    struct PageLayout: Layout {
        let page: PageAsWideAsItsLabel

        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            let size = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 200))
            guard size.width.isFinite else { return size }
            return CGSize(width: MainActor.assumeIsolated { page.width(offered: size.width) }, height: size.height)
        }

        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            for subview in subviews { subview.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size)) }
        }
    }
}
